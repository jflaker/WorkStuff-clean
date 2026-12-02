#Requires -Version 5.1
#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Identity.DirectoryManagement, Microsoft.Graph.Users
<#
.SYNOPSIS
    Reports Microsoft 365 license usage per SKU, and the license problems worth a look.

.DESCRIPTION
    READ-ONLY. Nothing in the tenant is changed. Uses the Microsoft Graph PowerShell SDK.

    Writes two CSV files:

      LicenseSummary_<timestamp>.csv
          One row per subscribed SKU: purchased units, assigned (consumed) units,
          and units still free.

      LicenseExceptions_<timestamp>.csv
          Disabled accounts that still hold a license (money going to nobody), and,
          with -IncludeUnlicensed, enabled member accounts with no license at all.

    Delegated scopes requested (read-only):
      Organization.Read.All   subscribed SKUs
      User.Read.All           user list and assigned licenses (skipped with -SkipUsers)

    The signed-in account also needs a directory role that can read these objects
    (Global Reader or License Administrator is enough for reading).

    The CSV files contain real account names. Leave them out of git.

    NOT TESTED against a live tenant. Try it in a test tenant first.

.PARAMETER IncludeUnlicensed
    Also list enabled member accounts that have no license assigned.

.PARAMETER SkipUsers
    Only produce the SKU summary. Does not request User.Read.All.

.PARAMETER OutputFolder
    Where the CSV files go. Defaults to Documents\M365Reports.

.EXAMPLE
    .\Get-M365LicenseReport.ps1
.EXAMPLE
    .\Get-M365LicenseReport.ps1 -IncludeUnlicensed -OutputFolder D:\Reports
.EXAMPLE
    .\Get-M365LicenseReport.ps1 -SkipUsers
#>
[CmdletBinding()]
param(
    [switch]$IncludeUnlicensed,

    [switch]$SkipUsers,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'M365Reports')
)

$scopes = @('Organization.Read.All')
if (-not $SkipUsers) { $scopes += 'User.Read.All' }

# Reuse an existing Graph session only if it already has every scope this script needs.
$ctx = Get-MgContext
if (-not $ctx -or @($scopes | Where-Object { $ctx.Scopes -notcontains $_ }).Count -gt 0) {
    Connect-MgGraph -Scopes $scopes -NoWelcome | Out-Null
}

if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'

# ---- SKU summary -------------------------------------------------------------------
$skus = @(Get-MgSubscribedSku -All)
$skuNames = @{}
foreach ($sku in $skus) { $skuNames[[string]$sku.SkuId] = $sku.SkuPartNumber }

$summary = foreach ($sku in $skus) {
    $purchased = [int]$sku.PrepaidUnits.Enabled
    [PSCustomObject]@{
        SkuPartNumber    = $sku.SkuPartNumber
        CapabilityStatus = $sku.CapabilityStatus
        Purchased        = $purchased
        Assigned         = [int]$sku.ConsumedUnits
        Available        = $purchased - [int]$sku.ConsumedUnits
        Warning          = [int]$sku.PrepaidUnits.Warning
        Suspended        = [int]$sku.PrepaidUnits.Suspended
    }
}
$summary = @($summary | Sort-Object SkuPartNumber)

$summaryPath = Join-Path $OutputFolder "LicenseSummary_$stamp.csv"
$summary | Export-Csv -Path $summaryPath -NoTypeInformation -Encoding UTF8

Write-Host "SKUs in tenant: $($summary.Count)"
$summary | Format-Table SkuPartNumber, Purchased, Assigned, Available -AutoSize
Write-Host "Summary written to $summaryPath" -ForegroundColor Green

if ($SkipUsers) { return }

# ---- Exceptions --------------------------------------------------------------------
# AccountEnabled and AssignedLicenses are not part of the default property set, so ask for them.
$users = @(Get-MgUser -All -Property 'Id,DisplayName,UserPrincipalName,AccountEnabled,UserType,AssignedLicenses')

$exceptions = foreach ($u in $users) {
    $licenseIds = @($u.AssignedLicenses | ForEach-Object { [string]$_.SkuId })
    $licenseNames = ($licenseIds | ForEach-Object {
        if ($skuNames.ContainsKey($_)) { $skuNames[$_] } else { $_ }
    }) -join ';'

    if ($u.AccountEnabled -eq $false -and $licenseIds.Count -gt 0) {
        [PSCustomObject]@{
            Issue             = 'Disabled but licensed'
            DisplayName       = $u.DisplayName
            UserPrincipalName = $u.UserPrincipalName
            UserType          = $u.UserType
            Licenses          = $licenseNames
        }
    }
    elseif ($IncludeUnlicensed -and $u.AccountEnabled -eq $true -and $u.UserType -eq 'Member' -and $licenseIds.Count -eq 0) {
        [PSCustomObject]@{
            Issue             = 'Enabled member, no license'
            DisplayName       = $u.DisplayName
            UserPrincipalName = $u.UserPrincipalName
            UserType          = $u.UserType
            Licenses          = ''
        }
    }
}
$exceptions = @($exceptions | Sort-Object Issue, UserPrincipalName)

Write-Host "Users read:               $($users.Count)"
Write-Host "Disabled but licensed:    $(@($exceptions | Where-Object Issue -eq 'Disabled but licensed').Count)"
if ($IncludeUnlicensed) {
    Write-Host "Enabled members, no lic.: $(@($exceptions | Where-Object Issue -eq 'Enabled member, no license').Count)"
}

if ($exceptions.Count -eq 0) {
    Write-Host 'No license exceptions found. Exceptions file not written.' -ForegroundColor Green
    return
}

$exceptionPath = Join-Path $OutputFolder "LicenseExceptions_$stamp.csv"
$exceptions | Export-Csv -Path $exceptionPath -NoTypeInformation -Encoding UTF8
Write-Host "Exceptions written to $exceptionPath" -ForegroundColor Green
Write-Warning 'This file contains real account names. Do not commit it to source control.'
