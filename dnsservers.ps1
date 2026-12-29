# WindowsPS_DNSServers - Copyright (C) 2025 Richamillion (https://github.com/Richamillion)
# Licensed under the GNU General Public License v3.0. Keep this notice when you share or change this file.

# Define target OU and DNS settings
$TargetOU = "OU=servers,DC=richamillion,DC=com" # Filter by AD server/workstation OU
$DNS1 = "192.168.1.10" # Your dns server/relay in location 1
$DNS2 = "192.168.2.10" # Your dns server/relay in location 2
$LOCATION1 = @($DNS1, $DNS2) # Primary/secondary dns server order based on location 1
$LOCATION2 = @($DNS2, $DNS1) # Primary/secondary dns server order based on location 2
$ExcludedServers = @("dnsserver1", "dnsserver2", "dc1", "dc2") # Exclude domain controllers and any dns servers you already have set the way you want (one name per item)

# Grab all servers/workstations in the target OU and filter by OS excluding server you don't want to change
$Servers = Get-ADComputer -SearchBase $TargetOU -Filter * -Properties OperatingSystem | Where-Object {
    ($_.OperatingSystem -like "*Windows Server*" -or $_.OperatingSystem -like "*Windows 10*" -or $_.OperatingSystem -like "*Windows 11*") -and
    ($ExcludedServers -notcontains $_.Name)
}

# Get and set dns servers/relays based on their IP/location
foreach ($Server in $Servers) {
    $ComputerName = $Server.Name
    Write-Host "Processing $ComputerName..."

    try {
        # Get all enabled network adapters
        $Adapters = Get-CimInstance -ClassName Win32_NetworkAdapterConfiguration -ComputerName $ComputerName -ErrorAction Stop | Where-Object { $_.IPEnabled }

        foreach ($Adapter in $Adapters) {
            # Decide DNS order based on IP prefix
            if ($Adapter.IPAddress -like '192.168.1.*') {
                $dnsOrder = $LOCATION1
            } elseif ($Adapter.IPAddress -like '192.168.2.*') {
                $dnsOrder = $LOCATION2
            } else {
                # If adapter information cannot be found, set dns order
                $dnsOrder = $LOCATION1
            }
            # Check if current DNS is already correct based on IP prefix
            $currentDNS = $Adapter.DNSServerSearchOrder
            if ($currentDNS -and ($currentDNS -join ',') -eq ($dnsOrder -join ',')) {
                Write-Host "No action needed on $ComputerName - DNS already set correctly on ($($Adapter.Description))."
                continue
            }
            # Change DNS based on IP prefix
            $result = Invoke-CimMethod -InputObject $Adapter -MethodName SetDNSServerSearchOrder -Arguments @{ DNSServerSearchOrder = $dnsOrder }
            if ($result.ReturnValue -eq 0) {
                Write-Host "DNS updated successfully on $ComputerName ($($Adapter.Description))"
            } else {
                Write-Warning "Failed to update DNS on $ComputerName ($($Adapter.Description)) (ReturnValue: $($result.ReturnValue))"
            }
        }
    } catch {
        Write-Error "Error connecting to ${ComputerName}: $_"
    }
}
