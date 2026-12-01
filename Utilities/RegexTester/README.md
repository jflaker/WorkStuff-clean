# Regex Tester

A single-file, offline regex tester for everyday IT work. No install, no dependencies, nothing is uploaded.

## Open it
Double-click `index.html` (or open it in any modern browser). Dark mode toggle is top-right; it follows your system setting and remembers your choice.

## What it does
- Pattern + flags (`g i m s u y d` checkboxes or type them), with an "Explain flags" table.
- Live highlighted matches, a match list with numbered and named capture groups, and a replace preview (`$1`, `$<name>`, `$&`).
- Clear error message for invalid patterns.
- Matching runs in a background Web Worker with a 2 second timeout, so a pathological pattern (for example `(a+)+$` or `(a|a)*$` on a long line) cannot freeze the page: it is stopped and you get a clear "timed out / possible catastrophic backtracking" message. A heuristic also shows a warning for nested repeats like `(a+)+`. If the browser cannot start a worker, matching falls back to the page itself and risky-looking patterns are skipped until you tick "Run this risky pattern anyway".
- Copy buttons for: `/pattern/flags`, PowerShell (`-match` / `[regex]::Matches`), bash (`grep -E` and `grep -P`) and Python (`re`), each with proper quoting. Notes are added where syntax must change (for example `\d` becomes `[0-9]` for `grep -E`, named groups become `(?P<name>...)` in Python).
- Pattern library: 22 built-ins (email, IPv4, CIDR, MAC, US phone, date YYYY-MM-DD, GUID, URL, Windows Event ID, hostname, FQDN, UPN, SID, Windows paths (quoted, or without spaces), UNC path, KB number, hashes, log lines, blank lines...). Save your own (browser localStorage), delete them, export to JSON, and import JSON (paste or file).

## Example
Pick "Windows Event ID" in the library, press Load, then copy the PowerShell snippet:

```powershell
$pattern = '\bEvent\s*ID[:=\s]+(\d{1,5})\b'
[regex]::Matches($text, $pattern) | ForEach-Object { $_.Value }
```

## Notes
- The tester uses your browser's JavaScript regex engine. PowerShell uses .NET, grep uses POSIX/PCRE and Python uses `re`; they are close but not identical (lookbehind, `\d`, named-group syntax, possessive/atomic groups). The generated snippets flag the common differences.
- Library data stays in your browser only. Use Export to back it up or move it to another PC.
- Sample data in the built-ins uses placeholders (example.com, 192.0.2.x).
