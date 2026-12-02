# Wi-Fi issues

**Use it when:** a user cannot connect to wireless, keeps dropping, or gets slow wireless.

## Before you start

- Ask which network name they are using, where they are, and whether other devices have the same problem.
- Ask if wired connection works, to separate Wi-Fi from a wider network issue.

## Steps

1. Check the basics: Wi-Fi turned on, airplane mode off, and the physical Wi-Fi switch or function key not off.
2. Check the current state. In a command window, run `netsh wlan show interfaces`. Note the network name, signal strength, radio type, and state.
3. If no networks show up at all, check the adapter in Device Manager under Network adapters. Disable and re-enable it, or restart the computer.
4. If the network shows but will not connect, forget it and reconnect. In **Settings**, **Network and internet**, **Wi-Fi**, **Manage known networks**, remove it, then add it again. From the command line, `netsh wlan delete profile name="<network name>"` does the same.
5. For networks that use a certificate or sign-in with work credentials, check that the user's password is current and that the device certificate is present. If the password changed recently, sign in again with the new one.
6. If the connection is slow or drops, check signal strength. Have the user move closer to an access point. Note whether the device is on 2.4 GHz or 5 GHz.
7. Run `ipconfig /release`, `ipconfig /renew`, and `ipconfig /flushdns`. If the user has an address starting with 169.254, the device is not getting an address from the network.
8. If problems persist, generate a report with `netsh wlan show wlanreport` and open `C:\ProgramData\Microsoft\Windows\WlanReport\wlan-report-latest.html`. Also check Event Viewer, Applications and Services Logs, Microsoft, Windows, WLAN-AutoConfig, Operational.
9. Update the Wi-Fi adapter driver from the approved source. As a last resort, reset the stack with `netsh winsock reset` and `netsh int ip reset`, then restart. Warn the user these change network settings.
10. Check the date and time on the device. A wrong clock can break certificate sign-in.

## Confirm it worked

The device connects, holds a stable signal, and the user can open internal and outside sites.

## Notes to record

Network name, location, signal strength, symptom, steps tried, and fix. Do not record passwords or keys.

## Escalate when

- Several users in one area have the same issue. Send it to the network team with location and times.
- The adapter is not detected after a driver reinstall, which may be hardware.
- The device fails certificate sign-in and you cannot reissue the certificate.
