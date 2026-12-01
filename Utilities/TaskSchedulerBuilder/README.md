# Task Scheduler Builder

A single-file web page (`index.html`, no dependencies) that builds one PowerShell command to create a job in Windows Task Scheduler. It is the Windows counterpart to the cron builder in `Linux/CronBuilder`.

- Pick a schedule: every day, weekdays, specific days, every N minutes, at logon, at startup, or one time.
- Enter the program and its arguments, and choose who the task runs as.
- Copy the generated PowerShell command and paste it into an elevated PowerShell window. If a task with the same name already exists, the command replaces it.
- The page also gives commands to check the task and to remove it.
- Dark mode toggle; it follows your system setting and remembers your choice.

Try a harmless test task first before relying on it.

## Use it

Open `index.html` in a browser, or host it on any static host (GitHub Pages, Netlify, IIS).
