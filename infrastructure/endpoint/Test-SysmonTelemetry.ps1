$ErrorActionPreference = "Stop"

$runId = Get-Date -Format "yyyyMMddHHmmss"
$marker = "SentinelSysmonValidation-$runId"

Write-Output "Test marker: $marker"
Write-Output "Test started (UTC): $([DateTime]::UtcNow.ToString('o'))"

# Event 1 - Process creation
cmd.exe /c echo $marker

# Event 11 - File creation
$testDirectory = "C:\SentinelLab\Tests"
New-Item -ItemType Directory -Path $testDirectory -Force |
    Out-Null

$testFile = Join-Path $testDirectory "$marker.txt"
Set-Content -Path $testFile -Value $marker
Write-Output "Test file created: $testFile"

# Events 12 and 13 - Harmless registry changes
$registryPath = "HKLM:\SOFTWARE\SentinelLab\$marker"

New-Item -Path $registryPath -Force | Out-Null

New-ItemProperty `
    -Path $registryPath `
    -Name "ValidationMarker" `
    -Value $marker `
    -PropertyType String `
    -Force | Out-Null

Write-Output "Test registry key: $registryPath"

# Event 22 - DNS query
[System.Net.Dns]::GetHostAddresses("www.microsoft.com") |
    Select-Object IPAddressToString

# Event 3 - Normal outbound HTTPS connection
curl.exe --head --max-time 15 https://www.microsoft.com/

# Clean up temporary test artifacts
Remove-Item -Path $testFile -Force
Remove-Item -Path $registryPath -Recurse -Force

Write-Output "Test artifacts cleaned up."
Write-Output "Test completed (UTC): $([DateTime]::UtcNow.ToString('o'))"