Rapport de laboratoire – Windows Server 2022

Étudiant : Amadou Barry
Numéro étudiant : 300147891
Établissement : Collège Boréal
Cours : INF1084

1. Introduction

L’objectif de ce laboratoire est de mettre en place une infrastructure réseau virtualisée sous Windows Server 2022 à l’aide de Hyper-V.

Cette infrastructure permet de centraliser la gestion des utilisateurs, des ordinateurs, des adresses IP et de la résolution des noms grâce aux services Active Directory, DNS et DHCP.

Une machine cliente a également été intégrée au domaine afin de vérifier le fonctionnement des différents services et de tester la connexion à distance avec un utilisateur du domaine.

2. Architecture du réseau

Élément	Configuration
Serveur hôte	SRV300147891
Adresse du serveur hôte	10.7.237.204
Réseau interne	172.16.18.0/24
Masque	255.255.255.0
Switch virtuel	LAB
Passerelle	172.16.18.1
Nom de la VM serveur	DC300147891
Nom Windows du serveur	SRV01
Adresse du serveur DNS/DHCP	172.16.18.10
Machine cliente	CLIENT01
Adresse initiale du client	172.16.18.20
Adresse attribuée par DHCP	172.16.18.100
Domaine	DC300147891.local

3. Configuration du réseau virtuel Hyper-V

3.1 Création du commutateur virtuel

Sur le serveur hôte, création d’un commutateur virtuel interne permettant la communication entre les machines virtuelles.

New-VMSwitch -Name "LAB" -SwitchType Internal

3.2 Configuration de la passerelle

New-NetIPAddress -InterfaceAlias "vEthernet (LAB)" -IPAddress 172.16.18.1 -PrefixLength 24

3.3 Configuration du NAT

New-NetNat -Name "LABNAT" -InternalIPInterfaceAddressPrefix "172.16.18.0/24"

3.4 Vérification

Get-VMSwitch
Get-NetNat
Get-VM

Les deux machines virtuelles sont en fonctionnement normal.

Machine virtuelle	État	Mémoire attribuée
DC300147891	Running	2048 Mo
CLIENT01	Running	4096 Mo

4. Installation et configuration d’Active Directory

4.1 Installation du rôle AD DS

Sur SRV01 :

Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

4.2 Création de la forêt et du domaine

Install-ADDSForest -DomainName "DC300147891.local" -InstallDNS

Cette commande permet de créer une nouvelle forêt Active Directory et de promouvoir SRV01 en contrôleur de domaine.

4.3 Vérification du domaine

Get-ADDomain
Get-ADForest
Get-ADDomainController

Le domaine utilisé est DC300147891.local.

5. Création des unités organisationnelles

Les unités organisationnelles permettent de structurer les ressources du domaine.

5.1 Création de l’OU principale

New-ADOrganizationalUnit -Name "OU300147891" -Path "DC=DC300147891,DC=local"

5.2 Création des sous-unités

New-ADOrganizationalUnit -Name "Students" -Path "OU=OU300147891,DC=DC300147891,DC=local"
New-ADOrganizationalUnit -Name "Groups" -Path "OU=OU300147891,DC=DC300147891,DC=local"
New-ADOrganizationalUnit -Name "Workstations" -Path "OU=OU300147891,DC=DC300147891,DC=local"
New-ADOrganizationalUnit -Name "Servers" -Path "OU=OU300147891,DC=DC300147891,DC=local"

5.3 Vérification

Get-ADOrganizationalUnit -Filter * | Select-Object Name

Toutes les unités organisationnelles ont été créées avec succès.

6. Intégration de CLIENT01 au domaine

La machine CLIENT01 a initialement été configurée avec une adresse IP statique.

Paramètre	Valeur
Adresse IP	172.16.18.20
Masque	255.255.255.0
Passerelle	172.16.18.1
DNS	172.16.18.10

6.1 Intégration au domaine

Sur CLIENT01 :

Add-Computer -DomainName "DC300147891.local" -Credential "Administrator@DC300147891.local" -Restart

6.2 Vérification sur SRV01

Get-ADComputer CLIENT01 | Select-Object Name,DNSHostName

Résultat obtenu :

CLIENT01    CLIENT01.DC300147891.local

6.3 Déplacement dans l’OU Workstations

Get-ADComputer CLIENT01 | Move-ADObject -TargetPath "OU=Workstations,OU=OU300147891,DC=DC300147891,DC=local"

7. Configuration du service DNS

Le service DNS permet de résoudre les noms des machines en adresses IP et inversement.

7.1 Vérification des zones DNS

Sur SRV01 :

Get-DnsServerZone

La zone de recherche directe DC300147891.local est présente et intégrée à Active Directory.

7.2 Création de la zone de recherche inverse

Add-DnsServerPrimaryZone -NetworkId "172.16.18.0/24" -ReplicationScope "Domain"

7.3 Vérification de la zone inverse

Get-DnsServerZone

La nouvelle zone apparaît :

18.16.172.in-addr.arpa



7.4 Création de l’enregistrement PTR

Add-DnsServerResourceRecordPtr -Name "10" -ZoneName "18.16.172.in-addr.arpa" -PtrDomainName "SRV01.DC300147891.local"

Cet enregistrement permet de retrouver le nom du serveur à partir de son adresse IP.

7.5 Test de résolution directe

nslookup SRV01.DC300147891.local 172.16.18.10

Résultat obtenu :

Name: SRV01.DC300147891.local
Address: 172.16.18.10




7.6 Test de résolution inverse

nslookup 172.16.18.10 172.16.18.10

Résultat obtenu :

Name: SRV01.DC300147891.local
Address: 172.16.18.10



7.7 Vérification depuis CLIENT01

nslookup SRV01.DC300147891.local
nslookup 172.16.18.10



Les deux tests ont réussi. CLIENT01 est capable d’utiliser SRV01 comme serveur DNS.

8. Configuration du service DHCP

Le service DHCP permet d’attribuer automatiquement les paramètres réseau aux machines clientes.

8.1 Installation du rôle DHCP

Commande d’installation du rôle :

Install-WindowsFeature DHCP -IncludeManagementTools

8.2 Autorisation du serveur DHCP dans Active Directory

Commande d’autorisation :

Add-DhcpServerInDC -DnsName "SRV01.DC300147891.local" -IPAddress 172.16.18.10

8.3 Vérification de l’étendue DHCP

Get-DhcpServerv4Scope

L’étendue utilisée correspond au réseau 172.16.18.0/24.

8.4 Configuration des options DHCP

Set-DhcpServerv4OptionValue -ScopeId 172.16.18.0 -Router 172.16.18.1 -DnsServer 172.16.18.10 -DnsDomain "DC300147891.local"

8.5 Vérification des options DHCP

Get-DhcpServerv4OptionValue -ScopeId 172.16.18.0

Option	Description	Valeur
003	Passerelle	172.16.18.1
006	Serveur DNS	172.16.18.10
015	Nom du domaine	DC300147891.local
051	Durée du bail	8 jours

Les options DHCP sont correctement configurées.

9. Configuration automatique de CLIENT01

Initialement, CLIENT01 utilisait l’adresse IP statique 172.16.18.20.

Afin de tester le fonctionnement du DHCP, j’ai modifié sa configuration réseau pour obtenir automatiquement une adresse IP.

9.1 Activation du DHCP

Sur CLIENT01 :

Set-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 -Dhcp Enabled

9.2 Obtention automatique du DNS

Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses

9.3 Renouvellement de l’adresse IP

ipconfig /renew

9.4 Vérification de la configuration

ipconfig /all

Résultats obtenus :

Paramètre	Résultat
DHCP Enabled	Yes
Adresse IPv4	172.16.18.100
Masque	255.255.255.0
Passerelle	172.16.18.1
Serveur DHCP	172.16.18.10
Serveur DNS	172.16.18.10
Suffixe DNS	DC300147891.local

CLIENT01 a obtenu automatiquement une nouvelle adresse IP auprès du serveur DHCP.

10. Vérification du bail DHCP

Sur SRV01 :

Get-DhcpServerv4Lease -ScopeId 172.16.18.0

Résultat obtenu :

Paramètre	Valeur
Adresse IP	172.16.18.100
Étendue	172.16.18.0
Client	CLIENT01
Adresse MAC	00-15-5D-ED-11-17
État	Active
Expiration	16 décembre 2026

Ce résultat confirme que SRV01 a correctement attribué une adresse IP à CLIENT01.

11. Vérification de la communication avec Active Directory

Après le changement d’adresse IP, j’ai vérifié que CLIENT01 communiquait toujours correctement avec le contrôleur de domaine.

Sur CLIENT01 :

Test-ComputerSecureChannel

Résultat obtenu :

True

Ce résultat confirme que le canal sécurisé entre CLIENT01 et le domaine reste fonctionnel malgré le changement d’adresse IP.

12. Création du compte utilisateur Etudiant1

Sur SRV01 :

New-ADUser -Name "Etudiant1" -SamAccountName "Etudiant1" -UserPrincipalName "Etudiant1@DC300147891.local" -Path "OU=Students,OU=OU300147891,DC=DC300147891,DC=local" -AccountPassword (Read-Host "Mot de passe" -AsSecureString) -Enabled $true

Vérification :

Get-ADUser Etudiant1

Le compte Etudiant1 a été créé dans l’unité organisationnelle Students.

13. Configuration de la connexion Bureau à distance

13.1 Autorisation de l’utilisateur

Sur CLIENT01, dans PowerShell en administrateur :

Add-LocalGroupMember -Group "Remote Desktop Users" -Member "Etudiant1@DC300147891.local"

13.2 Activation du Bureau à distance

Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0

13.3 Configuration du pare-feu

Enable-NetFirewallRule -DisplayGroup "Remote Desktop"

13.4 Connexion depuis SRV01

mstsc /v:172.16.18.100 /prompt

Compte utilisé :

Etudiant1@DC300147891.local

13.5 Vérification de la session

hostname

Résultat :

CLIENT01
whoami

Compte attendu et testé :

dc3001478910\etudiant1

La connexion Bureau à distance avec le compte Etudiant1 a réussi après le changement d’adresse IP de CLIENT01.

14. Difficultés rencontrées et solutions

Erreur de syntaxe PowerShell

Certaines commandes DHCP ont initialement généré des erreurs en raison de paramètres mal orthographiés.

La commande correcte pour afficher les baux DHCP est :

Get-DhcpServerv4Lease -ScopeId 172.16.18.0

Résolution DNS inverse

La zone de recherche inverse correspondant au réseau du laboratoire n’était pas présente initialement.

J’ai créé la zone inverse ainsi que l’enregistrement PTR de SRV01. Les tests de résolution inverse ont ensuite réussi.

Changement d’adresse IP

Après l’activation du DHCP, CLIENT01 est passé de l’adresse 172.16.18.20 à l’adresse 172.16.18.100.

J’ai utilisé cette nouvelle adresse pour établir la connexion RDP.

Avertissement de certificat RDP

Lors de la connexion à distance, Windows a affiché un avertissement concernant le certificat de sécurité.

Après avoir vérifié le nom de la machine distante, j’ai poursuivi la connexion dans l’environnement du laboratoire. La connexion a réussi.

15. Tableau récapitulatif des validations

Test	Résultat
Fonctionnement des machines virtuelles	Réussi
Création du domaine	Réussi
Création des OU	Réussi
Intégration de CLIENT01	Réussi
Création de l’utilisateur Etudiant1	Réussi
Résolution DNS directe	Réussi
Résolution DNS inverse	Réussi
Configuration des options DHCP	Réussi
Attribution automatique d’adresse IP	Réussi
Vérification du bail DHCP	Réussi
Vérification du canal sécurisé	True
Connexion RDP avec Administrator	Réussi
Connexion RDP avec Etudiant1	Réussi

16. Conclusion

Ce laboratoire m’a permis de mettre en place une infrastructure réseau virtualisée sous Windows Server 2022 en utilisant Hyper-V, Active Directory, DNS et DHCP.

J’ai créé un domaine, organisé les ressources à l’aide des unités organisationnelles, intégré une machine cliente et configuré les services réseau nécessaires à son fonctionnement.

Les tests réalisés ont confirmé le bon fonctionnement de la résolution DNS directe et inverse, de l’attribution automatique des adresses IP et de l’authentification au domaine.

Enfin, la connexion à distance avec le compte Etudiant1 a permis de valider l’accès d’un utilisateur du domaine à la machine CLIENT01.

Les principaux objectifs techniques du laboratoire ont été atteints.
