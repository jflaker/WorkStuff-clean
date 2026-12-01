# Windows Services + Group Policy Command Builder

Single standalone page (`index.html`, no network or dependencies). Open it in a browser, fill in the form, copy the generated command(s). Dark mode toggle (top right) remembers your choice. Nothing runs from the page.

**Services:** create, configure, start/stop/restart/pause/continue, recovery actions (`sc failure`), query/list, delete. Choose classic `sc.exe` (for cmd.exe or PowerShell) or PowerShell cmdlets (New-Service, Set-Service, Start/Stop/Restart-Service, Get-Service, Remove-Service).
**Group Policy:** gpupdate / Invoke-GPUpdate, gpresult / Get-GPResultantSetOfPolicy, Get-GPO, Backup-GPO, Get-GPOReport.

Notes
- sc.exe quoting (`binPath= "\"path\" args"`, space after `=`) is handled.
- **cmd.exe output:** cmd.exe flips its quote state on every `"` and ignores `\"`, so any `& | < > ^` that cmd sees outside quotes is `^`-escaped for you (for example `C:\R&D\a.exe` becomes `C:\R^&D\a.exe` inside the line). `%NAME%` is still expanded by cmd.exe even inside quotes; the page warns when a value contains `%` (use full literal paths, a `.bat` file with `%%`, or the PowerShell option).
- **PowerShell output:** every value goes into a single-quoted string and the typographic quotes ’ ‘ ‚ ‛ (pasted from Word or a web page) are doubled like `'`, so none of them can end the string. No user text is ever put in a double-quoted PowerShell string. The classic sc.exe/gpresult lines are run with `Start-Process -FilePath ... -ArgumentList '<exact command line>' -NoNewWindow -Wait` instead of `--%` (which mis-tracks `\"` and lets `|` run another command). `%NAME%` is passed literally there. Start-Process output appears in a console window; in the PowerShell ISE the output of these lines may not show.
- **Rejected input (output is disabled with a message):** in classic style a `"` in the service name, account, dependencies, executable path, gpresult path or user; characters `< > | ? * "` in the executable path; an odd number of `"` in arguments, start parameters or the failure program; `\` or `/` in dependency names; `* ? [ ]` in a service name in PowerShell style (wildcards); non-numeric failure delays or reset days. Values with `&`, `;`, `$`, backticks, `|` (in start parameters or text) are passed to the tool as plain text.
- Delete shows a warning and the Copy button stays disabled until you tick a confirmation.
- No passwords: use LocalService, NetworkService or a gMSA. A named account gets a `<PASSWORD>` placeholder (sc.exe) or `Get-Credential` (PowerShell).
- Cmdlet options need PowerShell 7 for AutomaticDelayedStart and Remove-Service; GPO cmdlets need RSAT GroupPolicy; Get-GPResultantSetOfPolicy is Windows PowerShell 5.1 only.
- Set Preview (`-WhatIf`, PowerShell style) to preview service changes. It also covers the `sc.exe` line for path/account/dependency changes (`Start-Process -WhatIf`), so nothing is changed. Read-only `sc.exe` lines (query) always run.
- Not verified on real Windows: cmd.exe and Windows PowerShell 5.1 were not available; the cmd.exe output was checked with a quote-state simulator and a C runtime argv parser, and the PowerShell output with the PowerShell 7 parser plus stubbed execution.
