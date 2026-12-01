# Permissions Calculator

One standalone HTML file (`index.html`, no dependencies, no network). Open it in a browser.
It builds commands for you to copy; it never runs anything.

- **chmod**: tick owner/group/other r/w/x plus setuid/setgid/sticky, or type an octal (`0755`) or symbolic
  (`u=rwx,g=rx,o=rx`, `a+r,u+w`, or ls style `rwxr-xr-x`) mode and the boxes update. Invalid input shows an error.
  Optional `-R` with a warning. Paths are single-quoted safely for bash and passed after `--`.
  A leading `~` or `~/` becomes `"$HOME"` so it expands (`~user/` is not expanded: use an absolute path); a path of just `-` is written `./-`.
  Also shows an "exact" 5-digit form (GNU) that clears setuid/setgid on directories too.
- **Linux ACL**: user/group/other/mask entries; actions: add/modify (`-m`), replace (`--set`), remove entries (`-x`),
  remove default ACL (`-k`), remove all (`-b`); default ACL (`-d`), recursive (`-R`, warning), `-n`. `-x` (remove entries) shows a lower-risk warning.
  Gives `setfacl`, `getfacl`, and a `getfacl > acl-backup.txt` backup command.
- **Windows icacls**: principal, simple rights (F, M, RX, R, W) or granular rights, inheritance flags (OI, CI, IO, NP),
  grant / grant:r / deny / remove / remove:g / remove:d / reset / `/inheritance:e|d|r` / view, `/T`, `/C`.
  Paths use double quotes (cmd.exe or PowerShell quoting; typographic double quotes are backtick-escaped in PowerShell mode).
  A plain SID such as `S-1-5-32-545` is written `*S-1-5-32-545`. Deny, remove, reset, `/inheritance:r` and `/T` show warnings.
  Also gives a view command and an `/save` backup command.

Dark mode follows the system setting until you click the toggle; the choice is remembered in `localStorage`.

Notes: typed symbolic modes start from 0000 and ignore umask. Run commands on a test path first.
See `TEST.md` (if present) for independent test results.
