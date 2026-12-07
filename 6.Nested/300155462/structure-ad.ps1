# TP6 - Creer et verifier les OU du domaine du laboratoire.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory

$domain = Get-ADDomain
if ($domain.DNSRoot -ne 'DC300155462.local') {
    throw 'Executer sur le domaine du laboratoire de Zakaria.'
}

$rootName = 'OU300155462'
$rootPath = "OU=$rootName,$($domain.DistinguishedName)"
$mainOu = Get-ADOrganizationalUnit -Filter "Name -eq '$rootName'" -SearchBase $domain.DistinguishedName -SearchScope OneLevel
if (-not $mainOu) {
    New-ADOrganizationalUnit -Name $rootName -Path $domain.DistinguishedName
}

foreach ($name in 'Students', 'Groups', 'Workstations', 'Servers') {
    $ou = Get-ADOrganizationalUnit -Filter "Name -eq '$name'" -SearchBase $rootPath -SearchScope OneLevel
    if (-not $ou) {
        New-ADOrganizationalUnit -Name $name -Path $rootPath
    }
}
Get-ADOrganizationalUnit -Filter * -SearchBase $rootPath |
    Sort-Object DistinguishedName |
    Select-Object Name, DistinguishedName
