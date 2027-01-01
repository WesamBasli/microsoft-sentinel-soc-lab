Write-Output "=== Azure Monitor Agent Processes ==="

Get-Process -Name "MonAgent*" -ErrorAction SilentlyContinue |
    Select-Object ProcessName, Id, StartTime |
    Format-Table -AutoSize

Write-Output "=== AMA Downloaded Configuration ==="

$stores = Get-ChildItem `
    -Path "C:\WindowsAzure\Resources" `
    -Directory `
    -Filter "AMADataStore.*"

foreach ($store in $stores) {

    $configPath = Join-Path $store.FullName `
        "mcs\mcsconfig.latest.xml"

    $chunksPath = Join-Path $store.FullName `
        "mcs\configchunks"

    $files = @()

    if (Test-Path $chunksPath) {
        $files = @(Get-ChildItem $chunksPath -File -Recurse)
    }

    $sysmonMatches = @(
        $files | Select-String `
            -SimpleMatch "Microsoft-Windows-Sysmon/Operational" `
            -List
    )

    [PSCustomObject]@{
        DataStore               = $store.Name
        MainConfigurationExists = Test-Path $configPath
        ConfigurationFiles      = $files.Count
        SysmonFilterFound       = ($sysmonMatches.Count -gt 0)
    } | Format-List
}