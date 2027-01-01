# DET-005 - Cloud-to-Endpoint Activity Correlation
# Author: Wesam Basli
# Requires a separately established Azure Serial Console connection.
# Operator-supplied connection time must be verified against AzureActivity.

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateSet("Correlated","OutsideWindow","EndToEnd")]
    [string]$Mode,

    [Parameter(Mandatory)]
    [DateTimeOffset]$ConnectionEstablishedUtc,

    [string]$ExpectedComputer = "vm-sentinel-win",

    [switch]$Execute
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

if (-not $Execute) {
    throw "Explicit -Execute is required for live testing."
}

if ($env:COMPUTERNAME -ine $ExpectedComputer) {
    throw "Incorrect endpoint. Expected $ExpectedComputer."
}

$ConnectionTime = $ConnectionEstablishedUtc.UtcDateTime

$ElapsedSeconds = (
    [DateTime]::UtcNow - $ConnectionTime
).TotalSeconds

if ($ElapsedSeconds -lt 0) {
    throw "Connection timestamp cannot be in the future."
}

if ($Mode -eq "OutsideWindow") {
    if ($ElapsedSeconds -lt 360) {
        throw "Wait at least six minutes after the last connection."
    }

    $Tests = @("N03")
}
else {
    if ($ElapsedSeconds -gt 240) {
        throw "Establish a fresh Serial Console connection first."
    }

    $Tests = if ($Mode -eq "Correlated") {
        @("P01","P02","P03","N01","N02")
    } else {
        @("EP01","EN01")
    }
}

foreach ($Test in $Tests) {

    if ($Mode -ne "OutsideWindow") {
        if (([DateTime]::UtcNow - $ConnectionTime).TotalSeconds -gt 270) {
            throw "Insufficient time remains in the correlation window."
        }
    }

    $Marker = "DET005-$Test-" +
        [guid]::NewGuid().ToString("N").Substring(0,8)

    $Encoded = [Convert]::ToBase64String(
        [Text.Encoding]::Unicode.GetBytes("Write-Output '$Marker'")
    )

    $Arguments = switch ($Test) {
        "P01" {
            "-NoProfile -EncodedCommand $Encoded"
        }
        "P02" {
            "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -Command `"Write-Output '$Marker'`""
        }
        "P03" {
            "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -EncodedCommand $Encoded"
        }
        "N01" {
            "-NoProfile -Command `"Write-Output '$Marker'`""
        }
        "N02" {
            "-NoProfile -ExecutionPolicy Bypass -Command `"Write-Output '$Marker'`""
        }
        "N03" {
            "-NoProfile -EncodedCommand $Encoded"
        }
        "EP01" {
            "-NoProfile -EncodedCommand $Encoded"
        }
        "EN01" {
            "-NoProfile -Command `"Write-Output '$Marker'`""
        }
    }

    $StartUtc = [DateTime]::UtcNow

    $Process = Start-Process -FilePath "powershell.exe" `
        -ArgumentList $Arguments -Wait -PassThru

    [PSCustomObject]@{
        TestCase = $Test
        Mode = $Mode
        Marker = $Marker
        PID = $Process.Id
        TimeUTC = $StartUtc.ToString("o")
        ConnectionUTC = $ConnectionTime.ToString("o")
        SecondsAfterConnection = [math]::Round(
            ($StartUtc - $ConnectionTime).TotalSeconds, 3)
        ExpectedDetection = if ($Test -in @("P01","P02","P03","EP01")) {
            "Match"
        } else {
            "No match"
        }
        ExitCode = $Process.ExitCode
    }
}
