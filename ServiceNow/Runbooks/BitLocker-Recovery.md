# BitLocker recovery

**Use it when:** a device stops at a blue BitLocker recovery screen and asks for a recovery key.

## Before you start

- Verify the user's identity with your team's approved method. A recovery key unlocks all data on the drive, so never give it to an unverified caller.
- Never write the recovery key in the ticket, chat, or email. Read it to the user by voice only.

## Steps

1. Ask the user to read the **Key ID** shown on the recovery screen, at least the first 8 characters. It is not the key itself.
2. Find the key that matches that ID in the place your organization stores keys, such as Active Directory, Microsoft Entra ID, or Intune. Make sure the ID matches, because a device can have more than one key.
3. Read the 48-digit key to the user in groups, and have them type it in.
4. Once Windows starts, find out why recovery was triggered. Common reasons are a BIOS or firmware update, a change to boot order or Secure Boot, a TPM reset or clear, a hardware change, or a docking or startup device change.
5. Check protection status. In an elevated window, run `manage-bde -status`. Look at Protection Status and the key protectors.
6. If protection is off, turn it on with `manage-bde -protectors -enable C:`. If a recovery key was shown on screen or read aloud, rotate it by your team's process so the old key is no longer valid.
7. Confirm a new key is backed up to your key store. In PowerShell, `manage-bde -protectors -get C:` lists the protectors.
8. If the key is not found, check that you have the right device record and the right drive. If it is still missing, do not guess. Escalate.
9. If the user is repeatedly asked for the key after restarts, check firmware settings and TPM state in `tpm.msc`.

## Confirm it worked

The device starts normally after a restart and `manage-bde -status` shows protection on.

## Notes to record

Device name or asset tag, the trigger if you found it, whether the key was rotated, and the date. Leave out the key and the full key ID.

## Escalate when

- No matching key is found. The data may be unrecoverable, so involve your endpoint or security team.
- Recovery screens keep returning with no change to the device, which may be a TPM or hardware fault.
- The device is lost or stolen. Treat it as a security incident.
