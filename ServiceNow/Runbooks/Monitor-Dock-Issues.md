# Monitor and dock issues

**Use it when:** an external monitor has no signal, flickers, is the wrong resolution, or a docking station does not work with the laptop.

## Before you start

- Ask what is connected: laptop model, dock model, monitor, and cable types.
- Ask what changed. Often it is a moved cable, a power loss, or a Windows or firmware update.

## Steps

1. Check power: the monitor is on, the dock's power adapter is plugged in, and the laptop is charging through the dock if it should be.
2. Check the monitor's input source on its on-screen menu. Make sure it is set to the right port.
3. Reseat each cable at both ends. Unplug the dock from the laptop, wait 10 seconds, and plug it back in. If the dock has a power button or a power supply, power cycle it too.
4. On the laptop, press `Windows+P` and pick Extend or Duplicate. In **Settings**, **System**, **Display**, select **Detect** if the monitor is not shown.
5. Reset the graphics driver with `Windows+Ctrl+Shift+B`. The screen briefly goes dark and a beep may sound.
6. Try a different cable and, if available, a different port on the dock or laptop. Try the monitor connected straight to the laptop, skipping the dock. This tells you whether the dock, the cable, or the monitor is at fault.
7. If the resolution or refresh rate is wrong, set it in **Display**, **Advanced display**. Pick the monitor's native resolution.
8. Check Device Manager under Display adapters and Monitors for warning icons. Install the approved graphics and chipset drivers, and the dock's firmware and driver package from the vendor if your team provides them.
9. If USB devices on the dock fail too, check that the dock's USB or Thunderbolt connection is trusted and recognized, and that the laptop's charger wattage matches the dock's needs.
10. Try the dock and monitor with another working laptop of the same type to isolate the fault.

## Confirm it worked

The monitor shows the picture at the right resolution and stays stable for several minutes, and dock devices work.

## Notes to record

Laptop, dock, monitor, and cable types, what you swapped to isolate the fault, and the fix. Use asset tags, not serial numbers pasted in public notes.

## Escalate when

- The dock fails on a second laptop. Replace the dock through the hardware swap runbook.
- The laptop's own video port or screen fails.
- A firmware update is needed that your team has not approved.
