# Microsoft 365

PowerShell reports for a Microsoft 365 tenant. They work in Windows PowerShell 5.1 or PowerShell 7. Every script is read-only: it signs in, reads, and writes a CSV. None of them creates, changes, or deletes anything in the tenant, so none needs `-WhatIf`.

**These scripts have not been run against a live tenant.** I checked that each one parses, passes PSScriptAnalyzer, and that the cmdlets and parameters exist in the current Microsoft Graph PowerShell SDK and ExchangeOnlineManagement modules. Property names in the usage-report CSVs (`Get-M365OneDriveTeamsUsage.ps1`) are written from Microsoft's documentation. Try them in a test or developer tenant first, and compare a few rows against the admin center before you trust a report.

## Modules

```powershell
Install-Module Microsoft.Graph.Authentication, Microsoft.Graph.Users, Microsoft.Graph.Identity.DirectoryManagement, Microsoft.Graph.Reports -Scope CurrentUser
Install-Module ExchangeOnlineManagement -Scope CurrentUser
```

The Graph scripts need the Microsoft Graph PowerShell SDK v2. The Exchange scripts need ExchangeOnlineManagement 3.0 or later (the REST-based `Get-EXO*` cmdlets and `Get-ConnectionInformation`).

## Permissions

Graph scripts sign in as you (delegated, interactive) and ask for the scopes below. These are the smallest read-only scopes that cover each script. The first run shows a consent prompt; a tenant admin may need to approve the scope. The account also needs a directory role that can read the data (Global Reader covers all of these).

| Script | Graph scopes | Other requirements |
|---|---|---|
| `Get-M365LicenseReport.ps1` | `Organization.Read.All`, `User.Read.All` (`-SkipUsers` drops `User.Read.All`) | |
| `Get-M365MfaRegistrationReport.ps1` | `AuditLog.Read.All` | Entra ID P1 or P2 for the registration report |
| `Get-M365InactiveUsers.ps1` | `User.Read.All`, `AuditLog.Read.All` | Entra ID P1 or P2 for sign-in activity |
| `Get-M365OneDriveTeamsUsage.ps1` | `Reports.Read.All` | A role that can read usage reports |
| `Get-ExoMailboxSizeReport.ps1` | none | Exchange roles View-Only Recipients and View-Only Configuration |
| `Get-ExoSharedMailboxPermissionReport.ps1` | none | Exchange role View-Only Recipients |
| `Test-M365Connectivity.ps1` | none | Network access only; no sign-in |

An existing Graph session is reused only if it already holds every scope the script needs. Run `Disconnect-MgGraph` when you are done. The Exchange scripts disconnect themselves if they opened the session.

## Output

Reports go to `Documents\M365Reports` unless you pass `-OutputFolder`. The connectivity test writes to `Documents\Diagnostics` with `-Csv`. The files contain real account and mailbox names. Leave them out of git (`.gitignore` already excludes `*.csv`).

| Script | What it does |
|---|---|
| `Get-M365LicenseReport.ps1` | `LicenseSummary_<timestamp>.csv`: per SKU, purchased, assigned, and available units. `LicenseExceptions_<timestamp>.csv`: disabled accounts that still hold a license. `-IncludeUnlicensed` adds enabled members with no license. `-SkipUsers` writes only the SKU summary. |
| `Get-M365MfaRegistrationReport.ps1` | `MfaRegistration_<timestamp>.csv`: one row per user with MFA registered, MFA capable, SSPR registered, admin flag, and registered methods. Prints how many admins have no MFA. `-OnlyNotRegistered`, `-AdminsOnly`. This shows what users registered, not what Conditional Access enforces. |
| `Get-M365InactiveUsers.ps1` | `InactiveUsers_<type>_<timestamp>.csv`: accounts with no sign-in for `-Days` (default 90), from the newest of the interactive, non-interactive, and successful sign-in times. Default `-UserType Guest`; `Member` and `All` also work. New accounts inside the window are skipped. It lists accounts and does not disable or delete any. |
| `Get-ExoMailboxSizeReport.ps1` | `MailboxSize_<timestamp>.csv`: item count, size in GB, the three quotas in GB, percent of the send quota, last logon, and a `NearQuota` flag at `-WarnPercent` (default 80). `-RecipientTypeDetails` picks mailbox types (default `UserMailbox`). |
| `Get-ExoSharedMailboxPermissionReport.ps1` | `SharedMailboxPermissions_<timestamp>.csv`: Full Access, Send As, and Send on Behalf per shared mailbox and trustee. Inherited entries, denies, and `NT AUTHORITY\SELF` are left out. Groups are listed, not expanded. `-Mailbox` limits it to named mailboxes. |
| `Get-M365OneDriveTeamsUsage.ps1` | Saves the OneDrive account usage and Teams user activity reports (`-Period` D7, D30, D90, or D180) as CSV files, and prints totals, accounts near their allocation, inactive accounts, the largest accounts, and how many Teams users had any activity. Usage reports run about two days behind. If the tenant hides user names in reports, the names are hashed. |
| `Test-M365Connectivity.ps1` | DNS lookup and a TCP 443 connect to sign-in, Exchange Online, Graph, Teams, Office portal, and Office download hosts. `-TenantName` adds the tenant's SharePoint and OneDrive hosts. `-AdditionalHost` adds more. Exit code is 1 if any test fails. A passing TCP test does not prove a proxy or TLS inspection will let real traffic through. Microsoft's endpoint list is the authority; this is a quick check. |

```powershell
.\Get-M365LicenseReport.ps1 -IncludeUnlicensed
.\Get-M365MfaRegistrationReport.ps1 -AdminsOnly -OnlyNotRegistered
.\Get-M365InactiveUsers.ps1 -Days 180
.\Get-ExoMailboxSizeReport.ps1 -RecipientTypeDetails UserMailbox,SharedMailbox -WarnPercent 90
.\Get-ExoSharedMailboxPermissionReport.ps1 -Mailbox support@example.com
.\Get-M365OneDriveTeamsUsage.ps1 -Period D90 -Top 25
.\Test-M365Connectivity.ps1 -TenantName '<TenantName>' -Csv
```

`support@example.com` and `<TenantName>` are placeholders. No tenant IDs, names, or credentials are stored in these scripts.

## Help

```powershell
Get-Help .\Get-M365InactiveUsers.ps1 -Full
```
