# Software install and SCCM deployment

**Use it when:** an app needs to be installed, or a deployed app or update is not arriving.

## Before you start

- Confirm the request is approved and the software is licensed.
- Get the device name, user, and the exact application name and version.

## Steps for a requested install

1. Check whether the app is available in Software Center on the device.
2. If it is, have the user install it from Software Center and watch for errors.
3. If it is not, check that the device or user is in the collection that targets the app. Add it only with approval.
4. Trigger a Machine Policy Retrieval and Evaluation Cycle from the Configuration Manager client, wait a few minutes, and refresh Software Center.

## Steps when a deployment is stuck

1. Confirm the device is online, on the corporate network or VPN, and has free disk space.
2. Check that the Configuration Manager client is running and healthy.
3. On the client, review `AppEnforce.log`, `AppDiscovery.log`, `execmgr.log`, and `CAS.log` for the application's error code.
4. Look up the deployment status for the device in the console: requirement not met, content not available, or install failed.
5. Common fixes: re-run the policy cycles, clear a failed attempt and retry, confirm the content has been distributed to the device's distribution point or boundary group, and reboot if a restart is pending.
6. Try again and record the result.

## Confirm it worked

The app shows as installed in Software Center and launches for the user.

## Notes to record

Application and version, collection, device, error code from the logs, and the fix.

## Escalate when

- The same error appears on several devices, which points to the package or deployment, not the device.
- Content is missing from the distribution point.
- The app needs packaging or a new deployment. Send it to the group that owns packaging.
