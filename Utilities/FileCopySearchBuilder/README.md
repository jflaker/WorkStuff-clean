# File Copy and Search Command Builder

One standalone HTML page (no dependencies, no network) that builds a ready-to-paste command for:

- **robocopy** (Windows): /E /MIR /Z /R /W /XD /XF /MT /LOG /L
- **rsync**: -a -v -z --progress --delete --exclude --dry-run -e ssh --partial
- **find**: -name/-iname, -type, -size, -mtime, -maxdepth, and -print / -exec / -delete
- **tar**: create, extract, list; gzip, bzip2, xz; --exclude; -C
- **grep**: -r -i -n -v -E -F -l -c, --include, context lines

Open `index.html` in a browser, pick a tab, fill in the paths, tick options (each has a one-line explanation), then press **Copy command**.

## Safety
- robocopy `/L` and rsync `--dry-run` are **on by default**; untick them to run for real.
- `/MIR`, `--delete` and `find -delete` each show a red warning and need a confirmation checkbox before the real command is produced. Until it is ticked the preview stays a `/L` or `--dry-run` list (or `-print` for find) and Copy is disabled. The box clears itself when you change the option.
- A leading `~` is written as `"$HOME"` outside the quotes so it expands. Warnings: destination inside source, a `.tar.gz` name with compression off, `sh -c '... {}'` in `find -exec`.
- bash commands use single-quote escaping; robocopy uses double quotes (a trailing backslash is removed so it cannot swallow the closing quote). A path with a `"` is rejected.
- `find -exec` commands are inserted as typed; the page adds `{}` and the terminator, and removes a trailing `{}` you typed.
- Dark mode toggle (top right) remembers your choice in localStorage and defaults to your system setting.
- Nothing is executed by the page; it only builds text.
