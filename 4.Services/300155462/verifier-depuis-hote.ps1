#Requires -Version 5.1
# Verifications en lecture seule depuis le serveur Hyper-V du laboratoire.
$ErrorActionPreference = 'Stop'
$ip = '172.16.10.10'
$domain = 'dc300155462.local'
$controller = "srv300155462.$domain"

Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
$ports = [ordered]@{ 'DNS TCP' = 53; Kerberos = 88; LDAP = 389; SMB = 445; ADWS = 9389 }
$ports.GetEnumerator() | ForEach-Object {
    $connection = [Net.Sockets.TcpClient]::new()
    try {
        $reachable = $connection.ConnectAsync($ip, [int]$_.Value).Wait(2500) -and $connection.Connected
    } catch {
        $reachable = $false
    } finally {
        $connection.Dispose()
    }
    [pscustomobject]@{ Service = $_.Key; TCP = $_.Value; Connexion = $reachable }
} | Format-Table -AutoSize

Resolve-DnsName -Server $ip -DnsOnly -QuickTimeout -Name $controller -Type A |
    Format-Table Name, IPAddress
Resolve-DnsName -Server $ip -DnsOnly -QuickTimeout -Name "_ldap._tcp.dc._msdcs.$domain" -Type SRV |
    Format-Table NameTarget, Port
Resolve-DnsName -Server $ip -DnsOnly -QuickTimeout -Name "_kerberos._tcp.$domain" -Type SRV |
    Format-Table NameTarget, Port

Add-Type -AssemblyName System.DirectoryServices.Protocols
$server = [DirectoryServices.Protocols.LdapDirectoryIdentifier]::new($ip, 389)
$ldap = [DirectoryServices.Protocols.LdapConnection]::new($server)
$ldap.AuthType = [DirectoryServices.Protocols.AuthType]::Anonymous
$ldap.SessionOptions.ProtocolVersion = 3
$ldap.Timeout = [TimeSpan]::FromSeconds(4)
try {
    $ldap.Bind()
    $names = [string[]]@('defaultNamingContext', 'rootDomainNamingContext', 'dnsHostName', 'domainFunctionality', 'forestFunctionality')
    $query = [DirectoryServices.Protocols.SearchRequest]::new('', '(objectClass=*)', [DirectoryServices.Protocols.SearchScope]::Base, $names)
    $entry = $ldap.SendRequest($query).Entries[0]
    foreach ($name in $names) {
        $value = $entry.Attributes[$name]
        if ($value) { [pscustomobject]@{ Attribut = $name; Valeur = $value.GetValues([string]) -join ', ' } }
    }
} finally {
    $ldap.Dispose()
}
