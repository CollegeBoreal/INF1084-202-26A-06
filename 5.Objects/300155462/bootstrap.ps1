# TP5 - Structure Students et comptes, sur la foret personnelle seulement.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
$domain = Get-ADDomain
if ($domain.DNSRoot -ne 'DC300155462.local') { throw 'Mauvais domaine : arret sans modification.' }
$base = $domain.DistinguishedName
$ou = "OU=Students,$base"
if (-not (Get-ADOrganizationalUnit -Filter 'Name -eq "Students"' -SearchBase $base -SearchScope OneLevel)) {
    New-ADOrganizationalUnit -Name Students -Path $base
}
if (-not (Get-ADGroup -Filter 'SamAccountName -eq "Students"')) {
    New-ADGroup -Name Students -SamAccountName Students -GroupScope Global -GroupCategory Security -Path $ou
}
foreach ($name in 'Etudiant1','Etudiant2') {
    if (-not (Get-ADUser -Filter "SamAccountName -eq '$name'")) {
        $password = Read-Host "Saisir personnellement le mot de passe de $name" -AsSecureString
        New-ADUser -Name $name -SamAccountName $name -UserPrincipalName "$name@$($domain.DNSRoot)" -Path $ou -AccountPassword $password -Enabled $true -ChangePasswordAtLogon $true
    }
    Add-ADGroupMember -Identity Students -Members $name
}
Get-ADOrganizationalUnit -Identity $ou
Get-ADGroupMember Students | Select-Object Name, SamAccountName
