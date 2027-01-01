param(
    [string]$Subscription = "Azure for Students",
    [string]$ResourceGroup = "rg-sentinel-lab",
    [string]$WorkspaceName = "law-sentinel-lab"
)

$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

$workspaceId = az monitor log-analytics workspace show `
    --subscription $Subscription `
    --resource-group $ResourceGroup `
    --workspace-name $WorkspaceName `
    --query customerId `
    --output tsv `
    --only-show-errors

if ($LASTEXITCODE -ne 0 -or -not $workspaceId) {
    throw "Workspace discovery failed."
}

$results = foreach ($number in 1..6) {

    $id = "DET-{0:D3}" -f $number

    Write-Host "Validating production query: $id" `
        -ForegroundColor Cyan

    $queryPath = Join-Path $root "detections\kql\$id-Scheduled.kql"

    $requestFile = [System.IO.Path]::GetTempFileName()

    try {

        $query = [System.IO.File]::ReadAllText($queryPath)

        $query = $query.TrimEnd() +
            "`n| summarize MatchCount = count()"

        $body = @{
            query = $query
            timespan = "PT30M"
        } | ConvertTo-Json -Compress

        [System.IO.File]::WriteAllText(
            $requestFile,
            $body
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
            throw "Query execution failed."
        }

        $response = ($rawResponse -join "`n") |
            ConvertFrom-Json -ErrorAction Stop

        if ($response.error) {
            throw "API returned an error or partial result."
        }

        $table = $response.tables |
            Where-Object { $_.name -eq "PrimaryResult" } |
            Select-Object -First 1

        if (-not $table -or
            $table.rows.Count -ne 1 -or
            $table.columns[0].name -ne "MatchCount") {
            throw "Unexpected result structure."
        }

        [PSCustomObject]@{
            Detection = $id
            Status = "PASS"
            MatchCount = [long]$table.rows[0][0]
            Details = "Production query executed successfully"
        }
    }
    catch {

        [PSCustomObject]@{
            Detection = $id
            Status = "FAIL"
            MatchCount = $null
            Details = $_.Exception.Message
        }
    }
    finally {
        Remove-Item $requestFile -ErrorAction SilentlyContinue
    }
}

$timestamp = (Get-Date).ToUniversalTime().ToString("yyyyMMdd-HHmmss")

$outputPath = Join-Path $root `
    "validation\results\Live-Query-Validation-$timestamp.csv"

$results | Export-Csv $outputPath -NoTypeInformation -Encoding UTF8

Write-Host "`nLIVE QUERY VALIDATION SUMMARY" -ForegroundColor Cyan

$results | Format-Table -AutoSize

$passed = @(
    $results | Where-Object { $_.Status -eq "PASS" }
).Count

Write-Host "Queries passed: $passed/6"
Write-Host "Report: $outputPath"

if ($passed -ne 6) {
    exit 1
}

exit 0
