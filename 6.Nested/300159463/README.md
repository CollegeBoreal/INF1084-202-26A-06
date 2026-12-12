INF1084 – Active Directory et Hyper-V

Collège Boréal — Étudiant 300159463

Objectif : mettre en place un réseau privé virtualisé, un domaine Active Directory et un client Windows 11.

SRV300159463 : 10.7.237.224
Passerelle LAB : 172.16.23.1
DC300159463 : 172.16.23.10
CLIENT01 : 172.16.23.20
Domaine : DC300159463.local
Réseau : 172.16.23.0/24
1. Commutateur et NAT

Sur le serveur principal, j’ai créé le commutateur interne LAB et le NAT LABNAT.

New-VMSwitch -Name LAB -SwitchType Internal
New-NetIPAddress -InterfaceAlias "vEthernet (LAB)" -IPAddress 172.16.23.1 -PrefixLength 24
New-NetNat -Name LABNAT -InternalIPInterfaceAddressPrefix 172.16.23.0/24

2. Contrôleur de domaine

J’ai créé une VM de génération 2 avec 4 Go de RAM, 2 processeurs et un disque de 60 Go, puis installé Windows Server 2022.

Rename-Computer -NewName DC300159463 -Restart
<img width="554" height="349" alt="image" src="https://github.com/user-attachments/assets/8fbe3962-6ef9-44b3-add3-3873b0f3dcea" />

Installation de Windows Server
3. Configuration IP

J’ai configuré une IP statique et le DNS local. Le ping vers la passerelle a réussi.

New-NetIPAddress -InterfaceAlias Ethernet -IPAddress 172.16.23.10 -PrefixLength 24 -DefaultGateway 172.16.23.1
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ServerAddresses 172.16.23.10
ipconfig /all
ping 172.16.23.1
<img width="696" height="709" alt="image" src="https://github.com/user-attachments/assets/4f6b4f22-f7af-4c4a-ab63-130a0573c324" />

Configuration IP et test de la passerelle
4. Installation AD DS

La commande a fonctionné dans PowerShell 64 bits en administrateur.

Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
<img width="762" height="591" alt="image" src="https://github.com/user-attachments/assets/5ce68ba5-1b62-4a10-a6a6-710d6aa5ab0c" />


Installation réussie du rôle AD DS
5. Forêt et domaine

Après un conflit de nom NetBIOS, la promotion a réussi. Le domaine DNS est DC300159463.local. Le nom NetBIOS final reste à vérifier avec Get-ADDomain.

Get-ADDomain
Get-ADForest
<img width="768" height="717" alt="image" src="https://github.com/user-attachments/assets/11f89369-0b15-4904-9eba-db8b8941891e" />

Vérification de la forêt et du domaine
6. Unités organisationnelles

J’ai créé OU300159463 et ses quatre sous-OU : Students, Groups, Workstations et Servers.

New-ADOrganizationalUnit -Name OU300159463
$p = "OU=OU300159463,DC=DC300159463,DC=local"
New-ADOrganizationalUnit -Name Students -Path $p
New-ADOrganizationalUnit -Name Groups -Path $p
New-ADOrganizationalUnit -Name Workstations -Path $p
New-ADOrganizationalUnit -Name Servers -Path $p
Get-ADOrganizationalUnit -Filter * | ft Name
<img width="766" height="713" alt="image" src="https://github.com/user-attachments/assets/6fe05267-aaf7-4431-bfc8-4516835de5f1" />

Liste des unités organisationnelles
7. Création de CLIENT01

Sur SRV300159463, j’ai vérifié l’espace disponible (84,39 Go), puis créé CLIENT01 avec 4 Go de RAM, 2 processeurs et un disque de 60 Go.

Get-PSDrive C
New-VM -Name CLIENT01 -Generation 2 -MemoryStartupBytes 4GB -NewVHDPath "C:\VMs\CLIENT01.vhdx" -NewVHDSizeBytes 60GB -SwitchName LAB
Set-VMProcessor -VMName CLIENT01 -Count 2
Add-VMDvdDrive -VMName CLIENT01
<img width="768" height="706" alt="image" src="https://github.com/user-attachments/assets/78433190-7006-4a43-87b9-c46d4dba0e6f" />

Vérification du serveur parent

<img width="772" height="717" alt="image" src="https://github.com/user-attachments/assets/b7541d72-f38d-4a3e-95bf-716145f7bb82" />

Création de CLIENT01
8. ISO et sécurité

J’ai attaché l’ISO Windows 11, configuré le démarrage DVD et activé Secure Boot et le TPM virtuel.

Set-VMDvdDrive -VMName CLIENT01 -Path "$HOME\Downloads\Windows11_Client_x64_en-us_26300_9457.iso"
Set-VMFirmware -VMName CLIENT01 -FirstBootDevice (Get-VMDvdDrive -VMName CLIENT01)
Set-VMFirmware -VMName CLIENT01 -EnableSecureBoot On
Set-VMKeyProtector -VMName CLIENT01 -NewLocalKeyProtector
Enable-VMTPM -VMName CLIENT01
Get-VMSecurity CLIENT01

<img width="772" height="715" alt="image" src="https://github.com/user-attachments/assets/b45dd6a2-3e9f-42f9-be50-87986372c23b" />


TPM activé et ISO attaché
9. Résolution du problème de démarrage

Le démarrage UEFI échouait. J’ai vérifié le firmware et monté l’ISO pour contrôler son contenu. Finalement, le démarrage a réussi en ouvrant la console avant de démarrer la VM et en appuyant rapidement sur une touche.

Get-VMFirmware CLIENT01 | fl SecureBoot,SecureBootTemplate,BootOrder
$iso = (Get-VMDvdDrive CLIENT01).Path
Mount-DiskImage -ImagePath $iso
Get-DiskImage -ImagePath $iso | Get-Volume

<img width="768" height="709" alt="image" src="https://github.com/user-attachments/assets/bed7b266-2cac-43c8-b5be-212135ed5b9e" />
Erreur UEFI

<img width="754" height="698" alt="image" src="https://github.com/user-attachments/assets/e3233075-d315-4379-bbe9-0aa8a4654ed5" />

Vérification du firmware

<img width="770" height="709" alt="image" src="https://github.com/user-attachments/assets/7ba50ad9-437a-4ca3-91ae-53effe515e2e" />

Contenu de l’ISO
10. Installation Windows 11

J’ai poursuivi sans clé de produit et sélectionné le disque de 60 Go. Une licence appropriée reste nécessaire pour l’activation.

<img width="443" height="567" alt="image" src="https://github.com/user-attachments/assets/6441d668-c9e8-4d92-af55-992ca33141c9" />
Écran de clé de produit

<img width="744" height="645" alt="image" src="https://github.com/user-attachments/assets/9e3ae727-995c-4b3a-89bf-f137e0b1514c" />

Sélection du disque
11. Réseau du client

Pendant la configuration initiale, j’ai ouvert CMD avec Maj + F10 puis configuré IPv4 : 172.16.23.20, masque 255.255.255.0, passerelle 172.16.23.1 et DNS 172.16.23.10.

ncpa.cpl
ping 172.16.23.10
ping 8.8.8.8
nslookup DC300159463.local
nslookup microsoft.com

<img width="1187" height="711" alt="image" src="https://github.com/user-attachments/assets/ec6372cb-ab5f-41dd-be31-c43027fc80f5" />
Absence initiale de connexion

<img width="682" height="710" alt="image" src="https://github.com/user-attachments/assets/e5221689-8933-4bdf-aac4-f1832894d13d" />

Ping du contrôleur : 0 % de perte

<img width="685" height="717" alt="image" src="https://github.com/user-attachments/assets/0c965fac-17ab-4f9d-967c-7a6e5ed06936" />

Internet et DNS fonctionnels
12. Configuration initiale

J’ai nommé le poste CLIENT01 et choisi la configuration professionnelle, puis créé un compte local. Windows affiche maintenant son écran de verrouillage.

<img width="1117" height="713" alt="image" src="https://github.com/user-attachments/assets/8d0c48e0-7320-4bef-8a8b-146bee69279a" />

Nom du poste

<img width="1104" height="691" alt="image" src="https://github.com/user-attachments/assets/60bacf05-e54c-4afc-b5f2-6fcb9b42473f" />

Configuration professionnelle

<img width="1036" height="698" alt="image" src="https://github.com/user-attachments/assets/cabd936a-fc52-492f-9449-d0e9e9806fd8" />

Création du compte local

<img width="1119" height="708" alt="image" src="https://github.com/user-attachments/assets/99781908-2559-4208-a3ca-b38558ba8d2c" />

Windows 11 installé
13. Intégration au domaine — à terminer

Cette étape reste à confirmer. Sur CLIENT01, ouvrir PowerShell en administrateur et utiliser le compte administrateur du domaine. Après redémarrage, vérifier PartOfDomain.

Add-Computer -DomainName DC300159463.local -Credential Administrator@DC300159463.local -Restart
Get-CimInstance Win32_ComputerSystem | Select Name,Domain,PartOfDomain

14. Conclusion

Le réseau privé, le NAT, Active Directory, les OU et Windows 11 sont configurés. Les tests de communication et de DNS ont réussi. L’intégration finale de CLIENT01 au domaine reste à vérifier.
