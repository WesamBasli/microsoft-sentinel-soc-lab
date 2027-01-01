param([ValidateRange(0,7)][int]$FailureAttempts=5)
& {
    $ErrorActionPreference = 'Stop'

    if (-not ('Det001Auth' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class Det001Auth
{
    [DllImport("advapi32.dll",
        CharSet = CharSet.Unicode,
        SetLastError = true)]
    private static extern bool LogonUser(
        string user,
        string domain,
        string password,
        int logonType,
        int provider,
        out IntPtr token);

    [DllImport("kernel32.dll")]
    private static extern bool CloseHandle(IntPtr handle);

    public static int Check(
        string user,
        string domain,
        string password)
    {
        IntPtr token;

        bool success = LogonUser(
            user, domain, password, 2, 0, out token);

        int result = success ? 0 : Marshal.GetLastWin32Error();

        if (success)
            CloseHandle(token);

        return result;
    }
}
'@
    }

    $username = 'det001-' +
        [Guid]::NewGuid().ToString('N').Substring(0, 8)

    $password = 'Aa1!' + [Guid]::NewGuid().ToString('N')
    $wrongPassword = 'Aa1!' + [Guid]::NewGuid().ToString('N')

    $securePassword = [System.Security.SecureString]::new()

    foreach ($character in $password.ToCharArray()) {
        $securePassword.AppendChar($character)
    }

    $created = $false

    Write-Host "Detection: DET-001"
    Write-Host "Test account: $username"
    Write-Host "Test started (UTC): $([DateTime]::UtcNow.ToString('o'))"

    try {
        $account = New-LocalUser `
            -Name $username `
            -Password $securePassword `
            -Description 'Temporary DET-001 validation account'

        $created = $true

        $usersGroup = Get-LocalGroup -SID 'S-1-5-32-545'

        $membership = Get-LocalGroupMember -Group $usersGroup |
            Where-Object {
                $_.SID.Value -eq $account.SID.Value
            }

        if (-not $membership) {
            Add-LocalGroupMember `
                -Group $usersGroup `
                -Member $account
        }

        for ($i = 1; $i -le $FailureAttempts; $i++) {
            $result = [Det001Auth]::Check(
                $username,
                $env:COMPUTERNAME,
                $wrongPassword
            )

            Write-Host "Failure test $i - Result: $result"

            if ($result -ne 1326) {
                throw "Unexpected authentication result: $result"
            }

            Start-Sleep -Seconds 1
        }

        $result = [Det001Auth]::Check(
            $username,
            $env:COMPUTERNAME,
            $password
        )

        Write-Host "Success test - Result: $result"

        if ($result -ne 0) {
            throw "Expected successful authentication did not occur."
        }

        Write-Host "Controlled authentication sequence completed."
    }
    finally {
        if ($created) {
            Remove-LocalUser -SID $account.SID
            Write-Host "Temporary test account removed."
        }

        $securePassword.Dispose()
        $password = $null
        $wrongPassword = $null
    }

    Write-Host "Test completed (UTC): $([DateTime]::UtcNow.ToString('o'))"
}