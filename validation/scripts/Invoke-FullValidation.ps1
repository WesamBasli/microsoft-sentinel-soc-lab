param(
    [string]$Subscription = "Azure for Students",
    [string]$ResourceGroup = "rg-sentinel-lab",
    [string]$WorkspaceName = "law-sentinel-lab"
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

$results = New-Object System.Collections.Generic.List[object]
$pipelineFailed = $false

Write-Host "`nSENTINEL DETECTION VALIDATION PIPELINE" -ForegroundColor Cyan

# Stage 1: Verify integrity

Write-Host "`nSTAGE 1 - File integrity verification" -ForegroundColor Cyan

try {
    $manifestPath = Join-Path $root `
        "validation\test-cases\Regression-Integrity-Manifest.csv"

    $manifest = @(Import-Csv $manifestPath)

    if ($manifest.Count -ne 6) {
        throw "Expected six detection manifest entries."
    }

    $verified = 0

    foreach ($number in 1..6) {

        $id = "DET-{0:D3}" -f $number

        $entry = @(
            $manifest |
                Where-Object { $_.Detection -eq $id }
        )

        if ($entry.Count -ne 1) {
            throw "Invalid manifest entry for $id."
        }

        $productionPath = "detections\kql\$id-Scheduled.kql"
        $regressionPath = "validation\test-cases\$id-Regression.kql"

        if ($entry[0].ProductionPath -ne $productionPath -or
            $entry[0].RegressionPath -ne $regressionPath) {
            throw "Unexpected manifest paths for $id."
        }

        $productionHash = (
            Get-FileHash (Join-Path $root $productionPath) `
                -Algorithm SHA256
        ).Hash

        $regressionHash = (
            Get-FileHash (Join-Path $root $regressionPath) `
                -Algorithm SHA256
        ).Hash

        if ($productionHash -ne $entry[0].ProductionSHA256) {
            throw "$id production query changed. Review regression compatibility."
        }

        $verified++

        if ($regressionHash -ne $entry[0].RegressionSHA256) {
            throw "$id regression query changed. Review test integrity."
        }

        $verified++

        Write-Host "$id integrity verified" -ForegroundColor Green
    }

    $results.Add([PSCustomObject]@{
        Stage = "Integrity verification"
        Status = "PASS"
        Details = "$verified/12 hashes verified"
    })
}
catch {

    $pipelineFailed = $true

    $results.Add([PSCustomObject]@{
        Stage = "Integrity verification"
        Status = "FAIL"
        Details = $_.Exception.Message
    })
}

# Stages 2-4: Execute validation scripts

$stages = @(
    @{
        Name = "Static artifact validation"
        File = "Test-DetectionArtifacts.ps1"
        Cloud = $false
    },
    @{
        Name = "Synthetic regression tests"
        File = "Invoke-RegressionTests.ps1"
        Cloud = $true
    },
    @{
        Name = "Live production query validation"
        File = "Test-LiveDetectionQueries.ps1"
        Cloud = $true
    }
)

foreach ($stage in $stages) {

    if ($pipelineFailed) {

        $results.Add([PSCustomObject]@{
            Stage = $stage.Name
            Status = "SKIPPED"
            Details = "Previous validation stage failed"
        })

        continue
    }

    Write-Host "`n$($stage.Name)" -ForegroundColor Cyan

    $scriptPath = Join-Path $PSScriptRoot $stage.File

    if (-not (Test-Path $scriptPath)) {

        $pipelineFailed = $true

        $results.Add([PSCustomObject]@{
            Stage = $stage.Name
            Status = "FAIL"
            Details = "Validation script missing"
        })

        continue
    }

    if ($stage.Cloud) {

        powershell.exe -NoProfile -ExecutionPolicy RemoteSigned `
            -File $scriptPath `
            -Subscription $Subscription `
            -ResourceGroup $ResourceGroup `
            -WorkspaceName $WorkspaceName
    }
    else {

        powershell.exe -NoProfile -ExecutionPolicy RemoteSigned `
            -File $scriptPath
    }

    $exitCode = $LASTEXITCODE

    if ($exitCode -eq 0) {
        $status = "PASS"
    }
    else {
        $status = "FAIL"
        $pipelineFailed = $true
    }

    $results.Add([PSCustomObject]@{
        Stage = $stage.Name
        Status = $status
        Details = "Process exit code: $exitCode"
    })
}

# Export consolidated pipeline results

$timestamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd-HHmmss")

$outputPath = Join-Path $root `
    "validation\results\Full-Validation-$timestamp.csv"

$results |
    Export-Csv $outputPath -NoTypeInformation -Encoding UTF8

Write-Host "`nMASTER VALIDATION SUMMARY" -ForegroundColor Cyan

$results | Format-Table -AutoSize

Write-Host "Consolidated report: $outputPath"

if ($pipelineFailed) {

    Write-Host "VALIDATION PIPELINE FAILED" -ForegroundColor Red

    exit 1
}

Write-Host "ALL VALIDATION STAGES PASSED" -ForegroundColor Green

exit 0
