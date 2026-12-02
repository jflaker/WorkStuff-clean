#Requires -Version 5.1
<#
.SYNOPSIS
    Summarises application deployment status: targeted, success, errors, in progress.

.DESCRIPTION
    READ-ONLY. Nothing in Configuration Manager is changed.

    Uses Get-CMDeployment -FeatureType Application and writes one CSV row per deployment:

      Application, Collection, Purpose, DeploymentId, DeployedAt, Targeted, Success,
      Errors, InProgress, Other, Unknown, SuccessPercent

    Purpose is Required or Available. The counts come from the site's deployment summary,
    which the site refreshes on its own schedule, so they can lag what the console shows
    when you open a single deployment.

    Rows are sorted with the most errors first. Use -OnlyWithErrors to keep just the
    deployments that have at least one error.

    Run it on a PC with the Configuration Manager console installed, as an account with
    at least the Read-only Analyst role. The module is loaded from the console install.

    The CSV file contains real application and collection names. Leave it out of git.

    NOT TESTED against a live site. Try it in a lab first.

.PARAMETER SiteCode
    Three-character site code. Replace <SiteCode>.

.PARAMETER SiteServer
    Site server (SMS Provider) name. Replace <SiteServer>.

.PARAMETER ApplicationName
    Only deployments of applications whose name matches this wildcard, for example 'Adobe*'.

.PARAMETER CollectionName
    Only deployments to collections whose name matches this wildcard.

.PARAMETER OnlyWithErrors
    Keep only deployments with at least one error.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\SCCMReports.

.EXAMPLE
    .\Get-SccmApplicationDeploymentSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>'
.EXAMPLE
    .\Get-SccmApplicationDeploymentSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -OnlyWithErrors
.EXAMPLE
    .\Get-SccmApplicationDeploymentSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -ApplicationName 'Chrome*'
#>
[CmdletBinding()]
param(
    # The three-character site code, for example the one shown in the console. Replace <SiteCode>.
    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9]{3}$')]
    [string]$SiteCode,

    # Site server (SMS Provider) name. Replace <SiteServer>.
    [Parameter(Mandatory)]
    [string]$SiteServer,
    [string]$ApplicationName,

    [string]$CollectionName,

    [switch]$OnlyWithErrors,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'SCCMReports')
)

# ---- Connect to the site -----------------------------------------------------------
# The console install provides the ConfigurationManager module and sets SMS_ADMIN_UI_PATH.
if (-not (Get-Module -Name ConfigurationManager)) {
    if (Get-Module -ListAvailable -Name ConfigurationManager) {
        Import-Module ConfigurationManager -ErrorAction Stop
    }
    elseif ($env:SMS_ADMIN_UI_PATH) {
        Import-Module (Join-Path (Split-Path -Path $env:SMS_ADMIN_UI_PATH -Parent) 'ConfigurationManager.psd1') -ErrorAction Stop
    }
    else {
        throw 'ConfigurationManager module not found. Install the Configuration Manager console on this PC, or import the module first.'
    }
}
if (-not (Get-PSDrive -Name $SiteCode -PSProvider CMSite -ErrorAction SilentlyContinue)) {
    New-PSDrive -Name $SiteCode -PSProvider CMSite -Root $SiteServer -ErrorAction Stop | Out-Null
}

Push-Location "${SiteCode}:"
try {
    $deployParams = @{ FeatureType = 'Application' }
    if ($CollectionName) { $deployParams['CollectionName'] = $CollectionName }
    $deployments = @(Get-CMDeployment @deployParams)

    if ($ApplicationName) {
        $deployments = @($deployments | Where-Object { $_.ApplicationName -like $ApplicationName -or $_.SoftwareName -like $ApplicationName })
    }
    Write-Host "Application deployments found: $($deployments.Count)"

    $rows = foreach ($d in $deployments) {
        $targeted = [int]$d.NumberTargeted
        $success  = [int]$d.NumberSuccess
        [PSCustomObject]@{
            Application    = $(if ($d.ApplicationName) { $d.ApplicationName } else { $d.SoftwareName })
            Collection     = $d.CollectionName
            Purpose        = $(switch ([int]$d.DeploymentIntent) { 1 { 'Required' } 2 { 'Available' } default { [string]$d.DeploymentIntent } })
            DeploymentId   = $d.DeploymentID
            DeployedAt     = $d.DeploymentTime
            Targeted       = $targeted
            Success        = $success
            Errors         = [int]$d.NumberErrors
            InProgress     = [int]$d.NumberInProgress
            Other          = [int]$d.NumberOther
            Unknown        = [int]$d.NumberUnknown
            SuccessPercent = $(if ($targeted -gt 0) { [math]::Round(100 * $success / $targeted, 1) } else { $null })
        }
    }
    $rows = @($rows)
    if ($OnlyWithErrors) { $rows = @($rows | Where-Object { $_.Errors -gt 0 }) }
    $rows = @($rows | Sort-Object @{ Expression = 'Errors'; Descending = $true }, Application)

    $withErrors = @($rows | Where-Object { $_.Errors -gt 0 })
    Write-Host "Deployments reported:         $($rows.Count)"
    Write-Host "Deployments with errors:      $($withErrors.Count)"

    if ($rows.Count -eq 0) {
        Write-Host 'Nothing to report. No file written.' -ForegroundColor Yellow
        return
    }

    $rows | Select-Object -First 10 | Format-Table Application, Collection, Purpose, Targeted, Success, Errors, InProgress -AutoSize

    if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
    $path = Join-Path $OutputFolder "AppDeploymentSummary_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $rows | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8
    Write-Host "Report written to $path" -ForegroundColor Green
}
finally {
    Pop-Location
}
