param(
    [string]$Subscription = "Azure for Students",
    [string]$ResourceGroup = "rg-sentinel-lab",
    [string]$WorkspaceName = "law-sentinel-lab"
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$testFolder = Join-Path $root "validation\test-cases"
$resultFolder = Join-Path $root "validation\results"

$expectedCounts = [ordered]@{
    "DET-001" = 8
    "DET-002" = 13
    "DET-003" = 9
    "DET-004" = 12
    "DET-005" = 16
    "DET-006" = 9
}

$workspaceId = az monitor log-analytics workspace show `
    --subscription $Subscription `
    --resource-group $ResourceGroup `
    --workspace-name $WorkspaceName `
    --query customerId `
    --output tsv `
    --only-show-errors

if ($LASTEXITCODE -ne 0 -or -not $workspaceId) {
    throw "Unable to retrieve Log Analytics workspace."
}

$allResults = New-Object System.Collections.Generic.List[object]
$summary = New-Object System.Collections.Generic.List[object]

$runId = (Get-Date).ToUniversalTime().ToString("yyyyMMdd-HHmmss")

foreach ($id in $expectedCounts.Keys) {

    Write-Host "`nExecuting $id regression suite..." -ForegroundColor Cyan

    $expectedCount = $expectedCounts[$id]
    $queryPath = Join-Path $testFolder "$id-Regression.kql"
    $requestFile = [System.IO.Path]::GetTempFileName()

    $timer = [System.Diagnostics.Stopwatch]::StartNew()

    try {

        if (-not (Test-Path $queryPath)) {
            throw "Regression query missing."
        }

        $queryText = [System.IO.File]::ReadAllText($queryPath)

        $requestBody = @{
            query = $queryText
        } | ConvertTo-Json -Compress

        [System.IO.File]::WriteAllText(
            $requestFile,
            $requestBody
        )

        $rawResponse = az rest `
            --subscription $Subscription `
            --method post `
            --url "https://api.loganalytics.io/v1/workspaces/$workspaceId/query" `
            --resource "https://api.loganalytics.io" `
            --headers "Content-Type=application/json" `
            --body "@$requestFile" `
            --output json `
            --only-show-errors

        if ($LASTEXITCODE -ne 0) {
            throw "Log Analytics query execution failed."
        }

        $response = ($rawResponse -join "`n") |
            ConvertFrom-Json -ErrorAction Stop

        if ($response.error) {
            throw "API returned an error or partial result."
        }

        $table = $response.tables |
            Where-Object { $_.name -eq "PrimaryResult" } |
            Select-Object -First 1

        if (-not $table) {
            throw "Primary result table missing."
        }

        $columnNames = [string[]]@($table.columns.name)

        $caseIndex = [array]::IndexOf(
            $columnNames, "TestCase"
        )

        $statusIndex = [array]::IndexOf(
            $columnNames, "TestResult"
        )

        if ($caseIndex -lt 0 -or $statusIndex -lt 0) {
            throw "Required result columns missing."
        }

        $suiteResults = foreach ($row in $table.rows) {

            [PSCustomObject]@{
                RunID = $runId
                Detection = $id
                TestCase = [string]$row[$caseIndex]
                Status = [string]$row[$statusIndex]
            }
        }

        $suiteResults = @($suiteResults)

        if ($suiteResults.Count -ne $expectedCount) {
            throw "Unexpected number of regression results."
        }

        $uniqueCases = @(
            $suiteResults.TestCase | Sort-Object -Unique
        )

        if ($uniqueCases.Count -ne $expectedCount) {
            throw "Duplicate or missing test case names."
        }

        foreach ($result in $suiteResults) {
            $allResults.Add($result)
        }

        $passed = @(
            $suiteResults |
                Where-Object { $_.Status -eq "PASS" }
        ).Count

        $failed = $expectedCount - $passed

        $suiteStatus = if ($failed -eq 0) {
            "PASS"
        } else {
            "FAIL"
        }

        $timer.Stop()

        $summary.Add([PSCustomObject]@{
            Detection = $id
            Expected = $expectedCount
            Passed = $passed
            Failed = $failed
            Status = $suiteStatus
            DurationSeconds = [math]::Round(
                $timer.Elapsed.TotalSeconds, 2
            )
        })

        $color = if ($failed -eq 0) {
            "Green"
        } else {
            "Red"
        }

        Write-Host "$id : $passed/$expectedCount PASSED" `
            -ForegroundColor $color
    }
    catch {

        $timer.Stop()

        $summary.Add([PSCustomObject]@{
            Detection = $id
            Expected = $expectedCount
            Passed = 0
            Failed = $expectedCount
            Status = "ERROR"
            DurationSeconds = [math]::Round(
                $timer.Elapsed.TotalSeconds, 2
            )
        })

        Write-Warning "$id : $($_.Exception.Message)"
    }
    finally {
        Remove-Item $requestFile -ErrorAction SilentlyContinue
    }
}

$detailPath = Join-Path $resultFolder "Regression-Details-$runId.csv"
$summaryPath = Join-Path $resultFolder "Regression-Summary-$runId.csv"

$allResults |
    Export-Csv $detailPath -NoTypeInformation -Encoding UTF8

$summary |
    Export-Csv $summaryPath -NoTypeInformation -Encoding UTF8

Write-Host "`nREGRESSION VALIDATION SUMMARY" -ForegroundColor Cyan

$summary | Format-Table -AutoSize

$totalPassed = ($summary |
    Measure-Object -Property Passed -Sum).Sum

$totalExpected = ($summary |
    Measure-Object -Property Expected -Sum).Sum

Write-Host "TOTAL PASSED: $totalPassed/$totalExpected"
Write-Host "Detailed report: $detailPath"
Write-Host "Summary report: $summaryPath"

if (@($summary | Where-Object { $_.Status -ne "PASS" }).Count -gt 0) {
    Write-Host "REGRESSION SUITE FAILED" -ForegroundColor Red
    exit 1
}

Write-Host "ALL REGRESSION SUITES PASSED" -ForegroundColor Green
exit 0
