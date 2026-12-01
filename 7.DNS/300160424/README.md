# DNS et DHCP dans Active Directory

**Étudiant :** Youcef Laziz  
**Matricule :** 300160424  
**Cours :** INF1084 – Administration Windows

## Objectif

Comprendre le rôle du DNS dans Active Directory et configurer DHCP pour distribuer automatiquement les paramètres réseau aux clients.

## Architecture du laboratoire

| Élément | Configuration |
|---|---|
| Serveur parent | SRV300160424 – 10.7.237.229 |
| Réseau privé | 172.16.28.0/24 |
| NAT | LABNAT |
| Passerelle | 172.16.28.1 |
| Contrôleur de domaine | DC300160424 |
| Domaine | DC300160424.local |
| IP du DC | 172.16.28.10 |
| Client | CLIENT01 |
| IP initiale du client | 172.16.28.20 |
| Plage DHCP | 172.16.28.100 à 172.16.28.200 |

Sur le serveur parent :

```powershell
Get-VM
Get-NetNat
```

Les deux machines virtuelles sont démarrées et le NAT est actif.

![Architecture Hyper-V et NAT](images/01.png)

## Exercice 1 – Vérifier la configuration DNS

**Machine :** CLIENT01

```powershell
ipconfig /all
```

Le client utilise une IP statique 172.16.28.20, le masque 255.255.255.0, la passerelle 172.16.28.1 et le DNS 172.16.28.10. DHCP est désactivé.

![Configuration initiale](images/02.png)

## Exercice 2 – Vérifier la résolution DNS

**Machine :** CLIENT01

```powershell
Resolve-DnsName DC300160424.local
```

Le domaine est résolu vers 172.16.28.10 grâce à un enregistrement A.

![Résolution DNS](images/03.png)

## Exercice 3 – Vérifier les enregistrements SRV

**Machine :** CLIENT01

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300160424.local -Type SRV
```

**Quel serveur est retourné ?** DC300160424.DC300160424.local (172.16.28.10).

**Pourquoi cet enregistrement est-il nécessaire ?** Il permet de localiser le contrôleur de domaine et le service LDAP.

**Que se passerait-il sans lui ?** La découverte du contrôleur de domaine pourrait échouer, ce qui perturberait la jonction au domaine, les nouvelles authentifications et les GPO.

![Enregistrement SRV](images/04.png)

## Exercice 4 – Localiser le contrôleur de domaine

**Machine :** CLIENT01

```powershell
nltest /dsgetdc:DC300160424.local
```

Le contrôleur de domaine est trouvé à 172.16.28.10. La commande réussit.

![Localisation du DC](images/05.png)

## Démonstration – Casser DNS

**Machine :** CLIENT01

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "8.8.8.8"
ipconfig /flushdns
Resolve-DnsName DC300160424.local
nltest /dsgetdc:DC300160424.local
```

La résolution DNS échoue avec le message « DNS name does not exist ». Google DNS ne connaît pas notre zone privée. La commande nltest réussit néanmoins, probablement grâce au cache de découverte du contrôleur de domaine. Les services de découverte AD, notamment LDAP et Kerberos, dépendent du DNS. Le test ne démontre donc pas un échec de nltest.

![Échec de résolution DNS](images/06.png)

![Résultat nltest sans force](images/07.png)

## Réparer DNS

**Machine :** CLIENT01

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "172.16.28.10"
ipconfig /flushdns
Resolve-DnsName DC300160424.local
nltest /dsgetdc:DC300160424.local
```

Après rétablissement du DNS interne, la résolution et la localisation du contrôleur de domaine réussissent.

![Réparation DNS](images/08.png)

## Exercice 5 – Installer DHCP

**Machine :** DC300160424

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

Installation réussie (Success : True), sans redémarrage nécessaire.

![Installation DHCP](images/09.png)

## Exercice 6 – Autoriser DHCP

**Machine :** DC300160424

```powershell
Add-DhcpServerInDC -DnsName DC300160424.DC300160424.local -IPAddress 172.16.28.10
Get-DhcpServerInDC
```

Le serveur était déjà autorisé. La commande de vérification confirme son autorisation dans Active Directory.

![Autorisation DHCP](images/10.png)

## Exercice 7 – Créer une plage DHCP

**Machine :** DC300160424

```powershell
Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.28.100 -EndRange 172.16.28.200 -SubnetMask 255.255.255.0
Get-DhcpServerv4Scope
```

La plage LAB est active sur le réseau 172.16.28.0/24.

![Plage DHCP](images/11.png)

## Exercice 8 – Configurer les options DHCP

**Machine :** DC300160424

```powershell
Set-DhcpServerv4OptionValue -Router 172.16.28.1
Set-DhcpServerv4OptionValue -DnsServer 172.16.28.10
Set-DhcpServerv4OptionValue -DnsDomain DC300160424.local
Get-DhcpServerv4OptionValue
```

Les options 003 (passerelle), 006 (DNS) et 015 (nom de domaine) sont configurées au niveau du serveur.

![Options DHCP](images/12.png)

## Exercice 9 – Activer DHCP sur CLIENT01

**Machine :** CLIENT01

```powershell
Set-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
ipconfig /renew
```

CLIENT01 reçoit automatiquement 172.16.28.100. La réinitialisation du DNS permet de recevoir également ce paramètre par DHCP. La faute de frappe hostnamehostname visible dans la capture a été corrigée.

![Activation DHCP](images/13.png)

## Exercice 10 – Vérifier la configuration reçue

**Machine :** CLIENT01

```powershell
ipconfig /all
```

| Paramètre | Valeur reçue |
|---|---|
| DHCP | Yes |
| IPv4 | 172.16.28.100 |
| Masque | 255.255.255.0 |
| Passerelle | 172.16.28.1 |
| Serveur DHCP | 172.16.28.10 |
| DNS | 172.16.28.10 |
| Domaine | DC300160424.local |
| Durée du bail | 8 jours |

![Configuration automatique](images/14.png)

## Exercice 11 – Vérifier les baux DHCP

**Machine :** DC300160424

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.28.0
```

**Que voyez-vous ?** Un bail actif pour CLIENT01, MAC 00-15-5D-ED-11-18.

**Adresse attribuée :** 172.16.28.100.

**Nom DNS :** CLIENT01.DC300160424.local (tronqué dans la liste, cohérent avec le suffixe DNS du client).

![Bail actif](images/15.png)

## Exercice 12 – Vérifier les enregistrements DNS dynamiques

**Machine :** DC300160424

```powershell
Get-DnsServerResourceRecord -ZoneName DC300160424.local
Get-DnsServerResourceRecord -ZoneName DC300160424.local -Name CLIENT01 | Format-List
```

CLIENT01 possède un enregistrement A avec l’adresse 172.16.28.100 et un TTL de 20 minutes.

**Pourquoi apparaît-il dans DNS ?** Grâce aux mises à jour dynamiques.

**Qui a créé cet enregistrement ?** Le client ou le serveur DHCP selon la configuration ; la capture ne permet pas de déterminer lequel.

**Quel lien existe entre DHCP et DNS ?** DHCP attribue l’adresse et les mises à jour DNS associent le nom du client à cette adresse.

![Zone DNS](images/16.png)

![Détail de CLIENT01](images/17.png)

## Exercice 13 – Réinitialiser CLIENT01

**Machine :** CLIENT01 puis DC300160424

```powershell
# Sur CLIENT01
ipconfig /release
ipconfig /renew
ipconfig /all
# Sur DC300160424
Get-DhcpServerv4Lease -ScopeId 172.16.28.0
```

**Le bail a-t-il changé ?** L’adresse est restée 172.16.28.100, mais l’heure d’obtention est passée de 10:03:07 à 10:13:04 et l’expiration a été actualisée. Le serveur confirme un bail actif. La capture client montre la configuration renouvelée, pas les deux commandes release et renew elles-mêmes.

![Configuration après renouvellement](images/18.png)

![Vérification finale du bail](images/19.png)

## Questions de réflexion

### DNS

**Pourquoi Active Directory dépend-il du DNS ?** Pour localiser les contrôleurs de domaine et les services nécessaires à l’authentification et aux GPO.

**Que contient la zone DNS du domaine ?** Des enregistrements A, NS, SOA et SRV, notamment pour LDAP et Kerberos.

**Pourquoi les enregistrements SRV sont-ils importants ?** Ils indiquent les serveurs qui fournissent les services du domaine.

**Pourquoi 8.8.8.8 ne peut-il pas remplacer le DNS Active Directory ?** Le DNS public ne connaît pas notre zone privée ni ses enregistrements SRV.

### DHCP

**Pourquoi DHCP simplifie-t-il l’administration réseau ?** Il centralise et automatise la configuration des clients.

**Quels paramètres peuvent être distribués automatiquement ?** L’adresse IP, le masque, la passerelle, les serveurs DNS et le suffixe DNS.

**Quels problèmes DHCP permet-il d’éviter ?** Il réduit les conflits IP et les erreurs de configuration manuelle.

**Quel est l’impact d’un mauvais DNS distribué par DHCP ?** Les clients risquent de ne plus localiser le domaine et ses services.

## Conclusion

Dans ce laboratoire, j’ai vérifié le fonctionnement du DNS et installé un serveur DHCP sur mon contrôleur de domaine. CLIENT01 est passé d’une adresse statique à une adresse automatique 172.16.28.100. J’ai également vérifié son bail DHCP et son enregistrement DNS dynamique. J’ai compris que le DNS est essentiel à la découverte des services Active Directory et que DHCP facilite la gestion des postes clients.

CLIENT01 était déjà membre du domaine avant le laboratoire. Une nouvelle jonction automatique au domaine n’a donc pas été réalisée séparément. DHCP ne joint pas à lui seul un ordinateur au domaine.

