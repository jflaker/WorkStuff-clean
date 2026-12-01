# ServiceNow Ticket Note Templates

A single-page tool for building clean, plain-text ServiceNow work notes and customer-visible comments from common IT support templates.

## Features

- 12 templates covering everyday support work, each with inputs, selects, and text areas
- Live preview of the final note as you type
- Work note (internal) and Customer-visible comment mode switch; customer wording follows the selected result or close code, and internal details and Additional notes stay out of customer comments
- Copy button (clipboard API with a fallback for restricted browsers)
- Insert date/time button, plus a Now button on each date/time field
- Dark mode toggle that remembers your choice (works even if storage is blocked)
- Required fields left blank show as `<placeholders>` so gaps are easy to spot
- Placeholders only: no real names, companies, or credentials, and the notes never contain passwords
- Plain text output that pastes cleanly into ServiceNow
- Single standalone HTML file with no dependencies, no external URLs, and no network calls

## Use it

1. Open `index.html` in any modern browser (double-click it), or host it on any static host (GitHub Pages, an internal web server, a file share).
2. Choose a template and a note type, fill in the fields, and check the preview.
3. Click **Copy note** and paste it into Work notes or Additional comments (Customer visible) on the ticket.

## Templates

1. Password reset / account unlock
2. New hire setup
3. Software install / SCCM deployment
4. Hardware swap / repair
5. VPN / network issue
6. Printer issue
7. M365 / Outlook issue
8. Escalation / handoff to another group
9. Waiting on user / pending
10. Resolution / close notes (close code and cause)
11. Customer contact attempt log (attempt 1, 2, 3 with timestamps)
12. General troubleshooting work note
