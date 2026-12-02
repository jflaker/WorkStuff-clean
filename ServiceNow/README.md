# ServiceNow

Runbooks and ticket standards for day-to-day service desk and desktop support work in ServiceNow. Everything here is generic. It uses placeholders such as `<username>` and `<hostname>` and has no company names, server names, or credentials. Adjust the steps to your own environment and policies.

## Layout

| Item | Contents |
|---|---|
| [Runbooks](Runbooks/) | Step-by-step guides for common ticket types. Start from [TEMPLATE.md](Runbooks/TEMPLATE.md) for a new one. |
| [Templates](Templates/) | Copy-and-paste text for opening, updating, pending, closing, and escalating tickets, plus major incidents, change requests, knowledge articles, and shift handoffs. |
| [Ticket-Standards.md](Ticket-Standards.md) | What a good work note, customer comment, and close note contain. |
| [Ticket note templates](../Utilities/ServiceNowNotes/) | A one-file browser tool that builds plain-text work notes and customer comments. Open `index.html` in a browser. |

## Runbooks

| Runbook | Use it when |
|---|---|
| [Password reset and account unlock](Runbooks/Password-Reset-Unlock.md) | A user is locked out or forgot a password. |
| [New hire setup](Runbooks/New-Hire-Setup.md) | A new employee needs an account, a computer, and access. |
| [Software install and SCCM deployment](Runbooks/Software-Install-SCCM.md) | An app needs to be installed or a deployment is not arriving. |
| [VPN and network issues](Runbooks/VPN-Network-Issues.md) | A user cannot connect remotely or has no network. |
| [Printer issues](Runbooks/Printer-Issues.md) | A printer is offline, a queue is stuck, or a user cannot add one. |
| [M365 and Outlook issues](Runbooks/M365-Outlook-Issues.md) | Mail, calendar, Teams, or sign-in problems in Microsoft 365. |
| [Hardware swap and repair](Runbooks/Hardware-Swap-Repair.md) | A device is failing or being replaced. |
| [Escalation and handoff](Runbooks/Escalation-Handoff.md) | A ticket has to move to another group. |

## Adding to this folder

Keep each runbook to one task, written as numbered steps someone can follow while on the phone with a user. Never commit real names, hostnames, IP addresses, ticket numbers, or credentials.
