#Requires -Version 5.1
<#
.SYNOPSIS
    Finds devices whose Configuration Manager client is missing, inactive, stale, or unhealthy.

.DESCRIPTION
    READ-ONLY. Nothing in Configuration Manager is changed, and no device is deleted.

    Reads devices with Get-CMDevice (default collection: All Systems) and flags each one
    that has at least one of these issues:

      NoClient           the device record has no Configuration Manager client
      Inactive           ClientActiveStatus is 0 (client health marks it inactive)
      HealthCheckFailed  ClientCheckPass is 2 (the client health check reported unhealthy)
      HealthCheckUnknown the device has a client but no health check result (neither 1 nor 2)
      Stale              LastActiveTime is older than -Days, or missing

    One CSV row per flagged device, with the issues in one column, the last-active,
    last-health-check, last-policy-request, last-heartbeat, and last-hardware-inventory
    times, and the client version.

    Obsolete records are skipped. Devices with no client are left out unless you pass
    -IncludeNoClient, because All Systems often holds discovered computers that never
    had a client.

    Run it on a PC with the Configuration Manager console installed, as an account with
    at least the Read-only Analyst role. The module is loaded from the console install.
    On a large site this takes a while: it reads every device in the collection.

    The CSV file contains real device names. Leave it out of git.

    NOT TESTED against a live site. Try it in a lab first.

.PARAMETER SiteCode
    Three-character site code. Replace <SiteCode>.

.PARAMETER SiteServer
    Site server (SMS Provider) name. Replace <SiteServer>.

.PARAMETER CollectionName
    Collection to read. Default 'All Systems'.

.PARAMETER Days
    A client counts as stale when its last activity is older than this. Default 30.

.PARAMETER IncludeNoClient
    Also list devices that have no client installed.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\SCCMReports.

.EXAMPLE
    .\Get-SccmStaleClientReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>'
.EXAMPLE
    .\Get-SccmStaleClientReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -Days 14 -IncludeNoClient
.EXAMPLE
    .\Get-SccmStaleClientReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -CollectionName 'All Desktop and Server Clients'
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
    [string]$CollectionName = 'All Systems',

    [ValidateRange(1, 3650)]
    [int]$Days = 30,

    [switch]$IncludeNoClient,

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
    $threshold = (Get-Date).AddDays(-$Days)
    $devices = @(Get-CMDevice -CollectionName $CollectionName)
    Write-Host "Devices read from '$CollectionName': $($devices.Count)"

    $rows = foreach ($d in $devices) {
        if ($d.IsObsolete) { continue }

        $issues = [System.Collections.Generic.List[string]]::new()
        if (-not $d.IsClient) {
            if (-not $IncludeNoClient) { continue }
            $issues.Add('NoClient')
        }
        else {
            if ($d.ClientActiveStatus -eq 0) { $issues.Add('Inactive') }
            if ($d.ClientCheckPass -eq 2)    { $issues.Add('HealthCheckFailed') }
            elseif ($d.ClientCheckPass -ne 1) { $issues.Add('HealthCheckUnknown') }
            if ($null -eq $d.LastActiveTime -or $d.LastActiveTime -lt $threshold) { $issues.Add('Stale') }
        }
        if ($issues.Count -eq 0) { continue }

        [PSCustomObject]@{
            DeviceName        = $d.Name
            ResourceId        = $d.ResourceID
            Issues            = ($issues -join ';')
            IsClient          = $d.IsClient
            ClientVersion     = $d.ClientVersion
            ClientActive      = $d.ClientActiveStatus
            HealthCheckResult = $(switch ([int]$d.ClientCheckPass) { 1 { 'Healthy' } 2 { 'Unhealthy' } default { 'Unknown' } })
            DaysSinceActive   = $(if ($null -ne $d.LastActiveTime) { [int]((Get-Date) - $d.LastActiveTime).TotalDays } else { $null })
            LastActiveTime    = $d.LastActiveTime
            LastHealthCheck   = $d.LastClientCheckTime
            LastPolicyRequest = $d.LastPolicyRequest
            LastHeartbeat     = $d.LastDDR
            LastHardwareScan  = $d.LastHardwareScan
            DeviceOS          = $d.DeviceOS
        }
    }
    $rows = @($rows | Sort-Object @{ Expression = { $null -eq $_.DaysSinceActive }; Descending = $true }, @{ Expression = 'DaysSinceActive'; Descending = $true })

    Write-Host "Devices with at least one issue: $($rows.Count)"
    foreach ($issue in 'NoClient', 'Inactive', 'HealthCheckFailed', 'HealthCheckUnknown', 'Stale') {
        $n = @($rows | Where-Object { $_.Issues -split ';' -contains $issue }).Count
        Write-Host ("  {0,-20} {1}" -f $issue, $n)
    }

    if ($rows.Count -eq 0) {
        Write-Host 'No problem clients found. No file written.' -ForegroundColor Green
        return
    }

    if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
    $path = Join-Path $OutputFolder "StaleClients_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $rows | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8
    Write-Host "Report written to $path" -ForegroundColor Green
    Write-Warning 'This file contains real device names. Do not commit it to source control.'
}
finally {
    Pop-Location
}
