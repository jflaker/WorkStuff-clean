# Cron Builder

A single-file web page (`index.html`, no dependencies) that builds a cron schedule and outputs one bash command that installs the job in your crontab.

- Pick a preset or fill in the five schedule fields, then enter the command and an optional log file.
- Copy the generated bash command and paste it into a terminal. It appends to your existing crontab and, by default, skips the install if the exact same job is already there.
- A button shows the matching removal command.
- Dark mode toggle in the top-right corner; it follows your system setting and remembers your choice.

## Use it

Open `index.html` in a browser, or host it on any static host (GitHub Pages, Netlify, nginx, IIS).

To publish with GitHub Pages: Settings, Pages, deploy from the `main` branch root.
