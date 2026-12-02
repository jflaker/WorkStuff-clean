#Requires -Version 5.1
#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Reports
<#
.SYNOPSIS
    Reports which users have registered for MFA and self-service password reset.

.DESCRIPTION
    READ-ONLY. Nothing in the tenant is changed. Reads the authentication methods
    registration report (userRegistrationDetails) through the Microsoft Graph
    PowerShell SDK and writes one CSV row per user:

      UserPrincipalName, DisplayName, UserType, IsAdmin, IsMfaRegistered,
      IsMfaCapable, IsSsprRegistered, MethodsRegistered, LastUpdated

    Prints a short summary, including how many admin accounts have no MFA
    registered. Those are the first accounts to chase.

    Delegated scope requested (read-only):
      AuditLog.Read.All

    The signed-in account needs a role that can read this report (for example
    Reports Reader, Security Reader, or Global Reader). Microsoft Entra ID P1 or P2
    is needed for this report. Without it the call returns a license error.

    "Registered" is not the same as "enforced". This report says what users have
    set up, not whether Conditional Access or security defaults require it.

    The CSV file contains real account names. Leave it out of git.

    NOT TESTED against a live tenant. Try it in a test tenant first.

.PARAMETER OnlyNotRegistered
    Write only users without MFA registered.

.PARAMETER AdminsOnly
    Write only accounts the report flags as admins.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\M365Reports.

.EXAMPLE
    .\Get-M365MfaRegistrationReport.ps1
.EXAMPLE
    .\Get-M365MfaRegistrationReport.ps1 -OnlyNotRegistered
.EXAMPLE
    .\Get-M365MfaRegistrationReport.ps1 -AdminsOnly -OnlyNotRegistered
#>
[CmdletBinding()]
param(
    [switch]$OnlyNotRegistered,

    [switch]$AdminsOnly,

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'M365Reports')
)

$scopes = @('AuditLog.Read.All')

$ctx = Get-MgContext
if (-not $ctx -or @($scopes | Where-Object { $ctx.Scopes -notcontains $_ }).Count -gt 0) {
    Connect-MgGraph -Scopes $scopes -NoWelcome | Out-Null
}

$details = @(Get-MgReportAuthenticationMethodUserRegistrationDetail -All)

$rows = foreach ($d in $details) {
    [PSCustomObject]@{
        UserPrincipalName = $d.UserPrincipalName
        DisplayName       = $d.UserDisplayName
        UserType          = $d.UserType
        IsAdmin           = $d.IsAdmin
        IsMfaRegistered   = $d.IsMfaRegistered
        IsMfaCapable      = $d.IsMfaCapable
        IsSsprRegistered  = $d.IsSsprRegistered
        MethodsRegistered = (@($d.MethodsRegistered) -join ';')
        LastUpdated       = $d.LastUpdatedDateTime
    }
}
$rows = @($rows)

$total      = $rows.Count
$noMfa      = @($rows | Where-Object { -not $_.IsMfaRegistered })
$adminNoMfa = @($noMfa | Where-Object { $_.IsAdmin })
$noSspr     = @($rows | Where-Object { -not $_.IsSsprRegistered })

Write-Host "Users in report:             $total"
Write-Host "No MFA registered:           $($noMfa.Count)"
Write-Host "Admins with no MFA:          $($adminNoMfa.Count)"
Write-Host "No SSPR registered:          $($noSspr.Count)"

if ($OnlyNotRegistered) { $rows = @($rows | Where-Object { -not $_.IsMfaRegistered }) }
if ($AdminsOnly)        { $rows = @($rows | Where-Object { $_.IsAdmin }) }
$rows = @($rows | Sort-Object IsMfaRegistered, UserPrincipalName)

if ($rows.Count -eq 0) {
    Write-Host 'Nothing matched. No report written.' -ForegroundColor Green
    return
}

if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
$path = Join-Path $OutputFolder "MfaRegistration_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
$rows | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8

Write-Host "Report written to $path" -ForegroundColor Green
Write-Warning 'This file contains real account names. Do not commit it to source control.'
