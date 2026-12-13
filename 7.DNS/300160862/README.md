TP07 – DNS et DHCP avec Active Directory
Nom et prénom : Yamna Cherif
Matricule : 300160862
Cours : INF1084 – Administration Windows
Dossier : 7.DNS
État du laboratoire : procédure préparée. Les commandes DHCP et les tests sur CLIENT01 n’ont pas encore été exécutés. Les résultats présentés ci-dessous sont les résultats attendus et non des résultats observés.

Objectif
Ce laboratoire explique pourquoi Active Directory dépend du DNS et comment DHCP simplifie la configuration des postes clients. La procédure permet de vérifier les enregistrements DNS du domaine, de démontrer les conséquences d’un mauvais serveur DNS, puis de préparer un serveur DHCP capable de distribuer automatiquement les paramètres réseau.
Architecture personnalisée
Élément	Configuration
Serveur parent	10.7.237.232
Réseau privé	172.16.31.0/24
Passerelle NAT	172.16.31.1
Contrôleur de domaine	DC300160862
Adresse du contrôleur	172.16.31.10
Serveur DNS	172.16.31.10
Client	CLIENT01
Adresse statique initiale du client	172.16.31.20
Domaine Active Directory	DC300160862.local
Plage DHCP prévue	172.16.31.100 à 172.16.31.200


```mermaid
flowchart TD
    H[Serveur hôte\n10.7.237.232] --> N[LAB + NAT\n172.16.31.0/24]
    N --> D[DC300160862\n172.16.31.10\nAD DS + DNS + DHCP]
    N --> C[CLIENT01\nAdresse fournie par DHCP]
```
Pourquoi Active Directory utilise DNS
Active Directory utilise DNS pour permettre aux postes clients de localiser :
- le contrôleur de domaine;
- le service LDAP;
- le service Kerberos;
- les stratégies de groupe;
- les autres ressources du domaine.
Les enregistrements SRV, comme _ldap._tcp.dc._msdcs, indiquent aux clients quel serveur fournit les services Active Directory. Un DNS public comme 8.8.8.8 ne connaît pas la zone privée DC300160862.local.
Exercice 1 – Vérifier la configuration DNS de CLIENT01
Commande à exécuter sur CLIENT01 :
ipconfig /all

Get-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -AddressFamily IPv4
Résultat attendu :
Serveur DNS : 172.16.31.10
Exercice 2 – Vérifier la résolution DNS
Resolve-DnsName DC300160862.local
Résultat attendu : le domaine doit être résolu vers le contrôleur de domaine 172.16.31.10.
Exercice 3 – Vérifier les enregistrements SRV
Resolve-DnsName `
    "_ldap._tcp.dc._msdcs.DC300160862.local" `
    -Type SRV
Résultat attendu :
- serveur retourné : DC300160862.DC300160862.local;
- port LDAP : 389;
- l’enregistrement permet aux clients de localiser automatiquement le contrôleur de domaine.
Sans cet enregistrement, la découverte automatique du contrôleur de domaine échouerait.
Exercice 4 – Localiser le contrôleur de domaine
nltest /dsgetdc:DC300160862.local
Résultat attendu :
DC      : \\DC300160862.DC300160862.local
Address : \\172.16.31.10
Démonstration – Casser temporairement DNS
Sur CLIENT01 :
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 8.8.8.8

Clear-DnsClientCache

Resolve-DnsName DC300160862.local `
    -Server 8.8.8.8 `
    -DnsOnly `
    -NoHostsFile

nltest /dsgetdc:DC300160862.local /force
Résultat attendu : Google DNS ne connaît pas le domaine privé. La résolution du domaine et la localisation du contrôleur doivent échouer.
Réparer DNS
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 172.16.31.10

Clear-DnsClientCache

Resolve-DnsName DC300160862.local
nltest /dsgetdc:DC300160862.local /force
Résultat attendu : le domaine est de nouveau résolu et le contrôleur est localisé.
Pourquoi utiliser DHCP
Sans DHCP, chaque ordinateur doit recevoir manuellement une adresse IP, un masque, une passerelle et un serveur DNS. Cette méthode augmente les risques de conflits d’adresses, de mauvais DNS et d’erreurs humaines.

DHCP permet de distribuer automatiquement :
- l’adresse IP;
- le masque de sous-réseau;
- la passerelle;
- le serveur DNS;
- le suffixe DNS du domaine.
Exercice 5 – Installer le rôle DHCP
Commande à exécuter sur DC300160862 :
Install-WindowsFeature DHCP -IncludeManagementTools
Vérification prévue :
Get-WindowsFeature DHCP
Exercice 6 – Autoriser le serveur DHCP
Add-DhcpServerInDC `
    -DnsName "DC300160862.DC300160862.local" `
    -IPAddress 172.16.31.10

Get-DhcpServerInDC
Exercice 7 – Créer la plage DHCP
Add-DhcpServerv4Scope `
    -Name "LAB" `
    -StartRange 172.16.31.100 `
    -EndRange 172.16.31.200 `
    -SubnetMask 255.255.255.0 `
    -State Active
Vérification prévue :
Get-DhcpServerv4Scope
Exercice 8 – Configurer les options DHCP
Set-DhcpServerv4OptionValue `
    -ScopeId 172.16.31.0 `
    -Router 172.16.31.1 `
    -DnsServer 172.16.31.10 `
    -DnsDomain "DC300160862.local"
Configuration des mises à jour DNS dynamiques :
Set-DhcpServerv4DnsSetting `
    -ComputerName "DC300160862" `
    -DynamicUpdates Always `
    -DeleteDnsRRonLeaseExpiry $true
Vérification prévue :
Get-DhcpServerv4OptionValue -ScopeId 172.16.31.0
Get-DhcpServerv4DnsSetting -ComputerName "DC300160862"
Exercice 9 – Activer DHCP sur CLIENT01
Commandes à exécuter dans PowerShell administrateur sur CLIENT01 :
$interface = "Ethernet"

Get-NetIPAddress `
    -InterfaceAlias $interface `
    -AddressFamily IPv4 `
    -ErrorAction SilentlyContinue |
Where-Object PrefixOrigin -eq "Manual" |
Remove-NetIPAddress -Confirm:$false

Get-NetRoute `
    -InterfaceAlias $interface `
    -DestinationPrefix "0.0.0.0/0" `
    -ErrorAction SilentlyContinue |
Remove-NetRoute -Confirm:$false

Set-NetIPInterface `
    -InterfaceAlias $interface `
    -AddressFamily IPv4 `
    -Dhcp Enabled

Set-DnsClientServerAddress `
    -InterfaceAlias $interface `
    -ResetServerAddresses

ipconfig /release
ipconfig /renew
Exercice 10 – Vérifier les paramètres reçus
ipconfig /all
Get-NetIPConfiguration -InterfaceAlias "Ethernet"
Résultat attendu :
Adresse IP : entre 172.16.31.100 et 172.16.31.200
Passerelle : 172.16.31.1
DNS        : 172.16.31.10
Exercice 11 – Vérifier les baux DHCP
Commande à exécuter sur le contrôleur de domaine :
Get-DhcpServerv4Lease `
    -ScopeId 172.16.31.0 |
Format-Table IPAddress,HostName,AddressState,LeaseExpiryTime -AutoSize
Résultat attendu : un bail actif associé à CLIENT01.
Exercice 12 – Vérifier l’enregistrement DNS dynamique
Get-DnsServerResourceRecord `
    -ZoneName "DC300160862.local" |
Where-Object HostName -eq "CLIENT01"
CLIENT01 doit apparaître parce que le client ou le serveur DHCP enregistre dynamiquement son nom et son adresse dans la zone DNS du domaine.
Exercice 13 – Renouveler le bail
Sur CLIENT01 :
ipconfig /release
ipconfig /renew
ipconfig /all
Sur le contrôleur de domaine :
Get-DhcpServerv4Lease -ScopeId 172.16.31.0
Réponses aux questions de réflexion
DNS
1. Pourquoi Active Directory dépend-il du DNS ?
   DNS permet aux clients de localiser les contrôleurs de domaine et les services LDAP et Kerberos.
2. Que contient la zone DNS du domaine ?
   Elle contient notamment des enregistrements A, PTR et SRV liés aux ordinateurs et services Active Directory.
3. Pourquoi les enregistrements SRV sont-ils importants ?
   Ils indiquent quels serveurs offrent LDAP, Kerberos et les autres services nécessaires au domaine.
4. Pourquoi 8.8.8.8 ne remplace-t-il pas le DNS Active Directory ?
   Google DNS ne contient pas la zone privée DC300160862.local ni ses enregistrements SRV.
DHCP
1. Pourquoi DHCP simplifie-t-il l’administration ?
   Il configure automatiquement les postes depuis un point central.
2. Quels paramètres peut-il distribuer ?
   Une adresse IP, un masque, une passerelle, un DNS et un suffixe de domaine.
3. Quels problèmes permet-il d’éviter ?
   Les conflits d’adresses, les erreurs de saisie et les mauvaises configurations DNS ou de passerelle.
4. Quel est l’impact d’un mauvais DNS distribué par DHCP ?
   Les clients peuvent perdre la résolution du domaine, l’authentification et l’application des GPO.
Captures à ajouter après l’exécution
- Configuration DNS initiale de CLIENT01.
- Résolution du domaine.
- Résultat de la requête SRV.
- Résultat de nltest.
- Échec avec 8.8.8.8.
- Réparation du DNS.
- Installation et autorisation du rôle DHCP.
- Création de la plage et des options.
- Adresse reçue par CLIENT01.
- Bail DHCP de CLIENT01.
- Enregistrement DNS dynamique de CLIENT01.
État d’avancement
Partie	État
Documentation et commandes personnalisées	✅ Préparées
Tests DNS sur CLIENT01	⏳ Non exécutés
Démonstration DNS incorrect	⏳ Non exécutée
Installation DHCP	⏳ Non exécutée
Création de la plage DHCP	⏳ Non exécutée
Passage de CLIENT01 en DHCP	⏳ Non exécuté
Vérification du bail et du DNS dynamique	⏳ Non exécutée


Conclusion
Cette documentation présente la procédure prévue pour démontrer le rôle essentiel du DNS dans Active Directory et l’intérêt de DHCP pour automatiser la configuration réseau. Les commandes ont été adaptées au réseau 172.16.31.0/24 et au domaine DC300160862.local. Les manipulations et les résultats devront être validés lorsque CLIENT01 sera installé et joint au domaine.
