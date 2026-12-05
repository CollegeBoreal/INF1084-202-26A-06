INF1084 - TP6 : Architecture simplifiee Active Directory et Hyper-V NAT

Informations generales
Cours : INF1084 - Administration des systemes Windows Server
Travaux pratiques : TP6 - Architecture simplifiee (1 etudiant = 1 foret = 1 sous-reseau)
Etudiant : Khalil Rouabah (300153416)
Serveur parent (Hote Hyper-V) : 10.7.237.210

Objectif du laboratoire
Mettre en place une infrastructure virtualisee isolee sous Windows Server 2022 et Hyper-V comprenant :
- Un commutateur virtuel interne (LAB) et une passerelle NAT (LABNAT) sur le sous-reseau prive 172.16.17.0/24.
- Une foret et un domaine Active Directory (AD DS) independants (DC300153416.local) avec serveur DNS integre.
- Une structure d'unites d'organisation (OU) dediee sous OU300153416.
- Une machine cliente (CLIENT01) integree au domaine.

Plan d'adressage et topologie
Serveur Parent (Hote Hyper-V) : 10.7.237.210 (/23)
Passerelle NAT (vEthernet LAB) : 172.16.17.1 (255.255.255.0)
Controleur de domaine (DC300153416) : 172.16.17.10 (255.255.255.0), Passerelle : 172.16.17.1, DNS : 172.16.17.10, Domaine : DC300153416.local
Poste client (CLIENT01) : 172.16.17.20 (255.255.255.0), Passerelle : 172.16.17.1, DNS : 172.16.17.10

Etapes de deploiement (PowerShell)

1. Verification et nettoyage reseau sur le serveur parent (10.7.237.210)
Get-NetIPAddress -AddressFamily IPv4 | Format-Table InterfaceAlias, IPAddress, PrefixLength -AutoSize

$mainIf = (Get-NetIPAddress -IPAddress "10.7.237.210" -AddressFamily IPv4).InterfaceAlias
Get-NetIPAddress -InterfaceAlias $mainIf -AddressFamily IPv4 | Where-Object { $_.IPAddress -ne "10.7.237.210" } | Remove-NetIPAddress -Confirm:$false

2. Creation du commutateur interne et configuration NAT
New-VMSwitch -Name "LAB" -SwitchType Internal
New-NetIPAddress -IPAddress 172.16.17.1 -PrefixLength 24 -InterfaceAlias "vEthernet (LAB)"
New-NetNat -Name "LABNAT" -InternalIPInterfaceAddressPrefix 172.16.17.0/24

3. Creation des machines virtuelles Hyper-V
New-VM -Name "DC300153416" -Generation 2 -MemoryStartupBytes 4GB -NewVHDPath "D:\VMs\DC300153416.vhdx" -NewVHDSizeBytes 60GB -SwitchName "LAB"
New-VM -Name "CLIENT01" -Generation 2 -MemoryStartupBytes 4GB -NewVHDPath "D:\VMs\CLIENT01.vhdx" -NewVHDSizeBytes 60GB -SwitchName "LAB"

4. Installation et promotion d'Active Directory (DC300153416)
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
Install-ADDSForest -DomainName "DC300153416.local"

5. Creation de l'arborescence Active Directory (OU)
New-ADOrganizationalUnit -Name "OU300153416"

$ouPath = "OU=OU300153416,DC=DC300153416,DC=local"
New-ADOrganizationalUnit -Name "Students" -Path $ouPath
New-ADOrganizationalUnit -Name "Groups" -Path $ouPath
New-ADOrganizationalUnit -Name "Workstations" -Path $ouPath
New-ADOrganizationalUnit -Name "Servers" -Path $ouPath

6. Jonction du poste client au domaine (CLIENT01)
Add-Computer -DomainName "DC300153416.local" -Credential "DC300153416\Administrator" -Restart

Commandes de validation
Get-VMSwitch -Name "LAB"
Get-NetNat -Name "LABNAT"
Get-VM
Get-ADDomain
Get-ADOrganizationalUnit -Filter * | Select-Object Name, DistinguishedName
<img width="2040" height="1536" alt="bm" src="https://github.com/user-attachments/assets/ed189da3-4a8a-4782-a670-c11dca9fce8b" />
<img width="2040" height="1536" alt="bmbm" src="https://github.com/user-attachments/assets/2e100319-9a88-40e4-b962-a487bc0cb973" />
<img width="2040" height="1536" alt="bmbmbm" src="https://github.com/user-attachments/assets/49581a3b-48ea-46db-b56b-bdbe6abe59bd" />




