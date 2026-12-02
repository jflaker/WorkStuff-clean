# ServiceNow

Runbooks and ticket standards for day-to-day service desk and desktop support work in ServiceNow. Everything here is generic. It uses placeholders such as `<username>` and `<hostname>` and has no company names, server names, or credentials. Adjust the steps to your own environment and policies.

## Layout

| Item | Contents |
|---|---|
| [Runbooks](Runbooks/) | Step-by-step guides for common ticket types. Start from [TEMPLATE.md](Runbooks/TEMPLATE.md) for a new one. |
| [Templates](Templates/) | Copy-and-paste text for opening, updating, pending, closing, and escalating tickets, plus major incidents, change requests, knowledge articles, shift handoffs, problem records, access and software requests, offboarding, security reports, loaners, and SLA notices. |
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
| [Slow computer](Runbooks/Slow-Computer.md) | A computer is slow, freezes, or takes a long time to start. |
| [BitLocker recovery](Runbooks/BitLocker-Recovery.md) | A device stops at a BitLocker recovery screen. |
| [MFA reset](Runbooks/MFA-Reset.md) | A user lost or replaced their phone or cannot get a verification prompt. |
| [Mapped drives and shares](Runbooks/Mapped-Drives-Shares.md) | A mapped drive is missing or a shared folder will not open. |
| [Teams audio and video](Runbooks/Teams-Audio-Video.md) | A user cannot be heard or seen in Teams, or call quality is poor. |
| [Phishing report](Runbooks/Phishing-Report.md) | A user reports a suspicious message or says they clicked or entered a password. |
| [Employee offboarding](Runbooks/Employee-Offboarding.md) | An employee or contractor is leaving and access must end. |
| [Wi-Fi issues](Runbooks/Wi-Fi-Issues.md) | A user cannot connect to wireless, or it drops or is slow. |
| [Monitor and dock issues](Runbooks/Monitor-Dock-Issues.md) | A monitor has no signal or a docking station does not work. |
| [Account access request](Runbooks/Account-Access-Request.md) | A user needs access to a folder, group, mailbox, or application. |

## Adding to this folder

Keep each runbook to one task, written as numbered steps someone can follow while on the phone with a user. Never commit real names, hostnames, IP addresses, ticket numbers, or credentials.
