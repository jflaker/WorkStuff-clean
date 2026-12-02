# Mapped drives and shared folders

**Use it when:** a mapped drive is missing, shows a red X, asks for credentials, or a user cannot open a shared folder.

## Before you start

- Get the full path of the share, such as `\\<server>\<share>`, and the drive letter if there is one.
- Find out whether the user is in the office or on VPN. Most internal shares need the corporate network.

## Steps

1. Ask for the exact error text and when it last worked.
2. Confirm the user is on the network or connected to VPN.
3. In a command window on the user's computer, run `net use` to list current mappings and their status.
4. Test that the server name resolves with `nslookup <server>`, and that the file sharing port answers with `Test-NetConnection <server> -Port 445` in PowerShell. If the name does not resolve or the port is blocked, see the VPN and network runbook.
5. Try opening the path directly in File Explorer. If it opens, only the mapping is broken.
6. To remove a stale mapping, run `net use <letter>: /delete`. Then remap with `net use <letter>: \\<server>\<share> /persistent:yes`, or refresh Group Policy with `gpupdate /force`, then sign out and back in if the drive is set by policy.
7. Check **Credential Manager** under Windows Credentials for an old saved entry for the server and remove it if it is out of date, such as after a password change.
8. If you get "access denied", check the user's group membership with `whoami /groups` and ask the share owner to check share and NTFS permissions. Do not add access without approval. See the account access request runbook.
9. If you suspect Kerberos ticket problems, run `klist purge`, then try again.
10. If the drive should be mapped by policy, run `gpresult /r` and check that the right group policy objects are applied.

## Confirm it worked

The user opens the drive and can open and save a file in it.

## Notes to record

Share path, error text, whether the user was on VPN, and the step that fixed it.

## Escalate when

- Several users cannot reach the same share, which points to a server or network problem.
- The share owner has to change permissions.
- Group policy is not applying for reasons you cannot find.
