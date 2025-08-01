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
    $daysRemaining = ($expires - (Get-Date)).Days

    Write-Output "$($expires.ToString('yyyy-MM-dd'))|$daysRemaining"
} catch {
    Write-Output "ERROR|$($_.Exception.Message)"
}
