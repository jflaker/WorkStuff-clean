# Slow computer

**Use it when:** a user says their computer is slow, freezes, or takes a long time to start or open apps.

## Before you start

- Ask when it started, whether it is slow all the time or only with certain apps, and whether anything changed recently, such as an update or new software.
- Ask the user to save their work before you restart anything.

## Steps

1. Check uptime. Many slow computers have not restarted in weeks. In PowerShell, run `(Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime`. If it is more than a few days, have the user restart, then test again.
2. Open Task Manager (`Ctrl+Shift+Esc`) and look at the Performance tab. Note CPU, memory, disk, and network use. On the Processes tab, sort by the column that is high and note the top items.
3. If disk is at or near 100 percent, check free space on the system drive. Under about 10 percent free causes slowness. Clear temporary files with Disk Cleanup or Storage settings.
4. If memory is high, close unneeded apps and browser tabs. Note whether the device is below the standard memory for the role.
5. Open the Startup apps tab in Task Manager and disable items the user does not need at sign-in. Do not disable security or management tools.
6. Check for pending updates and finish them. Also check that the antivirus is running and not in the middle of a long scan.
7. Check disk health. In PowerShell, run `Get-PhysicalDisk | Select FriendlyName, HealthStatus, OperationalStatus`. Anything other than Healthy needs hardware follow-up.
8. If you suspect system file damage, run these in an elevated window, one after the other: `DISM /Online /Cleanup-Image /RestoreHealth` and then `sfc /scannow`.
9. Check Reliability Monitor (`perfmon /rel`) and Event Viewer, Windows Logs, System, for repeated errors around the time it gets slow.
10. If it is slow only on the network, such as sign-in or file access, test with the VPN off and on and see the VPN and network runbook.
11. If nothing helps and the device is old or failing, plan a swap.

## Confirm it worked

The user repeats the slow task and it runs normally, and Task Manager shows normal use for a few minutes.

## Notes to record

Uptime, what was high in Task Manager, free disk space, steps taken, and whether a restart or cleanup helped.

## Escalate when

- Disk health is not Healthy or the device has repeated crashes. See the hardware swap runbook.
- CPU or disk stays high with no clear process, which may be malware. Follow your security team's process.
- The slowness affects many users, which may be a server or network issue.
