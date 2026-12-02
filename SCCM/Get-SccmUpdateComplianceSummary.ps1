#Requires -Version 5.1
<#
.SYNOPSIS
    Summarises software update deployment compliance per deployment.

.DESCRIPTION
    READ-ONLY. Nothing in Configuration Manager is changed.

    Uses Get-CMDeployment -FeatureType SoftwareUpdate and writes one CSV row per
    software update deployment (an update group sent to a collection):

      SoftwareUpdateGroup, Collection, DeploymentId, DeployedAt, Targeted, Compliant,
      Errors, InProgress, Other, Unknown, CompliantPercent

    Compliant is the deployment summary's success count. The counts come from the site's
    deployment summary, which the site refreshes on its own schedule, so they can lag the
    console. Two deployments to overlapping collections count the same device twice, so
    do not add rows up to get a fleet-wide figure.

    Rows are sorted with the lowest compliance first. Use -BelowPercent to keep only
    deployments under a threshold.

    Run it on a PC with the Configuration Manager console installed, as an account with
    at least the Read-only Analyst role. The module is loaded from the console install.

    The CSV file contains real collection names. Leave it out of git.

    NOT TESTED against a live site. Try it in a lab first.

.PARAMETER SiteCode
    Three-character site code. Replace <SiteCode>.

.PARAMETER SiteServer
    Site server (SMS Provider) name. Replace <SiteServer>.

.PARAMETER SoftwareName
    Only deployments whose software update group name matches this wildcard, for example '2026-*'.

.PARAMETER CollectionName
    Only deployments to collections whose name matches this wildcard.

.PARAMETER BelowPercent
    Keep only deployments whose compliant percent is below this value, for example 95.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\SCCMReports.

.EXAMPLE
    .\Get-SccmUpdateComplianceSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>'
.EXAMPLE
    .\Get-SccmUpdateComplianceSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -BelowPercent 95
.EXAMPLE
    .\Get-SccmUpdateComplianceSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -SoftwareName '2026-*'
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
    [string]$SoftwareName,

    [string]$CollectionName,

    [ValidateRange(1, 100)]
    [int]$BelowPercent,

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
    $deployParams = @{ FeatureType = 'SoftwareUpdate' }
    if ($SoftwareName)   { $deployParams['SoftwareName']   = $SoftwareName }
    if ($CollectionName) { $deployParams['CollectionName'] = $CollectionName }
    $deployments = @(Get-CMDeployment @deployParams)
    Write-Host "Software update deployments found: $($deployments.Count)"

    $rows = foreach ($d in $deployments) {
        $targeted  = [int]$d.NumberTargeted
        $compliant = [int]$d.NumberSuccess
        [PSCustomObject]@{
            SoftwareUpdateGroup = $d.SoftwareName
            Collection          = $d.CollectionName
            DeploymentId        = $d.DeploymentID
            DeployedAt          = $d.DeploymentTime
            Targeted            = $targeted
            Compliant           = $compliant
            Errors              = [int]$d.NumberErrors
            InProgress          = [int]$d.NumberInProgress
            Other               = [int]$d.NumberOther
            Unknown             = [int]$d.NumberUnknown
            CompliantPercent    = $(if ($targeted -gt 0) { [math]::Round(100 * $compliant / $targeted, 1) } else { $null })
        }
    }
    $rows = @($rows)
    if ($PSBoundParameters.ContainsKey('BelowPercent')) {
        $rows = @($rows | Where-Object { $null -ne $_.CompliantPercent -and $_.CompliantPercent -lt $BelowPercent })
    }
    $rows = @($rows | Sort-Object @{ Expression = { $null -eq $_.CompliantPercent } }, CompliantPercent)

    $withErrors = @($rows | Where-Object { $_.Errors -gt 0 })
    Write-Host "Deployments reported:     $($rows.Count)"
    Write-Host "Deployments with errors:  $($withErrors.Count)"

    if ($rows.Count -eq 0) {
        Write-Host 'Nothing to report. No file written.' -ForegroundColor Yellow
        return
    }

    $rows | Select-Object -First 10 | Format-Table SoftwareUpdateGroup, Collection, Targeted, Compliant, Errors, CompliantPercent -AutoSize

    if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
    $path = Join-Path $OutputFolder "UpdateCompliance_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $rows | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8
    Write-Host "Report written to $path" -ForegroundColor Green
}
finally {
    Pop-Location
}
