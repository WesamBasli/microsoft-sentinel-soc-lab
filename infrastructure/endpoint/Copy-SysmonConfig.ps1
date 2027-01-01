param(
    [Parameter(Mandatory = $true)]
    [string]$ConfigBase64,

    [Parameter(Mandatory = $true)]
    [string]$ExpectedSHA256
)

$ErrorActionPreference = "Stop"

$destination = "C:\SentinelLab\Sysmon\sysmon-config.xml"

$bytes = [Convert]::FromBase64String($ConfigBase64)

[System.IO.File]::WriteAllBytes($destination, $bytes)

$actualHash = (Get-FileHash `
    -Path $destination `
    -Algorithm SHA256).Hash

[xml]$config = Get-Content $destination -Raw

[PSCustomObject]@{
    Destination     = $destination
    SchemaVersion   = $config.Sysmon.schemaversion
    LocalSHA256     = $ExpectedSHA256
    RemoteSHA256    = $actualHash
    IntegrityPassed = ($actualHash -eq $ExpectedSHA256)
} | Format-List

if ($actualHash -ne $ExpectedSHA256) {
    throw "Configuration integrity verification failed."
}

Write-Output "Sysmon configuration transfer verified."