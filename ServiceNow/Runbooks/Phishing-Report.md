# Phishing report

**Use it when:** a user reports a suspicious email, text, or call, or says they clicked a link or entered their password on a strange page.

## Before you start

- Tell the user not to click anything, open attachments, or reply.
- Do not ask the user to forward the message to you. Use the report button or your team's approved process.
- Follow your security team's process. This runbook covers first-line steps.

## Steps

1. Ask what happened, in order: what the message looked like, whether the user clicked a link, opened an attachment, entered credentials, or replied.
2. Have the user report the message with the report button in Outlook, or use your approved process to collect it. Then have them delete it.
3. If the user did **not** click or respond, record the details from the report tool and check whether others received the same message. Your email security tool can search for and remove copies.
4. If the user **did** click a link or open an attachment but gave nothing, run an antivirus scan on the device and note the result. Contact your security team before you do anything else.
5. If the user **entered their password**, treat the account as exposed. Reset the password, revoke active sessions, and review the sign-in history for unfamiliar locations or devices. Also check the mailbox for new inbox rules and forwarding that the user did not make.
6. Review MFA methods for any the user does not recognize. See the MFA reset runbook.
7. If the user opened an attachment that may have run, isolate the device from the network through your endpoint tool and tell the security team right away.
8. Tell the user what to watch for, such as unexpected prompts, and who to contact.
9. Document the case with the security incident report template.

## Confirm it worked

The message is removed, the security team has the report, and, if credentials were entered, the password and sessions are reset and the account shows no unusual activity.

## Notes to record

What the user did, actions taken, who was told and when. Do not put live links, full addresses, or indicators in broadly visible ticket fields.

## Escalate when

- The user entered credentials, opened an attachment that may have run, or approved an unexpected MFA prompt.
- More than a few users received the message.
- The message targets executives or finance staff.
- Anything points to data being sent out.
