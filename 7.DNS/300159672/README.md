# 🌐 Pourquoi DNS et DHCP sont indispensables à Active Directory

**Étudiant :** Amadou — n° 300159672
**Cours :** INF1084 — Windows Server
**Date :** 7 décembre 2026
**Serveur parent :** SRV300159672 (Hyper-V)

---

## 🎯 Objectif du laboratoire

Comprendre pourquoi Active Directory dépend entièrement du DNS, et pourquoi DHCP simplifie l'administration des postes clients. Dans ce labo, j'ai :

- vérifié que mon client trouve mon contrôleur de domaine grâce au DNS ;
- cassé volontairement le DNS du client pour voir ce qui échoue, puis réparé ;
- installé et configuré un serveur DHCP sur mon contrôleur de domaine ;
- laissé CLIENT01 recevoir sa configuration réseau automatiquement ;
- vérifié que DHCP et DNS travaillent ensemble (enregistrement dynamique).

---

## 🏗️ Architecture utilisée

Le lab utilise des symboles génériques (`172.16.#️⃣.x`, `DC🆔`). Voici mes valeurs :

| Élément | Valeur dans mon labo |
|---|---|
| 🖥️ Serveur parent | SRV300159672 |
| 🌐 Réseau privé (commutateur interne `LAB`) | 172.16.24.0/24 |
| 🚪 Passerelle NAT | 172.16.24.1 |
| 🏢 Contrôleur de domaine | DC300159672 |
| 📍 IP du DC | 172.16.24.10 |
| 💻 Client | CLIENT01 |
| 📍 IP du client | 172.16.24.20 au départ (statique), puis 172.16.24.100 par DHCP |
| 🌲 Domaine | DC300159672.local |

Pour travailler dans les machines virtuelles, je me suis connecté depuis le serveur avec **PowerShell Direct** (`Enter-PSSession -VMName ...`). Le prompt montre où chaque commande s'exécute : `[CLIENT01]` pour le client et `[DC300159672]` pour le contrôleur de domaine.

---

# Partie 1 — DNS

## 🤔 Pourquoi Active Directory a besoin du DNS ?

Quand un utilisateur ouvre une session, le client doit trouver le contrôleur de domaine, Kerberos, LDAP, les GPO et les ressources du domaine. Windows utilise le DNS pour tout cela. Sans DNS, le client ne sait pas où est `DC300159672.local` : impossible de joindre le domaine, d'ouvrir une session ou d'appliquer les GPO.

---

## 🧪 Exercice 1 — Vérifier la configuration DNS du client

**Sur CLIENT01 :**

```powershell
ipconfig /all
```

Je vérifie la ligne `DNS Servers`, qui doit être `172.16.24.10` (le DC). Le client est bien configuré pour interroger mon DC.

📸 **Capture 1 — Configuration DNS du client**

<img width="1724" height="944" alt="01-dns-config" src="https://github.com/user-attachments/assets/a8fb233d-335f-4cdf-a3ee-c9ec8dc13c3a" />


> Cette capture a été prise à la fin du labo, après le passage en DHCP : on y voit `DHCP Enabled : Yes`, et le DNS `172.16.24.10` est alors reçu par DHCP. Au début, il était configuré à la main avec la même valeur.

---

## 🧪 Exercices 2, 3 et 4 — Résolution et localisation du DC

**Sur CLIENT01 :**

```powershell
Resolve-DnsName DC300159672.local -DnsOnly
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300159672.local -Type SRV
nltest /dsgetdc:DC300159672.local /force
```

- **Exercice 2** : le nom du domaine se résout en `172.16.24.10`, l'adresse du DC.
- **Exercice 3** : la requête SRV renvoie mon contrôleur de domaine.
- **Exercice 4** : `nltest` retrouve mon DC et son adresse.

📸 **Capture 2 — DNS qui fonctionne (exercices 2 à 4)**

<img width="2184" height="1098" alt="02-dns-ok" src="https://github.com/user-attachments/assets/3bf43f81-d6db-42ff-ae25-ed02d5c92a2e" />


### Réponses aux questions de l'exercice 3

- **Quel serveur est retourné ?** Mon contrôleur de domaine, `dc300159672.DC300159672.local`.
- **Pourquoi cet enregistrement est-il nécessaire ?** L'enregistrement SRV `_ldap._tcp.dc._msdcs` indique aux clients *où se trouve un service* (LDAP) et sur quel serveur. C'est ainsi que le client localise un contrôleur de domaine sans qu'on lui donne son nom à la main.
- **Que se passerait-il s'il était absent ?** Le client ne trouverait plus de contrôleur de domaine : impossible de joindre le domaine ou d'ouvrir une session de domaine.

---

## 💥 Démonstration — Casser le DNS

J'ai changé temporairement le DNS du client pour `8.8.8.8` (le DNS public de Google), puis j'ai relancé les tests :

```powershell
Resolve-DnsName DC300159672.local -DnsOnly
nltest /dsgetdc:DC300159672.local /force
```

Les deux commandes échouent.

📸 **Capture 3 — DNS cassé (8.8.8.8)**
<img width="1896" height="360" alt="03-dns-casse" src="https://github.com/user-attachments/assets/f5e7e3aa-e1e0-40ac-8f5b-9c4efcc410b3" />


### Réponses

- **Pourquoi la recherche échoue-t-elle ?** Le client demande à `8.8.8.8` où se trouve `DC300159672.local`, et ce serveur ne connaît pas ma zone : il ne peut donc pas répondre.
- **Pourquoi Google DNS ne connaît-il pas mon domaine ?** `DC300159672.local` est un domaine privé, qui n'existe que dans mon laboratoire. Seul mon serveur DNS (sur le DC) contient cette zone ; un DNS public ne l'a jamais vue.
- **Quel service AD dépend du DNS ?** Le *localisateur de contrôleur de domaine* (DC Locator), et à travers lui l'ouverture de session, Kerberos, LDAP et l'application des GPO.

## ✅ Réparer le DNS

J'ai remis le DNS du client à `172.16.24.10`, puis relancé les deux mêmes tests. Cette fois, ils réussissent.

📸 **Capture 4 — DNS réparé**

<img width="2214" height="1082" alt="04-dns-repare" src="https://github.com/user-attachments/assets/2c90ef79-b4d4-4d94-b1ab-75c907fc5e9d" />


---

# Partie 2 — DHCP

## 🚪 Pourquoi DHCP est-il important ?

Sans DHCP, il faut configurer à la main l'adresse IP, le masque, la passerelle et le DNS de chaque machine. Pour 100 ordinateurs, cela fait 100 configurations manuelles, avec des risques de conflits d'adresses, de mauvais DNS, de mauvaise passerelle et d'erreurs humaines. DHCP distribue tout cela automatiquement et de façon centralisée.

---

## 🧪 Exercice 5 — Installer DHCP

**Sur le DC :**

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

Résultat : `Success : True`, `Restart Needed : No`. Le rôle serveur DHCP et ses outils de gestion sont installés.

## 🧪 Exercice 6 — Autoriser le serveur DHCP

**Sur le DC :**

```powershell
Add-DhcpServerInDC -DnsName DC300159672.DC300159672.local -IPAddress 172.16.24.10
```

Dans un domaine, un serveur DHCP doit être *autorisé* dans Active Directory avant de distribuer des adresses. Cela empêche un serveur DHCP non autorisé de se mettre à répondre aux clients. La commande n'affiche rien quand elle réussit.

## 🧪 Exercice 7 — Créer une plage DHCP

**Sur le DC :**

```powershell
Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.24.100 -EndRange 172.16.24.200 -SubnetMask 255.255.255.0
```

La plage `LAB` distribue les adresses de `172.16.24.100` à `172.16.24.200`.

## 🧪 Exercice 8 — Configurer les options DHCP

**Sur le DC :**

```powershell
Set-DhcpServerv4OptionValue -Router 172.16.24.1
Set-DhcpServerv4OptionValue -DnsServer 172.16.24.10
Set-DhcpServerv4OptionValue -DnsDomain DC300159672.local
```

Les options sont envoyées avec l'adresse : la passerelle, le serveur DNS et le nom de domaine.

📸 **Capture 5 — Installation, autorisation, plage et options DHCP**

<img width="2756" height="804" alt="05-dhcp-plage" src="https://github.com/user-attachments/assets/67b2796d-036f-451f-a424-21bb407c2234" />


---

## 🧪 Exercice 9 — Activer DHCP sur CLIENT01

**Sur CLIENT01 :**

```powershell
Set-NetIPInterface -Dhcp Enabled
ipconfig /renew
```

`Set-NetIPInterface` a affiché une erreur (voir les écarts), mais l'interface `Ethernet` était bien passée en DHCP. Après `ipconfig /renew`, CLIENT01 reçoit `172.16.24.100`, la passerelle `172.16.24.1` et le suffixe DNS `DC300159672.local`.

## 🧪 Exercice 10 — Vérifier la configuration reçue

**Sur CLIENT01 :**

```powershell
ipconfig /all
```

Je vérifie : IP `172.16.24.100`, passerelle `172.16.24.1`, DNS `172.16.24.10`, `DHCP Enabled : Yes` et `DHCP Server : 172.16.24.10`.

📸 **Capture 6 — Configuration reçue par DHCP**

<img width="3024" height="1964" alt="06-dhcp-client" src="https://github.com/user-attachments/assets/1dd8075b-0511-44e2-aba9-2229b1bbd679" />


---

## 🧪 Exercice 11 — Vérifier les baux DHCP

**Sur le DC :**

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.24.0
```

📸 **Capture 7 — Baux DHCP**

<img width="2466" height="636" alt="07-dhcp-baux" src="https://github.com/user-attachments/assets/20246850-991f-47e9-908a-b8ae74d8c466" />


### Réponses

- **Que voit-on ?** Un bail actif, rattaché à la plage `172.16.24.0`, avec l'adresse MAC du client, son nom d'hôte et la date d'expiration (15 décembre 2026).
- **Quelle adresse a été attribuée à CLIENT01 ?** `172.16.24.100`, la première de la plage.
- **Quel est son nom DNS ?** `CLIENT01.DC300159672.local`.

## 🧪 Exercice 12 — Vérifier les enregistrements DNS dynamiques

**Sur le DC :**

```powershell
Get-DnsServerResourceRecord -ZoneName DC300159672.local
```

Dans la liste, je trouve `CLIENT01`, un enregistrement de type `A` qui pointe vers `172.16.24.100`.

📸 **Capture 8 — Enregistrement DNS de CLIENT01**

<img width="2068" height="798" alt="08-dns-enregistrement" src="https://github.com/user-attachments/assets/05fa6bde-a7a0-4359-83db-d94d76b18bac" />


### Réponses

- **Pourquoi CLIENT01 apparaît-il dans le DNS ?** Dès qu'il a obtenu son adresse, son nom et son IP ont été inscrits dans la zone `DC300159672.local`, ce qui permet de le retrouver par son nom.
- **Qui a créé cet enregistrement ?** Il a été créé automatiquement (enregistrement dynamique), pas à la main : il porte un horodatage et une durée de vie de 20 minutes, contrairement à l'enregistrement du DC, qui est statique. C'est le client, ou le serveur DHCP pour lui, qui l'a inscrit.
- **Quel lien entre DHCP et DNS ?** DHCP attribue l'adresse ; le nom et l'adresse sont ensuite inscrits dans le DNS. Les deux services restent synchronisés sans intervention de l'administrateur.

## 🧪 Exercice 13 — Réinitialiser CLIENT01

**Sur CLIENT01 :**

```powershell
ipconfig /release
ipconfig /renew
```

Après `/release`, l'adresse IPv4 et la passerelle disparaissent. Après `/renew`, CLIENT01 récupère la même adresse, `172.16.24.100`.

**Sur le DC :**

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.24.0
```

- **Le bail a-t-il changé ?** L'adresse est restée la même (`172.16.24.100`), parce que le serveur DHCP reconnaît la carte réseau du client (son adresse MAC) et lui redonne la même adresse. En revanche, le bail a été **renouvelé** : son heure d'expiration est passée de `10:00:57` à `10:23:33` (15 décembre 2026).

---

## 🎓 Questions de réflexion

### DNS

1. **Pourquoi Active Directory dépend-il du DNS ?** Parce que les clients trouvent les contrôleurs de domaine, Kerberos et LDAP grâce aux enregistrements du DNS. Sans DNS, aucun service du domaine n'est localisable.
2. **Que contient la zone DNS du domaine ?** Les enregistrements `A` (noms et adresses, comme `dc300159672` et `CLIENT01`), les enregistrements `NS` et `SOA` du serveur DNS, et surtout de nombreux enregistrements `SRV` (`_ldap._tcp`, `_kerberos._tcp`, `_kpasswd._tcp`, `_gc._tcp`) qui indiquent où trouver chaque service.
3. **Pourquoi les enregistrements SRV sont-ils importants ?** Ils indiquent quel serveur offre quel service (LDAP, Kerberos, catalogue global) : c'est ce que le client interroge pour trouver un contrôleur de domaine.
4. **Pourquoi 8.8.8.8 ne peut-il pas remplacer mon DNS Active Directory ?** Parce qu'il ne contient pas la zone privée du domaine. Il ne peut ni résoudre `DC300159672.local` ni fournir les enregistrements SRV.

### DHCP

5. **Pourquoi DHCP simplifie-t-il l'administration réseau ?** Il attribue automatiquement et de façon centralisée les paramètres réseau, au lieu de configurer chaque poste à la main.
6. **Quels paramètres peuvent être distribués automatiquement ?** L'adresse IP, le masque, la passerelle, le serveur DNS et le nom de domaine (c'est ce que j'ai configuré dans l'exercice 8).
7. **Quels problèmes DHCP permet-il d'éviter ?** Les conflits d'adresses IP, les mauvais DNS ou mauvaises passerelles, les erreurs humaines et le temps perdu en configuration manuelle.
8. **Quel est l'impact d'un mauvais DNS distribué par DHCP ?** Tous les clients qui reçoivent ce DNS se retrouvent avec le même problème : ils ne trouvent plus le contrôleur de domaine, donc ne peuvent plus ouvrir de session ni appliquer les GPO. Une seule erreur de configuration touche tous les postes.

---

## ⚠️ Écarts par rapport à l'énoncé

| # | Étape | Énoncé | Ce que j'ai fait | Pourquoi |
|---|---|---|---|---|
| 1 | Toutes | `172.16.#️⃣.x`, `DC🆔`, exemples `172.16.17.x` | `172.16.24.x` et `DC300159672.local` | Valeurs de mon propre laboratoire |
| 2 | Ex. 2 à 4 | `Resolve-DnsName DC🆔.local` | Ajout de `-DnsOnly` | Un nom en `.local` peut être résolu par mDNS/LLMNR sans passer par le DNS ; `-DnsOnly` force l'usage du serveur DNS |
| 3 | Ex. 4 et démonstration | `nltest /dsgetdc:...` | Ajout de `/force` | Sans cela, `nltest` peut répondre depuis son cache et masquer la panne |
| 4 | Ex. 6 | `-DnsName DC🆔.local` | `-DnsName DC300159672.DC300159672.local` | La commande attend le nom complet (FQDN) du serveur DHCP |
| 5 | Ex. 9 | `Set-NetIPInterface -Dhcp Enabled` | Même commande, erreur 87 ignorée | La commande, sans interface précisée, s'applique aussi à la pseudo-interface *Loopback*, qui refuse le DHCP ; l'interface `Ethernet` était bien passée en `Dhcp : Enabled` (vérifié avec `Get-NetIPInterface`) |
| 6 | Ex. 11 et 13 | `Get-DhcpServerv4Lease` | `Get-DhcpServerv4Lease -ScopeId 172.16.24.0` | Le paramètre `-ScopeId` est obligatoire |
| 7 | Ex. 5 | Installer DHCP sur le DC | DHCP d'abord installé par erreur sur CLIENT01, puis désinstallé, et réinstallé sur le DC | Erreur de machine : j'étais encore dans la session de CLIENT01. Le redémarrage demandé a été refusé par Windows (session ouverte) et je ne l'ai pas forcé |
| 8 | Toutes | « Sur CLIENT01 » / « Sur DC » | Connexion avec PowerShell Direct depuis le serveur | Plus fiable que le copier-coller dans la console de la VM |
| 9 | Ex. 1 | Capture au début du labo | Capture prise à la fin, après le passage en DHCP | Voir la note sous la capture 1 |

---

## 🏆 Bilan

Une infrastructure Microsoft repose sur trois services qui s'empilent :

```
   Active Directory   (authentification, groupes, utilisateurs, GPO)
          ▲
         DNS          (localisation des DC, résolution de noms, enregistrements SRV)
          ▲
        DHCP          (adresses IP, DNS, passerelle distribués automatiquement)
```

- **Sans DNS**, Active Directory ne fonctionne pas : je l'ai vu en pointant le client vers `8.8.8.8`.
- **Sans DHCP**, l'administration devient manuelle et source d'erreurs.
- **Avec DNS + DHCP + AD DS**, on obtient l'infrastructure Windows complète : un client reçoit tout seul son adresse, sa passerelle et le bon DNS, puis s'inscrit dans la zone du domaine.

---

## 📁 Fichiers du dossier

```
README.md
images/
├── 01-dns-config.png
├── 02-dns-ok.png
├── 03-dns-casse.png
├── 04-dns-repare.png
├── 05-dhcp-plage.png
├── 06-dhcp-client.png
├── 07-dhcp-baux.png
└── 08-dns-enregistrement.png
```
