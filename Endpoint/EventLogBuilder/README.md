# Event Log & Troubleshooting Command Builder

A single standalone HTML page (`index.html`, no dependencies, works offline). Fill in the form and it writes a read-only PowerShell command you can copy or download as a `.ps1`. Light/dark toggle (top-right) follows your system setting and remembers your choice.

## Modes
- **Event log query** - builds `Get-WinEvent -FilterHashtable` from log name (System, Application, Security, Setup, custom, or provider only), provider, event IDs (lists and ranges), levels (Critical/Error/Warning/Information = 1-4), time range (last N minutes/hours/days or explicit start/end), optional remote `-ComputerName`, max events, optional "message contains" filter, and output (Format-Table, Format-List, Out-GridView, Export-Csv). Presets: unexpected shutdowns (41/6008), failed logons (4625), service crashes (7031/7034), app crashes (1000), BugCheck (1001).
- **Network checks** - ping (`Test-Connection`), DNS (`Resolve-DnsName`, record type and optional server), TCP port test (`Test-NetConnection -Port`), traceroute (`Test-NetConnection -TraceRoute`). Multiple targets, one per line, are looped.
- **Quick health snippets** - disk space (CIM or Get-PSDrive), uptime/last boot, top processes by CPU or memory, stopped automatic services (local machine).

## Safety
Commands only read data (the CSV output only writes the file you name). All user text is single-quoted with quotes doubled; event IDs, ports, counts and hostnames are validated, and invalid input shows a hint instead of a command.

## Notes
- Security log and remote queries need an elevated prompt / rights.
- When "message contains" is used, the max-events limit is applied after the message filter.
