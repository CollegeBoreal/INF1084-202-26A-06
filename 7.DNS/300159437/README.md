🌐 Laboratoire — Pourquoi DNS et DHCP sont indispensables à Active Directory

Collège Boréal — Techniques des systèmes informatiques
Identifiant étudiant : 300159437
Environnement : Windows Server 2022 / Hyper-V (virtualisation imbriquée)

📑 Sommaire
Objectif
Architecture du laboratoire
Partie 1 — DNS
Partie 2 — DHCP
Questions de réflexion
Difficultés rencontrées
Conclusion
🎯 Objectif

Ce laboratoire montre :

pourquoi Active Directory dépend entièrement du DNS ;
ce qui se passe quand le DNS d'un client est mal configuré ;
comment installer et configurer un serveur DHCP sur le contrôleur de domaine ;
comment DHCP distribue automatiquement l'adresse IP, la passerelle et le DNS aux clients ;
comment le client est enregistré automatiquement dans le DNS (mise à jour dynamique).
🏗️ Architecture du laboratoire
Élément	Configuration
🖥️ Serveur parent (hôte Hyper-V)	SRV300159437
🌐 Réseau privé	172.16.22.0/24
🚪 Passerelle NAT	172.16.22.1
🏢 Contrôleur de domaine (VM)	DC300159437
📍 IP du DC	172.16.22.10
💻 Client (VM)	CLIENT01
📍 IP du client au départ (fixe)	172.16.22.20
🌲 Domaine	DC300159437.local (nom NetBIOS : LAB300159437)
📦 Plage DHCP	172.16.22.100 → 172.16.22.200
                 SRV300159437 (hôte Hyper-V)
                 passerelle NAT 172.16.22.1
                            │
              ┌─────────────┴─────────────┐
              │                           │
      DC300159437                     CLIENT01
      172.16.22.10                    DHCP → 172.16.22.100
      AD DS + DNS + DHCP              membre du domaine
Partie 1 — DNS
🤔 Pourquoi Active Directory a besoin du DNS

Quand un poste ouvre une session dans le domaine, il doit trouver :

le contrôleur de domaine ;
le service Kerberos (authentification) ;
le service LDAP (annuaire) ;
les stratégies de groupe (GPO).

Windows trouve tous ces services grâce au DNS. Le contrôleur de domaine publie dans sa zone DNS des enregistrements spéciaux de type SRV, par exemple _ldap._tcp.dc._msdcs.DC300159437.local. Le client interroge ces enregistrements pour savoir quel serveur offre quel service.

Sans DNS, le client ne sait pas où se trouve le domaine : il ne peut ni joindre le domaine, ni ouvrir une session, ni appliquer les GPO.

🧪 Exercice 1 — Vérifier la configuration DNS du client

Sur CLIENT01 :

powershell
ipconfig /all

Résultat : le serveur DNS configuré sur CLIENT01 est 172.16.22.10, c'est-à-dire le contrôleur de domaine. C'est indispensable : un client d'un domaine doit toujours utiliser le DNS d'Active Directory.

🧪 Exercice 2 — Vérifier la résolution DNS
powershell
Resolve-DnsName DC300159437.local

Résultat : le nom de domaine DC300159437.local est résolu en 172.16.22.10. Le client sait donc où se trouve le domaine.

🧪 Exercice 3 — Vérifier les enregistrements Active Directory
powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300159437.local -Type SRV

Quel serveur est retourné ? Le contrôleur de domaine DC300159437.DC300159437.local, sur le port 389 (LDAP).

Pourquoi cet enregistrement est-il nécessaire ? C'est grâce à lui qu'un client trouve automatiquement un contrôleur de domaine qui offre le service LDAP, sans connaître son nom ni son adresse à l'avance.

Que se passerait-il s'il était absent ? Le client ne trouverait aucun contrôleur de domaine. Il serait impossible de joindre le domaine, d'ouvrir une session ou d'appliquer les GPO.

🧪 Exercice 4 — Localiser un contrôleur de domaine
powershell
nltest /dsgetdc:DC300159437.local

Résultat : nltest trouve le contrôleur de domaine à l'adresse \\172.16.22.10, et la commande se termine avec The command completed successfully. C'est exactement la recherche que fait Windows lors d'une ouverture de session.

💥 Démonstration — Casser le DNS

On remplace temporairement le DNS du client par celui de Google :

powershell
$IF = (Get-NetAdapter | Where-Object Status -eq "Up").Name
Set-DnsClientServerAddress -InterfaceAlias $IF -ServerAddresses 8.8.8.8
Clear-DnsClientCache
Resolve-DnsName DC300159437.local
nltest /dsgetdc:DC300159437.local /force

Résultat : Resolve-DnsName échoue, car le nom n'existe pas sur Google DNS.

Observation : sans l'option /force, nltest a encore trouvé le contrôleur de domaine. Le service Netlogon garde en cache l'emplacement du DC trouvé récemment. Avec /force, le client doit refaire une vraie recherche DNS, et celle-ci échoue.

Pourquoi la recherche échoue-t-elle ? Le client interroge 8.8.8.8, qui ne connaît pas la zone DC300159437.local.

Pourquoi Google DNS ne connaît-il pas votre domaine ? La zone DC300159437.local existe uniquement sur notre contrôleur de domaine. Un domaine en .local est privé : il n'est jamais publié sur Internet.

Quel service AD dépend du DNS ? La localisation des contrôleurs de domaine (enregistrements SRV), et donc Kerberos, LDAP, l'application des GPO et la jonction au domaine.

✅ Réparer le DNS
powershell
Set-DnsClientServerAddress -InterfaceAlias $IF -ServerAddresses 172.16.22.10
Clear-DnsClientCache
Resolve-DnsName DC300159437.local
nltest /dsgetdc:DC300159437.local

Résultat : dès que le client utilise de nouveau le DNS du DC, la résolution fonctionne et le contrôleur de domaine est retrouvé.

Partie 2 — DHCP
🚪 Pourquoi DHCP est important

Sans DHCP, chaque machine doit être configurée à la main : adresse IP, masque, passerelle et DNS. Pour 100 ordinateurs, cela fait 100 configurations manuelles, avec des risques de conflits d'adresses IP, de mauvais DNS, de mauvaise passerelle et d'erreurs humaines. DHCP centralise toute cette configuration sur un seul serveur et la distribue automatiquement.

🧪 Exercice 5 — Installer DHCP

Sur DC300159437 :

powershell
Install-WindowsFeature DHCP -IncludeManagementTools

Exercice 5 - Installation DHCP

Explication de la capture :

Success : True : l'installation a réussi.
Restart Needed : No : aucun redémarrage n'est nécessaire.
Feature Result : deux composants ont été installés, le rôle DHCP Server et les outils d'administration DHCP Server Tools (console et commandes PowerShell).
🧪 Exercice 6 — Autoriser le serveur DHCP
powershell
Add-DhcpServerSecurityGroup
Restart-Service DHCPServer
Add-DhcpServerInDC -DnsName DC300159437.DC300159437.local -IPAddress 172.16.22.10
Get-DhcpServerInDC

Exercice 6 - Autorisation

Explication de la capture :

Add-DhcpServerSecurityGroup crée les groupes de sécurité locaux DHCP Administrators et DHCP Users. Le service est ensuite redémarré pour qu'il en tienne compte : c'est le sens des messages jaunes Waiting for service… to start.
Add-DhcpServerInDC autorise le serveur DHCP dans Active Directory.
Get-DhcpServerInDC affiche la liste des serveurs autorisés : on y voit dc300159437.dc300159437.local avec l'adresse 172.16.22.10.

Pourquoi autoriser le serveur ? Dans un domaine, un serveur DHCP Windows non autorisé refuse de distribuer des adresses. Cette autorisation empêche qu'un serveur DHCP installé par erreur (ou malveillant) perturbe le réseau.

🧪 Exercice 7 — Créer une plage DHCP
powershell
Add-DhcpServerv4Scope -Name LAB -StartRange 172.16.22.100 -EndRange 172.16.22.200 -SubnetMask 255.255.255.0 -State Active
Get-DhcpServerv4Scope | fl

Exercice 7 - Plage

Explication de la capture :

Champ	Valeur	Signification
ScopeId	172.16.22.0	Le réseau couvert par l'étendue
Name	LAB	Le nom de l'étendue
StartRange / EndRange	172.16.22.100 → 172.16.22.200	Les 101 adresses que le serveur peut distribuer
SubnetMask	255.255.255.0	Le masque donné aux clients (/24)
LeaseDuration	8.00:00:00	La durée du bail : 8 jours
State	Active	L'étendue distribue des adresses

Les adresses fixes du réseau (.1 pour la passerelle, .10 pour le DC) sont en dehors de la plage. Le serveur ne peut donc pas les attribuer à un client par erreur.

🧪 Exercice 8 — Configurer les options DHCP
powershell
Set-DhcpServerv4OptionValue -Router 172.16.22.1 -DnsServer 172.16.22.10 -DnsDomain DC300159437.local
Get-DhcpServerv4OptionValue | ft -a

Exercice 8 - Options

Explication de la capture :

Option	Nom	Valeur	Rôle
003	Router	172.16.22.1	La passerelle par défaut, pour sortir du réseau
006	DNS Servers	172.16.22.10	Le serveur DNS, le DC, indispensable pour trouver le domaine
015	DNS Domain Name	DC300159437.local	Le suffixe DNS ajouté au nom des clients

Ces options sont définies au niveau du serveur : elles s'appliquent à toutes les étendues. L'option 006 est la plus importante pour Active Directory : si elle pointait vers un mauvais DNS, aucun client ne trouverait le domaine (voir la démonstration de la partie 1).

🧪 Exercice 9 — Activer DHCP sur CLIENT01

Avant d'activer DHCP, il faut retirer l'adresse IP fixe, la passerelle et le DNS manuels. Sinon, le client garde son ancienne configuration.

powershell
Remove-NetIPAddress -InterfaceAlias Ethernet -AddressFamily IPv4 -Confirm:$false
Remove-NetRoute -InterfaceAlias Ethernet -DestinationPrefix 0.0.0.0/0 -Confirm:$false
Set-NetIPInterface -InterfaceAlias Ethernet -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ResetServerAddresses
ipconfig /renew
ipconfig /registerdns

Exercice 9 - CLIENT01 en DHCP

Explication de la capture :

Remove-NetIPAddress et Remove-NetRoute suppriment l'ancienne adresse fixe 172.16.22.20 et la passerelle saisie à la main.
Set-NetIPInterface -Dhcp Enabled active le mode DHCP sur la carte réseau.
Set-DnsClientServerAddress -ResetServerAddresses efface le DNS manuel : le client utilisera celui fourni par DHCP.
ipconfig /renew demande une adresse au serveur DHCP. CLIENT01 reçoit 172.16.22.100, la première adresse de la plage, avec le masque 255.255.255.0, la passerelle 172.16.22.1 et le suffixe DNS DC300159437.local (option 015).
ipconfig /registerdns force l'enregistrement du client dans le DNS. Le message confirme que l'enregistrement a été lancé.
🧪 Exercice 10 — Vérifier la configuration reçue
powershell
ipconfig /all | findstr /i "Host DHCP IPv4 Subnet Gateway Servers Lease"

Exercice 10 - Configuration reçue

Explication de la capture :

Ligne	Valeur	Ce que ça prouve
Host Name	CLIENT01	C'est bien le client
DHCP Enabled	Yes	La configuration n'est plus manuelle
IPv4 Address	172.16.22.100 (Preferred)	Adresse reçue de la plage LAB
Subnet Mask	255.255.255.0	Masque reçu de l'étendue
Lease Obtained / Expires	30 nov. → 8 déc. 2026	Bail de 8 jours, comme configuré
Default Gateway	172.16.22.1	Option 003 reçue
DHCP Server	172.16.22.10	C'est bien notre DC qui a répondu
DNS Servers	172.16.22.10	Option 006 reçue : le client utilise le DNS d'AD

Tous les paramètres réseau ont été reçus automatiquement, sans aucune saisie manuelle.

🧪 Exercice 11 — Vérifier les baux DHCP

Sur DC300159437 :

powershell
Get-DhcpServerv4Lease -ScopeId 172.16.22.0 | ft IPAddress,HostName,ClientId,AddressState,LeaseExpiryTime -a

Exercice 11 - Baux

Que voyez-vous ? Le serveur DHCP garde la trace de chaque adresse qu'il a attribuée. On voit un seul bail, celui de CLIENT01 :

Champ	Valeur	Signification
IPAddress	172.16.22.100	L'adresse attribuée
HostName	CLIENT01.DC300159437.local	Le nom complet du client
ClientId	00-15-5d-ed-11-18	L'adresse MAC de la carte réseau de CLIENT01
AddressState	Active	Le bail est en cours
LeaseExpiryTime	8 déc. 2026	La date d'expiration du bail

Quelle adresse a été attribuée à CLIENT01 ? 172.16.22.100.

Quel est son nom DNS ? CLIENT01.DC300159437.local.

🧪 Exercice 12 — Vérifier les enregistrements DNS dynamiques
powershell
Get-DnsServerResourceRecord -ZoneName DC300159437.local -Name CLIENT01 | ft HostName,RecordType,Timestamp,TimeToLive,@{n="IP";e={$_.RecordData.IPv4Address}} -a

Exercice 12 - DNS dynamique

Explication de la capture :

La zone DC300159437.local contient un enregistrement A (nom → adresse IPv4) : CLIENT01 → 172.16.22.100. C'est bien la nouvelle adresse donnée par DHCP, et plus l'ancienne adresse fixe.
L'enregistrement possède un horodatage (Timestamp). C'est la preuve qu'il a été créé dynamiquement : un enregistrement créé à la main n'a pas d'horodatage. Cet horodatage sert aussi au nettoyage automatique des enregistrements périmés.
Le TTL de 20 minutes indique combien de temps les autres machines peuvent garder cette réponse en cache.

Pourquoi CLIENT01 apparaît-il dans le DNS ? Grâce à la mise à jour dynamique du DNS : quand le client reçoit son adresse, il l'enregistre automatiquement dans la zone du domaine.

Qui a créé cet enregistrement ? Le client Windows lui-même. Comme il est membre du domaine, il fait une mise à jour sécurisée de son enregistrement A auprès du DNS d'Active Directory. Le serveur DHCP peut aussi créer l'enregistrement inverse (PTR).

Quel lien existe-t-il entre DHCP et DNS ? DHCP attribue l'adresse au client, puis cette adresse est enregistrée automatiquement dans le DNS. Même si l'adresse d'un poste change, son nom pointe toujours vers la bonne adresse IP, sans intervention de l'administrateur.

🧪 Exercice 13 — Réinitialiser CLIENT01

Sur CLIENT01 :

powershell
ipconfig /release
ipconfig /renew
ipconfig /all | findstr /i "IPv4 Lease"

Exercice 13 - Release / Renew

Explication de la capture :

ipconfig /release rend l'adresse au serveur DHCP : le client n'a plus d'adresse.
ipconfig /renew demande une nouvelle adresse : le client reçoit de nouveau 172.16.22.100.
Les dates du bail ont changé : le bail a été obtenu de nouveau, et son expiration est repoussée de 8 jours à partir de ce moment.

Le bail a-t-il changé ? L'adresse n'a pas changé, mais le bail a été renouvelé (nouvelles dates). Le serveur DHCP reconnaît le client grâce à son adresse MAC (00-15-5d-ed-11-18) et lui redonne la même adresse, puisqu'elle est encore libre. Côté serveur, Get-DhcpServerv4Lease affiche la nouvelle date d'expiration : la capture de l'exercice 11 a été prise après ce renouvellement.

🎓 Questions de réflexion
DNS

Pourquoi Active Directory dépend-il du DNS ? Les clients localisent les contrôleurs de domaine, Kerberos et LDAP grâce aux enregistrements SRV du DNS. Sans DNS, aucun service AD n'est accessible.

Que contient la zone DNS du domaine ? Un enregistrement SOA, des enregistrements NS, des enregistrements A pour les serveurs et les postes (par exemple CLIENT01 → 172.16.22.100), des enregistrements SRV (_ldap, _kerberos, _gc) et la zone _msdcs.

Pourquoi les enregistrements SRV sont-ils importants ? Ils indiquent quel serveur offre quel service (LDAP, Kerberos, catalogue global) et sur quel port. C'est grâce à eux qu'un client trouve automatiquement un contrôleur de domaine.

Pourquoi 8.8.8.8 ne peut-il pas remplacer votre DNS Active Directory ? Google DNS ne connaît que les domaines publics d'Internet. Il ne possède ni la zone privée DC300159437.local, ni ses enregistrements SRV.

DHCP

Pourquoi DHCP simplifie-t-il l'administration réseau ? La configuration réseau est centralisée sur un seul serveur et distribuée automatiquement. Il n'y a plus d'intervention à faire poste par poste : dans ce lab, CLIENT01 a reçu toute sa configuration avec un simple ipconfig /renew.

Quels paramètres réseau peuvent être distribués automatiquement ? L'adresse IP, le masque de sous-réseau, la passerelle (option 003), les serveurs DNS (option 006), le nom de domaine (option 015) et la durée du bail.

Quels problèmes DHCP permet-il d'éviter ? Les conflits d'adresses IP, les erreurs de saisie (mauvais DNS, mauvaise passerelle) et la perte de temps.

Quel est l'impact d'un mauvais DNS distribué par DHCP ? Tous les postes reçoivent la même erreur en même temps. Plus aucun ne trouve le contrôleur de domaine : jonction au domaine, ouverture de session et GPO échouent sur tout le réseau. C'est la panne de la démonstration de la partie 1, mais sur tous les postes à la fois.

🛠️ Difficultés rencontrées
Cache Netlogon : pendant la démonstration, nltest trouvait encore le DC malgré le DNS 8.8.8.8. L'option /force a été nécessaire pour forcer une nouvelle recherche DNS.
DHCP installé sur la mauvaise machine : le rôle DHCP a d'abord été installé sur CLIENT01 au lieu du contrôleur de domaine. Les commandes suivantes renvoyaient l'erreur ResourceUnavailable. Le rôle a été désinstallé de CLIENT01 (Uninstall-WindowsFeature DHCP), puis installé sur DC300159437.
Passage en DHCP : la commande Set-NetIPInterface -Dhcp Enabled seule ne suffit pas. Il faut d'abord supprimer l'adresse IP fixe et la route par défaut, puis réinitialiser les DNS manuels. Sinon, le client garde son ancienne configuration.
🏆 Conclusion

Une infrastructure Microsoft repose sur trois services qui dépendent les uns des autres :

        Active Directory   → authentification, utilisateurs, groupes, GPO
               ▲
              DNS          → localisation des DC, résolution de noms, enregistrements SRV
               ▲
             DHCP          → adresses IP, DNS et passerelle distribués automatiquement

Ce laboratoire l'a montré concrètement :

avec un mauvais DNS (8.8.8.8), le client ne trouve plus le domaine ;
avec DHCP, CLIENT01 a reçu automatiquement son adresse (172.16.22.100), sa passerelle et le bon DNS ;
grâce à la mise à jour dynamique, CLIENT01 a été enregistré automatiquement dans le DNS d'Active Directory.

Sans DNS, Active Directory ne fonctionne pas. Sans DHCP, l'administration devient manuelle. Avec AD DS, DNS et DHCP ensemble, on obtient une infrastructure Windows complète, comme dans la majorité des entreprises.
