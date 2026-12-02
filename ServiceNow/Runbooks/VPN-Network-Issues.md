# VPN and network issues

**Use it when:** a user cannot connect remotely, has no network, or has slow or dropping connections.

## Steps

1. Ask where the user is, how they connect (Wi-Fi, wired, hotspot), and whether anything else on the same network works.
2. Check the basics: airplane mode off, Wi-Fi on, cable seated, and the device shows an IP address that is not a self-assigned one starting with `169.254`.
3. Restart the router or modem at home, then the computer, if the user has not already.
4. Confirm the user can reach the internet without the VPN. If not, this is a home network or provider problem, not a VPN problem.
5. If the internet works but the VPN does not:
   - Confirm the VPN client is current and the user is using the right sign-in.
   - Check that the account is not locked and the password is not expired.
   - Ask for the exact error message and note the time.
   - Try a different network, such as a phone hotspot, to rule out blocking by the local network.
6. If the VPN connects but internal resources do not open, test by name and then by IP address. A name that fails when the IP works points to DNS.
7. On the device you can flush DNS and renew the address: `ipconfig /flushdns`, then `ipconfig /release` and `ipconfig /renew`.
8. For slow connections, run a speed check with and without the VPN and compare.

## Confirm it worked

The user connects and opens an internal resource such as a file share or intranet page.

## Notes to record

Connection type, location, error text, what worked and what did not, and the network used for testing.

## Escalate when

- Several users in the same place or on the same service are affected.
- The VPN gateway or authentication is suspected.
- A site has no network. Send it to the network team.
