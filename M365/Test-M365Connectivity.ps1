#Requires -Version 5.1
<#
.SYNOPSIS
    Tests that this PC can resolve and reach the main Microsoft 365 endpoints on TCP 443.

.DESCRIPTION
    READ-ONLY. Makes DNS lookups and plain TCP connections to port 443 of a short list of
    well-known Microsoft 365 hostnames (sign-in, Exchange Online, Microsoft Graph, Teams,
    SharePoint/OneDrive, Office portals, Office downloads). Each host gets:

      DNS     resolves, with the first address returned
      TCP443  connects within -TimeoutSeconds, with the connect time in milliseconds

    It does not sign in, send credentials, or change anything. A TCP connect that works
    tells you the firewall and proxy path is open at the network level; it does not prove
    TLS inspection, authentication, or a web proxy that needs credentials will let real
    traffic through. This script does not use the system proxy.

    The list is a quick helpdesk check, not the full Microsoft list. Microsoft publishes
    the authoritative and current endpoint list at:
    https://learn.microsoft.com/microsoft-365/enterprise/urls-and-ip-address-ranges

    SharePoint and OneDrive hostnames are tenant-specific. Pass -TenantName (the part before
    .onmicrosoft.com) to test <tenant>.sharepoint.com and <tenant>-my.sharepoint.com.

    Exit code is 0 when every test passes and 1 when any test fails.

.PARAMETER TenantName
    Tenant name for the SharePoint and OneDrive hosts. Optional.

.PARAMETER AdditionalHost
    Extra hostnames to test on port 443.

.PARAMETER TimeoutSeconds
    Seconds to wait for each TCP connection. Default 5.

.PARAMETER Csv
    Also write the results to Documents\Diagnostics\M365Connectivity_<timestamp>.csv.

.PARAMETER OutputFolder
    Where the CSV goes with -Csv. Defaults to Documents\Diagnostics.

.EXAMPLE
    .\Test-M365Connectivity.ps1
.EXAMPLE
    .\Test-M365Connectivity.ps1 -TenantName '<TenantName>' -Csv
.EXAMPLE
    .\Test-M365Connectivity.ps1 -AdditionalHost smtp.office365.com -TimeoutSeconds 10
#>
[CmdletBinding()]
param(
    [string]$TenantName,

    [string[]]$AdditionalHost,

    [ValidateRange(1, 60)]
    [int]$TimeoutSeconds = 5,

    [switch]$Csv,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Diagnostics')
)

# Service area, hostname. All tested on TCP 443.
$targets = [System.Collections.Generic.List[object]]::new()
function Add-Target {
    param([string]$Service, [string]$HostName)
    $targets.Add([PSCustomObject]@{ Service = $Service; HostName = $HostName })
}

Add-Target 'Sign-in'           'login.microsoftonline.com'
Add-Target 'Sign-in'           'login.windows.net'
Add-Target 'Sign-in'           'device.login.microsoftonline.com'
Add-Target 'Device join'       'enterpriseregistration.windows.net'
Add-Target 'Exchange Online'   'outlook.office365.com'
Add-Target 'Exchange Online'   'outlook.office.com'
Add-Target 'Exchange Online'   'autodiscover.outlook.com'
Add-Target 'Microsoft Graph'   'graph.microsoft.com'
Add-Target 'Teams'             'teams.microsoft.com'
Add-Target 'Portals'           'portal.office.com'
Add-Target 'Portals'           'admin.microsoft.com'
Add-Target 'Portals'           'www.office.com'
Add-Target 'Office downloads'  'officecdn.microsoft.com'

if ($TenantName) {
    Add-Target 'SharePoint'    "$TenantName.sharepoint.com"
    Add-Target 'OneDrive'      "$TenantName-my.sharepoint.com"
}
foreach ($h in $AdditionalHost) {
    if ($h) { Add-Target 'Additional' $h }
}

$results = foreach ($t in $targets) {
    # DNS
    $dnsOk = $false
    $address = ''
    try {
        $addresses = [System.Net.Dns]::GetHostAddresses($t.HostName)
        if ($addresses.Count -gt 0) { $dnsOk = $true; $address = $addresses[0].ToString() }
    }
    catch { $address = $_.Exception.GetBaseException().Message }

    # TCP 443, with a timeout so one blocked host does not stall the whole run.
    $tcpOk = $false
    $ms = $null
    $detail = ''
    if ($dnsOk) {
        $client = New-Object System.Net.Sockets.TcpClient
        try {
            $sw = [System.Diagnostics.Stopwatch]::StartNew()
            $task = $client.ConnectAsync($t.HostName, 443)
            if ($task.Wait([TimeSpan]::FromSeconds($TimeoutSeconds)) -and $client.Connected) {
                $sw.Stop()
                $tcpOk = $true
                $ms = [int]$sw.ElapsedMilliseconds
            }
            else { $detail = "No connection within $TimeoutSeconds s" }
        }
        catch { $detail = $_.Exception.GetBaseException().Message }
        finally { $client.Close() }
    }
    else { $detail = 'DNS failed, TCP not tried' }

    [PSCustomObject]@{
        Service   = $t.Service
        HostName  = $t.HostName
        Dns       = $(if ($dnsOk) { 'OK' } else { 'FAIL' })
        Address   = $address
        Tcp443    = $(if ($tcpOk) { 'OK' } else { 'FAIL' })
        ConnectMs = $ms
        Detail    = $detail
    }
}
$results = @($results)

$results | Format-Table Service, HostName, Dns, Tcp443, ConnectMs, Detail -AutoSize

$failed = @($results | Where-Object { $_.Dns -ne 'OK' -or $_.Tcp443 -ne 'OK' })
Write-Host "Hosts tested: $($results.Count)   Failed: $($failed.Count)"
if ($failed.Count -gt 0) {
    Write-Host 'Failed hosts:' -ForegroundColor Yellow
    $failed | ForEach-Object { Write-Host "  $($_.HostName)  $($_.Detail)" -ForegroundColor Yellow }
}
else {
    Write-Host 'All tests passed.' -ForegroundColor Green
}

if ($Csv) {
    if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
    $path = Join-Path $OutputFolder "M365Connectivity_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
    $results | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8
    Write-Host "Results written to $path" -ForegroundColor Green
}

if ($failed.Count -gt 0) { exit 1 } else { exit 0 }
