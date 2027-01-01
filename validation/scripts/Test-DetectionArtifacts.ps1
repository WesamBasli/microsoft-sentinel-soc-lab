$ErrorActionPreference = "Stop"

$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$results = New-Object System.Collections.Generic.List[object]

function Add-Result {
    param(
        [string]$Detection,
        [string]$Test,
        [string]$Status,
        [string]$Details
    )

    $results.Add([PSCustomObject]@{
        Detection = $Detection
        Test      = $Test
        Status    = $Status
        Details   = $Details
    })
}

foreach ($number in 1..6) {

    $id = "DET-{0:D3}" -f $number

    $reportName = if ($number -eq 6) {
        "$id-Validation.md"
    } else {
        "$id-Live-Validation.md"
    }

    $files = [ordered]@{
        InvestigationKQL = "detections\kql\$id.kql"
        ScheduledKQL     = "detections\kql\$id-Scheduled.kql"
        AnalyticsJSON   = "detections\analytics-rules\$id-Scheduled-Analytics-Rule.json"
        MetadataYAML    = "detections\metadata\$id.yaml"
        ValidationReport = "02-Documentation\$reportName"
    }

    foreach ($entry in $files.GetEnumerator()) {

        $path = Join-Path $root $entry.Value

        if ((Test-Path $path -PathType Leaf) -and
            ((Get-Item $path).Length -gt 0)) {

            Add-Result $id $entry.Key "PASS" "File exists and is not empty"
        }
        else {
            Add-Result $id $entry.Key "FAIL" "Missing or empty file"
        }
    }

    $jsonPath = Join-Path $root $files.AnalyticsJSON
    $kqlPath = Join-Path $root $files.ScheduledKQL
    $yamlPath = Join-Path $root $files.MetadataYAML

    if (Test-Path $jsonPath) {

        try {
            $template = Get-Content $jsonPath -Raw |
                ConvertFrom-Json -ErrorAction Stop

            $rule = $template.resources[0]

            if ($rule.kind -eq "Scheduled" -and
                $rule.properties.query -and
                $rule.properties.displayName) {

                Add-Result $id "JSONStructure" "PASS" "Scheduled rule properties found"
            }
            else {
                Add-Result $id "JSONStructure" "FAIL" "Required rule properties missing"
            }

            if (Test-Path $kqlPath) {

                $savedQuery = (Get-Content $kqlPath -Raw).Trim() -replace "\r\n", "`n"
                $ruleQuery = ([string]$rule.properties.query).Trim() -replace "\r\n", "`n"

                if ($savedQuery -ceq $ruleQuery) {
                    Add-Result $id "KQLConsistency" "PASS" "Saved and embedded queries match"
                }
                else {
                    Add-Result $id "KQLConsistency" "REVIEW" "Query differences require inspection"
                }
            }
        }
        catch {
            Add-Result $id "JSONStructure" "FAIL" $_.Exception.Message
        }
    }

    if (Test-Path $yamlPath) {

        $metadata = Get-Content $yamlPath -Raw
        $pattern = "(?m)^id:\s*" + [regex]::Escape($id) + "\s*$"

        if ($metadata -match $pattern) {
            Add-Result $id "MetadataIdentity" "PASS" "Detection ID matches"
        }
        else {
            Add-Result $id "MetadataIdentity" "FAIL" "Detection ID mismatch"
        }
    }
}

$scriptsPath = Join-Path $root "threat-emulation\scripts"

foreach ($scriptFile in Get-ChildItem $scriptsPath -Filter "*.ps1" -File) {

    $tokens = $null
    $parseErrors = $null

    $null = [System.Management.Automation.Language.Parser]::ParseFile(
        $scriptFile.FullName,
        [ref]$tokens,
        [ref]$parseErrors
    )

    if ($parseErrors.Count -eq 0) {
        Add-Result $scriptFile.BaseName "PowerShellSyntax" "PASS" "Zero parsing errors"
    }
    else {
        Add-Result $scriptFile.BaseName "PowerShellSyntax" "FAIL" "$($parseErrors.Count) parsing errors"
    }
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

$outputPath = Join-Path $root "validation\results\Artifact-Validation-$timestamp.csv"

$results | Export-Csv $outputPath -NoTypeInformation -Encoding UTF8

$results | Format-Table Detection, Test, Status, Details -AutoSize

Write-Host "`nVALIDATION SUMMARY" -ForegroundColor Cyan

$results |
    Group-Object Status |
    Select-Object Name, Count |
    Format-Table -AutoSize

Write-Host "Total checks: $($results.Count)"
Write-Host "Report: $outputPath" -ForegroundColor Green

# Validation exit status
if (@($results | Where-Object { $_.Status -ne "PASS" }).Count -gt 0) {
    exit 1
}

exit 0
