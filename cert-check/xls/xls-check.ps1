param (
    [string]$HostName
)

try {
    $tcp = New-Object Net.Sockets.TcpClient($HostName, 443)
    $ssl = New-Object Net.Security.SslStream($tcp.GetStream(), $false, ({ $true }))
    $ssl.AuthenticateAsClient($HostName)
    $cert = $ssl.RemoteCertificate
    $cert2 = New-Object Security.Cryptography.X509Certificates.X509Certificate2 $cert

    $expires = $cert2.NotAfter
    $issuer = $cert2.Issuer
    $subject = $cert2.Subject

    $daysRemaining = ($expires - (Get-Date)).Days

    if ($issuer -eq $subject) {
        $ca = "Self-signed"
    } else {
        # Strip out CN from issuer if available
        if ($issuer -match "CN=([^,]+)") {
            $ca = $matches[1]
        } else {
            $ca = $issuer
        }
    }

    Write-Output "$($expires.ToString('yyyy-MM-dd'))|$daysRemaining|$ca"
} catch {
    Write-Output "ERROR|$($_.Exception.Message)"
}
