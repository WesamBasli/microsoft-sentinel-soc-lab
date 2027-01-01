# DET-004 - Azure NSG Security Rule Modification
# Author: Wesam Basli
# Controlled validation against an isolated temporary NSG.

[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$SubscriptionId,

    [ValidateSet("rg-sentinel-lab")]
    [string]$ResourceGroup = "rg-sentinel-lab",

    [ValidateSet("westus2")]
    [string]$Location = "westus2",

    [switch]$Execute
)

$ErrorActionPreference = "Stop"

if (-not $Execute) {
    throw "Explicit -Execute is required for live Azure testing."
}

$RunId = [guid]::NewGuid().ToString("N").Substring(0,8)
$NsgName = "nsg-det004-test-$RunId"
$RuleName = "deny-det004-validation"
$Created = $false

function Invoke-AzChecked {
    param([string[]]$Arguments)

    & az @Arguments --only-show-errors

    if ($LASTEXITCODE -ne 0) {
        throw "Azure CLI operation failed: exit code $LASTEXITCODE"
    }
}

function Write-TestResult {
    param(
        [string]$TestCase,
        [string]$Operation,
        [string]$ExpectedDetection,
        [string]$Result = "Success"
    )

    [PSCustomObject]@{
        TestCase = $TestCase
        Resource = $NsgName
        Operation = $Operation
        ExpectedDetection = $ExpectedDetection
        TimeUTC = [DateTime]::UtcNow.ToString("o")
        Result = $Result
    }
}

try {
    # N01: Parent NSG creation.
    Invoke-AzChecked -Arguments @(
        "network","nsg","create",
        "--subscription",$SubscriptionId,
        "--resource-group",$ResourceGroup,
        "--name",$NsgName,
        "--location",$Location,
        "--tags","Purpose=DET004-Test","Lifecycle=Temporary",
        "--output","none"
    )

    $Created = $true

    $Nsg = Invoke-AzChecked -Arguments @(
        "network","nsg","show",
        "--subscription",$SubscriptionId,
        "--resource-group",$ResourceGroup,
        "--name",$NsgName,
        "--output","json"
    ) | Out-String | ConvertFrom-Json

    if ($Nsg.subnets -or $Nsg.networkInterfaces -or $Nsg.securityRules) {
        throw "Temporary NSG is not isolated or empty."
    }

    Write-TestResult "N01" "NSG creation" "No match"

    # P01: Create a harmless deny rule.
    Invoke-AzChecked -Arguments @(
        "network","nsg","rule","create",
        "--subscription",$SubscriptionId,
        "--resource-group",$ResourceGroup,
        "--nsg-name",$NsgName,
        "--name",$RuleName,
        "--priority","4000",
        "--direction","Inbound",
        "--access","Deny",
        "--protocol","Tcp",
        "--source-address-prefixes","192.0.2.0/24",
        "--source-port-ranges","*",
        "--destination-address-prefixes","*",
        "--destination-port-ranges","65000",
        "--description","DET004-P01 controlled validation",
        "--output","none"
    )

    Write-TestResult "P01" "Rule creation" "Match"

    # P02: Description-only modification.
    Invoke-AzChecked -Arguments @(
        "network","nsg","rule","update",
        "--subscription",$SubscriptionId,
        "--resource-group",$ResourceGroup,
        "--nsg-name",$NsgName,
        "--name",$RuleName,
        "--description","DET004-P02 controlled modification",
        "--output","none"
    )

    Write-TestResult "P02" "Rule modification" "Match"

    # P03: Delete the temporary security rule.
    Invoke-AzChecked -Arguments @(
        "network","nsg","rule","delete",
        "--subscription",$SubscriptionId,
        "--resource-group",$ResourceGroup,
        "--nsg-name",$NsgName,
        "--name",$RuleName
    )

    Write-TestResult "P03" "Rule deletion" "Match"

    # N02: Attempt a parent NSG tag update.
    # Azure Policy may deny this operation.
    $PreviousPreference = $ErrorActionPreference

    try {
        $ErrorActionPreference = "Continue"

        $UpdateOutput = & az network nsg update `
            --subscription $SubscriptionId `
            --resource-group $ResourceGroup `
            --name $NsgName `
            --tags Purpose=DET004-Test Lifecycle=Temporary Validation=N02 `
            --output none --only-show-errors 2>&1

        $UpdateExit = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $PreviousPreference
    }

    if ($UpdateExit -eq 0) {
        Write-TestResult "N02" "Parent NSG update" "No match"
    }
    elseif (($UpdateOutput | Out-String) -match "RequestDisallowedByAzure") {
        Write-TestResult "N02" "Parent NSG update" "No match" "PolicyDenied"
    }
    else {
        throw "Unexpected parent NSG update failure."
    }

    # N03: Resource tag modification.
    Invoke-AzChecked -Arguments @(
        "tag","update",
        "--subscription",$SubscriptionId,
        "--resource-id",$Nsg.id,
        "--operation","Merge",
        "--tags","TagValidation=N03",
        "--output","none"
    )

    Write-TestResult "N03" "Resource tag modification" "No match"
}
finally {
    if ($Created -and $NsgName -match "^nsg-det004-test-[0-9a-f]{8}$") {

        $CurrentNsg = Invoke-AzChecked -Arguments @(
            "network","nsg","show",
            "--subscription",$SubscriptionId,
            "--resource-group",$ResourceGroup,
            "--name",$NsgName,
            "--output","json"
        ) | Out-String | ConvertFrom-Json

        if (
            $CurrentNsg.tags.Purpose -eq "DET004-Test" -and
            $CurrentNsg.tags.Lifecycle -eq "Temporary" -and
            -not $CurrentNsg.subnets -and
            -not $CurrentNsg.networkInterfaces
        ) {
            Invoke-AzChecked -Arguments @(
                "network","nsg","delete",
                "--subscription",$SubscriptionId,
                "--resource-group",$ResourceGroup,
                "--name",$NsgName
            )

            Write-TestResult "Cleanup" "Temporary NSG deletion" "No match"
        }
        else {
            Write-Warning "Cleanup blocked by resource safety checks."
        }
    }
}
