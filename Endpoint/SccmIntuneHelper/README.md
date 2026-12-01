# SCCM / MECM + Intune Helper

One standalone HTML file (`index.html`): no dependencies, no network, dark mode toggle (remembered in localStorage). Open it in a browser; every tab ends in a copy button.

1. **WQL collection query builder** - device (SMS_R_System) and user (SMS_R_User) collections. Conditions: installed software (name/version, 32+64-bit), OS/build, last logon or client activity age, client installed/version, active status, last boot, RAM, disk size/free, manufacturer, model, AD OU, AD group, device name. AND/OR combining, per-condition NOT, presets. Optional PowerShell to create the collection with the query rule.
2. **Report snippets** - Get-CMDevice, Get-CimInstance / Invoke-CimMethod (SMS Provider), read-only SQL on v_R_System / v_GS_* views via Invoke-Sqlcmd, and Intune (Microsoft Graph). CSV export or table.
3. **Detection script generator** - PowerShell for Win32 apps (Intune/ConfigMgr): registry key/value, file/folder (+version), MSI product code, service. Exit 0 + STDOUT = detected; otherwise exit 1.

Notes: WQL version comparisons are string comparisons. Output is generated in the browser; review it and test on a test collection/device first. Nothing generated deletes or changes anything except creating a collection (tab 1 optional snippet) and requesting a normal refresh/inventory cycle (two labeled actions in tab 2).
