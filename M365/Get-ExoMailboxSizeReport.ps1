#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'ExchangeOnlineManagement'; ModuleVersion = '3.0.0' }
<#
.SYNOPSIS
    Reports Exchange Online mailbox size against quota.

.DESCRIPTION
    READ-ONLY. Nothing in Exchange Online is changed. Uses the ExchangeOnlineManagement
    module (REST-based Get-EXO* cmdlets).

    One CSV row per mailbox: item count, total size in GB, the warning / prohibit-send /
    prohibit-send-and-receive quotas in GB, the percent of the prohibit-send quota used,
    and the last logon time. Mailboxes at or above -WarnPercent are flagged.

    Roles needed: View-Only Recipients and View-Only Configuration are enough for
    reading these values (the View-Only Organization Management role group has both).
    No Graph scopes are used.

    Sizes come from Get-EXOMailboxStatistics. Exchange returns them as text such as
    "1.2 GB (1,288,490,188 bytes)"; the script reads the byte count from that text.
    An "Unlimited" quota shows as blank.

    The CSV file contains real mailbox names. Leave it out of git.

    NOT TESTED against a live tenant. Try it in a test tenant first.

.PARAMETER RecipientTypeDetails
    Mailbox types to include. Default UserMailbox. Use SharedMailbox, RoomMailbox, and so on as needed.

.PARAMETER WarnPercent
    Flag mailboxes using at least this percent of the prohibit-send quota. Default 80.

.PARAMETER UserPrincipalName
    Optional sign-in name for Connect-ExchangeOnline. Leave out to be prompted.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\M365Reports.

.EXAMPLE
    .\Get-ExoMailboxSizeReport.ps1
.EXAMPLE
    .\Get-ExoMailboxSizeReport.ps1 -RecipientTypeDetails UserMailbox,SharedMailbox -WarnPercent 90
.EXAMPLE
    .\Get-ExoMailboxSizeReport.ps1 -UserPrincipalName admin@example.com
#>
[CmdletBinding()]
param(
    [string[]]$RecipientTypeDetails = @('UserMailbox'),

    [ValidateRange(1, 100)]
    [int]$WarnPercent = 80,

    [string]$UserPrincipalName,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'M365Reports')
)

# Exchange size values come back as text like "1.2 GB (1,288,490,188 bytes)".
# Returns the byte count, or $null for Unlimited / empty values.
function ConvertTo-ByteCount {
    param($Value)
    $text = [string]$Value
    if ($text -match '\(([\d,]+) bytes\)') { return [int64]($Matches[1] -replace ',', '') }
    return $null
}

function ConvertTo-Gb {
    param($Bytes)
    if ($null -eq $Bytes) { return $null }
    return [math]::Round($Bytes / 1GB, 2)
}

# Get-ConnectionInformation needs ExchangeOnlineManagement 3.0 or later. Reuse a session that is
# already open, and only disconnect at the end if this script opened it.
$connectedHere = $false
if (-not (Get-ConnectionInformation -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Connected' })) {
    $connect = @{ ShowBanner = $false }
    if ($UserPrincipalName) { $connect['UserPrincipalName'] = $UserPrincipalName }
    Connect-ExchangeOnline @connect
    $connectedHere = $true
}

try {
    $mailboxes = @(Get-EXOMailbox -ResultSize Unlimited -RecipientTypeDetails $RecipientTypeDetails `
        -Properties IssueWarningQuota, ProhibitSendQuota, ProhibitSendReceiveQuota)
    Write-Host "Mailboxes found: $($mailboxes.Count)"

    $rows = [System.Collections.Generic.List[object]]::new()
    $i = 0
    foreach ($mbx in $mailboxes) {
        $i++
        Write-Progress -Activity 'Reading mailbox statistics' -Status $mbx.UserPrincipalName `
            -PercentComplete ([int](100 * $i / [math]::Max($mailboxes.Count, 1)))

        try {
            $stats = Get-EXOMailboxStatistics -UserPrincipalName $mbx.UserPrincipalName `
                -Properties LastLogonTime -ErrorAction Stop
        }
        catch {
            Write-Warning "Could not read statistics for $($mbx.UserPrincipalName): $($_.Exception.Message)"
            continue
        }

        $sizeBytes = ConvertTo-ByteCount $stats.TotalItemSize
        $sendQuota = ConvertTo-ByteCount $mbx.ProhibitSendQuota
        $percent   = $null
        if ($null -ne $sizeBytes -and $null -ne $sendQuota -and $sendQuota -gt 0) {
            $percent = [math]::Round(100 * $sizeBytes / $sendQuota, 1)
        }

        $rows.Add([PSCustomObject]@{
            DisplayName          = $mbx.DisplayName
            UserPrincipalName    = $mbx.UserPrincipalName
            RecipientTypeDetails = $mbx.RecipientTypeDetails
            ItemCount            = $stats.ItemCount
            SizeGB               = ConvertTo-Gb $sizeBytes
            WarningQuotaGB       = ConvertTo-Gb (ConvertTo-ByteCount $mbx.IssueWarningQuota)
            ProhibitSendGB       = ConvertTo-Gb $sendQuota
            ProhibitSendReceiveGB = ConvertTo-Gb (ConvertTo-ByteCount $mbx.ProhibitSendReceiveQuota)
            PercentOfSendQuota   = $percent
            NearQuota            = ($null -ne $percent -and $percent -ge $WarnPercent)
            LastLogonTime        = $stats.LastLogonTime
        })
    }
    Write-Progress -Activity 'Reading mailbox statistics' -Completed

    $sorted = @($rows | Sort-Object SizeGB -Descending)
    $near = @($sorted | Where-Object { $_.NearQuota })
    Write-Host "Mailboxes reported:                    $($sorted.Count)"
    Write-Host "At or above $WarnPercent% of send quota:       $($near.Count)"

    if ($sorted.Count -eq 0) {
        Write-Host 'No mailboxes to report. No file written.' -ForegroundColor Yellow
        return
    }

    if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
    $path = Join-Path $OutputFolder "MailboxSize_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $sorted | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8

    Write-Host "Report written to $path" -ForegroundColor Green
    Write-Warning 'This file contains real mailbox names. Do not commit it to source control.'
}
finally {
    if ($connectedHere) { Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null }
}
