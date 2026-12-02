# Employee offboarding

**Use it when:** an employee or contractor is leaving or changing roles and their access must end or change.

## Before you start

- Work only from a request by HR or the user's manager, with the last day and time.
- Find out whether it is a planned or immediate departure. Immediate departures need access removed at once.
- Agree on mailbox handling, file ownership, and device return before you start.

## Steps

1. Record the request on the ticket with the last day and time, manager, mailbox plan, and devices to collect.
2. At the agreed time, disable the account in the directory. In Active Directory: `Disable-ADAccount -Identity <username>`. Move it to your disabled users container if your process uses one.
3. Reset the password to a random value that nobody will use. Do not record it.
4. Revoke sign-in sessions so existing logins end. In Microsoft Graph PowerShell: `Revoke-MgUserSignInSession -UserId <user principal name>`.
5. Remove or review MFA methods and registered devices for the user.
6. Handle the mailbox as requested. To keep it as a shared mailbox for the manager, run `Set-Mailbox -Identity <mailbox> -Type Shared` in Exchange Online. Set up forwarding or delegate access only as approved.
7. Transfer files and cloud storage ownership to the manager, or export them to the archive location your policy sets.
8. Remove group memberships and distribution lists. To list them first, run `Get-ADPrincipalGroupMembership <username> | Select Name`. Save the list on the ticket so the access can be reviewed.
9. Remove licenses only after the mailbox and files are handled.
10. Remove or wipe the phone and any mobile device management enrollment.
11. Disable VPN and remote access, and rotate any shared passwords the person knew.
12. Collect laptop, accessories, badge, and other hardware. Record asset tags and condition, and update the asset record.
13. Reclaim software licenses and update records.
14. Tell the manager when it is complete.

## Confirm it worked

The account cannot sign in, the mailbox and files are with the right person, and all devices are accounted for.

## Notes to record

Request source, time of disablement, each step completed with time, mailbox and file decisions, devices collected. Use the Offboarding template.

## Escalate when

- The departure is a termination for cause and the security team must be present.
- The user holds admin rights or owns services, scheduled tasks, or shared secrets.
- Hardware is not returned.
- You are asked to give someone access to the user's mailbox without a written approval.
