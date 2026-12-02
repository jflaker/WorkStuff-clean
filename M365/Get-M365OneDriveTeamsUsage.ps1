#Requires -Version 5.1
#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Reports
<#
.SYNOPSIS
    Summarises OneDrive storage and Teams activity from the Microsoft 365 usage reports.

.DESCRIPTION
    READ-ONLY. Nothing in the tenant is changed. Downloads two Microsoft 365 usage
    reports through the Microsoft Graph PowerShell SDK, saves each as a CSV, and prints
    a short summary:

      OneDrive   accounts, total storage used, accounts above -QuotaWarnPercent of their
                 allocation, accounts with no activity for -InactiveDays, and the -Top
                 largest accounts.
      Teams      users in the report, users with any activity in the period, and users
                 with none.

    Files written:
      OneDriveUsage_<period>_<timestamp>.csv
      TeamsUserActivity_<period>_<timestamp>.csv

    Delegated scope requested (read-only):
      Reports.Read.All

    The signed-in account needs a role that can read usage reports (for example
    Reports Reader or Global Reader). Microsoft reports lag by about two days.

    If the tenant hides user names in reports (Microsoft 365 admin center, Settings,
    Org settings, Reports), the names in the CSV are hashed. That is a tenant setting;
    the script does not change it.

    The CSV files contain real account names. Leave them out of git.

    NOT TESTED against a live tenant. Try it in a test tenant first.

.PARAMETER Period
    Report period: D7, D30, D90, or D180. Default D30.

.PARAMETER InactiveDays
    A OneDrive account counts as inactive when its last activity is older than this
    many days, or missing. Default 90.

.PARAMETER QuotaWarnPercent
    Flag OneDrive accounts using at least this percent of their allocation. Default 80.

.PARAMETER Top
    How many of the largest OneDrive accounts to show. Default 10.

.PARAMETER OutputFolder
    Where the CSV files go. Defaults to Documents\M365Reports.

.EXAMPLE
    .\Get-M365OneDriveTeamsUsage.ps1
.EXAMPLE
    .\Get-M365OneDriveTeamsUsage.ps1 -Period D90 -InactiveDays 120 -Top 25
#>
[CmdletBinding()]
param(
    [ValidateSet('D7', 'D30', 'D90', 'D180')]
    [string]$Period = 'D30',

    [ValidateRange(1, 3650)]
    [int]$InactiveDays = 90,

    [ValidateRange(1, 100)]
    [int]$QuotaWarnPercent = 80,

    [ValidateRange(1, 1000)]
    [int]$Top = 10,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'M365Reports')
)

$scopes = @('Reports.Read.All')

$ctx = Get-MgContext
if (-not $ctx -or @($scopes | Where-Object { $ctx.Scopes -notcontains $_ }).Count -gt 0) {
    Connect-MgGraph -Scopes $scopes -NoWelcome | Out-Null
}

if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'

# ---- OneDrive ----------------------------------------------------------------------
$oneDrivePath = Join-Path $OutputFolder "OneDriveUsage_${Period}_$stamp.csv"
Get-MgReportOneDriveUsageAccountDetail -Period $Period -OutFile $oneDrivePath

$oneDrive = @(Import-Csv -Path $oneDrivePath | Where-Object { $_.'Is Deleted' -ne 'True' })
$cutoff = (Get-Date).AddDays(-$InactiveDays)

$accounts = foreach ($r in $oneDrive) {
    $used      = 0.0; [void][double]::TryParse($r.'Storage Used (Byte)', [ref]$used)
    $allocated = 0.0; [void][double]::TryParse($r.'Storage Allocated (Byte)', [ref]$allocated)
    $last      = [datetime]::MinValue
    $hasLast   = [datetime]::TryParse($r.'Last Activity Date', [ref]$last)
    [PSCustomObject]@{
        Owner       = $r.'Owner Principal Name'
        UsedGB      = [math]::Round($used / 1GB, 2)
        PercentUsed = $(if ($allocated -gt 0) { [math]::Round(100 * $used / $allocated, 1) } else { $null })
        Inactive    = (-not $hasLast) -or ($last -lt $cutoff)
    }
}
$accounts = @($accounts)

$totalGb  = [math]::Round((($accounts | Measure-Object UsedGB -Sum).Sum), 1)
$nearFull = @($accounts | Where-Object { $null -ne $_.PercentUsed -and $_.PercentUsed -ge $QuotaWarnPercent })
$inactive = @($accounts | Where-Object { $_.Inactive })

Write-Host ''
Write-Host "OneDrive ($Period)" -ForegroundColor Cyan
Write-Host "  Accounts:                         $($accounts.Count)"
Write-Host "  Total storage used:               $totalGb GB"
Write-Host "  At or above $QuotaWarnPercent% of allocation:    $($nearFull.Count)"
Write-Host "  No activity in $InactiveDays days:         $($inactive.Count)"
Write-Host "  Largest $Top accounts:"
$accounts | Sort-Object UsedGB -Descending | Select-Object -First $Top |
    Format-Table Owner, UsedGB, PercentUsed -AutoSize

# ---- Teams -------------------------------------------------------------------------
$teamsPath = Join-Path $OutputFolder "TeamsUserActivity_${Period}_$stamp.csv"
Get-MgReportTeamUserActivityUserDetail -Period $Period -OutFile $teamsPath

$teams = @(Import-Csv -Path $teamsPath | Where-Object { $_.'Is Deleted' -ne 'True' })
$activityColumns = @('Team Chat Message Count', 'Private Chat Message Count', 'Call Count', 'Meeting Count')

$teamsActive = @($teams | Where-Object {
    $row = $_
    $sum = 0
    foreach ($col in $activityColumns) {
        $n = 0
        if ([int]::TryParse([string]$row.$col, [ref]$n)) { $sum += $n }
    }
    $sum -gt 0
})

Write-Host "Teams ($Period)" -ForegroundColor Cyan
Write-Host "  Users in report:                  $($teams.Count)"
Write-Host "  With chat, call, or meeting use:  $($teamsActive.Count)"
Write-Host "  With none:                        $($teams.Count - $teamsActive.Count)"

Write-Host ''
Write-Host "OneDrive report: $oneDrivePath" -ForegroundColor Green
Write-Host "Teams report:    $teamsPath" -ForegroundColor Green
Write-Warning 'These files contain real account names. Do not commit them to source control.'
