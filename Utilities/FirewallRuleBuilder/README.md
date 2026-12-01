# Firewall Rule Builder

Single standalone HTML page (no dependencies, no network). Fill in one rule and it writes the same rule as:

- Windows `netsh advfirewall firewall add rule ...`
- PowerShell `New-NetFirewallRule ...`
- Linux `ufw` (allow / deny / reject / limit)
- Linux `iptables` / `ip6tables` (-A or -I, optional comment module)

Each syntax has a copy button, a matching removal command, and notes on verifying and persisting
(`netfilter-persistent save`, `ufw status numbered`). Inputs are validated (ports 1-65535, ranges, IPv4/IPv6 and CIDR)
with inline errors, and warnings appear for block-all rules or rules that could lock out SSH (22) / RDP (3389).
Dark mode toggle (top right) remembers your choice.

Open `index.html` in a browser. Nothing is executed for you; review each command before running it as admin/root.

## Safety notes
- Rule names may not contain `*`, `?`, `[` or `]` (PowerShell treats them as wildcards, so a verify/remove command could match other rules). The page shows an inline error and disables the output. The PowerShell verify/remove commands also wrap the name in `[WildcardPattern]::Escape()` as a second safeguard.
- Names also reject control characters, invisible/bidirectional formatting characters, double quotes, and anything over 255 characters or 255 UTF-8 bytes.
- ufw has no command-line ICMP option, so ICMP rules are edits to `/etc/ufw/before.rules` (IPv4) or `/etc/ufw/before6.rules` (IPv6). The default files already accept echo-request early, so a DROP added just above `COMMIT` is never reached. For inbound blocks (IPv4 and IPv6) and outbound IPv6 blocks the page tells you to insert the DROP line BEFORE the existing `echo-request ... -j ACCEPT` line in the named chain (`ufw-before-input`, `ufw6-before-input` or `ufw6-before-output`), or change that ACCEPT to DROP. Outbound IPv4 has no such early ACCEPT, so it still says to add the line above `COMMIT`. For IPv6 only echo-request is touched; do not block all ICMPv6 or IPv6 neighbour discovery breaks.
- The iptables output adds a note when ufw's chain would accept ping first (use `-I`).

## Self-test
`node selftest.js` runs the generator against valid and invalid inputs, including wildcard names and the ICMP guidance. `node selftest.js --dump DIR` also writes the generated PowerShell and shell lines so they can be syntax-checked with the `pwsh` parser and `bash -n`.
