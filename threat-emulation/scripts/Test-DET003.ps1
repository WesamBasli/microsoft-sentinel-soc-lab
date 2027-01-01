[CmdletBinding()]
param(
    [ValidateSet("All", "Positive", "Negative")]
    [string]$Mode = "All",

    [string]$ExpectedComputer = "vm-sentinel-win"
)

$ErrorActionPreference = "Stop"

if ($env:COMPUTERNAME -ne $ExpectedComputer) {
    throw "Incorrect test computer."
}

$cases = @(
    @{ ID = "P01"; GroupSid = "S-1-5-32-544"; ExpectedMatch = $true }
    @{ ID = "P02"; GroupSid = "S-1-5-32-544"; ExpectedMatch = $true }
    @{ ID = "P03"; GroupSid = "S-1-5-32-544"; ExpectedMatch = $true }
    @{ ID = "N01"; GroupSid = "S-1-5-32-545"; ExpectedMatch = $false }
    @{ ID = "N03"; GroupSid = $null; ExpectedMatch = $false }
)

if ($Mode -eq "Positive") {
    $cases = $cases | Where-Object ExpectedMatch
}
elseif ($Mode -eq "Negative") {
    $cases = $cases | Where-Object { -not $_.ExpectedMatch }
}

foreach ($case in $cases) {
    $name = "det003-" + $case.ID.ToLower() + "-" +
        [guid]::NewGuid().ToString("N").Substring(0,8)

    $password = ConvertTo-SecureString (
        "Aa1!" + [guid]::NewGuid().ToString("N")
    ) -AsPlainText -Force

    $user = $null
    $added = $false

    try {
        $user = New-LocalUser -Name $name -Password $password -Disabled

        if ($user.Enabled) {
            throw "Test account must remain disabled."
        }

        if ($case.GroupSid) {
            $existing = Get-LocalGroupMember -SID $case.GroupSid |
                Where-Object { $_.SID.Value -eq $user.SID.Value }

            if ($existing) {
                Remove-LocalGroupMember -SID $case.GroupSid -Member $user
            }

            Add-LocalGroupMember -SID $case.GroupSid -Member $user
            $added = $true
        }

        $result = [PSCustomObject]@{
            DetectionID = "DET-003"
            TestCase = $case.ID
            Account = $user.Name
            MemberSid = $user.SID.Value
            GroupSid = $case.GroupSid
            Enabled = $user.Enabled
            ExpectedMatch = $case.ExpectedMatch
            TimeUTC = [DateTime]::UtcNow
        }
    }
    finally {
        if ($user) {
            try {
                if ($added) {
                    Remove-LocalGroupMember -SID $case.GroupSid -Member $user
                }
            }
            finally {
                Remove-LocalUser -SID $user.SID
            }
        }
    }

    $result
}
