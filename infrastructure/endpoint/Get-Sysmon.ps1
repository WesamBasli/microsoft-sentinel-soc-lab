$ErrorActionPreference = "Stop"

$directory = "C:\SentinelLab\Sysmon"
$zipPath = Join-Path $directory "Sysmon.zip"
$downloadUri = "https://download.sysinternals.com/files/Sysmon.zip"

New-Item -ItemType Directory -Path $directory -Force | Out-Null

Invoke-WebRequest `
    -Uri $downloadUri `
    -OutFile $zipPath `
    -UseBasicParsing

Expand-Archive `
    -Path $zipPath `
    -DestinationPath $directory `
    -Force

$binary = Join-Path $directory "Sysmon64.exe"
$signature = Get-AuthenticodeSignature -FilePath $binary
$file = Get-Item $binary

[PSCustomObject]@{
    FileName        = $file.Name
    FileVersion     = $file.VersionInfo.FileVersion
    SignatureStatus = $signature.Status
    Publisher       = $signature.SignerCertificate.Subject
    SHA256          = (Get-FileHash $binary -Algorithm SHA256).Hash
} | Format-List

if ($signature.Status -ne "Valid" -or
    $signature.SignerCertificate.Subject -notmatch "Microsoft Corporation") {
    throw "Sysmon signature verification failed."
}

Write-Output "Sysmon binary verification passed."