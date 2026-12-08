# TP7 - Installer et configurer DHCP sur le DC du laboratoire.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'

$domain = 'dc300155462.local'
$dnsName = "srv300155462.$domain"
$serverIp = '172.16.10.10'
$scopeId = '172.16.10.0'
$start = '172.16.10.100'
$end = '172.16.10.200'
$mask = '255.255.255.0'
$computer = Get-CimInstance Win32_ComputerSystem
if ($computer.DomainRole -lt 4 -or $computer.Domain -ne $domain -or $computer.Name -ne 'SRV300155462') {
    throw 'Executer sur SRV300155462 dans le domaine du laboratoire.'
}
Get-NetIPAddress -IPAddress $serverIp -AddressFamily IPv4 -ErrorAction Stop | Out-Null

if (-not (Get-WindowsFeature -Name DHCP).Installed) {
    $result = Install-WindowsFeature -Name DHCP -IncludeManagementTools
    if (-not $result.Success -or $result.RestartNeeded -eq 'Yes') {
        throw 'Verifier le resultat de l installation DHCP avant de relancer.'
    }
}
Import-Module DhcpServer

$authorized = Get-DhcpServerInDC | Where-Object {
    $_.DnsName -eq $dnsName -and $_.IPAddress -eq $serverIp
}
if (-not $authorized) {
    Add-DhcpServerInDC -DnsName $dnsName -IPAddress $serverIp
}

$scope = Get-DhcpServerv4Scope -ComputerName $dnsName | Where-Object ScopeId -eq $scopeId
if (-not $scope) {
    Add-DhcpServerv4Scope -ComputerName $dnsName -Name 'LAB' -StartRange $start -EndRange $end -SubnetMask $mask -State InActive
} elseif ($scope.StartRange -ne $start -or $scope.EndRange -ne $end -or $scope.SubnetMask -ne $mask) {
    throw 'Une autre plage est deja configuree pour ce sous-reseau. Verifier les baux avant de la changer.'
}
Set-DhcpServerv4OptionValue -ComputerName $dnsName -ScopeId $scopeId -Router '172.16.10.1' -DnsServer $serverIp -DnsDomain $domain
Set-DhcpServerv4Scope -ComputerName $dnsName -ScopeId $scopeId -State Active

Get-DhcpServerInDC
Get-DhcpServerv4Scope -ComputerName $dnsName -ScopeId $scopeId
Get-DhcpServerv4OptionValue -ComputerName $dnsName -ScopeId $scopeId
