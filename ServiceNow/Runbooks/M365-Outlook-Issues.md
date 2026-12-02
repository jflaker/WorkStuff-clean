# M365 and Outlook issues

**Use it when:** a user has mail, calendar, Teams, OneDrive, or sign-in problems in Microsoft 365.

## Steps

1. Get the exact symptom, which app, which device, and whether the web version works.
2. Test the web version of the app in a private browser window. If the web works, the problem is the desktop app or profile. If it fails, the problem is the account, licence, or service.
3. Check the user's licence and sign-in status in the admin portal. Check the Microsoft 365 service health page for a known outage.
4. If the user is prompted for credentials repeatedly, sign out of Office, clear stored credentials in Credential Manager, and sign in again.
5. For Outlook that will not start or keeps hanging, start it in safe mode with `outlook.exe /safe`. If that works, disable add-ins one at a time.
6. For Outlook that will not sync, check the connection status, confirm Work Offline is off, and check mailbox size. As a last step, create a new Outlook profile.
7. For missing shared mailboxes or calendars, check the user's permissions on the mailbox.
8. For Teams, sign out and back in, clear the Teams cache, and check that the user's device is not blocking the app.
9. For OneDrive, check the sync status icon, confirm there is free space, and pause and resume sync before resetting it.
10. For multi-factor authentication problems, follow your team's identity verification process before changing any method.

## Confirm it worked

The user can send and receive mail and open the affected app.

## Notes to record

App and version, symptom, whether the web version worked, and the fix.

## Escalate when

- Service health shows an outage.
- A mailbox, licence, or tenant setting needs an administrator.
- You suspect a compromised account. Follow the security process.
