INF1084 – Projet final : Hyper-V et Active Directory
Étudiant : Ameur Azzeddine
Numéro étudiant : 300147253
Établissement : Collège Boréal
Date : 11 décembre 2026
1. Introduction:
Ce projet consiste à mettre en place une infrastructure indépendante sous Hyper-V et Windows Server 2022, à configurer un réseau privé avec NAT, un contrôleur de domaine Active Directory et un serveur DNS, puis à intégrer CLIENT01 au domaine et à ouvrir une session avec le compte Etudiant1.
2. Architecture du laboratoire:
3. | Élément | Configuration |
|---|---|
| Hôte Hyper-V | SRV300147253 |
| Contrôleur de domaine | DC300147253 |
| Domaine | DC300147253.local |
| Client | CLIENT01 |
| Commutateur | LAB (Internal) |
| Réseau privé | 172.16.1.0/24 |
| Passerelle | 172.16.1.1 |
| Adresse du DC et DNS IPv4 | 172.16.1.10 |
| Adresse de CLIENT01 | 172.16.1.20 |
| NAT | LABNAT |
| Génération des deux VM | 2 |
| Capacité des disques virtuels | 60 Gio chacun |
| RAM du DC | 4 Go |
| RAM de CLIENT01 | Dynamique, 2 Go au démarrage, maximum 4 Go |
3. Vérification de Hyper-V et du réseau NAT:
Sur le serveur hôte, j'ai vérifié les machines virtuelles, leurs disques, le commutateur et les cartes réseau.
hostname
Get-NetNat
Get-VM -Name DC300147253,CLIENT01 | Format-Table Name,State,Generation,MemoryStartup
Get-VMHardDiskDrive -VMName DC300147253,CLIENT01 | ForEach-Object { Get-VHD -Path $_.Path } | Format-Table Path,Size,VhdType
Get-VMSwitch -Name LAB | Format-Table Name,SwitchType
Get-VMNetworkAdapter -VMName DC300147253,CLIENT01 | Format-Table VMName,SwitchName,Status
Résultat : LABNAT est actif sur 172.16.1.0/24. Le commutateur LAB est de type Internal et les deux cartes réseau affichent le statut Ok.
4. Configuration DNS du contrôleur de domaine:
Depuis PowerShell sur l'hôte Hyper-V, j'ai utilisé PowerShell Direct pour accéder au contrôleur de domaine.
Enter-PSSession -VMName DC300147253 -Credential Administrator
Get-NetIPConfiguration
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 172.16.1.10
Get-NetIPConfiguration
Exit-PSSession
Résultat : le contrôleur de domaine utilise l'adresse 172.16.1.10, la passerelle 172.16.1.1 et sa propre adresse comme DNS IPv4. Le DNS IPv6 de bouclage ::1 est également affiché.
5. Configuration réseau de CLIENT01:
   Enter-PSSession -VMName CLIENT01 -Credential CLIENT01\Administrator
New-NetRoute -DestinationPrefix "0.0.0.0/0" -InterfaceAlias "Ethernet" -NextHop 172.16.1.1
Get-NetIPConfiguration
Résultat : CLIENT01 possède l'adresse 172.16.1.20, la passerelle 172.16.1.1 et le DNS 172.16.1.10.
6. Tests réseau et validation du domaine
Depuis CLIENT01 :
ping 172.16.1.1
ping 172.16.1.10
Resolve-DnsName DC300147253.local
Get-CimInstance Win32_ComputerSystem | Select-Object Name,Domain,PartOfDomain
Test-ComputerSecureChannel -Verbose
Resolve-DnsName www.microsoft.com
Exit-PSSession
| Test | Résultat observé |
|---|---|
| Ping passerelle | 0 % de perte |
| Ping contrôleur de domaine | 0 % de perte |
| DNS interne | 172.16.1.10 |
| Appartenance au domaine | True |
| Canal sécurisé | True |
| DNS externe | Résolution réussie |
7. Résolution du problème de mémoire
Le démarrage de CLIENT01 avec 4 Go de RAM fixe a échoué (erreur 0x8007000E). J'ai diagnostiqué la mémoire disponible et activé la mémoire dynamique.
Get-CimInstance Win32_OperatingSystem | Select-Object @{N='RAM_Totale_Go';E={[math]::Round($_.TotalVisibleMemorySize/1MB,2)}},@{N='RAM_Libre_Go';E={[math]::Round($_.FreePhysicalMemory/1MB,2)}}
Get-VM | Format-Table Name,State,MemoryAssigned,MemoryStartup,DynamicMemoryEnabled
Set-VMMemory -VMName CLIENT01 -DynamicMemoryEnabled $true -MinimumBytes 2GB -StartupBytes 2GB -MaximumBytes 4GB
Start-VM -Name CLIENT01
Get-VM -Name DC300147253,CLIENT01 | Format-Table Name,State,Generation
Résultat : les deux machines affichent Running. Cette adaptation répond à la limitation de mémoire de l'hôte ; elle ne correspond pas à une allocation fixe de 4 Go.
8. Création du compte Etudiant1 dans Active Directory
Sur le contrôleur de domaine, j'ai créé un utilisateur dans l'unité Students, située sous OU300147253, puis je l'ai ajouté au groupe Students.
Enter-PSSession -VMName DC300147253 -Credential Administrator
Get-ADUser -Filter * | Format-Table Name,SamAccountName,Enabled
$Password = Read-Host "Mot de passe Etudiant1" -AsSecureString
New-ADUser -Name "Etudiant1" -SamAccountName "Etudiant1" -UserPrincipalName "Etudiant1@DC300147253.local" -Path "OU=Students,OU=OU300147253,DC=DC300147253,DC=local" -AccountPassword $Password -Enabled $true
Add-ADGroupMember -Identity "Students" -Members "Etudiant1"
Get-ADUser -Identity Etudiant1 | Format-List Name,SamAccountName,Enabled,DistinguishedName
Get-ADGroupMember -Identity Students
Résultat : Etudiant1 est activé (Enabled = True) et membre du groupe Students. Son mot de passe n'est pas publié dans ce rapport.
9. Ouverture de session Etudiant1 sur CLIENT01
J'ai ouvert la console de CLIENT01 dans Hyper-V, sélectionné Other user et utilisé le compte Etudiant1@DC300147253.local. Après authentification, j'ai ouvert PowerShell directement dans la session graphique de l'étudiant.
whoami
hostname
Résultat obtenu :
dom300147253\etudiant1
CLIENT01
Cette vérification confirme que l'utilisateur du domaine peut ouvrir une session sur la machine cliente.
10. Captures d'écran
Captures à joindre dans le dossier images/ : configuration NAT, commutateur LAB, configuration IP du DC et de CLIENT01, tests réseau, canal sécurisé, création du compte Etudiant1, appartenance au groupe Students et résultat de whoami/hostname dans CLIENT01. Ne pas publier de capture affichant un mot de passe.
11. Conclusion:
Ce projet m'a permis de développer mes compétences en virtualisation Hyper-V, en configuration réseau, en DNS et en administration Active Directory. Les tests confirment le fonctionnement du réseau privé, la résolution DNS, l'intégration de CLIENT01 au domaine et l'authentification du compte Etudiant1.

Le rapport présente les commandes dont l'exécution est confirmée par les captures examinées. Les commandes initiales d'installation d'AD DS, de création des VM, des OU et du NAT ne sont pas reproduites comme commandes exécutées faute de confirmation exacte dans les éléments examinés. La conformité à l'ensemble des consignes du professeur reste à vérifier.
