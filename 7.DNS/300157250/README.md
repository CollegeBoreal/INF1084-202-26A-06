# 🌐 INF1084 — DNS et DHCP dans Active Directory

**Numéro étudiant :** 300157250  
**Date du laboratoire :** 3 décembre 2026

## 🎯 Objectif

Comprendre le rôle du DNS dans Active Directory, démontrer les conséquences d'un mauvais DNS, configurer un serveur DHCP et vérifier l'attribution automatique des paramètres réseau ainsi que les enregistrements DNS dynamiques.

## 🏗️ Architecture du laboratoire

| Élément | Configuration |
|---|---|
| Serveur parent Hyper-V | SRV01 |
| Réseau privé | `172.16.12.0/24` |
| Passerelle NAT prévue | `172.16.12.1` |
| Contrôleur de domaine | `DC300157250` |
| Nom DNS complet du DC | `DC300157250.DC300157250.local` |
| Adresse IP du DC | `172.16.12.10` |
| Domaine | `DC300157250.local` |
| Client | `CLIENT01` |
| Adresse initiale du client | `172.16.12.20` |
| Plage DHCP LAB | `172.16.12.100` à `172.16.12.200` |
| Masque | `255.255.255.0` |
| Durée du bail | 8 jours |

## 🧪 Exercice 1 — Vérifier la configuration DNS du client

**Machine : CLIENT01**

```powershell
ipconfig /all
```

Le client possède initialement l'adresse statique `172.16.12.20`, la passerelle `172.16.12.1` et le DNS `172.16.12.10`. DHCP est désactivé.

![Configuration DNS initiale](images/01-ipconfig.png)

## 🧪 Exercice 2 — Vérifier la résolution DNS

**Machine : CLIENT01**

```powershell
Resolve-DnsName DC300157250.local
```

**Résultat :** le domaine est résolu vers `172.16.12.10` (enregistrement A).

![Résolution DNS](images/02-resolution-dns.png)

## 🧪 Exercice 3 — Vérifier les enregistrements Active Directory

**Machine : CLIENT01**

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300157250.local -Type SRV
```

![Enregistrements SRV](images/03-enregistrement-srv.png)

**Quel serveur est retourné ?** Le serveur `DC300157250.DC300157250.local`, à l'adresse `172.16.12.10`, sur le port LDAP 389.

**Pourquoi cet enregistrement est-il nécessaire ?** Il permet aux clients de localiser automatiquement le contrôleur de domaine et son service LDAP.

**Que se passerait-il s'il était absent ?** Les clients pourraient ne plus localiser correctement le contrôleur de domaine, ce qui entraînerait des problèmes d'authentification, de jonction au domaine et d'application des GPO.

## 🧪 Exercice 4 — Localiser un contrôleur de domaine

**Machine : CLIENT01**

```powershell
nltest /dsgetdc:DC300157250.local
```

**Résultat :** le contrôleur `DC300157250.DC300157250.local` est localisé à l'adresse `172.16.12.10`. La commande se termine par `The command completed successfully`.

![Localisation du contrôleur de domaine](images/04-localisation-dc.png)

## 💥 Démonstration — Casser DNS

**Machine : CLIENT01 uniquement**

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 8.8.8.8
Clear-DnsClientCache
ipconfig /all
Resolve-DnsName DC300157250.local
nltest /dsgetdc:DC300157250.local
```

Les premières recherches ont encore réussi, possiblement grâce aux mécanismes de résolution locale et au cache de localisation. Pour vérifier directement le DNS public et forcer une nouvelle recherche du DC, j'ai utilisé :

```powershell
Resolve-DnsName DC300157250.local -Server 8.8.8.8 -DnsOnly -NoHostsFile
nltest /dsgetdc:DC300157250.local /force
```

**Résultat :** `DNS name does not exist` et `ERROR_NO_SUCH_DOMAIN` (1355).

![Échec DNS et localisation du DC](images/05-dns-casse.png)

**Pourquoi la recherche échoue-t-elle ?** Le DNS public ne possède pas les enregistrements de notre domaine privé.

**Pourquoi Google DNS ne connaît-il pas notre domaine ?** Les enregistrements de `DC300157250.local` sont hébergés sur le DNS interne et ne sont pas publiés sur Internet.

**Quel service AD dépend du DNS ?** AD DS dépend du DNS pour localiser les contrôleurs de domaine et les services tels que LDAP et Kerberos.

## 🛠️ Réparer DNS

**Machine : CLIENT01**

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 172.16.12.10
Clear-DnsClientCache
Resolve-DnsName DC300157250.local
nltest /dsgetdc:DC300157250.local /force
```

**Résultat :** la résolution DNS et la localisation du contrôleur de domaine fonctionnent de nouveau.

![DNS réparé](images/06-dns-repare.png)

## 🧪 Exercice 5 — Installer DHCP

**Machine : DC300157250**

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
Get-WindowsFeature DHCP
```

L'installation a réussi (`Success: True`) sans redémarrage. La capture de vérification affiche `Installed`.

![Installation DHCP](images/07-installation-dhcp.png)

## 🧪 Exercice 6 — Autoriser le serveur DHCP

**Machine : DC300157250**

```powershell
Add-DhcpServerInDC -DnsName DC300157250.DC300157250.local -IPAddress 172.16.12.10
Get-DhcpServerInDC
```

**Résultat :** le serveur DHCP est autorisé dans Active Directory. Le nom DNS complet du serveur est utilisé pour l'autorisation.

![Autorisation DHCP](images/08-autorisation-dhcp.png)

## 🧪 Exercice 7 — Créer une plage DHCP

**Machine : DC300157250**

```powershell
Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.12.100 -EndRange 172.16.12.200 -SubnetMask 255.255.255.0
Get-DhcpServerv4Scope
```

**Résultat :** la plage LAB est active, comprend 101 adresses et utilise un bail de 8 jours.

![Plage DHCP](images/09-plage-dhcp.png)

## 🧪 Exercice 8 — Configurer les options DHCP

**Machine : DC300157250**

```powershell
Set-DhcpServerv4OptionValue -Router 172.16.12.1
Set-DhcpServerv4OptionValue -DnsServer 172.16.12.10
Set-DhcpServerv4OptionValue -DnsDomain DC300157250.local
Get-DhcpServerv4OptionValue
```

| Option | Paramètre | Valeur |
|---|---|---|
| 3 | Router | `172.16.12.1` |
| 6 | DNS Servers | `172.16.12.10` |
| 15 | DNS Domain Name | `DC300157250.local` |

![Options DHCP](images/10-options-dhcp.png)

## 🧪 Exercice 9 — Activer DHCP sur CLIENT01

**Machine : CLIENT01**

```powershell
Set-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
ipconfig /renew
Get-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4
```

Le DNS manuel est également réinitialisé afin de recevoir les paramètres automatiquement. CLIENT01 obtient l'adresse `172.16.12.100` et la vérification affiche `Dhcp: Enabled`.

![Activation DHCP](images/11-activation-dhcp.png)

## 🧪 Exercice 10 — Vérifier la configuration reçue

**Machine : CLIENT01**

```powershell
ipconfig /all
```

| Paramètre | Valeur obtenue |
|---|---|
| DHCP Enabled | Yes |
| Adresse IPv4 | `172.16.12.100` |
| Masque | `255.255.255.0` |
| Passerelle | `172.16.12.1` |
| Serveur DHCP | `172.16.12.10` |
| Serveur DNS | `172.16.12.10` |
| Suffixe DNS | `DC300157250.local` |

![Configuration reçue par DHCP](images/12-configuration-dhcp.png)

## 🧪 Exercice 11 — Vérifier les baux DHCP

**Machine : DC300157250**

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.12.0 | Format-List
```

![Bail DHCP](images/13-baux-dhcp.png)

**Que voyez-vous ?** Un bail actif pour CLIENT01 avec son identifiant client, son nom DNS, son adresse IP et sa date d'expiration.

**Quelle adresse a été attribuée à CLIENT01 ?** `172.16.12.100`.

**Quel est son nom DNS ?** `CLIENT01.DC300157250.local`.

## 🧪 Exercice 12 — Vérifier les enregistrements DNS dynamiques

**Machine : DC300157250**

```powershell
Get-DnsServerResourceRecord -ZoneName DC300157250.local
```

**Résultat :** l'enregistrement A de CLIENT01 pointe vers `172.16.12.100`, avec un TTL de 20 minutes.

![Enregistrements DNS dynamiques](images/14-dns-dynamique.png)

**Pourquoi apparaît-il dans DNS ?** La mise à jour dynamique DNS permet d'associer le nom du client à son adresse IP.

**Qui a créé cet enregistrement ?** Le client Windows ou le serveur DHCP selon les paramètres de mise à jour dynamique. Le bail affiche `DnsRR: PTR` et `DnsRegistration: Complete`, mais les captures ne permettent pas d'identifier avec certitude le créateur de l'enregistrement A.

**Quel lien existe-t-il entre DHCP et DNS ?** DHCP attribue les adresses IP et DNS associe ces adresses aux noms d'hôtes. Les deux services peuvent collaborer pour maintenir ces informations à jour.

## 🧪 Exercice 13 — Réinitialiser CLIENT01

**Machine : CLIENT01**

```powershell
ipconfig /release
ipconfig /renew
```

![Libération et renouvellement IP](images/15-renouvellement-client.png)

**Machine : DC300157250**

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.12.0 | Format-List
```

![Bail renouvelé](images/16-renouvellement-bail.png)

| Paramètre | Avant | Après |
|---|---|---|
| Adresse IP | `172.16.12.100` | `172.16.12.100` |
| État | Active | Active |
| Expiration (heure du DC) | 11 décembre 2026, 23:28:03 | 11 décembre 2026, 23:55:59 |

**Le bail a-t-il changé ?** Oui, son heure d'expiration a été actualisée. L'adresse IP est restée identique, car le serveur DHCP peut réattribuer la même adresse au même client.

## 🎓 Questions de réflexion

### DNS

**1. Pourquoi Active Directory dépend-il du DNS ?**  
Pour localiser les contrôleurs de domaine et les services nécessaires à l'authentification et à l'application des GPO.

**2. Que contient la zone DNS du domaine ?**  
Des enregistrements A, NS, SOA et SRV, notamment ceux permettant de localiser les ordinateurs et les services AD.

**3. Pourquoi les enregistrements SRV sont-ils importants ?**  
Ils permettent de trouver automatiquement les contrôleurs de domaine et les services LDAP et Kerberos.

**4. Pourquoi 8.8.8.8 ne peut-il pas remplacer notre DNS Active Directory ?**  
Il s'agit d'un DNS public qui ne possède pas les enregistrements de notre domaine privé.

### DHCP

**5. Pourquoi DHCP simplifie-t-il l'administration réseau ?**  
Il distribue automatiquement les paramètres réseau sans configuration manuelle de chaque ordinateur.

**6. Quels paramètres peuvent être distribués automatiquement ?**  
L'adresse IP, le masque, la passerelle, les serveurs DNS et le nom de domaine.

**7. Quels problèmes DHCP permet-il d'éviter ?**  
Il réduit les conflits d'adresses, les erreurs de configuration et le temps consacré à la configuration manuelle.

**8. Quel est l'impact d'un mauvais DNS distribué par DHCP ?**  
Les clients risquent de ne plus localiser le contrôleur de domaine, ce qui peut perturber l'authentification, la résolution DNS et l'application des GPO.

## 🏆 Conclusion

Ce laboratoire m'a permis de comprendre la relation entre Active Directory, DNS et DHCP. J'ai démontré les conséquences d'un mauvais DNS, rétabli la résolution interne, installé et autorisé DHCP, créé une plage d'adresses et vérifié les options distribuées. CLIENT01 reçoit automatiquement l'adresse `172.16.12.100`, utilise le DNS interne `172.16.12.10` et possède un enregistrement DNS dynamique. Le renouvellement du bail a également été confirmé.

Les 13 exercices sont documentés. La passerelle est distribuée par DHCP, mais le fonctionnement du NAT n'a pas été testé dans ce laboratoire. La jonction automatique de nouveaux clients au domaine n'a pas fait l'objet d'un exercice distinct ni d'une vérification spécifique dans les captures.
