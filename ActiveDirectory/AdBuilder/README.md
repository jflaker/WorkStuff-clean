# Active Directory PowerShell Builder

One standalone HTML file (`index.html`, no dependencies, works offline). Open it in a browser, pick a task, fill in the fields, then use **Copy PowerShell command** or **Download as .ps1**. It has a light/dark toggle (top right) that remembers your choice.

Modes:
- **Query users or computers** - `Get-ADUser` / `Get-ADComputer`, inactive for N days (`Search-ADAccount -AccountInactive -TimeSpan` or a `LastLogonDate` filter), enabled/disabled filter, optional SearchBase OU, property picker, optional `Export-Csv`.
- **Create a user** - `New-ADUser` with name, SamAccountName, UPN, OU, department, title.
- **Bulk add group members** - paste usernames (one per line) or read them from a CSV; `Add-ADGroupMember` in a loop with per-user error handling.
- **Reset a password** - `Set-ADAccountPassword -Reset`, optional change-at-logon and unlock.
- **Unlock** (`Unlock-ADAccount`) and **Disable** (`Disable-ADAccount`) an account.

Safety:
- Passwords are never in the command. Create-user and reset use `Read-Host -AsSecureString`, so PowerShell prompts for them.
- `-WhatIf` is on by default for every command that changes something. Untick it to run for real.
- All typed values are single-quoted with embedded quotes doubled (including curly quotes), so names like `O'Brien` are safe. Empty or invalid fields show a message instead of a broken command.
- Requires the ActiveDirectory module (RSAT) and rights in AD. Optional `-Server` field targets a specific domain controller.

Limits: `LastLogonDate` replicates about every 14 days; accounts that never logged on may not match. Search-ADAccount's inactivity test uses lastLogonTimestamp. Distinguished names are used as typed (escape special characters in the DN yourself). Output is not run against a real domain by the builder.
