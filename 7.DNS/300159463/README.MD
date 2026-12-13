
Projet 7 – DNS et DHCP dans Active Directory

INF1084 – Collège Boréal | Étudiant : 300159463

Objectif : comprendre le rôle du DNS dans Active Directory et automatiser la configuration réseau de CLIENT01 avec DHCP.
Architecture
Élément	Configuration
Serveur parent	SRV300159463 – 10.7.237.224
Réseau privé	172.16.23.0/24
Passerelle NAT	172.16.23.1
Contrôleur de domaine / DNS / DHCP	DC300159463 – 172.16.23.10
Domaine	DC300159463.local
Client	CLIENT01 – 172.16.23.100 (DHCP)
Plage DHCP	172.16.23.100 à 172.16.23.200
1. Vérification de la configuration DNS

Sur CLIENT01, j’ai vérifié la configuration statique initiale. Le DNS pointe vers le contrôleur de domaine (172.16.23.10).

ipconfig /all


Configuration initiale de CLIENT01
Configuration initiale de CLIENT01
2. Résolution DNS du domaine

La résolution du domaine retourne 172.16.23.10. Le DNS interne fonctionne.

Resolve-DnsName DC300159463.local

Résolution du domaine
Résolution du domaine
3. Localisation du contrôleur de domaine

La commande retourne le contrôleur de domaine et son adresse 172.16.23.10. Les indicateurs LDAP et KDC sont présents.

nltest /dsgetdc:DC300159463.local

Localisation réussie du contrôleur
Localisation réussie du contrôleur
4. Installation du rôle DHCP

Sur DC300159463, j’ai installé le rôle DHCP et ses outils. Le résultat Success est True.

Install-WindowsFeature DHCP -IncludeManagementTools

Installation réussie de DHCP
Installation réussie de DHCP
5. Autorisation et configuration DHCP

J’ai autorisé le serveur DHCP dans Active Directory, créé la plage LAB et configuré les options réseau. La plage est active, de 172.16.23.100 à 172.16.23.200, avec une durée de bail de huit jours.

Add-DhcpServerInDC
Add-DhcpServerv4Scope -Name LAB -StartRange 172.16.23.100 -EndRange 172.16.23.200 -SubnetMask 255.255.255.0
Set-DhcpServerv4OptionValue -Router 172.16.23.1 -DnsServer 172.16.23.10 -DnsDomain DC300159463.local
Get-DhcpServerv4Scope

Plage DHCP active et options configurées
Plage DHCP active et options configurées
6. Attribution automatique sur CLIENT01

J’ai activé DHCP sur la carte Ethernet et renouvelé l’adresse. CLIENT01 a reçu 172.16.23.100, le masque 255.255.255.0 et la passerelle 172.16.23.1. Le DNS et le serveur DHCP sont à 172.16.23.10.

Set-NetIPInterface -InterfaceAlias Ethernet -AddressFamily IPv4 -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ResetServerAddresses
ipconfig /renew
ipconfig /all

Adresse automatique reçue
Adresse automatique reçue
7. Vérification des baux et du DNS

Sur le contrôleur de domaine, le bail de CLIENT01 est actif. La zone DNS contient les enregistrements SRV de LDAP et Kerberos. CLIENT01 n’apparaissait pas encore dans la zone.

Get-DhcpServerv4Lease -ScopeId 172.16.23.0
Get-DnsServerResourceRecord -ZoneName DC300159463.local

Bail actif et enregistrements DNS
Bail actif et enregistrements DNS
8. Intégration de CLIENT01 au domaine

La vérification initiale a retourné False. J’ai donc joint CLIENT01 au domaine avec les identifiants de l’administrateur du domaine. Après redémarrage, le résultat True confirme l’intégration.

(Get-WmiObject Win32_ComputerSystem).PartOfDomain
Add-Computer -DomainName DC300159463.local -Credential Administrator@DC300159463.local -Restart
# Après redémarrage :
(Get-WmiObject Win32_ComputerSystem).PartOfDomain

Avant intégration : False
Avant intégration : False
Après intégration : True
Après intégration : True
9. Vérification finale du DNS dynamique

Après l’intégration, j’ai demandé l’enregistrement DNS sur CLIENT01, puis vérifié la zone sur le serveur. L’enregistrement A de CLIENT01 apparaît avec l’adresse 172.16.23.100 et un TTL de 20 minutes.

# Sur CLIENT01
ipconfig /registerdns
# Sur DC300159463
Get-DnsServerResourceRecord -ZoneName DC300159463.local -Name CLIENT01

Enregistrement DNS dynamique réussi
Enregistrement DNS dynamique réussi
Conclusion

Active Directory utilise DNS pour localiser les contrôleurs de domaine et les services LDAP et Kerberos. DHCP distribue automatiquement les adresses IP, le masque, la passerelle et le DNS, ce qui réduit les erreurs de configuration. Un DNS public ne connaît pas la zone privée du domaine. Le client a reçu un bail DHCP, rejoint le domaine et enregistré son adresse dans DNS.
Limites du laboratoire

Version courte : la démonstration de panne DNS avec 8.8.8.8, la requête SRV dédiée depuis le client et le test final de libération/renouvellement du bail n’ont pas été documentés comme réalisés. L’intégration au domaine a été effectuée manuellement avec Add-Computer, et non automatiquement par DHCP. Les commandes présentées décrivent la procédure utilisée ou sa forme explicite ; les captures montrent les résultats réellement obtenus.
