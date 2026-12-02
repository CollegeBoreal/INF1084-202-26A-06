# Laboratoire 7 — Pourquoi DNS et DHCP sont indispensables à Active Directory

**Cours :** INF1084 — Administration Windows  
**Établissement :** Collège Boréal  
**Numéro étudiant :** 300153405  
**Numéro dans la liste de participation :** 8  
**Date de réalisation :** 2 décembre 2026  
**Environnement :** Windows Server 2022, Hyper-V, PowerShell, AD DS, DNS et DHCP

## 🎯 Objectif du laboratoire

Dans ce laboratoire, je reprends l'infrastructure Active Directory que j'ai créée dans le [laboratoire 6 — Hyper-V imbriqué](../../6.Nested/300153405/README.md). Je vérifie d'abord le rôle du DNS dans la localisation du contrôleur de domaine, puis je provoque volontairement une mauvaise configuration DNS et je la corrige. Ensuite, j'installe et configure DHCP pour distribuer automatiquement les paramètres réseau à CLIENT01. Enfin, je vérifie les baux DHCP et la mise à jour dynamique du DNS.

CLIENT01 est déjà membre du domaine depuis le laboratoire 6 : je conserve cette jonction et je ne recrée pas le domaine ni les machines virtuelles.

## 🏗️ Architecture du laboratoire

Mon numéro dans la [liste de participation](../.scripts/Participation.md) est **8**. J'utilise donc le réseau privé `172.16.8.0/24`.

| Élément | Configuration |
|---|---|
| Serveur parent Hyper-V | `SRV300153405` |
| Commutateur virtuel interne | `LAB` |
| Réseau privé | `172.16.8.0/24` |
| Masque de sous-réseau | `255.255.255.0` |
| Passerelle NAT | `172.16.8.1` |
| Contrôleur de domaine | `DC300153405` |
| Adresse statique du DC | `172.16.8.10` |
| Serveur DNS | `172.16.8.10` |
| Serveur DHCP (installé dans ce laboratoire) | `172.16.8.10` |
| Domaine Active Directory | `DC300153405.local` |
| Nom NetBIOS du domaine | `DOM300153405` |
| FQDN du contrôleur de domaine | `dc300153405.dc300153405.local` |
| Machine cliente | `CLIENT01` |
| Adresse initiale du client (statique) | `172.16.8.20` |
| Étendue DHCP | `LAB` : `172.16.8.100` à `172.16.8.200` |
| Adresse finale du client (DHCP) | `172.16.8.100` |

```text
SRV300153405 — Hyper-V
        │
        │ LABNAT — passerelle 172.16.8.1
        │
   LAB — 172.16.8.0/24
        │
        ├── DC300153405 — 172.16.8.10 (statique)
        │   AD DS + DNS + DHCP
        │
        └── CLIENT01
            Avant : 172.16.8.20 (statique)
            Après : 172.16.8.100 (DHCP)
```

J'exécute les commandes dans Windows PowerShell en mode administrateur, sur la machine indiquée dans chaque exercice. Les captures ci-dessous montrent les résultats obtenus dans mon environnement.

## Partie 1 — DNS et Active Directory

### Pourquoi Active Directory a besoin du DNS

Active Directory utilise DNS pour permettre aux postes clients de localiser les contrôleurs de domaine et leurs services, notamment LDAP et Kerberos. Les enregistrements A associent les noms aux adresses IPv4, tandis que les enregistrements SRV indiquent où se trouvent les services du domaine. Un DNS mal configuré peut empêcher la découverte du contrôleur de domaine, l'authentification en ligne, la jonction au domaine et l'application des GPO.

## 🧪 Exercice 1 — Vérifier la configuration DNS du client

**Machine :** `CLIENT01`.

Je vérifie mon identité, le nom de la machine et sa configuration réseau initiale.

```powershell
whoami
hostname
ipconfig /all
```

| Paramètre | Résultat obtenu |
|---|---|
| Compte | `dom300153405\administrator` |
| Host Name | `CLIENT01` |
| Primary DNS Suffix | `DC300153405.local` |
| DHCP Enabled | `No` |
| IPv4 Address | `172.16.8.20` |
| Subnet Mask | `255.255.255.0` |
| Default Gateway | `172.16.8.1` |
| DNS Servers | `172.16.8.10` |

Le client possède encore son adresse statique du laboratoire 6 et utilise bien le DNS interne du contrôleur de domaine.

![Capture 01 — Configuration DNS initiale de CLIENT01](images/01-configuration-dns-client.png)

## 🧪 Exercice 2 — Vérifier la résolution DNS

**Machine :** `CLIENT01`.

```powershell
Resolve-DnsName DC300153405.local
```

| Name | Type | TTL | Section | IPAddress |
|---|---|---:|---|---|
| `DC300153405.local` | A | 600 s | Answer | `172.16.8.10` |

La résolution réussit : le nom du domaine renvoie l'adresse IPv4 de mon contrôleur de domaine. Cela confirme que la résolution DNS interne fonctionne.

![Capture 02 — Résolution DNS du domaine](images/02-resolution-dns.png)

## 🧪 Exercice 3 — Vérifier les enregistrements Active Directory

**Machine :** `CLIENT01`.

```powershell
Resolve-DnsName `
    _ldap._tcp.dc._msdcs.DC300153405.local `
    -Type SRV
```

| Paramètre | Résultat obtenu |
|---|---|
| Type | `SRV` |
| NameTarget | `dc300153405.dc300153405.local` |
| Priority | `0` |
| Weight | `100` |
| Port | `389` (LDAP) |
| TTL du SRV | `600` secondes |
| Adresse IPv4 (enregistrement A supplémentaire) | `172.16.8.10` |

![Capture 03 — Enregistrement SRV LDAP](images/03-enregistrement-srv.png)

### Questions

**1. Quel serveur est retourné ?**

Mon contrôleur de domaine `dc300153405.dc300153405.local`, dont l'adresse IPv4 est `172.16.8.10`.

**2. Pourquoi cet enregistrement est-il nécessaire ?**

Il permet à CLIENT01 de découvrir un contrôleur de domaine qui fournit le service LDAP sur le port 389, sans devoir connaître à l'avance son adresse IP.

**3. Que se passerait-il s'il était absent ?**

La découverte du contrôleur de domaine par DNS pourrait échouer. Cela pourrait empêcher la jonction au domaine et perturber l'authentification ainsi que l'application des stratégies de groupe.

## 🧪 Exercice 4 — Localiser un contrôleur de domaine

**Machine :** `CLIENT01`.

```powershell
nltest /dsgetdc:DC300153405.local
```

| Paramètre | Résultat obtenu |
|---|---|
| DC | `\\DC300153405.DC300153405.local` |
| Address | `\\172.16.8.10` |
| Dom Name | `DC300153405.local` |
| Forest Name | `DC300153405.local` |
| DC Site Name | `Default-First-Site-Name` |
| Résultat | `The command completed successfully` |

Les indicateurs retournés comprennent notamment `LDAP`, `KDC`, `GC`, `DNS_DC` et `DNS_DOMAIN`. CLIENT01 parvient à localiser mon contrôleur de domaine.

![Capture 04 — Localisation du contrôleur de domaine](images/04-localisation-controleur-domaine.png)

## 💥 Démonstration — Casser DNS

**Machine :** `CLIENT01` uniquement.

Pour démontrer la dépendance d'Active Directory au DNS interne, je remplace temporairement le serveur DNS de CLIENT01 par le DNS public `8.8.8.8`.

```powershell
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 8.8.8.8

Resolve-DnsName DC300153405.local
nltest /dsgetdc:DC300153405.local
```

Lors du premier essai, les deux commandes réussissent encore. La résolution renvoie une adresse IPv6 locale et l'adresse IPv4 `172.16.8.10` avec un TTL de 60 secondes. La localisation du DC réussit également. Un cache ou un mécanisme de résolution locale peut expliquer ces résultats ; cette capture ne permet pas de déterminer précisément lequel a été utilisé. Elle ne prouve pas que le DNS public connaît mon domaine.

![Capture 05 — DNS public et premiers tests](images/05-dns-public-premiers-tests.png)

Je vérifie le DNS configuré, je vide le cache DNS du client et j'interroge explicitement le serveur public, sans utiliser le fichier Hosts ni les autres protocoles de résolution de noms.

```powershell
Get-DnsClientServerAddress -InterfaceAlias "Ethernet"
ipconfig /flushdns
Resolve-DnsName DC300153405.local -Server 8.8.8.8 -DnsOnly -NoHostsFile
```

Le DNS IPv4 configuré est bien `8.8.8.8`. Le cache est vidé avec succès, puis la requête DNS échoue avec `DNS_ERROR_RCODE_NAME_ERROR` et le message `DNS name does not exist`.

![Capture 06 — Vérification du DNS public et échec de résolution](images/06-echec-resolution-dns-public.png)

Je répète le test et je force ensuite une nouvelle découverte du contrôleur de domaine, au lieu de réutiliser une localisation mise en cache.

```powershell
ipconfig /flushdns
Resolve-DnsName DC300153405.local -Server 8.8.8.8 -DnsOnly -NoHostsFile
nltest /dsgetdc:DC300153405.local /force
```

| Test | Résultat obtenu |
|---|---|
| Résolution DNS explicite | `DNS name does not exist` |
| Découverte forcée du DC | `1355 0x54b ERROR_NO_SUCH_DOMAIN` |

La panne attendue est maintenant reproduite : CLIENT01 ne peut plus découvrir le contrôleur de domaine par la configuration DNS publique utilisée dans ce test.

![Capture 07 — Échec de localisation forcée du contrôleur de domaine](images/07-echec-localisation-dc.png)

### Questions

**1. Pourquoi la recherche échoue-t-elle ?**

Le client interroge un DNS public qui ne possède pas les enregistrements internes nécessaires pour résoudre mon domaine et découvrir son contrôleur de domaine.

**2. Pourquoi Google DNS ne connaît-il pas votre domaine ?**

`DC300153405.local` est une zone DNS privée de mon laboratoire. Elle est hébergée par mon serveur DNS interne et n'est pas publiée dans le DNS public.

**3. Quel service AD dépend du DNS ?**

AD DS dépend du DNS pour la découverte des contrôleurs de domaine et des services tels que LDAP et Kerberos. La localisation de ces services est nécessaire au fonctionnement normal de l'authentification et de l'accès aux ressources du domaine.

## ✅ Réparer DNS

**Machine :** `CLIENT01`.

Je restaure le DNS interne, je vide le cache et je relance les tests.

```powershell
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 172.16.8.10

ipconfig /flushdns
Resolve-DnsName DC300153405.local
nltest /dsgetdc:DC300153405.local
```

La résolution retourne de nouveau l'enregistrement A `172.16.8.10` avec un TTL de 600 secondes. La commande `nltest` retrouve le contrôleur de domaine et se termine avec succès. J'ai rétabli la configuration DNS correcte avant de poursuivre le laboratoire.

![Capture 08 — Rétablissement du DNS interne](images/08-reparation-dns.png)

## Partie 2 — Installation et configuration de DHCP

### Pourquoi DHCP est-il important ?

Avant l'installation de DHCP, je dois saisir manuellement l'adresse IP, le masque, la passerelle et le DNS de chaque poste. Sur un réseau comportant de nombreux ordinateurs, cette méthode augmente les risques d'erreur et de conflit d'adresses. DHCP centralise l'attribution des adresses et la distribution des paramètres réseau, ce qui simplifie l'administration des clients.

## 🧪 Exercice 5 — Installer DHCP

**Machine :** `DC300153405`.

J'installe le rôle DHCP et ses outils d'administration sur le contrôleur de domaine, qui conserve son adresse statique `172.16.8.10`.

```powershell
Install-WindowsFeature `
    DHCP `
    -IncludeManagementTools
```

| Paramètre | Résultat obtenu |
|---|---|
| Success | `True` |
| Restart Needed | `No` |
| Exit Code | `Success` |
| Feature Result | `DHCP Server`, `DHCP Server Tools` |

L'installation réussit sans redémarrage.

![Capture 09 — Installation du rôle DHCP](images/09-installation-dhcp.png)

## 🧪 Exercice 6 — Autoriser le serveur DHCP

**Machine :** `DC300153405`.

J'autorise mon serveur DHCP dans Active Directory en utilisant le nom DNS complet du contrôleur de domaine, puis je vérifie son autorisation.

```powershell
Add-DhcpServerInDC `
    -DnsName DC300153405.DC300153405.local `
    -IPAddress 172.16.8.10

Get-DhcpServerInDC
```

| IPAddress | DnsName |
|---|---|
| `172.16.8.10` | `dc300153405.dc300153405.local` |

Le serveur apparaît dans la liste des serveurs DHCP autorisés dans Active Directory. Cette autorisation permet au serveur DHCP Windows de fonctionner dans le domaine.

![Capture 10 — Autorisation du serveur DHCP](images/10-autorisation-dhcp.png)

## 🧪 Exercice 7 — Créer une plage DHCP

**Machine :** `DC300153405`.

Je crée une étendue IPv4 nommée `LAB` pour mon réseau privé.

```powershell
Add-DhcpServerv4Scope `
    -Name "LAB" `
    -StartRange 172.16.8.100 `
    -EndRange 172.16.8.200 `
    -SubnetMask 255.255.255.0

Get-DhcpServerv4Scope
```

| Paramètre | Résultat obtenu |
|---|---|
| ScopeId | `172.16.8.0` |
| Name | `LAB` |
| SubnetMask | `255.255.255.0` |
| State | `Active` |
| StartRange | `172.16.8.100` |
| EndRange | `172.16.8.200` |
| LeaseDuration | `8.00:00:00` (8 jours) |

La plage contient 101 adresses IPv4. Elle ne comprend ni la passerelle `172.16.8.1`, ni le contrôleur de domaine `172.16.8.10`, ni l'ancienne adresse statique du client `172.16.8.20`. Je conserve la durée de bail par défaut.

![Capture 11 — Création et vérification de l'étendue DHCP](images/11-creation-plage-dhcp.png)

## 🧪 Exercice 8 — Configurer les options DHCP

**Machine :** `DC300153405`.

Je configure les trois options DHCP au niveau du serveur afin que les clients reçoivent automatiquement la passerelle, le DNS et le nom de domaine.

```powershell
Set-DhcpServerv4OptionValue `
    -Router 172.16.8.1

Set-DhcpServerv4OptionValue `
    -DnsServer 172.16.8.10

Set-DhcpServerv4OptionValue `
    -DnsDomain DC300153405.local

Get-DhcpServerv4OptionValue
```

| OptionId | Name | Valeur obtenue |
|---|---|---|
| 003 | Router | `172.16.8.1` |
| 006 | DNS Servers | `172.16.8.10` |
| 015 | DNS Domain Name | `DC300153405.local` |

Les trois options sont correctement configurées. En particulier, je distribue le DNS interne du domaine et non le DNS public utilisé dans la démonstration précédente.

![Capture 12 — Configuration des options DHCP](images/12-options-dhcp.png)

## 🧪 Exercice 9 — Activer DHCP sur CLIENT01

**Machine :** `CLIENT01`.

Je passe l'interface Ethernet du client en configuration IPv4 automatique. Je réinitialise également les adresses DNS configurées manuellement pour que le client reçoive celles distribuées par DHCP.

```powershell
Set-NetIPInterface `
    -InterfaceAlias "Ethernet" `
    -AddressFamily IPv4 `
    -Dhcp Enabled

Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ResetServerAddresses

ipconfig /renew
```

| Paramètre | Avant | Après |
|---|---|---|
| Adresse IPv4 | `172.16.8.20` | `172.16.8.100` |
| Masque | `255.255.255.0` | `255.255.255.0` |
| Passerelle | `172.16.8.1` | `172.16.8.1` |
| Suffixe DNS de connexion | Aucun | `DC300153405.local` |

CLIENT01 reçoit la première adresse de mon étendue DHCP. Je n'ai pas eu besoin de supprimer manuellement l'ancienne adresse statique. Le contrôleur de domaine conserve son adresse statique.

![Capture 13 — Activation de DHCP et renouvellement sur CLIENT01](images/13-activation-dhcp-client.png)

## 🧪 Exercice 10 — Vérifier la configuration reçue

**Machine :** `CLIENT01`.

```powershell
ipconfig /all
```

| Paramètre | Résultat obtenu |
|---|---|
| Host Name | `CLIENT01` |
| DHCP Enabled | `Yes` |
| IPv4 Address | `172.16.8.100` (Preferred) |
| Subnet Mask | `255.255.255.0` |
| Default Gateway | `172.16.8.1` |
| DHCP Server | `172.16.8.10` |
| DNS Servers | `172.16.8.10` |
| Connection-specific DNS Suffix | `DC300153405.local` |
| Lease Obtained | 2 décembre 2026 à 11:26:06 |
| Lease Expires | 10 décembre 2026 à 11:26:33 |

La configuration reçue correspond à l'étendue et aux trois options DHCP configurées précédemment. Le client utilise maintenant DHCP pour son adresse et ses paramètres réseau, tout en conservant son suffixe DNS de domaine.

![Capture 14 — Vérification de la configuration DHCP reçue](images/14-verification-configuration-dhcp.png)

## 🧪 Exercice 11 — Vérifier les baux DHCP

**Machine :** `DC300153405`.

```powershell
Get-DhcpServerv4Lease
```

PowerShell me demande le paramètre `ScopeId`. Je saisis `172.16.8.0`.

| Paramètre | Résultat obtenu |
|---|---|
| IPAddress | `172.16.8.100` |
| ScopeId | `172.16.8.0` |
| ClientId | `00-15-5d-ed-11-18` |
| HostName (affichage tronqué) | `CLIENT01.DC300153...` |
| AddressState | `Active` |
| LeaseExpiryTime | 10 décembre 2026 à 11:26:34 |

Le bail est actif et l'identifiant client correspond à l'adresse MAC de CLIENT01 observée dans `ipconfig /all`. L'heure d'expiration affichée côté serveur diffère d'une seconde de celle affichée côté client dans l'exercice 10.

![Capture 15 — Bail DHCP actif de CLIENT01](images/15-verification-baux-dhcp.png)

### Questions

**Quelle adresse a été attribuée à CLIENT01 ?**

L'adresse IPv4 `172.16.8.100`.

**Quel est son nom DNS ?**

`CLIENT01.DC300153405.local`. Le nom est tronqué dans l'affichage du bail ; le nom d'hôte et le suffixe du domaine sont visibles dans l'exercice 10, et l'enregistrement correspondant est confirmé dans l'exercice 12.

## 🧪 Exercice 12 — Vérifier les enregistrements DNS dynamiques

**Machine :** `DC300153405`.

```powershell
Get-DnsServerResourceRecord `
    -ZoneName DC300153405.local
```

Je retrouve l'enregistrement suivant dans la zone DNS du domaine :

| Paramètre | Résultat obtenu |
|---|---|
| HostName | `CLIENT01` |
| RecordType | `A` |
| RecordData | `172.16.8.100` |
| Timestamp | 2 décembre 2026 (heure tronquée) |
| TimeToLive | `00:20:00` (20 minutes) |

L'enregistrement A de CLIENT01 correspond à la nouvelle adresse attribuée par DHCP. Son horodatage non nul est cohérent avec un enregistrement dynamique. La zone contient aussi des enregistrements A, NS, SOA et SRV nécessaires au fonctionnement du domaine.

![Capture 16 — Enregistrement DNS dynamique de CLIENT01](images/16-enregistrements-dns-dynamiques.png)

### Questions

**1. Pourquoi apparaît-il dans DNS ?**

Grâce aux mises à jour dynamiques DNS, le nom de CLIENT01 est associé à son adresse IPv4 actuelle dans la zone du domaine. Les autres machines peuvent ainsi résoudre son nom sans devoir connaître manuellement son adresse.

**2. Qui a créé cet enregistrement ?**

Le client Windows peut enregistrer ou actualiser son enregistrement A automatiquement. Le serveur DHCP peut également effectuer des mises à jour DNS au nom du client selon sa configuration. Dans mon laboratoire, la capture confirme la présence de l'enregistrement dynamique, mais ne permet pas d'identifier avec certitude l'auteur de sa création ou de sa mise à jour.

**3. Quel lien existe-t-il entre DHCP et DNS ?**

DHCP attribue l'adresse IP et fournit les paramètres DNS au client. DNS associe le nom de la machine à son adresse. Les mises à jour dynamiques permettent de maintenir cette association lorsque l'adresse du client change.

## 🧪 Exercice 13 — Réinitialiser CLIENT01

### Libérer et renouveler l'adresse IP

**Machine :** `CLIENT01`.

```powershell
ipconfig /release
ipconfig /renew
```

Après `ipconfig /release`, l'adresse IPv4 et la passerelle ne sont plus affichées. Après `ipconfig /renew`, CLIENT01 récupère automatiquement l'adresse `172.16.8.100`, le masque `255.255.255.0`, la passerelle `172.16.8.1` et le suffixe DNS `DC300153405.local`.

![Capture 17 — Libération et renouvellement de l'adresse DHCP](images/17-liberation-renouvellement-dhcp.png)

### Vérifier le bail renouvelé

**Machine :** `DC300153405`.

```powershell
Get-DhcpServerv4Lease
```

Je saisis à nouveau `172.16.8.0` lorsque PowerShell demande le `ScopeId`.

| Paramètre | Avant (exercice 11) | Après (exercice 13) |
|---|---|---|
| IPAddress | `172.16.8.100` | `172.16.8.100` |
| ScopeId | `172.16.8.0` | `172.16.8.0` |
| ClientId | `00-15-5d-ed-11-18` | `00-15-5d-ed-11-18` |
| AddressState | `Active` | `Active` |
| LeaseExpiryTime | 10/12/2026 à 11:26:34 | 10/12/2026 à 11:34:22 |

![Capture 18 — Vérification du bail renouvelé sur le serveur](images/18-verification-bail-renouvele.png)

**Le bail a-t-il changé ?**

Oui. L'heure d'expiration a été repoussée de 7 minutes et 48 secondes. En revanche, l'adresse IPv4 n'a pas changé : CLIENT01 a récupéré `172.16.8.100`. DHCP peut réattribuer la même adresse au même client lorsqu'elle reste disponible. Un renouvellement de bail ne signifie donc pas nécessairement un changement d'adresse IP.

## 🎓 Questions de réflexion

### DNS

**1. Pourquoi Active Directory dépend-il du DNS ?**

Active Directory utilise DNS pour découvrir les contrôleurs de domaine et localiser les services LDAP et Kerberos. Dans mon laboratoire, la résolution du domaine et la découverte du DC fonctionnent avec `172.16.8.10`, mais échouent lors des tests forcés avec le DNS public. Un DNS incorrect peut empêcher la jonction au domaine, l'authentification en ligne et l'application des GPO. Une session déjà ouverte ou des identifiants mis en cache ne constituent pas une preuve que le DNS fonctionne.

**2. Que contient la zone DNS du domaine ?**

Elle contient notamment des enregistrements A qui associent les noms aux adresses IPv4, des enregistrements SRV qui localisent les services, des enregistrements NS qui désignent les serveurs DNS faisant autorité et un enregistrement SOA qui décrit les informations d'autorité de la zone. Dans ma zone `DC300153405.local`, l'enregistrement A de CLIENT01 pointe vers `172.16.8.100`.

**3. Pourquoi les enregistrements SRV sont-ils importants ?**

Ils indiquent le nom du serveur qui fournit un service, son port, sa priorité et son poids. Par exemple, mon enregistrement `_ldap._tcp.dc._msdcs.DC300153405.local` désigne le contrôleur de domaine et le port LDAP 389. Les clients peuvent ainsi découvrir les services Active Directory automatiquement.

**4. Pourquoi 8.8.8.8 ne peut-il pas remplacer votre DNS Active Directory ?**

Le DNS public `8.8.8.8` ne connaît pas ma zone privée `DC300153405.local` ni ses enregistrements SRV internes. Il ne peut donc pas remplacer le DNS interne pour les clients du domaine. Pour les noms Internet, le serveur DNS interne peut utiliser des redirecteurs ou la résolution récursive selon sa configuration, tout en restant le DNS des postes du domaine.

### DHCP

**1. Pourquoi DHCP simplifie-t-il l'administration réseau ?**

Il centralise la configuration IP des clients. Au lieu de configurer chaque poste manuellement, je définis une étendue et des options sur le serveur DHCP. Les clients obtiennent et renouvellent automatiquement leurs paramètres.

**2. Quels paramètres réseau peuvent être distribués automatiquement ?**

L'adresse IPv4, le masque de sous-réseau, la passerelle par défaut, les serveurs DNS, le suffixe DNS et la durée du bail. Dans mon laboratoire, CLIENT01 reçoit l'adresse `172.16.8.100`, le masque `255.255.255.0`, la passerelle `172.16.8.1`, le DNS `172.16.8.10` et le suffixe `DC300153405.local`.

**3. Quels problèmes DHCP permet-il d'éviter ?**

Une étendue correctement gérée réduit les conflits d'adresses IP, les erreurs de masque, les mauvaises passerelles, les erreurs de saisie du DNS et le temps nécessaire à la configuration des postes. Les adresses statiques des équipements doivent rester en dehors de la plage distribuée ou être correctement exclues.

**4. Quel est l'impact d'un mauvais DNS distribué par DHCP ?**

Tous les clients qui reçoivent ce mauvais paramètre peuvent rencontrer des problèmes de résolution des noms internes et de découverte du contrôleur de domaine, même s'ils disposent d'une adresse IP et d'une passerelle valides. Cela peut perturber l'authentification et l'accès aux services Active Directory. C'est pourquoi j'ai configuré l'option DHCP 006 avec `172.16.8.10`.

## 🏆 Conclusion

J'ai réalisé les 13 exercices du laboratoire, ainsi que la démonstration de panne DNS et sa réparation. Les résultats obtenus montrent la complémentarité des trois services :

- **AD DS** gère les utilisateurs, les ordinateurs, l'authentification et les stratégies du domaine.
- **DNS** permet la résolution des noms et la découverte des contrôleurs de domaine et de leurs services.
- **DHCP** automatise l'attribution des adresses IP et la distribution des paramètres réseau, dont le DNS interne.

| Vérification finale | Résultat observé |
|---|---|
| Résolution DNS interne après réparation | Réussie |
| Découverte du DC après réparation | Réussie |
| Serveur DHCP installé et autorisé | Confirmé |
| Étendue DHCP `LAB` | Active |
| Configuration DHCP reçue par CLIENT01 | Confirmée |
| Enregistrement A dynamique de CLIENT01 | `172.16.8.100` |
| Bail DHCP après libération et renouvellement | Actif, expiration actualisée |

À la fin du laboratoire, CLIENT01 conserve son intégration au domaine réalisée au laboratoire 6 et reçoit sa configuration réseau par DHCP. Le contrôleur de domaine conserve son adresse statique `172.16.8.10`. Les tests réalisés valident le fonctionnement DNS et DHCP dans les conditions observées ; je n'ai pas effectué de nouvelle jonction au domaine ni de test supplémentaire de connexion utilisateur après le renouvellement.

## Références

- [Énoncé officiel du laboratoire 7.DNS](../README.md)
- [Liste de participation et attribution du réseau](../.scripts/Participation.md)
- [Mon laboratoire 6.Nested — Hyper-V imbriqué et Active Directory](../../6.Nested/300153405/README.md)
