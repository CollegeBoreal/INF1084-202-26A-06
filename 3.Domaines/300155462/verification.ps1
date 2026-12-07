# TP3 - Controle apres promotion et redemarrage.
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
hostname
Get-NetIPAddress -AddressFamily IPv4 | Format-Table InterfaceAlias, IPAddress, PrefixLength, AddressState
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, PDCEmulator
Get-ADForest | Select-Object Name, ForestMode, RootDomain, Domains
Get-Service NTDS, ADWS, DNS, Netlogon
Resolve-DnsName '_ldap._tcp.dc._msdcs.DC300155462.local' -Type SRV
Get-SmbShare -Name SYSVOL, NETLOGON
