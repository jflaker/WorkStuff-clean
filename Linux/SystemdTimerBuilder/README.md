# systemd Timer and Service Builder

A single standalone page (`index.html`, no dependencies, works offline). Open it in a browser, fill in the form, and copy the generated bash command.

## What it does
- Builds a `.service` (Type=oneshot) and a `.timer` unit from: unit name, description, command (ExecStart), optional user and working directory.
- Schedules: hourly, daily, weekdays, chosen weekdays, monthly, every N seconds/minutes/hours (`OnBootSec` + `OnUnitActiveSec`), once after boot (`OnBootSec`), or a custom `OnCalendar` expression. Options: `Persistent=true` (calendar schedules only) and `RandomizedDelaySec`.
- Scope: system (`sudo tee` into `/etc/systemd/system`) or user (`~/.config/systemd/user`, `systemctl --user`).
- The install command is one bash command: it writes both files with quoted heredocs (nothing in them is expanded by your shell), then runs `daemon-reload` and `enable --now <name>.timer`. By default it refuses to overwrite existing unit files with the same name.
- Also shows check commands (`systemd-analyze calendar/verify`, `list-timers`, `status`, `journalctl -u`, run once) and, in a separate warned block, a removal command.
- Dark mode toggle; it follows the system setting until you click it, then remembers your choice in localStorage.

## Command styles
- **Direct**: systemd runs the program itself, no shell. The command must start with an absolute path; quote arguments with spaces using systemd quoting. `%` is written as `%%`. An unclosed `'` or `"` is rejected with a message (systemd treats it as fatal); close it, escape it with a backslash, or use Shell style. `$VAR` is expanded by systemd and `$$` gives a literal `$`.
- **Shell**: wrapped as `/bin/bash -c "..."`; quotes, `$` and `%` are escaped for systemd so you write the script as you would in a shell. Multiple lines are allowed.

## Notes
- Unit name: letters, digits, dash, underscore, dot; no `.service`/`.timer` suffix.
- Working directory: an absolute path (`/home/you/work`) or just `~`. systemd does not expand `~/work`, so the page rejects it.
- A custom `OnCalendar` expression gets a non-blocking warning if it does not look valid; the page's own sanity check is only a hint, so confirm with `systemd-analyze calendar '<expression>'`.
- `User=` is ignored in user scope. For user timers that must run while logged out, run `loginctl enable-linger $USER`.
- Review the generated text before pasting. Nothing runs from the page itself.
