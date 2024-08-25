# Get system information
$hostname = $env:COMPUTERNAME
$model = (Get-WmiObject -Class Win32_ComputerSystem).Model
$serialNumber = (Get-WmiObject -Class Win32_BIOS).SerialNumber
$cpu = (Get-WmiObject -Class Win32_Processor).Name
$os = (Get-WmiObject -Class Win32_OperatingSystem).Caption
$osVersion = (Get-WmiObject -Class Win32_OperatingSystem).Version
$osBuild = (Get-WmiObject -Class Win32_OperatingSystem).BuildNumber
$antivirus = Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntivirusProduct | Select-Object displayName, productState
$ipAddresses = Get-WmiObject Win32_NetworkAdapterConfiguration | Where-Object {$_.IPAddress -ne $null} | Select-Object Description, IPAddress, MACAddress

# Get BIOS information
$biosVersion = (Get-WmiObject -Class Win32_BIOS).SMBIOSBIOSVersion
$biosManufacturer = (Get-WmiObject -Class Win32_BIOS).Manufacturer

# Get last boot time
$lastBootTime = (Get-WmiObject -Class Win32_OperatingSystem).LastBootUpTime

# Get installed hotfixes
$hotfixes = Get-HotFix | Select-Object Description, HotFixID, InstalledOn | Format-Table -AutoSize | Out-String

# Get memory information
$memoryModules = Get-WmiObject -Class Win32_PhysicalMemory | Select-Object Manufacturer, Capacity, Speed, PartNumber, SerialNumber
$memorySlots = (Get-WmiObject -Class Win32_PhysicalMemoryArray).MemoryDevices
$usedMemorySlots = $memoryModules.Count
$totalMemorySlots = $memorySlots

# Get user accounts
$userAccounts = Get-WmiObject -Class Win32_UserAccount | Where-Object { $_.LocalAccount -eq $true } | Select-Object Name, Status | Format-Table -AutoSize | Out-String

# Get domain information
$domain = (Get-WmiObject -Class Win32_ComputerSystem).Domain
$isDomainJoined = if ($domain -ne $hostname) { "Yes" } else { "No" }

# Get startup programs
$startupPrograms = Get-CimInstance -ClassName Win32_StartupCommand | Select-Object Name, Command, Location | Format-Table -AutoSize | Out-String

# Get firewall status
$firewallStatus = (Get-NetFirewallProfile | Select-Object Name, Enabled | Format-Table -AutoSize | Out-String)

# Get Windows activation status
$windowsActivationStatus = (Get-WmiObject -Class SoftwareLicensingProduct | Where-Object { $_.PartialProductKey } | Select-Object LicenseStatus).LicenseStatus
$activationStatusText = switch ($windowsActivationStatus) {
    0 { "Unlicensed" }
    1 { "Licensed" }
    2 { "OOB Grace Period" }
    3 { "OOT Grace Period" }
    4 { "Non-Genuine Grace Period" }
    5 { "Notification" }
    6 { "Extended Grace" }
    Default { "Unknown" }
}

# Disk information
$diskInfo = Get-PSDrive -PSProvider FileSystem | Where-Object {$_.Used -ne $null} | ForEach-Object {
    "Drive: $($_.Name) - Used: $([math]::Round($_.Used/1GB, 2)) GB / $([math]::Round($_.Used/1GB + $_.Free/1GB, 2)) GB"
}

# Installed applications
$installedApps = Get-ItemProperty HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\* | 
    Select-Object DisplayName, DisplayVersion | 
    Sort-Object DisplayName | 
    Format-Table -AutoSize | 
    Out-String

# Prepare the output
$output = @"
Hostname: $hostname
Model: $model
Serial Number: $serialNumber
CPU: $cpu
Memory: $([math]::Round(($memoryModules | Measure-Object -Property Capacity -Sum).Sum/1GB, 2)) GB
Memory Details:
$($memoryModules | Format-Table Manufacturer, @{Name="Size (GB)"; Expression={[math]::Round($_.Capacity/1GB, 2)}}, Speed, PartNumber, SerialNumber -AutoSize | Out-String)
Total Memory Slots: $totalMemorySlots
Used Memory Slots: $usedMemorySlots
Operating System: $os $osVersion (Build $osBuild)
BIOS Version: $biosVersion
BIOS Manufacturer: $biosManufacturer
Last Boot Time: $lastBootTime
Windows Activation Status: $activationStatusText
Antivirus: $(if ($antivirus) { $antivirus.displayName } else { "No antivirus detected" })
Network Information:
$($ipAddresses | Format-Table -AutoSize | Out-String)
Domain Joined: $isDomainJoined (Domain: $domain)
User Accounts:
$userAccounts
Firewall Status:
$firewallStatus
Startup Programs:
$startupPrograms
Disk Information:
$($diskInfo | Format-Table -AutoSize | Out-String)
Installed Hotfixes:
$hotfixes
Installed Applications:
$installedApps
"@

# Save to text file
$outputFilePath = "$PSScriptRoot\$hostname.txt"
$output | Out-File -FilePath $outputFilePath

Write-Host "Inventory saved to $outputFilePath"