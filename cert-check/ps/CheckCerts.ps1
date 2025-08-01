param (
    [string[]]$Websites = @("https://google.com", "https://expired.badssl.com"),
    [int]$AlertThresholdDays = 30
)

Write-Host "`n--- Certificate Expiration Checker ---`n"

foreach ($site in $Websites) {
    try {
        $uri = [Uri]$site
        $tcpClient = New-Object System.Net.Sockets.TcpClient
        $tcpClient.Connect($uri.Host, 443)

        $sslStream = New-Object System.Net.Security.SslStream($tcpClient.GetStream(), $false, ({ $true }))
        $sslStream.AuthenticateAsClient($uri.Host)

        $cert = $sslStream.RemoteCertificate
        $cert2 = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 $cert

        $expirationDate = $cert2.NotAfter
        $daysLeft = ($expirationDate - (Get-Date)).Days

        Write-Host "$site`n - Expires: $expirationDate ($daysLeft days remaining)" -NoNewline

        if ($daysLeft -lt 0) {
            Write-Host " ❌ EXPIRED" -ForegroundColor Red
        } elseif ($daysLeft -le $AlertThresholdDays) {
            Write-Host " ⚠️ Expiring soon!" -ForegroundColor Yellow
        } else {
            Write-Host " ✅ Valid" -ForegroundColor Green
        }

        $sslStream.Close()
        $tcpClient.Close()
    } catch {
        Write-Host "$site`n - Error: $_" -ForegroundColor Red
    }

    Write-Host ""
}
