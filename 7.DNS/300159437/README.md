# Laboratoire — DNS et DHCP au service d'Active Directory

| | |
|---|---|
| **Établissement** | Collège Boréal — Techniques des systèmes informatiques |
| **Identifiant étudiant** | 300159437 |
| **Environnement** | Windows Server 2022 · Hyper-V (virtualisation imbriquée) |
| **Domaine** | `DC300159437.local` |
| **Date** | 30 novembre 2026 |

---

## Table des matières

1. [Objectifs](#1-objectifs)
2. [Architecture](#2-architecture)
3. [Partie 1 — Rôle du DNS dans Active Directory](#3-partie-1--rôle-du-dns-dans-active-directory)
4. [Partie 2 — Mise en place du service DHCP](#4-partie-2--mise-en-place-du-service-dhcp)
5. [Questions de réflexion](#5-questions-de-réflexion)
6. [Difficultés rencontrées](#6-difficultés-rencontrées)
7. [Conclusion](#7-conclusion)

---

## 1. Objectifs

Ce laboratoire a pour but de :

- démontrer la **dépendance d'Active Directory envers le DNS** ;
- observer les **conséquences d'un DNS mal configuré** sur un poste client ;
- **installer, autoriser et configurer un serveur DHCP** sur le contrôleur de domaine ;
- **distribuer automatiquement** l'adresse IP, la passerelle et le DNS aux clients ;
- vérifier l'**enregistrement dynamique** des clients dans le DNS.

---

## 2. Architecture

### 2.1 Plan d'adressage

| Rôle | Nom | Adresse IP |
|---|---|---|
| Hôte Hyper-V / passerelle NAT | `SRV300159437` | `172.16.22.1` |
| Contrôleur de domaine (AD DS, DNS, DHCP) | `DC300159437` | `172.16.22.10` (fixe) |
| Poste client | `CLIENT01` | `172.16.22.20` (fixe) → `172.16.22.100` (DHCP) |

| Paramètre | Valeur |
|---|---|
| Réseau | `172.16.22.0/24` |
| Domaine | `DC300159437.local` (NetBIOS : `LAB300159437`) |
| Plage DHCP | `172.16.22.100` – `172.16.22.200` |

### 2.2 Schéma logique

```
                    SRV300159437 — Hôte Hyper-V
                    Passerelle NAT : 172.16.22.1
                               │
                 Réseau privé 172.16.22.0/24
                               │
            ┌──────────────────┴──────────────────┐
            │                                     │
     DC300159437                             CLIENT01
     172.16.22.10                            172.16.22.100 (DHCP)
     AD DS · DNS · DHCP                      Membre du domaine
```

---

## 3. Partie 1 — Rôle du DNS dans Active Directory

### 3.1 Principe

Lors d'une ouverture de session, un poste membre du domaine doit localiser le **contrôleur de domaine**, le service **Kerberos** (authentification), le service **LDAP** (annuaire) et les **stratégies de groupe**.

Cette localisation repose sur le DNS. Le contrôleur de domaine publie dans sa zone des **enregistrements SRV**, par exemple `_ldap._tcp.dc._msdcs.DC300159437.local`, qui indiquent quel serveur fournit quel service. Sans un DNS capable de répondre à ces requêtes, aucun service Active Directory n'est accessible.

### 3.2 Exercice 1 — Configuration DNS du client

```powershell
ipconfig /all
```

**Résultat :** le serveur DNS de `CLIENT01` est `172.16.22.10`, c'est-à-dire le contrôleur de domaine. C'est la configuration requise pour tout poste membre d'un domaine.

### 3.3 Exercice 2 — Résolution du nom de domaine

```powershell
Resolve-DnsName DC300159437.local
```

**Résultat :** le nom `DC300159437.local` est résolu en `172.16.22.10`.

### 3.4 Exercice 3 — Enregistrement SRV du contrôleur de domaine

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300159437.local -Type SRV
```

| Question | Réponse |
|---|---|
| Quel serveur est retourné ? | `DC300159437.DC300159437.local`, port **389** (LDAP). |
| Pourquoi cet enregistrement est-il nécessaire ? | Il permet au client de trouver automatiquement un contrôleur de domaine offrant LDAP, sans connaître son nom ni son adresse. |
| Que se passerait-il s'il était absent ? | Aucun contrôleur de domaine ne serait trouvé : jonction au domaine, ouverture de session et application des GPO échoueraient. |

### 3.5 Exercice 4 — Localisation du contrôleur de domaine

```powershell
nltest /dsgetdc:DC300159437.local
```

**Résultat :** le contrôleur de domaine est localisé à l'adresse `\\172.16.22.10` (*The command completed successfully*). Il s'agit de la même recherche que celle effectuée par Windows lors d'une ouverture de session.

### 3.6 Démonstration — Panne DNS

Le DNS du client est remplacé temporairement par un DNS public :

```powershell
$IF = (Get-NetAdapter | Where-Object Status -eq "Up").Name
Set-DnsClientServerAddress -InterfaceAlias $IF -ServerAddresses 8.8.8.8
Clear-DnsClientCache
Resolve-DnsName DC300159437.local
nltest /dsgetdc:DC300159437.local /force
```

**Résultat :** la résolution du domaine échoue.

> **Remarque :** sans l'option `/force`, `nltest` a d'abord retrouvé le contrôleur de domaine. Le service **Netlogon** conserve en cache l'emplacement du dernier DC trouvé. L'option `/force` oblige le client à refaire une recherche DNS, qui échoue alors.

| Question | Réponse |
|---|---|
| Pourquoi la recherche échoue-t-elle ? | Le client interroge `8.8.8.8`, qui ne détient pas la zone `DC300159437.local`. |
| Pourquoi Google DNS ne connaît-il pas le domaine ? | La zone `.local` est privée : elle n'existe que sur le contrôleur de domaine et n'est jamais publiée sur Internet. |
| Quel service AD dépend du DNS ? | La localisation des contrôleurs de domaine (enregistrements SRV), donc Kerberos, LDAP, les GPO et la jonction au domaine. |

### 3.7 Rétablissement du DNS

```powershell
Set-DnsClientServerAddress -InterfaceAlias $IF -ServerAddresses 172.16.22.10
Clear-DnsClientCache
Resolve-DnsName DC300159437.local
nltest /dsgetdc:DC300159437.local
```

**Résultat :** dès que le client utilise de nouveau le DNS du contrôleur de domaine, la résolution et la localisation du DC fonctionnent.

---

## 4. Partie 2 — Mise en place du service DHCP

### 4.1 Intérêt du DHCP

Une configuration manuelle de chaque poste (adresse IP, masque, passerelle, DNS) devient vite ingérable : pour 100 postes, il faut 100 interventions, avec des risques de **conflits d'adresses**, de **DNS erroné**, de **passerelle incorrecte** et d'**erreurs de saisie**. Le DHCP centralise cette configuration sur un serveur unique et la distribue automatiquement.

### 4.2 Exercice 5 — Installation du rôle DHCP

*Exécuté sur `DC300159437`.*

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

![Figure 1 — Installation du rôle DHCP](images/ex05-install-dhcp.jpg)

*Figure 1 — Installation du rôle DHCP sur DC300159437*

**Analyse :**
- `Success : True` : l'installation a réussi.
- `Restart Needed : No` : aucun redémarrage n'est requis.
- `Feature Result` : le rôle **DHCP Server** et les outils d'administration **DHCP Server Tools** sont installés.

### 4.3 Exercice 6 — Autorisation du serveur dans Active Directory

```powershell
Add-DhcpServerSecurityGroup
Restart-Service DHCPServer
Add-DhcpServerInDC -DnsName DC300159437.DC300159437.local -IPAddress 172.16.22.10
Get-DhcpServerInDC
```

![Figure 2 — Autorisation du serveur DHCP](images/ex06-autorisation.jpg)

*Figure 2 — Autorisation du serveur DHCP dans Active Directory*

**Analyse :**
- `Add-DhcpServerSecurityGroup` crée les groupes locaux *DHCP Administrators* et *DHCP Users*. Le service est ensuite redémarré, d'où les avertissements *Waiting for service… to start*.
- `Add-DhcpServerInDC` inscrit le serveur dans la liste des serveurs DHCP autorisés du domaine.
- `Get-DhcpServerInDC` confirme l'autorisation de `dc300159437.dc300159437.local` (`172.16.22.10`).

> Dans un domaine, un serveur DHCP Windows **non autorisé** ne distribue aucune adresse. Ce mécanisme protège le réseau contre les serveurs DHCP installés par erreur ou malveillants.

### 4.4 Exercice 7 — Création de l'étendue

```powershell
Add-DhcpServerv4Scope -Name LAB -StartRange 172.16.22.100 -EndRange 172.16.22.200 `
    -SubnetMask 255.255.255.0 -State Active
Get-DhcpServerv4Scope | Format-List
```

![Figure 3 — Création de l'étendue LAB](images/ex07-plage.jpg)

*Figure 3 — Propriétés de l'étendue DHCP « LAB »*

**Analyse :**

| Propriété | Valeur | Signification |
|---|---|---|
| `ScopeId` | `172.16.22.0` | Réseau couvert par l'étendue |
| `Name` | `LAB` | Nom de l'étendue |
| `StartRange` – `EndRange` | `172.16.22.100` – `172.16.22.200` | 101 adresses distribuables |
| `SubnetMask` | `255.255.255.0` | Masque transmis aux clients (/24) |
| `LeaseDuration` | `8.00:00:00` | Durée du bail : 8 jours |
| `State` | `Active` | L'étendue distribue des adresses |

Les adresses statiques de l'infrastructure (`.1` pour la passerelle, `.10` pour le DC) sont **exclues de la plage**. Aucun conflit d'adresses n'est donc possible.

### 4.5 Exercice 8 — Configuration des options

```powershell
Set-DhcpServerv4OptionValue -Router 172.16.22.1 -DnsServer 172.16.22.10 -DnsDomain DC300159437.local
Get-DhcpServerv4OptionValue | Format-Table -AutoSize
```

![Figure 4 — Options DHCP du serveur](images/ex08-options.jpg)

*Figure 4 — Options DHCP configurées au niveau du serveur*

**Analyse :**

| Option | Nom | Valeur | Rôle |
|---|---|---|---|
| **003** | Router | `172.16.22.1` | Passerelle par défaut |
| **006** | DNS Servers | `172.16.22.10` | Serveur DNS : le contrôleur de domaine |
| **015** | DNS Domain Name | `DC300159437.local` | Suffixe DNS des clients |

Ces options, définies au niveau du serveur, s'appliquent à toutes les étendues. **L'option 006 est critique** pour Active Directory : un DNS erroné à cet endroit rendrait le domaine introuvable pour tous les clients (voir la section 3.6).

### 4.6 Exercice 9 — Passage de CLIENT01 en DHCP

*Exécuté sur `CLIENT01`.*

```powershell
Remove-NetIPAddress -InterfaceAlias Ethernet -AddressFamily IPv4 -Confirm:$false
Remove-NetRoute -InterfaceAlias Ethernet -DestinationPrefix 0.0.0.0/0 -Confirm:$false
Set-NetIPInterface -InterfaceAlias Ethernet -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ResetServerAddresses
ipconfig /renew
ipconfig /registerdns
```

![Figure 5 — CLIENT01 passe en DHCP](images/ex09-dhcp-client.jpg)

*Figure 5 — Bascule de CLIENT01 d'une adresse statique vers le DHCP*

**Analyse :**

| Étape | Effet |
|---|---|
| `Remove-NetIPAddress` / `Remove-NetRoute` | Suppression de l'adresse fixe `172.16.22.20` et de la passerelle manuelle |
| `Set-NetIPInterface -Dhcp Enabled` | Activation du DHCP sur la carte réseau |
| `Set-DnsClientServerAddress -ResetServerAddresses` | Suppression du DNS manuel au profit de celui fourni par DHCP |
| `ipconfig /renew` | Obtention de l'adresse **`172.16.22.100`** et du suffixe `DC300159437.local` |
| `ipconfig /registerdns` | Enregistrement du client dans le DNS du domaine |

### 4.7 Exercice 10 — Vérification de la configuration reçue

```powershell
ipconfig /all | findstr /i "Host DHCP IPv4 Subnet Gateway Servers Lease"
```

![Figure 6 — Configuration IP reçue par CLIENT01](images/ex10-ipconfig-dhcp.jpg)

*Figure 6 — Paramètres réseau reçus par CLIENT01*

**Analyse :**

| Paramètre | Valeur | Origine |
|---|---|---|
| DHCP Enabled | `Yes` | Mode automatique actif |
| IPv4 Address | `172.16.22.100` | Étendue LAB |
| Subnet Mask | `255.255.255.0` | Étendue LAB |
| Default Gateway | `172.16.22.1` | Option 003 |
| DHCP Server | `172.16.22.10` | Serveur ayant répondu : DC300159437 |
| DNS Servers | `172.16.22.10` | Option 006 |
| Lease Obtained / Expires | 30 nov. → 8 déc. 2026 | Bail de 8 jours |

L'ensemble de la configuration réseau a été obtenu **sans aucune saisie manuelle**.

### 4.8 Exercice 11 — Consultation des baux

*Exécuté sur `DC300159437`.*

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.22.0 |
    Format-Table IPAddress, HostName, ClientId, AddressState, LeaseExpiryTime -AutoSize
```

![Figure 7 — Baux DHCP actifs](images/ex11-baux.jpg)

*Figure 7 — Bail attribué à CLIENT01, vu depuis le serveur DHCP*

**Analyse :**

| Champ | Valeur | Signification |
|---|---|---|
| `IPAddress` | `172.16.22.100` | Adresse attribuée |
| `HostName` | `CLIENT01.DC300159437.local` | Nom complet (FQDN) du client |
| `ClientId` | `00-15-5d-ed-11-18` | Adresse MAC de la carte réseau du client |
| `AddressState` | `Active` | Bail en cours de validité |
| `LeaseExpiryTime` | 8 déc. 2026 | Expiration du bail |

| Question | Réponse |
|---|---|
| Que voyez-vous ? | Le bail unique de CLIENT01, avec son adresse, son nom, son adresse MAC et son expiration. |
| Quelle adresse a été attribuée ? | `172.16.22.100` |
| Quel est son nom DNS ? | `CLIENT01.DC300159437.local` |

### 4.9 Exercice 12 — Enregistrement DNS dynamique

```powershell
Get-DnsServerResourceRecord -ZoneName DC300159437.local -Name CLIENT01 |
    Format-Table HostName, RecordType, Timestamp, TimeToLive,
        @{n="IP"; e={$_.RecordData.IPv4Address}} -AutoSize
```

![Figure 8 — Enregistrement DNS de CLIENT01](images/ex12-dns-dynamique.jpg)

*Figure 8 — Enregistrement A de CLIENT01 dans la zone DC300159437.local*

**Analyse :**
- La zone contient un enregistrement **A** `CLIENT01` → **`172.16.22.100`**. Il pointe vers la nouvelle adresse DHCP, et non vers l'ancienne adresse fixe.
- La présence d'un **horodatage** (*Timestamp*) prouve que l'enregistrement a été créé **dynamiquement**. Un enregistrement statique n'en possède pas. Cet horodatage sert aussi au nettoyage automatique des enregistrements obsolètes.
- Le **TTL de 20 minutes** fixe la durée pendant laquelle les autres machines peuvent conserver cette réponse en cache.

| Question | Réponse |
|---|---|
| Pourquoi CLIENT01 apparaît-il dans le DNS ? | Grâce à la **mise à jour dynamique du DNS** : le client enregistre son adresse dès qu'il la reçoit. |
| Qui a créé cet enregistrement ? | Le client lui-même, par une mise à jour **sécurisée** autorisée parce qu'il est membre du domaine. Le serveur DHCP peut en complément créer l'enregistrement inverse (PTR). |
| Quel lien existe-t-il entre DHCP et DNS ? | DHCP attribue l'adresse, puis celle-ci est enregistrée automatiquement dans le DNS. Le nom d'un poste reste ainsi toujours associé à sa bonne adresse IP. |

### 4.10 Exercice 13 — Libération et renouvellement du bail

*Exécuté sur `CLIENT01`.*

```powershell
ipconfig /release
ipconfig /renew
ipconfig /all | findstr /i "IPv4 Lease"
```

![Figure 9 — Libération et renouvellement du bail](images/ex13-renew-client.jpg)

*Figure 9 — CLIENT01 après `ipconfig /release` puis `ipconfig /renew`*

**Analyse :**
- `ipconfig /release` restitue l'adresse au serveur DHCP.
- `ipconfig /renew` déclenche une nouvelle demande : le client obtient de nouveau **`172.16.22.100`**.
- Les dates d'obtention et d'expiration du bail sont mises à jour.

**Le bail a-t-il changé ?**
L'**adresse IP est identique**, mais le **bail a été renouvelé** avec de nouvelles dates. Le serveur identifie le client par son adresse MAC (`00-15-5d-ed-11-18`) et lui réattribue la même adresse, restée disponible. La figure 7 a été capturée après ce renouvellement et reflète la nouvelle date d'expiration.

---

## 5. Questions de réflexion

### 5.1 DNS

| Question | Réponse |
|---|---|
| Pourquoi Active Directory dépend-il du DNS ? | Les clients localisent les contrôleurs de domaine, Kerberos et LDAP grâce aux enregistrements SRV. Sans DNS, aucun service AD n'est accessible. |
| Que contient la zone DNS du domaine ? | Les enregistrements SOA et NS, les enregistrements A des serveurs et des postes (par exemple `CLIENT01` → `172.16.22.100`), les enregistrements SRV (`_ldap`, `_kerberos`, `_gc`) et la zone `_msdcs`. |
| Pourquoi les enregistrements SRV sont-ils importants ? | Ils indiquent quel serveur fournit quel service, et sur quel port. Ils permettent la découverte automatique des contrôleurs de domaine. |
| Pourquoi `8.8.8.8` ne peut-il pas remplacer le DNS AD ? | Un DNS public ne détient ni la zone privée `DC300159437.local`, ni ses enregistrements SRV. |

### 5.2 DHCP

| Question | Réponse |
|---|---|
| Pourquoi DHCP simplifie-t-il l'administration ? | La configuration est centralisée et distribuée automatiquement. Dans ce lab, un simple `ipconfig /renew` a suffi à configurer entièrement CLIENT01. |
| Quels paramètres peuvent être distribués ? | Adresse IP, masque, passerelle (003), serveurs DNS (006), nom de domaine (015) et durée du bail. |
| Quels problèmes DHCP évite-t-il ? | Les conflits d'adresses, les erreurs de saisie (DNS, passerelle) et la perte de temps. |
| Quel est l'impact d'un mauvais DNS distribué par DHCP ? | Tous les postes héritent de l'erreur simultanément : plus aucun ne trouve le domaine, ce qui bloque la jonction, l'ouverture de session et les GPO sur l'ensemble du réseau. |

---

## 6. Difficultés rencontrées

| Problème | Cause | Résolution |
|---|---|---|
| `nltest` trouvait encore le DC malgré le DNS `8.8.8.8` | Cache du service Netlogon | Utilisation de l'option `/force` pour imposer une nouvelle recherche DNS |
| Erreur `ResourceUnavailable` lors de la configuration DHCP | Rôle DHCP installé par erreur sur CLIENT01 au lieu du DC | Désinstallation sur CLIENT01 (`Uninstall-WindowsFeature DHCP`), puis installation sur DC300159437 |
| Le client conservait son adresse fixe | `Set-NetIPInterface -Dhcp Enabled` ne supprime pas la configuration statique | Suppression préalable de l'adresse IP, de la route par défaut et des DNS manuels |

---

## 7. Conclusion

Une infrastructure Microsoft repose sur trois services interdépendants :

```
   Active Directory   →  Authentification · utilisateurs · groupes · GPO
          ▲
         DNS          →  Localisation des DC · résolution de noms · enregistrements SRV
          ▲
        DHCP          →  Distribution automatique de l'adresse IP, du DNS et de la passerelle
```

Ce laboratoire l'a démontré de façon concrète :

- avec un DNS public (`8.8.8.8`), le client **ne localise plus le domaine** ;
- avec DHCP, CLIENT01 a reçu **automatiquement** son adresse (`172.16.22.100`), sa passerelle et le **DNS du domaine** ;
- grâce à la mise à jour dynamique, CLIENT01 a été **enregistré automatiquement** dans la zone DNS d'Active Directory.

Sans DNS, Active Directory ne peut pas fonctionner. Sans DHCP, l'administration du réseau reste manuelle et source d'erreurs. Réunis, **AD DS, DNS et DHCP** forment le socle d'une infrastructure Windows d'entreprise.
