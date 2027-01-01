#Requires -Version 5.1

param(
    [ValidateSet("All", "P01", "P02", "P03", "N01", "N02", "N03")]
    [string]$TestCase = "All",

    [string]$ExpectedComputer = "vm-sentinel-win"
)

$ErrorActionPreference = "Stop"

if ($env:COMPUTERNAME -ne $ExpectedComputer) {
    throw "Run this script only on the designated lab endpoint."
}

$PowerShellPath = Join-Path $env:SystemRoot `
    "System32\WindowsPowerShell\v1.0\powershell.exe"

$RunId = [guid]::NewGuid().ToString("N").Substring(0, 8)

$TestCases = if ($TestCase -eq "All") {
    @("P01", "P02", "P03", "N01", "N02", "N03")
}
else {
    @($TestCase)
}

foreach ($Case in $TestCases) {

    $Marker = "DET002-$Case-$RunId"
    $Command = "Write-Output $Marker"

    $Encoded = [Convert]::ToBase64String(
        [Text.Encoding]::Unicode.GetBytes($Command)
    )

    $Arguments = switch ($Case) {
        "P01" {
            "-NoProfile -EncodedCommand $Encoded"
        }
        "P02" {
            "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"$Command`""
        }
        "P03" {
            "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -EncodedCommand $Encoded"
        }
        "N01" {
            "-NoProfile -Command `"$Command`""
        }
        "N02" {
            "-NoProfile -ExecutionPolicy Bypass -Command `"$Command`""
        }
        "N03" {
            "-NoProfile -WindowStyle Hidden -Command `"$Command`""
        }
    }

    $StartedUtc = [DateTime]::UtcNow

    $Process = Start-Process `
        -FilePath $PowerShellPath `
        -ArgumentList $Arguments `
        -Wait `
        -PassThru

    [PSCustomObject]@{
        DetectionID       = "DET-002"
        RunID             = $RunId
        TestCase          = $Case
        Marker            = $Marker
        ProcessId         = $Process.Id
        ExitCode          = $Process.ExitCode
        ExpectedDetection = ($Case -like "P*")
        StartedUtc        = $StartedUtc.ToString("o")
        CompletedUtc      = [DateTime]::UtcNow.ToString("o")
    }

    Start-Sleep -Seconds 1
}
