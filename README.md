# WindowsPS_DNSServers

Sets the DNS servers on domain-joined Windows servers and workstations based on which site (subnet) each machine is in, so every machine asks its local DNS server first and the other site's second.

## What it does

1. Finds every computer in one AD OU whose OS is Windows Server, Windows 10 or Windows 11, leaving out the machines you list.
2. Connects to each one over CIM and reads its enabled network adapters.
3. Picks the DNS order from the adapter's IP: `192.168.1.*` gets location 1's order, `192.168.2.*` gets location 2's order.
4. Changes the DNS servers only where they differ, and prints what it changed.

## Requirements

- The ActiveDirectory PowerShell module (RSAT) on the machine you run it from
- An account with admin rights on the target machines, and WinRM/CIM reachable on them

## Settings

Edit the variables at the top of `dnsservers.ps1`:

| Variable | What to set |
|---|---|
| `$TargetOU` | The OU that holds the machines to change |
| `$DNS1`, `$DNS2` | Your DNS server (or relay) at location 1 and location 2 |
| `$ExcludedServers` | Machines to leave alone, such as domain controllers and the DNS servers themselves |

Change the `192.168.1.*` and `192.168.2.*` checks to match your own subnets.

## Usage

Run it from an elevated PowerShell session:

```powershell
.\dnsservers.ps1
```

Try it on a small test OU first.

## License

Copyright (C) 2025 [Richamillion](https://github.com/Richamillion). Licensed under the [GNU General Public License v3.0](LICENSE): you can use, share and change it, as long as you keep this credit and share your changes under the same license.
