# MFA reset

**Use it when:** a user lost or replaced their phone, cannot get a verification prompt, or needs to register multi-factor authentication again.

## Before you start

- Verify identity with a stronger check than a normal password reset. Use a callback to the number on file, a video call with an ID check, or manager approval, as your policy says.
- Never ask for, or record, one-time codes or backup codes.
- Steps below use Microsoft Entra ID names. Other MFA providers have similar options.

## Steps

1. Confirm what happened: new phone, lost phone, app removed, or prompts not arriving. Ask whether the old device could be in someone else's hands. If so, treat it as a security issue and tell your security team.
2. In the admin portal, open the user and go to **Authentication methods**.
3. Review the registered methods. Delete the method on the lost device.
4. Select **Require re-register multifactor authentication** so the user must register again at next sign-in. If the old device may be lost, also select **Revoke multifactor authentication sessions** to sign out existing sessions.
5. If the user cannot sign in to register and your tenant allows it, issue a **Temporary Access Pass** with a short lifetime and one use. Give it by voice only.
6. Walk the user through registration at the Microsoft sign-in security info page. Have them add at least two methods, such as the authenticator app plus a phone number.
7. If the prompts did not arrive but the phone is the same, check the phone's date and time, notifications, and the app version. Remove and re-add the account in the app if needed.
8. Remind the user to move other accounts in their authenticator app when they change phones.

## Confirm it worked

The user signs in, completes a prompt on the new method, and can see their sign-in methods listed.

## Notes to record

Identity check method, which methods were removed, whether a Temporary Access Pass was used, and the new methods registered. Leave out codes.

## Escalate when

- The user cannot be verified.
- The user reports prompts they did not start, or a lost device that may be in the wrong hands.
- The account is blocked by a risk policy you cannot clear.
