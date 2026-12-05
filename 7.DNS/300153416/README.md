TP7 - Pourquoi DNS et DHCP sont indispensables a Active Directory

Etudiant : Khalil Rouabah (300153416)
Cours : INF1084 - Administration des services reseau
Serveur parent : SRV09 (10.7.237.210)
Domaine Active Directory : DC300153416.local

------------------------------------------------------------
OBJECTIFS DU LABORATOIRE
------------------------------------------------------------
- Comprendre le role central du service DNS dans Active Directory Domain Services (AD DS).
- Observer l impact direct d une mauvaise configuration DNS sur la localisation des controleurs de domaine.
- Installer, autoriser et configurer un serveur DHCP sous Windows Server.
- Automatiser l attribution des parametres reseau (IP, Masque, Passerelle, DNS, Suffixe DNS) aux postes clients.
- Verifier l enregistrement dynamique des hotes dans la zone DNS du domaine.

------------------------------------------------------------
PLAN D ADRESSAGE (300153416)
------------------------------------------------------------
Serveur parent : SRV09 (10.7.237.210)
Reseau prive : 172.16.9.0/24
Passerelle NAT : 172.16.9.1
Controleur de domaine : DC300153416
Adresse IP du DC : 172.16.9.10
Poste client : CLIENT01
Adresse IP initiale du client : 172.16.9.20 (puis DHCP : 172.16.9.100 - 172.16.9.200)
Domaine AD DS : DC300153416.local

------------------------------------------------------------
PARTIE 1 - ROLE ET DIAGNOSTIC DU DNS DANS ACTIVE DIRECTORY
------------------------------------------------------------

Exercice 1 - Verifier la configuration DNS sur CLIENT01
Commande :
ipconfig /all

Resultat attendu :
Le serveur DNS configure sur l interface reseau de CLIENT01 est 172.16.9.10.
Capture : images/ex01_ipconfig.png

Exercice 2 - Verifier la resolution DNS du domaine
Commande :
Resolve-DnsName DC300153416.local

Resultat attendu :
Name      : DC300153416.local
IPAddress : 172.16.9.10
Capture : images/ex02_resolve_dns.png

Exercice 3 - Verifier les enregistrements SRV d Active Directory
Commande :
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300153416.local -Type SRV

Capture : images/ex03_srv_record.png

Reponses aux questions :
1. Quel serveur est retourne ?
Le controleur de domaine DC300153416.DC300153416.local (172.16.9.10).

2. Pourquoi cet enregistrement est-il necessaire ?
Les enregistrements SRV permettent aux postes clients de localiser dynamiquement les services essentiels d Active Directory (LDAP, Kerberos, Global Catalog) et d identifier quel serveur heberge le role de controleur de domaine.

3. Que se passerait-il s il etait absent ?
Les clients seraient incapables de trouver le controleur de domaine pour l authentification Kerberos, la jonction au domaine, l ouverture de session ou l application des strategies de groupe (GPO).

Exercice 4 - Localiser un controleur de domaine avec nltest
Commande :
nltest /dsgetdc:DC300153416.local

Resultat attendu :
DC: \\DC300153416.DC300153416.local
Address: \\172.16.9.10
Capture : images/ex04_nltest.png

Demonstration : Casser puis reparer le DNS sur CLIENT01
1. Modification temporaire vers le DNS public 8.8.8.8 :
$nic = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
Set-DnsClientServerAddress -InterfaceAlias $nic.Name -ServerAddresses "8.8.8.8"
Resolve-DnsName DC300153416.local
nltest /dsgetdc:DC300153416.local
Capture : images/ex04b_dns_broken.png

Reponses aux questions :
1. Pourquoi la recherche echoue-t-elle ?
Parce que CLIENT01 interroge desormais le serveur 8.8.8.8 qui ne dispose ni de la zone DNS DC300153416.local ni de ses enregistrements SRV.

2. Pourquoi Google DNS ne connait-il pas votre domaine ?
DC300153416.local est une zone DNS privee interne hebergee uniquement sur notre reseau isole (172.16.9.0/24) et non publiee sur Internet.

3. Quel service AD depend du DNS ?
La localisation des controleurs de domaine (DC Locator), l authentification Kerberos, l annuaire LDAP, la replication AD et l application des GPO dependent directement du DNS.

2. Reparation du DNS vers 172.16.9.10 :
Set-DnsClientServerAddress -InterfaceAlias $nic.Name -ServerAddresses "172.16.9.10"
Resolve-DnsName DC300153416.local
nltest /dsgetdc:DC300153416.local
Capture : images/ex04c_dns_fixed.png

------------------------------------------------------------
PARTIE 2 - INSTALLATION ET CONFIGURATION DU SERVEUR DHCP
------------------------------------------------------------

Exercice 5 - Installer le role DHCP sur DC300153416
Commande :
Install-WindowsFeature DHCP -IncludeManagementTools
Capture : images/ex05_install_dhcp.png

Exercice 6 - Autoriser le serveur DHCP dans Active Directory
Commande :
Add-DhcpServerInDC -DnsName DC300153416.local -IPAddress 172.16.9.10
Capture : images/ex06_authorize_dhcp.png

Exercice 7 - Creer l etendue (plage) DHCP LAB
Commande :
Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.9.100 -EndRange 172.16.9.200 -SubnetMask 255.255.255.0
Capture : images/ex07_dhcp_scope.png

Exercice 8 - Configurer les options de l etendue DHCP
Commandes :
Set-DhcpServerv4OptionValue -Router 172.16.9.1
Set-DhcpServerv4OptionValue -DnsServer 172.16.9.10
Set-DhcpServerv4OptionValue -DnsDomain DC300153416.local
Capture : images/ex08_dhcp_options.png

Exercices 9 et 10 - Activer DHCP sur CLIENT01 et verifier la configuration recues
Commandes :
$nic = Get-NetAdapter | Where-Object { $_.Status -eq "Up" } | Select-Object -First 1
Set-NetIPInterface -InterfaceAlias $nic.Name -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias $nic.Name -ResetServerAddresses
ipconfig /renew
ipconfig /all

Configuration verifiee :
Adresse IPv4 : 172.16.9.100 (dans la plage 172.16.9.100 - 172.16.9.200)
Masque de sous-reseau : 255.255.255.0
Passerelle par defaut : 172.16.9.1
Serveur DNS : 172.16.9.10
Suffixe DNS : DC300153416.local
Capture : images/ex09_10_client_dhcp.png

Exercice 11 - Verifier les baux DHCP sur DC300153416
Commande :
Get-DhcpServerv4Lease -ScopeId 172.16.9.0
Capture : images/ex11_dhcp_leases.png

Reponses aux questions :
- Quelle adresse a ete attribuee a CLIENT01 ? 172.16.9.100
- Quel est son nom DNS ? CLIENT01.DC300153416.local

Exercice 12 - Verifier les enregistrements DNS dynamiques
Commande :
Get-DnsServerResourceRecord -ZoneName DC300153416.local
Capture : images/ex12_dynamic_dns.png

Reponses aux questions :
1. Pourquoi apparait-il dans DNS ?
Grace a la mise a jour dynamique DNS (Dynamic DNS), l enregistrement de type A de CLIENT01 est automatiquement cree et mis a jour avec sa nouvelle adresse IP attribuee par DHCP.

2. Qui a cree cet enregistrement ?
Le client DHCP (CLIENT01) et/ou le serveur DHCP lors de l attribution du bail IP dans la zone integree Active Directory DC300153416.local.

3. Quel lien existe-t-il entre DHCP et DNS ?
Lorsqu un client recoit une adresse IP dynamique via DHCP, le mecanisme DDNS met a jour automatiquement l enregistrement A (et PTR si configure) dans le serveur DNS afin que les autres machines du domaine puissent toujours resoudre le nom CLIENT01 malgre le changement d IP.

Exercice 13 - Liberer et renouveler le bail sur CLIENT01
Commandes sur CLIENT01 :
ipconfig /release
ipconfig /renew

Commande sur DC300153416 :
Get-DhcpServerv4Lease -ScopeId 172.16.9.0

Observation :
Apres ipconfig /release et ipconfig /renew, CLIENT01 obtient un bail renouvele (generalement la meme adresse 172.16.9.100 car le serveur DHCP conserve l association avec l adresse MAC tant que le bail est disponible) avec une nouvelle heure d expiration (LeaseExpiryTime).
Capture : images/ex13_release_renew.png

------------------------------------------------------------
QUESTIONS DE REFLEXION
------------------------------------------------------------

DNS :
1. Pourquoi Active Directory depend-il du DNS ?
Active Directory utilise le DNS comme service de localisation principal : sans DNS, aucun poste client ou serveur membre ne peut trouver les controleurs de domaine ni les services d authentification associes.

2. Que contient la zone DNS du domaine ?
Elle contient les enregistrements d hotes (A / AAAA), les alias (CNAME), les serveurs de noms (NS), le debut d autorite (SOA), ainsi que la hierarchie _msdcs regroupant les enregistrements SRV de localisation des services AD.

3. Pourquoi les enregistrements SRV sont-ils importants ?
Ils associent un service et un protocole (ex. _ldap._tcp, _kerberos._tcp) au nom d hote et au port du serveur qui les fournit, permettant la decouverte automatique des controleurs de domaine.

4. Pourquoi 8.8.8.8 ne peut-il pas remplacer votre DNS Active Directory ?
8.8.8.8 est un resolveur DNS public sur Internet : il ne connait pas les zones privees internes (.local) ni les enregistrements SRV propres a notre foret Active Directory.

DHCP :
1. Pourquoi DHCP simplifie-t-il l administration reseau ?
Il centralise la gestion de l adressage IP et evite de devoir configurer manuellement chaque poste client lors d un ajout, d un deplacement ou d un changement de serveur DNS/passerelle.

2. Quels parametres reseau peuvent etre distribues automatiquement ?
L adresse IPv4, le masque de sous-reseau, la passerelle par defaut (option 003), les serveurs DNS (option 006), le nom de domaine DNS (option 015) et la duree du bail.

3. Quels problemes DHCP permet-il d eviter ?
Il elimine les conflits d adresses IP statiques en double, les fautes de frappe sur le masque ou la passerelle, ainsi que les erreurs de saisie du serveur DNS.

4. Quel est l impact d un mauvais DNS distribue par DHCP ?
Tous les postes clients recevant ce mauvais DNS perdront l acces au domaine Active Directory (impossibilite d ouvrir une session, echec des GPO et perte d acces aux ressources partagees du domaine).

------------------------------------------------------------
CONCLUSION
------------------------------------------------------------
Une infrastructure Windows Server en entreprise repose sur l integration etroite de trois piliers :
- DHCP automatise la configuration reseau des clients et alimente le DNS via les mises a jour dynamiques.
- DNS assure la resolution des noms et permet aux clients de localiser les services d Active Directory via les enregistrements SRV.
- Active Directory (AD DS) centralise l authentification, les identites et les strategies de securite du domaine DC300153416.local.
  <img width="1200" height="896" alt="wow1" src="https://github.com/user-attachments/assets/67e46f54-81c1-48c0-ab32-0ccce9fd2e31" />
<img width="1200" height="896" alt="wow2" src="https://github.com/user-attachments/assets/59f37c7c-d8d8-473e-be0f-40cde2a4c78d" />

