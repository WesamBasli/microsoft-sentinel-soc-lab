param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-zA-Z0-9-]+$')]
    [string]$VaultName
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.Net.Http
Add-Type -AssemblyName System.Web.Extensions

$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.UseProxy = $false

$client = [System.Net.Http.HttpClient]::new($handler)
$client.Timeout = [TimeSpan]::FromSeconds(30)

$serializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer

$testMarker = "SentinelKeyVaultValidation-" +
    (Get-Date).ToUniversalTime().ToString('yyyyMMddHHmmss')

Write-Host "Test marker: $testMarker"
Write-Host "Test started (UTC): $((Get-Date).ToUniversalTime().ToString('o'))"

try {
    $metadataUri = 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fvault.azure.net'

    $client.DefaultRequestHeaders.Add('Metadata', 'true')

    $tokenResponse = $client.GetAsync(
        $metadataUri
    ).GetAwaiter().GetResult()

    if (-not $tokenResponse.IsSuccessStatusCode) {
        throw 'Managed identity authentication failed.'
    }

    $tokenJson = $serializer.DeserializeObject(
        $tokenResponse.Content.ReadAsStringAsync().GetAwaiter().GetResult()
    )

    $accessToken = $tokenJson['access_token']

    Write-Host "Managed identity authentication: Successful"

    [void]$client.DefaultRequestHeaders.Remove('Metadata')

    $client.DefaultRequestHeaders.Authorization =
        [System.Net.Http.Headers.AuthenticationHeaderValue]::new(
            'Bearer', $accessToken
        )

    $vaultUri = "https://$VaultName.vault.azure.net/secrets?api-version=2025-07-01"

    $response = $client.GetAsync(
        $vaultUri
    ).GetAwaiter().GetResult()

    $statusCode = [int]$response.StatusCode

    Write-Host "Operation: List secrets"
    Write-Host "HTTP status: $statusCode"

    if ($statusCode -eq 403) {
        $errorBody = $serializer.DeserializeObject(
            $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
        )

        Write-Host "Error code: $($errorBody['error']['code'])"

        if ($errorBody['error']['innererror']) {
            Write-Host "Denial reason: $($errorBody['error']['innererror']['code'])"
        }

        Write-Host "Access denial confirmed."
    }
    else {
        Write-Host "Unexpected response. Further validation required."
    }
}
finally {
    $client.Dispose()
    $accessToken = $null
    $tokenJson = $null
}

Write-Host "Test completed (UTC): $((Get-Date).ToUniversalTime().ToString('o'))"