Push-Location $PSScriptRoot

try {
    Write-Host "=== AZURE SUBSCRIPTION SAFETY CHECK ==="

    $accountJson = az account show `
        --query "{name:name,id:id,tenantId:tenantId}" `
        --output json

    if ($LASTEXITCODE -ne 0) {
        throw "Unable to retrieve Azure account."
    }

    $account = $accountJson | ConvertFrom-Json
    $privateConfig = Get-Content "terraform.tfvars" -Raw

    $subscription = [regex]::Match(
        $privateConfig,
        '(?m)^\s*subscription_id\s*=\s*"([^"]+)"'
    ).Groups[1].Value

    $tenant = [regex]::Match(
        $privateConfig,
        '(?m)^\s*tenant_id\s*=\s*"([^"]+)"'
    ).Groups[1].Value

    if ($account.name -ne "Azure for Students" -or
        $account.id -ne $subscription -or
        $account.tenantId -ne $tenant) {
        throw "Azure account does not match authorized lab configuration."
    }

    Write-Host "Subscription verification: PASSED" -ForegroundColor Green

    Write-Host "`n=== TERRAFORM FORMATTING CHECK ==="
    terraform fmt -check

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform formatting check failed."
    }

    Write-Host "Formatting check: PASSED" -ForegroundColor Green

    Write-Host "`n=== TERRAFORM CONFIGURATION VALIDATION ==="
    terraform validate

    if ($LASTEXITCODE -ne 0) {
        throw "Terraform validation failed."
    }

    Write-Host "`n=== INFRASTRUCTURE DRIFT CHECK ==="

    $planOutput = terraform plan -input=false -detailed-exitcode -no-color 2>&1
    $planExitCode = $LASTEXITCODE

    $planOutput | ForEach-Object {
        $line = [string]$_
        $line = $line.Replace($subscription, "[REDACTED-SUBSCRIPTION]")
        $line = $line.Replace($tenant, "[REDACTED-TENANT]")
        Write-Output $line
    }

    Write-Host "`n=== VALIDATION SUMMARY ==="

    switch ($planExitCode) {
        0 {
            Write-Host "PASS: No infrastructure changes detected." -ForegroundColor Green
        }
        1 {
            Write-Host "ERROR: Terraform plan failed." -ForegroundColor Red
        }
        2 {
            Write-Host "REVIEW: Infrastructure changes detected." -ForegroundColor Yellow
        }
    }

    Write-Host "No infrastructure changes were applied."
    exit $planExitCode
}
finally {
    Pop-Location
}
