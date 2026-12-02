#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'ExchangeOnlineManagement'; ModuleVersion = '3.0.0' }
<#
.SYNOPSIS
    Reports who has Full Access, Send As, and Send on Behalf on shared mailboxes.

.DESCRIPTION
    READ-ONLY. No permission is added or removed. Uses the ExchangeOnlineManagement
    module (REST-based Get-EXO* cmdlets).

    One CSV row per mailbox and trustee:

      Mailbox, MailboxAddress, PermissionType, Trustee, AccessRights

    PermissionType is FullAccess (Get-EXOMailboxPermission), SendAs
    (Get-EXORecipientPermission), or SendOnBehalf (the GrantSendOnBehalfTo property).
    Inherited permissions, denies, and the built-in NT AUTHORITY\SELF entry are left out.
    Trustees can be user names or group names; a group is not expanded.

    Roles needed: View-Only Recipients is enough to read these permissions
    (the View-Only Organization Management role group has it). No Graph scopes are used.

    The CSV file contains real mailbox and user names. Leave it out of git.

    NOT TESTED against a live tenant. Try it in a test tenant first.

.PARAMETER Mailbox
    One or more mailbox addresses to check. Omit to check every shared mailbox.

.PARAMETER UserPrincipalName
    Optional sign-in name for Connect-ExchangeOnline. Leave out to be prompted.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\M365Reports.

.EXAMPLE
    .\Get-ExoSharedMailboxPermissionReport.ps1
.EXAMPLE
    .\Get-ExoSharedMailboxPermissionReport.ps1 -Mailbox support@example.com,billing@example.com
#>
[CmdletBinding()]
param(
    [string[]]$Mailbox,

    [string]$UserPrincipalName,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'M365Reports')
)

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
    if ($Mailbox) {
        $mailboxes = @($Mailbox | ForEach-Object {
            Get-EXOMailbox -Identity $_ -Properties GrantSendOnBehalfTo -ErrorAction Stop
        })
    }
    else {
        $mailboxes = @(Get-EXOMailbox -ResultSize Unlimited -RecipientTypeDetails SharedMailbox `
            -Properties GrantSendOnBehalfTo)
    }
    Write-Host "Mailboxes to check: $($mailboxes.Count)"

    $rows = [System.Collections.Generic.List[object]]::new()
    $i = 0
    foreach ($mbx in $mailboxes) {
        $i++
        Write-Progress -Activity 'Reading mailbox permissions' -Status $mbx.PrimarySmtpAddress `
            -PercentComplete ([int](100 * $i / [math]::Max($mailboxes.Count, 1)))
        $address = [string]$mbx.PrimarySmtpAddress

        try {
            $full = @(Get-EXOMailboxPermission -UserPrincipalName $mbx.UserPrincipalName -ErrorAction Stop |
                Where-Object { -not $_.IsInherited -and -not $_.Deny -and $_.User -ne 'NT AUTHORITY\SELF' })
            foreach ($p in $full) {
                $rows.Add([PSCustomObject]@{
                    Mailbox        = $mbx.DisplayName
                    MailboxAddress = $address
                    PermissionType = 'FullAccess'
                    Trustee        = [string]$p.User
                    AccessRights   = (@($p.AccessRights) -join ';')
                })
            }

            $sendAs = @(Get-EXORecipientPermission -UserPrincipalName $mbx.UserPrincipalName -ErrorAction Stop |
                Where-Object { $_.Trustee -ne 'NT AUTHORITY\SELF' })
            foreach ($p in $sendAs) {
                $rows.Add([PSCustomObject]@{
                    Mailbox        = $mbx.DisplayName
                    MailboxAddress = $address
                    PermissionType = 'SendAs'
                    Trustee        = [string]$p.Trustee
                    AccessRights   = (@($p.AccessRights) -join ';')
                })
            }
        }
        catch {
            Write-Warning "Could not read permissions for ${address}: $($_.Exception.Message)"
            continue
        }

        foreach ($t in @($mbx.GrantSendOnBehalfTo)) {
            if ([string]::IsNullOrWhiteSpace([string]$t)) { continue }
            $rows.Add([PSCustomObject]@{
                Mailbox        = $mbx.DisplayName
                MailboxAddress = $address
                PermissionType = 'SendOnBehalf'
                Trustee        = [string]$t
                AccessRights   = 'SendOnBehalf'
            })
        }
    }
    Write-Progress -Activity 'Reading mailbox permissions' -Completed

    $sorted = @($rows | Sort-Object Mailbox, PermissionType, Trustee)
    Write-Host "Permission entries found: $($sorted.Count)"

    if ($sorted.Count -eq 0) {
        Write-Host 'No delegated permissions found. No file written.' -ForegroundColor Green
        return
    }

    if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
    $path = Join-Path $OutputFolder "SharedMailboxPermissions_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $sorted | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8

    Write-Host "Report written to $path" -ForegroundColor Green
    Write-Warning 'This file contains real mailbox and user names. Do not commit it to source control.'
}
finally {
    if ($connectedHere) { Disconnect-ExchangeOnline -Confirm:$false -ErrorAction SilentlyContinue | Out-Null }
}
