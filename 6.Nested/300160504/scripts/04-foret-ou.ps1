# AD DS + forêt DC300160504.local (NetBIOS NESTED) puis structure d'OU
$cred = Get-Credential -UserName Administrator -Message "Administrator local de la VM"
Invoke-Command -VMName DC300160504 -Credential $cred -ScriptBlock {
    Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
    Install-ADDSForest -DomainName "DC300160504.local" -DomainNetbiosName "NESTED" -InstallDns:$true `
        -SafeModeAdministratorPassword (ConvertTo-SecureString "MotDePasseDSRM123!" -AsPlainText -Force) -Force
}
# Après le redémarrage : compte du domaine
$cred2 = Get-Credential -UserName "NESTED\Administrator" -Message "Mot de passe du domaine"
Invoke-Command -VMName DC300160504 -Credential $cred2 -ScriptBlock {
    Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode, PDCEmulator
    Get-ADForest | Select-Object Name, ForestMode, RootDomain
    $base = "DC=DC300160504,DC=local"
    New-ADOrganizationalUnit -Name "OU300160504" -Path $base
    foreach ($ou in "Students","Groups","Workstations","Servers") {
        New-ADOrganizationalUnit -Name $ou -Path "OU=OU300160504,$base"
    }
    Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName | Sort-Object DistinguishedName | Format-Table -AutoSize
}
