# IP statique + nom du DC, via PowerShell Direct (depuis l'hôte)
$cred = Get-Credential -UserName Administrator -Message "Mot de passe Administrator de la VM"
Invoke-Command -VMName DC300160504 -Credential $cred -ScriptBlock {
    $i = (Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object -First 1).ifIndex
    Set-NetIPInterface -InterfaceIndex $i -Dhcp Disabled
    New-NetIPAddress -InterfaceIndex $i -IPAddress 172.16.29.10 -PrefixLength 24 -DefaultGateway 172.16.29.1
    Set-DnsClientServerAddress -InterfaceIndex $i -ServerAddresses 172.16.29.10
    Rename-Computer -NewName DC300160504 -Restart
}
