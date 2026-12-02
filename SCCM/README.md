# SCCM / Configuration Manager

PowerShell for Microsoft Configuration Manager (SCCM / MECM). The scripts run in Windows PowerShell 5.1. By default they are read-only. The one script that asks a client to do something, `Invoke-SccmClientCycle.ps1`, supports `-WhatIf` and `-Confirm`.

**These scripts have not been run against a live site.** I checked that each one parses and passes PSScriptAnalyzer. I could not load the ConfigurationManager module outside a Windows console install, so I checked the Configuration Manager cmdlets, parameters, and properties against Microsoft's documentation, and ran the four report scripts against stand-in test data to check the logic. Try them in a lab first. For the two client scripts, use `-WhatIf` first, then one lab PC.

## Which scripts need what

| Script | Needs the console and module | Runs as |
|---|---|---|
| `Get-SccmCollectionMembershipReport.ps1` | Yes | Read-only Analyst role (or higher) |
| `Get-SccmApplicationDeploymentSummary.ps1` | Yes | Read-only Analyst role |
| `Get-SccmStaleClientReport.ps1` | Yes | Read-only Analyst role |
| `Get-SccmUpdateComplianceSummary.ps1` | Yes | Read-only Analyst role |
| `Invoke-SccmClientCycle.ps1` | No | Local administrator on each client, WinRM reachable |
| `Get-SccmClientLog.ps1` | No | Local administrator on each client, `C$` share reachable |

The four report scripts load the ConfigurationManager module from the console install (`SMS_ADMIN_UI_PATH`), create the site drive, and switch to it for you. Run them on a PC with the Configuration Manager console installed.

## Site code and server

The report scripts require `-SiteCode` (three characters) and `-SiteServer` (the SMS Provider). Nothing is stored in the scripts. The examples use `<SiteCode>` and `<SiteServer>` as placeholders; replace them with your own values.

## Output

Reports go to `Documents\SCCMReports`, copied logs to `Documents\SCCMLogs\<computer>_<timestamp>\`, unless you pass `-OutputFolder`. These files contain real device and collection names, and logs can contain user names and file paths. Leave them out of git (`.gitignore` already excludes `*.csv` and `*.log`).

| Script | What it does |
|---|---|
| `Get-SccmCollectionMembershipReport.ps1` | With no `-CollectionName`: every device collection with ID, member count, limiting collection, and last membership change (`CollectionList_<timestamp>.csv`). With `-CollectionName` (wildcards allowed): one row per member device, with client, active, and version columns (`CollectionMembers_<timestamp>.csv`). |
| `Get-SccmApplicationDeploymentSummary.ps1` | One row per application deployment: targeted, success, errors, in progress, other, unknown, and success percent, most errors first. `-ApplicationName`, `-CollectionName`, `-OnlyWithErrors`. Counts come from the site's deployment summary, which can lag the console. |
| `Get-SccmStaleClientReport.ps1` | Devices in `-CollectionName` (default All Systems) flagged `Inactive`, `HealthCheckFailed`, `HealthCheckUnknown`, or `Stale` (no activity for `-Days`, default 30). `-IncludeNoClient` adds `NoClient`. Obsolete records are skipped. It lists devices and deletes none. Reads every device in the collection, so allow time on a large site. |
| `Get-SccmUpdateComplianceSummary.ps1` | One row per software update deployment: targeted, compliant, errors, in progress, other, unknown, and compliant percent, lowest first. `-SoftwareName`, `-CollectionName`, `-BelowPercent`. Overlapping collections count a device twice, so do not add the rows up. |
| `Invoke-SccmClientCycle.ps1` | Triggers client actions through CIM (`SMS_Client.TriggerSchedule` in `root\ccm`). Default Machine Policy and Software Updates Evaluation; `-Cycle` also takes MachinePolicyEvaluation, SoftwareUpdatesScan, ApplicationEvaluation, HardwareInventory, SoftwareInventory, and DiscoveryData. `-ComputerName`, `-Credential`, `-WhatIf`. It reports that the request was accepted. It does not wait for the cycle. Check the client logs for the result. One failing PC does not stop the rest. |
| `Get-SccmClientLog.ps1` | Copies `AppEnforce.log` and `execmgr.log` (or any `-LogName`) from `\\<computer>\C$\Windows\CCM\Logs` into a timestamped folder on your PC. `-IncludeRolledOver` adds the `.lo_` files, `-Tail <n>` prints the last lines, `-LogFolder` and `-Drive` cover a client installed elsewhere, `-WhatIf` lists what would be copied. Files on the client are only read. |

```powershell
.\Get-SccmCollectionMembershipReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -CollectionName 'Win11*'
.\Get-SccmApplicationDeploymentSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -OnlyWithErrors
.\Get-SccmStaleClientReport.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -Days 14
.\Get-SccmUpdateComplianceSummary.ps1 -SiteCode '<SiteCode>' -SiteServer '<SiteServer>' -BelowPercent 95
.\Invoke-SccmClientCycle.ps1 -ComputerName PC-104 -WhatIf
.\Invoke-SccmClientCycle.ps1 -ComputerName PC-104
.\Get-SccmClientLog.ps1 -ComputerName PC-104 -Tail 40
```

`PC-104` is a sample name.

## Client health fields

`Get-SccmStaleClientReport.ps1` reads these `Get-CMDevice` properties:

| Property | Meaning |
|---|---|
| `ClientActiveStatus` | 0 inactive, 1 active (from Client Health). |
| `ClientCheckPass` | 1 healthy, 2 unhealthy. Anything else is shown as Unknown. |
| `LastActiveTime` | Last time the client reported any of policy request, heartbeat, hardware or software inventory, or status messages. |
| `LastClientCheckTime` | Last client health evaluation. |

## Help

```powershell
Get-Help .\Get-SccmStaleClientReport.ps1 -Full
```
