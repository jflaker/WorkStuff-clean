# Account access request

**Use it when:** a user asks for access to a shared folder, group, mailbox, application, or role.

## Before you start

- Verify the user's identity.
- Find the owner or approver of the resource. Access needs their approval, recorded on the ticket, unless your policy says a role grants it automatically.
- Ask for the least access that does the job, and ask if it is temporary.

## Steps

1. Record what is needed: the resource name or path, level of access (read, read and write, member, admin), who it is for, and the business reason.
2. Identify the owner. If the user does not know, check the group's description, the folder's owner record, or ask the team that runs the application.
3. Request approval from the owner. Put the approval in the ticket, or link to where it is recorded. Set the ticket to pending while you wait. See the Pending template.
4. After approval, find the right group. Prefer adding the user to an access group over giving permissions to the person directly.
5. Add the user. In Active Directory: `Add-ADGroupMember -Identity <group name> -Members <username>`. For cloud groups, use the admin portal for the group or your access management tool.
6. Verify the change. Run `Get-ADPrincipalGroupMembership <username> | Select Name` and check the group is listed.
7. Tell the user it may take time to apply. Sign out and back in so a new sign-in token includes the group. Run `gpupdate /force` if the access arrives through policy. Synced cloud groups can take longer.
8. Have the user test and confirm they can open the resource.
9. If access was temporary, set a reminder or expiry for removal, and record the date.

## Confirm it worked

The user opens the resource and can do the approved action, and cannot do more than was approved.

## Notes to record

Resource, level, approver and date of approval, the group changed, expiry if any, and the test result. Use the Access request template.

## Escalate when

- The approver cannot be found or does not respond.
- The request is for admin rights or sensitive data, which needs your security team's review.
- The request conflicts with policy, such as separation of duties.
- The group is managed by another team that you cannot edit.
