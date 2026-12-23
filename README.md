# scripts

Small tools for setting up and recording Windows computers.

- `Inventory.ps1`: saves hardware, Windows, network, user, security, disk and installed app details to `<computer name>.txt` beside the script.
- `bginfo-configs/remotelaptops/`: BGInfo layout for the logon screen of remote laptops.
- `desktopinfo/RemoteLaptop.exe`: desktop information tool for remote laptops.

```powershell
powershell -ExecutionPolicy Bypass -File .\Inventory.ps1
```

The inventory file has serial numbers, IP addresses and user accounts in it, so don't commit it here.
