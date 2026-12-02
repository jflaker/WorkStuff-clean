# Printer issues

**Use it when:** a printer is offline, a print queue is stuck, a user cannot add a printer, or output is wrong.

## Steps

1. Identify the printer name, location, and whether one user or many are affected.
2. Check the printer itself: power, paper, toner, jams, and any message on the display. Confirm it shows a network connection.
3. From the user's computer, send a test page. If it prints, the issue is in the application or document.
4. If the job is stuck, open the print queue, cancel the jobs, and restart the Print Spooler service on the computer, which is `net stop spooler` followed by `net start spooler` in an elevated window.
5. If the printer shows offline, confirm the printer's address has not changed and the port in the printer's properties still points to it.
6. If the user cannot add the printer, remove the old entry, then add it again from the print server or Self-Service. Check that the user has permission.
7. If the driver is the problem, remove and reinstall the approved driver. Do not install drivers from unknown sites.
8. For print quality, run the printer's cleaning or alignment routine and check supplies.

## Confirm it worked

A test page prints from the user's computer.

## Notes to record

Printer name and location, symptom, steps tried, and the fix.

## Escalate when

- The printer hardware needs service. Open a vendor or facilities request.
- The print server or the whole print queue is down for many users.
