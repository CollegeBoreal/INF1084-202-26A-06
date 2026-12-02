
TP07 — DNS ET DHCP AU SERVICE D’ACTIVE DIRECTORY 

Collège Boréal — INF1084 Administration Windows 


Étudiante : Ouahiba Bouzidi

Matricule : 300157606 

Date : 1 décembre 2026



INTRODUCTION

	Dans le cadre du cours INF1084 – Administration Windows au Collège Boréal, j’ai réalisé le travail pratique 07 consacré aux services DNS (Domain Name System) et DHCP (Dynamic Host Configuration Protocol) dans un environnement Active Directory.


	L’objectif de ce laboratoire est de comprendre comment le DNS permet aux postes clients de résoudre les noms et de localiser les contrôleurs de domaine, et comment le DHCP automatise l’attribution des adresses IP et des paramètres réseau.

	Pour réaliser ce travail, j’ai utilisé Windows Server 2022, Hyper-V et PowerShell. Mon environnement comprend le serveur parent SRV300157606, le contrôleur de domaine DC300157606 et le poste CLIENT01, reliés au réseau privé 172.16.17.0/24.

	J’ai d’abord vérifié les services Active Directory et la configuration DNS du client. J’ai ensuite simulé une mauvaise configuration DNS, observé ses conséquences et rétabli le fonctionnement normal. Enfin, j’ai installé et autorisé le serveur DHCP, configuré une étendue, vérifié l’attribution automatique des paramètres réseau et contrôlé les enregistrements DNS dynamiques ainsi que le renouvellement du bail.

	Ce rapport présente les étapes réalisées, les commandes utilisées, les résultats observés et les descriptions des 30 captures d’écran dans leur ordre d’envoi. Les réponses aux questions du professeur et une conclusion générale complètent le travail.

	PLAN D’ADRESSAGE Serveur parent : SRV300157606 — 10.7.237.216 Réseau privé LAB : 172.16.17.0/24 Passerelle : 172.16.17.1 Contrôleur de domaine : DC300157606 — 172.16.17.10 (statique) Domaine : DC300157606.local CLIENT01 : 172.16.17.20 initialement, puis 172.16.17.100 par DHCP Masque : 255.255.255.0 Étendue LAB : 172.16.17.100 à 172.16.17.200 Durée du bail : 8 jours



PRÉPARATION — Vérification de l’environnement 

Capture 01 : Les services DNS, Netlogon et NTDS sont démarrés. Le nom de la machine n’est pas visible.

<img width="1000" height="242" alt="1" src="https://github.com/user-attachments/assets/7ebbd733-5f6d-4236-9f7f-cc63da902f34" />


Capture 02 : Sur SRV300157606, Get-ADDomain confirme le domaine DC300157606.local et Get-NetIPAddress montre la passerelle LAB 172.16.17.1/24. 

<img width="1000" height="482" alt="2" src="https://github.com/user-attachments/assets/7ff145da-1658-4967-8ad4-e81cbbce8f53" />

Capture 03 : Get-VM confirme que CLIENT01 et DC300157606 sont en cours d’exécution avec 4096 Mo chacun. SRV01 est arrêté. 

<img width="1000" height="176" alt="3" src="https://github.com/user-attachments/assets/d9c6e35e-1461-4417-bb28-ec6f9a7ac706" />

Capture 04 : Ouverture de la console Hyper-V du contrôleur de domaine DC300157606. 

<img width="1000" height="421" alt="4" src="https://github.com/user-attachments/assets/0afc47a6-25aa-49ba-afb6-f6bc0a4263a1" />

Capture 05 : Écran de connexion du contrôleur de domaine avec le compte administrateur. 

<img width="1000" height="469" alt="5" src="https://github.com/user-attachments/assets/828e099a-3dd9-4646-a95d-d63f0012aa49" />

Capture 06 : Accès au bureau du contrôleur de domaine après connexion. 


<img width="1000" height="481" alt="6" src="https://github.com/user-attachments/assets/0f76ef74-a2d0-4bc5-94ae-1877a2e06fc7" />

Capture 07 : Vérification de l’adresse 172.16.17.10, de la passerelle 172.16.17.1, des DNS locaux ::1 et 127.0.0.1 et des services DNS, NTDS et Netlogon en état Running. 

<img width="1000" height="484" alt="7" src="https://github.com/user-attachments/assets/5154dc07-f213-47be-b034-a3cd5a3ceca0" />

Capture 08 : hostname et ipconfig /all confirment le nom DC300157606, le suffixe du domaine et l’adresse statique 172.16.17.10/24. 

<img width="1000" height="473" alt="8" src="https://github.com/user-attachments/assets/8752ca8a-9fea-4f4e-963d-61324eec095d" />


Capture 09 : Écran de connexion de CLIENT01 avec le compte du domaine Etudiant1.


<img width="1000" height="483" alt="9" src="https://github.com/user-attachments/assets/09977f6a-1ffa-4a82-905b-27d0c43a7749" />


EXERCICE 1 — Vérifier le DNS du client (CLIENT01) ipconfig /all Get-
DnsClientServerAddress -InterfaceAlias “Ethernet” -AddressFamily IPv4. 



Capture 10 : CLIENT01 possède initialement l’adresse statique 172.16.17.20, le masque /24 et la passerelle 172.16.17.1. Son suffixe DNS correspond au domaine. 


<img width="1000" height="452" alt="10" src="https://github.com/user-attachments/assets/42a8ac6b-e86d-4be1-ad6a-4b878227cebb" />

Capture 11 : Le serveur DNS IPv4 de l’interface Ethernet est 172.16.17.10, soit le contrôleur de domaine.


<img width="1000" height="263" alt="11" src="https://github.com/user-attachments/assets/df67fa50-2b83-4b53-b93a-5b5f457c10ce" />



EXERCICE 2 — Résolution DNS (CLIENT01) Resolve-DnsName DC300157606.local 

Capture 12 : La résolution retourne un enregistrement A pour le domaine. L’adresse est coupée sur la capture initiale ; la capture 19 confirme ensuite 172.16.17.10.


<img width="1000" height="127" alt="12" src="https://github.com/user-attachments/assets/5fbb2151-43d4-43c0-8510-aeef528d82f4" />


EXERCICE 3 — Enregistrements SRV (CLIENT01) Resolve-DnsName _ldap._tcp.dc._msdcs.DC300157606.local -Type SRV | Format-List .

Capture 13 : L’enregistrement SRV retourne dc300157606.dc300157606.local, port LDAP 389, priorité 0, poids 100 et adresse IPv4 172.16.17.10.


<img width="1000" height="384" alt="13" src="https://github.com/user-attachments/assets/2f2a8992-088b-4dde-81ef-a4bd48b6b887" />



EXERCICE 4 — Localisation du contrôleur de domaine (CLIENT01) nltest /dsgetdc:DC300157606.local. 

Capture 14 : Le contrôleur de domaine est localisé à 172.16.17.10. La commande se termine avec succès.


<img width="1000" height="326" alt="14" src="https://github.com/user-attachments/assets/853211cc-0adb-476b-acf3-aac584215900" />



DÉMONSTRATION — Casser DNS (CLIENT01, administrateur) Set-DnsClientServerAddress -InterfaceAlias “Ethernet” -ServerAddresses 8.8.8.8 Clear-DnsClientCache Resolve-DnsName DC300157606.local Resolve-DnsName DC300157606.local -Server 8.8.8.8 -DnsOnly -NoHostsFile nltest /dsgetdc:DC300157606.local /force .

Capture 15 : Demande UAC pour ouvrir PowerShell avec les droits administrateur sur CLIENT01. 


<img width="1000" height="476" alt="15" src="https://github.com/user-attachments/assets/66aa6145-f7e3-4135-ad62-b90a76e3cdec" />

Capture 16 : PowerShell est ouvert en mode administrateur. 


<img width="1000" height="347" alt="16" src="https://github.com/user-attachments/assets/4fb5b870-1b3b-4e2e-96dc-fae25deffb29" />


Capture 17 : Le DNS est remplacé par 8.8.8.8 et la configuration est vérifiée. La résolution ordinaire retourne encore des réponses, mais le test DNS direct échoue. 


<img width="1000" height="452" alt="17" src="https://github.com/user-attachments/assets/f6f9688b-41c6-45fe-8dca-389f789ce146" />


Capture 18 : L’interrogation directe de Google DNS retourne DNS name does not exist. La résolution ordinaire avait initialement encore répondu ; sa cause exacte n’a pas été établie. La recherche forcée du contrôleur de domaine échoue avec l’erreur 1355 ERROR_NO_SUCH_DOMAIN.

RÉPARATION DNS (CLIENT01) Set-DnsClientServerAddress -InterfaceAlias “Ethernet” -ServerAddresses 172.16.17.10 Clear-DnsClientCache Resolve-DnsName DC300157606.local | Format-List nltest /dsgetdc:DC300157606.local /force 

<img width="1000" height="425" alt="18" src="https://github.com/user-attachments/assets/94505561-5bed-422e-92bd-a8b6e72264b1" />


Capture 19 : Après restauration du DNS interne, le domaine retourne l’adresse 172.16.17.10 et le contrôleur de domaine est de nouveau localisé.


<img width="1000" height="444" alt="19" src="https://github.com/user-attachments/assets/61937bc5-cea9-4411-a01c-3c7943a58f6a" />



EXERCICE 5 — Installer DHCP (DC300157606) Install-WindowsFeature DHCP -IncludeManagementTools Get-Service DHCPServer .


Capture 20 : Installation réussie (Success True), sans redémarrage requis. Le service DHCPServer est Running.


<img width="1000" height="442" alt="20" src="https://github.com/user-attachments/assets/afae3af5-2ac4-436b-a39d-1f9742956437" />



EXERCICE 6 — Autoriser DHCP dans Active Directory (DC300157606) Add-DhcpServerSecurityGroup Restart-Service DHCPServer Add-DhcpServerInDC -DnsName DC300157606.DC300157606.local -IPAddress 172.16.17.10 Get-DhcpServerInDC 

Capture 21 : Le serveur DHCP figure dans la liste des serveurs autorisés avec son nom DNS complet et son adresse 172.16.17.10. Les avertissements de démarrage sont temporaires.


<img width="1000" height="350" alt="21" src="https://github.com/user-attachments/assets/277f0e42-4575-435b-ac03-c7984bf81756" />




EXERCICE 7 — Créer une étendue DHCP (DC300157606) Get-DhcpServerv4Scope Add-DhcpServerv4Scope -Name “LAB” -StartRange 172.16.17.100 -EndRange 172.16.17.200 -SubnetMask 255.255.255.0 -State Active Get-DhcpServerv4Scope | Format-List .

Capture 22 : L’étendue LAB est active, couvre 101 adresses et possède une durée de bail de 8 jours. Les adresses fixes de la passerelle et du DC sont hors de la plage.


<img width="1000" height="436" alt="22" src="https://github.com/user-attachments/assets/927ba7b9-a782-4d39-a6cf-a58523ee1a93" />



EXERCICE 8 — Configurer les options DHCP (DC300157606) Set-DhcpServerv4OptionValue -Router 172.16.17.1 Set-DhcpServerv4OptionValue -DnsServer 172.16.17.10 Set-DhcpServerv4OptionValue -DnsDomain DC300157606.local Get-DhcpServerv4OptionValue .

Capture 23 : Les options 003 (passerelle), 006 (DNS) et 015 (nom du domaine) sont correctement configurées.


<img width="1000" height="287" alt="23" src="https://github.com/user-attachments/assets/c045e08f-c524-4fc1-bc3a-efcf12f997b4" />


EXERCICE 9 — Activer DHCP (CLIENT01) Set-NetIPInterface -InterfaceAlias “Ethernet” -AddressFamily IPv4 -Dhcp Enabled Set-DnsClientServerAddress -InterfaceAlias “Ethernet” -ResetServerAddresses ipconfig /renew .

Capture 24 : CLIENT01 reçoit automatiquement 172.16.17.100, le masque /24, la passerelle et le suffixe DNS du domaine.


<img width="1000" height="363" alt="24" src="https://github.com/user-attachments/assets/65b814e3-6e83-4c2c-be13-427e7c7dd89f" />



EXERCICE 10 — Vérifier la configuration reçue (CLIENT01) ipconfig /all Get-DnsClientServerAddress -InterfaceAlias “Ethernet” -AddressFamily IPv4 ipconfig /registerdns .

Capture 25 : DHCP est activé. L’adresse reçue est 172.16.17.100, le serveur DHCP est 172.16.17.10 et le bail dure huit jours. 


<img width="1000" height="446" alt="25" src="https://github.com/user-attachments/assets/2b428d2e-7715-4874-a7e7-576a95e429aa" />


Capture 26 : Le DNS reçu est 172.16.17.10. La demande d’enregistrement dynamique DNS est lancée.


<img width="1000" height="335" alt="26" src="https://github.com/user-attachments/assets/7d224690-32c2-4ad3-81ce-4dc64452d4af" />




EXERCICE 11 — Consulter les baux DHCP (DC300157606) Get-DhcpServerv4Lease -ScopeId 172.16.17.0 .

Capture 27 : Le bail de CLIENT01 est actif, avec l’adresse 172.16.17.100 et l’identifiant MAC 00-15-5d-ed-11-18. Le nom complet est confirmé dans la capture 30.


<img width="1000" height="295" alt="27" src="https://github.com/user-attachments/assets/96e692e1-b1a7-4b9f-823a-479fa3665a98" />



EXERCICE 12 — Vérifier DNS dynamique (DC300157606) Get-DnsServerResourceRecord -ZoneName DC300157606.local -Name CLIENT01 | Format-List .

Capture 28 : L’enregistrement A CLIENT01 contient 172.16.17.100. Le TTL est de 20 minutes et un horodatage est présent, ce qui est cohérent avec une mise à jour dynamique.


<img width="1000" height="365" alt="28" src="https://github.com/user-attachments/assets/fb926c8e-d60a-4cce-abe2-4880424203e1" />



EXERCICE 13 — Renouveler le bail Sur CLIENT01 : ipconfig /release ipconfig /renew ipconfig /all Sur DC300157606 : Get-DhcpServerv4Lease -ScopeId 172.16.17.0 | Format-List .

Capture 29 : CLIENT01 conserve l’adresse 172.16.17.100 après renouvellement ; les dates du bail sont actualisées. 

<img width="1000" height="460" alt="29" src="https://github.com/user-attachments/assets/c7ef8d3c-0792-41ec-a2cf-fc6b56336b50" />


Capture 30 : Le bail de CLIENT01.DC300157606.local est actif. DnsRR indique PTR et DnsRegistration indique Complete. Le serveur est 172.16.17.10. Le bail expire le 9 décembre 2026 à 18 h 40 min 12 s selon l’horloge du serveur.


<img width="1000" height="449" alt="30" src="https://github.com/user-attachments/assets/84f73d45-f339-4b6f-b7c0-a71fc4ad3402" />


RÉPONSES AUX QUESTIONS DU PROFESSEUR (20 questions, avec observation complémentaire à l’exercice 11) Exercice 3 1. Quel serveur est retourné ? DC300157606.DC300157606.local (172.16.17.10), port LDAP 389. 2. Pourquoi cet enregistrement est-il nécessaire ? Il permet aux clients de découvrir automatiquement le contrôleur de domaine et son service LDAP. 3. Que se passerait-il s’il était absent ? La découverte du contrôleur de domaine pourrait échouer, perturbant l’authentification, la jonction au domaine et les GPO.

Démonstration DNS 1. Pourquoi la recherche échoue-t-elle ? Le DNS public ne possède pas les enregistrements internes du domaine. 2. Pourquoi Google DNS ne connaît-il pas notre domaine ? DC300157606.local est une zone privée non publiée dans le DNS public. 3. Quel service AD dépend du DNS ? La découverte des contrôleurs de domaine par AD DS, nécessaire notamment à LDAP et Kerberos.


Exercice 11 1. Que voyez-vous ? Un bail DHCP actif pour CLIENT01, avec son adresse IP et son identifiant MAC. 2. Quelle adresse a été attribuée ? 172.16.17.100. 3. Quel est son nom DNS ? CLIENT01.DC300157606.local.


Exercice 12 1. Pourquoi CLIENT01 apparaît-il dans DNS ? Grâce aux mises à jour dynamiques qui associent son nom à son adresse IP. 2. Qui a créé cet enregistrement ? Le client Windows peut enregistrer son A et le serveur DHCP peut enregistrer le PTR selon la configuration. J’ai lancé ipconfig /registerdns sur CLIENT01 ; le bail indique PTR et Complete. Les captures ne permettent pas de prouver à elles seules l’identité exacte du créateur de l’enregistrement A. 3. Quel lien existe-t-il entre DHCP et DNS ? DHCP distribue les paramètres IP et DNS associe les noms aux adresses ; les mises à jour dynamiques permettent de maintenir cette association.


Exercice 13 Le bail a-t-il changé ? L’adresse IP est restée 172.16.17.100, mais les dates du bail ont été renouvelées. Le bail est toujours actif.



QUESTIONS DE RÉFLEXION — DNS 1. Pourquoi Active Directory dépend-il du DNS ? Pour localiser les contrôleurs de domaine et les services LDAP et Kerberos nécessaires à son fonctionnement. 2. Que contient la zone DNS du domaine ? Des enregistrements SOA, NS, A et SRV notamment, qui décrivent la zone, ses serveurs, ses machines et ses services. 3. Pourquoi les enregistrements SRV sont-ils importants ? Ils indiquent les serveurs et les ports fournissant les services du domaine. 4. Pourquoi 8.8.8.8 ne peut-il pas remplacer le DNS AD ? Il ne connaît pas les enregistrements privés du domaine, notamment les SRV nécessaires à sa découverte.



QUESTIONS DE RÉFLEXION — DHCP 1. Pourquoi DHCP simplifie-t-il l’administration ? Il centralise et automatise la configuration réseau des clients. 2. Quels paramètres peuvent être distribués ? Adresse IP, masque, passerelle, serveur DNS, suffixe DNS et durée du bail. 3. Quels problèmes DHCP permet-il d’éviter ? Il réduit les conflits d’adresses, les erreurs de saisie et le temps consacré à la configuration manuelle. 4. Quel est l’impact d’un mauvais DNS distribué par DHCP ? Les clients peuvent perdre la capacité de localiser le domaine et ses services, ce qui perturbe l’authentification et les GPO.



DIFFICULTÉS RENCONTRÉES ET SOLUTIONS - Identification du réseau : les vérifications sur le serveur parent et le DC ont confirmé le réseau 172.16.17.0/24. - Droits administrateur sur CLIENT01 : le compte Etudiant1 ne permettait pas directement de modifier DNS. L’ouverture de PowerShell avec des identifiants administrateur autorisés a résolu le problème. - Résolution DNS encore possible après changement : une interrogation directe de 8.8.8.8 avec -DnsOnly et -NoHostsFile a démontré l’absence de la zone privée ; nltest /force a confirmé l’échec de découverte du DC. - Le DNS interne a ensuite été restauré et les deux tests ont réussi.



CONCLUSION 

	Ce laboratoire m’a permis de comprendre l’interdépendance entre Active Directory, DNS et DHCP. J’ai vérifié la résolution du domaine et les enregistrements SRV, démontré les conséquences d’un DNS incorrect et rétabli le fonctionnement du domaine. J’ai installé et autorisé DHCP, créé une étendue et configuré les options réseau. CLIENT01 a reçu automatiquement l’adresse 172.16.17.100, a été enregistré dans DNS et a renouvelé son bail avec succès. Les résultats confirment le bon fonctionnement de l’infrastructure du laboratoire.



