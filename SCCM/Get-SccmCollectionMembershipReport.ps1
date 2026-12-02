#Requires -Version 5.1
<#
.SYNOPSIS
    Reports device collections, or the members of the collections you name.

.DESCRIPTION
    READ-ONLY. Nothing in Configuration Manager is changed.

    Without -CollectionName the script lists every device collection with its
    ID, member count, limiting collection, and the time its membership last changed.
    With -CollectionName it writes one row per member device:

      Collection, CollectionId, DeviceName, ResourceId, Domain, IsClient, IsActive, ClientVersion

    Uses the ConfigurationManager module (Get-CMDeviceCollection, Get-CMCollectionMember).
    Run it on a PC with the Configuration Manager console installed, as an account with
    at least the Read-only Analyst role in Configuration Manager. The module is loaded from
    the console install; the site drive is created for you.

    -SiteCode and -SiteServer are required. Use your own values for the <SiteCode> and
    <SiteServer> placeholders in the examples.

    The CSV file contains real device names. Leave it out of git.

    NOT TESTED against a live site. Try it in a lab first.

.PARAMETER SiteCode
    Three-character site code. Replace <SiteCode>.

.PARAMETER SiteServer
    Site server (SMS Provider) name. Replace <SiteServer>.

.PARAMETER CollectionName
    One or more device collection names. Wildcards are accepted, for example 'Win11*'.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\SCCMReports.

.EXAMPLE
    .\Get-SccmCollectionMembershipReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>'
.EXAMPLE
    .\Get-SccmCollectionMembershipReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -CollectionName 'All Systems'
.EXAMPLE
    .\Get-SccmCollectionMembershipReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -CollectionName 'Win11*','Pilot Group'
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
    [string[]]$CollectionName,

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

if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'

Push-Location "${SiteCode}:"
try {
    if (-not $CollectionName) {
        # ---- Collection inventory ----
        $collections = @(Get-CMDeviceCollection | ForEach-Object {
            [PSCustomObject]@{
                CollectionName       = $_.Name
                CollectionId         = $_.CollectionID
                MemberCount          = $_.MemberCount
                LimitToCollection    = $_.LimitToCollectionName
                LastMemberChangeTime = $_.LastMemberChangeTime
            }
        } | Sort-Object CollectionName)

        Write-Host "Device collections: $($collections.Count)"
        $empty = @($collections | Where-Object { $_.MemberCount -eq 0 })
        Write-Host "Collections with no members: $($empty.Count)"

        if ($collections.Count -eq 0) {
            Write-Host 'No device collections returned. No file written.' -ForegroundColor Yellow
            return
        }
        $path = Join-Path $OutputFolder "CollectionList_$stamp.csv"
        $collections | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8
        Write-Host "Report written to $path" -ForegroundColor Green
        return
    }

    # ---- Members of the named collections ----
    $rows = [System.Collections.Generic.List[object]]::new()
    foreach ($name in $CollectionName) {
        $found = @(Get-CMDeviceCollection -Name $name)
        if ($found.Count -eq 0) {
            Write-Warning "No device collection matches '$name'."
            continue
        }
        foreach ($collection in $found) {
            $members = @(Get-CMCollectionMember -CollectionId $collection.CollectionID)
            Write-Host "$($collection.Name) ($($collection.CollectionID)): $($members.Count) members"
            foreach ($m in $members) {
                $rows.Add([PSCustomObject]@{
                    Collection    = $collection.Name
                    CollectionId  = $collection.CollectionID
                    DeviceName    = $m.Name
                    ResourceId    = $m.ResourceID
                    Domain        = $m.Domain
                    IsClient      = $m.IsClient
                    IsActive      = $m.IsActive
                    ClientVersion = $m.ClientVersion
                })
            }
        }
    }

    if ($rows.Count -eq 0) {
        Write-Host 'No members found. No file written.' -ForegroundColor Yellow
        return
    }
    $path = Join-Path $OutputFolder "CollectionMembers_$stamp.csv"
    $rows | Sort-Object Collection, DeviceName | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8
    Write-Host "Report written to $path" -ForegroundColor Green
    Write-Warning 'This file contains real device names. Do not commit it to source control.'
}
finally {
    Pop-Location
}
