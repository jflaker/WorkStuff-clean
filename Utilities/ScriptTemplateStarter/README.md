# Script Template Starter

A single-file, offline generator for PowerShell and bash starter scripts. No install, no dependencies, nothing is uploaded.

## Open it
Double-click `index.html`. Dark mode toggle is top-right; it follows your system setting and remembers your choice.

## What it does
Pick PowerShell or bash, enter script name, description and author, add parameters (name, type, default, required, help), then tick options:
- **Logging** to a file with timestamps and levels (DEBUG/INFO/WARN/ERROR), `-LogPath`/`-LogLevel` (PowerShell) or `--log-file`/`--log-level` (bash).
- **Error handling**: PowerShell `try/catch/finally` with exit codes; bash `set -euo pipefail`, `set -o errtrace`, and `ERR`/`EXIT`/`INT`/`TERM` traps. Exit codes: 0 success, 1 unexpected error, 2 invalid input.
- **Dry run**: PowerShell `-WhatIf` (`SupportsShouldProcess`); bash `--dry-run` with a `run` helper that only prints commands.
- **Usage/help**: PowerShell `-Help` plus comment-based help; bash `-h/--help`.
- **Transcript**: `Start-Transcript` (PowerShell) or tee of all output to a file (bash).

Buttons: Copy script, Download file, Copy bash installer (quoted heredoc with a delimiter checked not to collide with the script, then `chmod +x`), Copy PowerShell installer (single-quoted here-string + `Set-Content`). The installers only write the file; they do not run it, and overwrite a file with the same name.

## Example
Defaults produce `Invoke-SampleTask.ps1`:

```powershell
.\Invoke-SampleTask.ps1 -Target 'example' -Count 3 -WhatIf
```

or, with the bash language selected, `Invoke-SampleTask.sh`:

```bash
./Invoke-SampleTask.sh --target example --count 3 --dry-run
```

## Notes
- Generated scripts contain placeholders only; the "work" section just logs a line. Add your commands between the marked lines.
- Logging is not suppressed by `-WhatIf`/`--dry-run`, so you can see what would happen.
- bash `datetime` parameters use GNU `date -d`. bash `string[]` options are repeatable (`--tags a --tags b`); passing one replaces the defaults.
- Parameter names that clash with PowerShell common parameters, the template's own options (`-LogPath`, `-LogLevel`, `-TranscriptPath`, `-Help`) or the variables the generated PowerShell script uses itself (for example `BaseDir`, `LogDir`, `ScriptName`, `Level`, `Message`) are rejected. In bash, parameter variables are prefixed `OPT_`, so only the template's own options (`--help`, `--dry-run`, `--log-file`, `--log-level`, `--transcript-file`) and names ending in `_set` are reserved.
- The PowerShell installer for a **bash** script writes the file with `[System.IO.File]::WriteAllText` as UTF-8 without BOM and with LF line endings, so it also works from Windows PowerShell 5.1 (a `.sh` file with a BOM or CRLF would fail on Linux/WSL). For `.ps1` scripts it uses `Set-Content -Encoding UTF8`.
- Test new scripts with `-WhatIf` / `--dry-run` first.
