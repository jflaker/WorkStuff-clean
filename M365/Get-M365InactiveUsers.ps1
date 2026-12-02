#Requires -Version 5.1
#Requires -Modules Microsoft.Graph.Authentication, Microsoft.Graph.Users
<#
.SYNOPSIS
    Reports guest (or member) accounts with no sign-in for N days.

.DESCRIPTION
    READ-ONLY. Nothing in the tenant is changed, and nothing is disabled or
    deleted. Uses the Microsoft Graph PowerShell SDK.

    For each account the script takes the most recent of three timestamps from
    the signInActivity property: last interactive sign-in, last non-interactive
    sign-in, and last successful sign-in. An account is listed when that date is
    older than -Days, or when there is no sign-in at all and the account was
    created more than -Days ago. Accounts created inside the window are left out,
    because a new invite has not had time to sign in.

    Default is guest accounts, which is the usual clean-up target. Use
    -UserType Member or All to include employees.

    Delegated scopes requested (read-only):
      User.Read.All
      AuditLog.Read.All       needed to read signInActivity

    Reading signInActivity needs Microsoft Entra ID P1 or P2. The signed-in
    account also needs a role that can read sign-in activity (for example
    Reports Reader or Global Reader). Sign-in data begins when the feature was
    turned on for the tenant, so a blank date does not always mean "never".

    The CSV file contains real account names. Leave it out of git.

    NOT TESTED against a live tenant. Try it in a test tenant first.

.PARAMETER Days
    Inactivity threshold in days. Default 90.

.PARAMETER UserType
    Guest (default), Member, or All.

.PARAMETER OutputFolder
    Where the CSV file goes. Defaults to Documents\M365Reports.

.EXAMPLE
    .\Get-M365InactiveUsers.ps1
.EXAMPLE
    .\Get-M365InactiveUsers.ps1 -Days 180
.EXAMPLE
    .\Get-M365InactiveUsers.ps1 -UserType Member -Days 60
#>
[CmdletBinding()]
param(
    [ValidateRange(1, 3650)]
    [int]$Days = 90,

    [ValidateSet('Guest', 'Member', 'All')]
    [string]$UserType = 'Guest',

    [string]$OutputFolder = (Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'M365Reports')
)

$scopes = @('User.Read.All', 'AuditLog.Read.All')

$ctx = Get-MgContext
if (-not $ctx -or @($scopes | Where-Object { $ctx.Scopes -notcontains $_ }).Count -gt 0) {
    Connect-MgGraph -Scopes $scopes -NoWelcome | Out-Null
}

$threshold = (Get-Date).AddDays(-$Days)

# SignInActivity is NOT in the default property set. Ask for it by name.
$properties = 'Id,DisplayName,UserPrincipalName,Mail,UserType,AccountEnabled,CreatedDateTime,ExternalUserState,SignInActivity'
if ($UserType -eq 'All') {
    $users = @(Get-MgUser -All -Property $properties)
}
else {
    $users = @(Get-MgUser -All -Property $properties -Filter "userType eq '$UserType'")
}

$rows = foreach ($u in $users) {
    $dates = @(
        $u.SignInActivity.LastSignInDateTime,
        $u.SignInActivity.LastNonInteractiveSignInDateTime,
        $u.SignInActivity.LastSuccessfulSignInDateTime
    ) | Where-Object { $null -ne $_ }
    $lastSignIn = $null
    if (@($dates).Count -gt 0) { $lastSignIn = ($dates | Measure-Object -Maximum).Maximum }

    if ($null -ne $lastSignIn) {
        if ($lastSignIn -ge $threshold) { continue }
        $daysInactive = [int]((Get-Date) - $lastSignIn).TotalDays
    }
    else {
        # No sign-in on record. Skip brand-new accounts that have not had time to sign in.
        if ($null -ne $u.CreatedDateTime -and $u.CreatedDateTime -ge $threshold) { continue }
        $daysInactive = $null
    }

    [PSCustomObject]@{
        DisplayName       = $u.DisplayName
        UserPrincipalName = $u.UserPrincipalName
        Mail              = $u.Mail
        UserType          = $u.UserType
        AccountEnabled    = $u.AccountEnabled
        ExternalUserState = $u.ExternalUserState
        Created           = $u.CreatedDateTime
        LastSignIn        = $lastSignIn
        DaysInactive      = $daysInactive
    }
}
$rows = @($rows | Sort-Object @{ Expression = { $null -ne $_.LastSignIn } }, LastSignIn)

$neverCount = @($rows | Where-Object { $null -eq $_.LastSignIn }).Count
Write-Host "Accounts checked ($UserType):         $($users.Count)"
Write-Host "Inactive more than $Days days:        $($rows.Count)"
Write-Host "  of those, no sign-in on record:     $neverCount"

if ($rows.Count -eq 0) {
    Write-Host 'Nothing inactive found. No report written.' -ForegroundColor Green
    return
}

if (-not (Test-Path $OutputFolder)) { New-Item -Path $OutputFolder -ItemType Directory -Force | Out-Null }
$path = Join-Path $OutputFolder "InactiveUsers_${UserType}_$(Get-Date -Format 'yyyyMMdd_HHmmss').csv"
$rows | Export-Csv -Path $path -NoTypeInformation -Encoding UTF8

Write-Host "Report written to $path" -ForegroundColor Green
Write-Warning 'This file contains real account names. Do not commit it to source control.'
