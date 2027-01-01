$ErrorActionPreference = "Stop"

Write-Output "=== Sysmon XPath Validation ==="

$xpath = "*[System[(EventID=1 or EventID=3 or EventID=11 or EventID=12 or EventID=13 or EventID=22)]]"

Get-WinEvent `
    -LogName "Microsoft-Windows-Sysmon/Operational" `
    -FilterXPath $xpath `
    -MaxEvents 100 |
    Group-Object Id |
    Select-Object Name, Count |
    Format-Table -AutoSize

Write-Output "=== Azure Monitor Agent Services ==="

Get-Service |
    Where-Object {
        $_.Name -match "AzureMonitor|MonAgent" -or
        $_.DisplayName -match "Azure Monitor"
    } |
    Format-Table Name, DisplayName, Status -AutoSize