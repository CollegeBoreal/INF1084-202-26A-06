# Laboratoire — DNS, DHCP et Active Directory

**Cours :** Administration Windows  
**Numéro étudiant :** 300151722  
**Date :** 1er décembre 2026

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de comprendre l'importance du DNS
dans Active Directory et de configurer un serveur DHCP pour distribuer
automatiquement les paramètres réseau aux postes clients.

## 2. Architecture du laboratoire

| Élément | Configuration |
|---|---|
| Serveur parent (VM1) | 10.7.237.206 |
| Réseau privé | 172.16.17.0/24 |
| Passerelle NAT | 172.16.17.1 |
| Contrôleur de domaine | DC300151722 |
| Domaine | DC300151722.local |
| Serveur DNS | 172.16.17.10 |
| Serveur DHCP | 172.16.17.10 |
| Client | CLIENT01 |
| Adresse IP initiale | 172.16.17.20 |
| Adresse IP attribuée par DHCP | 172.16.17.100 |

---

## Exercice 1 — Vérifier la configuration DNS du client

**Machine :** CLIENT01

```powershell
ipconfig /all
```

### Résultat

- Adresse IP : 172.16.17.20
- Masque : 255.255.255.0
- Passerelle : 172.16.17.1
- Serveur DNS : 172.16.17.10
- DHCP : désactivé

Le client utilise une configuration réseau manuelle.

## Exercice 2 — Vérifier la résolution DNS

```powershell
Resolve-DnsName DC300151722.local
```

### Résultat

Le domaine DC300151722.local est correctement résolu
vers l'adresse IP 172.16.17.10.

<img width="982" height="721" alt="1" src="https://github.com/user-attachments/assets/0da402d2-68af-4778-8fc1-408a3aca6b4b" />

---

## Exercice 3 — Vérifier les enregistrements Active Directory

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300151722.local -Type SRV
```

<img width="984" height="297" alt="2" src="https://github.com/user-attachments/assets/11495610-b380-41dc-baa9-ac9891fd96d4" />

### Questions

**1. Quel serveur est retourné ?**

Le serveur DC300151722.DC300151722.local,
avec l'adresse IP 172.16.17.10 et le port LDAP 389.

**2. Pourquoi cet enregistrement est-il nécessaire ?**

Il permet aux clients de localiser automatiquement
le service LDAP du contrôleur de domaine.

**3. Que se passerait-il s'il était absent ?**

Le client pourrait ne plus trouver le contrôleur de domaine.
Cela pourrait empêcher l'authentification et la jonction au domaine.

---

## Exercice 4 — Localiser un contrôleur de domaine

```powershell
nltest /dsgetdc:DC300151722.local
```

### Résultat

Le contrôleur de domaine est trouvé à l'adresse 172.16.17.10.

La commande se termine avec succès.

<img width="1054" height="803" alt="9-1" src="https://github.com/user-attachments/assets/7435e522-d9cc-4f83-a5ce-926303e75e31" />

---

## Démonstration — Casser DNS

J'ai temporairement remplacé le serveur DNS interne
par le serveur DNS de Google (8.8.8.8).

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 8.8.8.8
Clear-DnsClientCache
Resolve-DnsName DC300151722.local
nltest /dsgetdc:DC300151722.local /force
```

<img width="995" height="347" alt="10" src="https://github.com/user-attachments/assets/901e69d1-ba30-4b40-915d-c3a4af8b8693" />

### Résultat

La recherche du contrôleur de domaine échoue avec l'erreur :

ERROR_NO_SUCH_DOMAIN (1355)

La résolution du nom retourne encore des adresses,
possiblement grâce à un mécanisme de résolution local.

### Questions

**1. Pourquoi la recherche échoue-t-elle ?**

Le client utilise un serveur DNS externe qui ne possède
pas les enregistrements Active Directory du domaine.

**2. Pourquoi Google DNS ne connaît-il pas votre domaine ?**

Parce que notre domaine est privé et que sa zone DNS
n'est pas publiée sur Internet.

**3. Quel service AD dépend du DNS ?**

La localisation des contrôleurs de domaine et des services
LDAP et Kerberos dépend du DNS.

---

## Réparer DNS

J'ai rétabli le serveur DNS interne distribué par DHCP.

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
Clear-DnsClientCache
nltest /dsgetdc:DC300151722.local /force
Restart-Service Netlogon
Test-ComputerSecureChannel -Verbose
```

### Résultat

- Serveur DNS : 172.16.17.10
- Contrôleur de domaine : accessible
- Test-ComputerSecureChannel : True

Le fonctionnement normal d'Active Directory est rétabli.

---

## Exercice 5 — Installer DHCP

**Machine :** DC300151722

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
Get-WindowsFeature DHCP
Get-Service DHCPServer
```

<img width="798" height="349" alt="3" src="https://github.com/user-attachments/assets/56bb879b-48dd-4f22-b176-e7131ceaf232" />

### Résultat

- Success : True
- Install State : Installed
- Service DHCPServer : Running

Le serveur DHCP est installé correctement.

---

## Exercice 6 — Autoriser le serveur DHCP

```powershell
Add-DhcpServerInDC -DnsName "DC300151722.DC300151722.local" -IPAddress 172.16.17.10
Restart-Service DHCPServer
Get-DhcpServerInDC
```

<img width="858" height="201" alt="4" src="https://github.com/user-attachments/assets/b07b2fd4-ea30-474d-8e2e-4296fe27c2f8" />

### Résultat

Le serveur DHCP est autorisé dans Active Directory
avec l'adresse IP 172.16.17.10.

---

## Exercice 7 — Créer une plage DHCP

```powershell
Add-DhcpServerv4Scope -Name "LAN17" -StartRange 172.16.17.100 -EndRange 172.16.17.200 -SubnetMask 255.255.255.0 -State Active
```

### Configuration

| Paramètre | Valeur |
|---|---|
| Nom de l'étendue | LAN17 |
| Adresse de début | 172.16.17.100 |
| Adresse de fin | 172.16.17.200 |
| Masque | 255.255.255.0 |
| État | Active |
| Durée du bail | 8 jours |

---

## Exercice 8 — Configurer les options DHCP

```powershell
Set-DhcpServerv4OptionValue -ScopeId 172.16.17.0 -Router 172.16.17.1 -DnsServer 172.16.17.10 -DnsDomain "DC300151722.local"

Get-DhcpServerv4Scope
Get-DhcpServerv4OptionValue -ScopeId 172.16.17.0
```

### Résultat

| Option | Configuration |
|---|---|
| 003 — Passerelle | 172.16.17.1 |
| 006 — Serveur DNS | 172.16.17.10 |
| 015 — Nom de domaine | DC300151722.local |

<img width="789" height="262" alt="5" src="https://github.com/user-attachments/assets/03d4df89-e8c1-4d5b-b62c-cea86fd9ab55" />

L'étendue DHCP est active et les options réseau
sont correctement configurées.

---

## Exercice 9 — Activer DHCP sur CLIENT01

**Machine :** CLIENT01

```powershell
Set-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
ipconfig /renew
```

Le client reçoit automatiquement une adresse IP
depuis le serveur DHCP.

---

## Exercice 10 — Vérifier la configuration reçue

```powershell
ipconfig /all
```

<img width="767" height="757" alt="6" src="https://github.com/user-attachments/assets/d02a656a-ceed-40de-b1c8-e50107d7861e" />

### Résultat

| Paramètre | Valeur reçue |
|---|---|
| DHCP Enabled | Yes |
| Adresse IP | 172.16.17.100 |
| Masque | 255.255.255.0 |
| Passerelle | 172.16.17.1 |
| Serveur DNS | 172.16.17.10 |
| Serveur DHCP | 172.16.17.10 |
| Domaine | DC300151722.local |

CLIENT01 reçoit correctement tous les paramètres réseau.

---

## Exercice 11 — Vérifier les baux DHCP

**Machine :** DC300151722

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.17.0
Get-DhcpServerv4ScopeStatistics -ScopeId 172.16.17.0
```

<img width="849" height="245" alt="7" src="https://github.com/user-attachments/assets/4f864a8d-0233-4488-8d5f-c189a8385d0a" />

### Questions

**1. Quelle adresse a été attribuée à CLIENT01 ?**

L'adresse IP 172.16.17.100.

**2. Quel est son nom DNS ?**

CLIENT01.DC300151722.local.

### Résultat

- Bail : Active
- Adresses utilisées : 1
- Adresses disponibles : 100

---

## Exercice 12 — Vérifier les enregistrements DNS dynamiques

```powershell
Get-DhcpServerv4DnsSetting

Get-DnsServerResourceRecord -ZoneName "DC300151722.local" -Name "CLIENT01" -RRType A

Resolve-DnsName CLIENT01.DC300151722.local
```

<img width="807" height="438" alt="8" src="https://github.com/user-attachments/assets/f485a884-dc7a-4a5f-95e9-e48eef7e2dc9" />

### Résultat

- Nom : CLIENT01
- Type : A
- Adresse IP : 172.16.17.100
- DynamicUpdates : OnClientRequest

### Questions

**1. Pourquoi CLIENT01 apparaît-il dans DNS ?**

Parce que les mises à jour DNS dynamiques permettent
d'enregistrer automatiquement son nom et son adresse IP.

**2. Qui a créé cet enregistrement ?**

L'enregistrement peut être créé automatiquement par
le client Windows ou par le serveur DHCP selon
la configuration des mises à jour dynamiques.

La capture ne permet pas de confirmer lequel des deux
a créé précisément cet enregistrement.

**3. Quel lien existe-t-il entre DHCP et DNS ?**

DHCP attribue automatiquement une adresse IP au client.
DNS permet d'associer son nom à cette adresse IP.
Les mises à jour dynamiques permettent de maintenir
ces informations à jour.

---

## Exercice 13 — Réinitialiser CLIENT01

**Sur CLIENT01 :**

```powershell
ipconfig /release
ipconfig /renew
ipconfig /all
```

**Sur DC300151722 :**

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.17.0
Get-DhcpServerv4ScopeStatistics -ScopeId 172.16.17.0
```

<img width="851" height="241" alt="11" src="https://github.com/user-attachments/assets/a0e34d81-b25d-491f-9d00-4431d08235ff" />

### Résultat

| Paramètre | Avant | Après |
|---|---|---|
| Adresse IP | 172.16.17.100 | 172.16.17.100 |
| Expiration | 09/12/2026 07:46:54 | 09/12/2026 08:02:03 |

### Le bail a-t-il changé ?

Oui, le bail DHCP a été renouvelé et sa date
d'expiration a changé.

Cependant, CLIENT01 a conservé la même adresse IP
172.16.17.100.

---

## Vérification du fonctionnement

Les tests suivants ont été effectués après la configuration
du DHCP et avant la démonstration DNS.

**Machine :** CLIENT01

```powershell
hostname
ipconfig /all
Resolve-DnsName DC300151722.local
nltest /dsgetdc:DC300151722.local
Test-ComputerSecureChannel
ping 172.16.17.10
```

<img width="1054" height="803" alt="9-1" src="https://github.com/user-attachments/assets/b93991fe-0aae-47a7-bef6-4ab9fcc109d7" />

<img width="553" height="209" alt="9-2" src="https://github.com/user-attachments/assets/8dd06824-8408-4c91-83a6-2c03fccb1d66" />

### Résultats

| Test | Résultat |
|---|---|
| DHCP | Fonctionnel |
| DNS | Fonctionnel |
| Active Directory | Accessible |
| Test-ComputerSecureChannel | True |
| Ping | 4 paquets reçus sur 4 |
| Perte de paquets | 0 % |

Après la démonstration DNS, le bon serveur DNS a été
rétabli et le canal sécurisé a été vérifié de nouveau.

---

# Questions de réflexion

## DNS

### 1. Pourquoi Active Directory dépend-il du DNS ?

Active Directory utilise DNS pour localiser les contrôleurs
de domaine et les services nécessaires à l'authentification
des utilisateurs et à l'application des GPO.

### 2. Que contient la zone DNS du domaine ?

Elle contient les noms des machines, leurs adresses IP
et différents enregistrements comme A, AAAA et SRV.

### 3. Pourquoi les enregistrements SRV sont-ils importants ?

Ils permettent aux clients de trouver automatiquement
les serveurs qui fournissent les services LDAP et Kerberos.

### 4. Pourquoi 8.8.8.8 ne peut-il pas remplacer votre DNS Active Directory ?

Le serveur DNS de Google ne connaît pas les enregistrements
privés de notre domaine Active Directory.

---

## DHCP

### 1. Pourquoi DHCP simplifie-t-il l'administration réseau ?

Il permet de distribuer automatiquement les paramètres
réseau sans configurer chaque ordinateur manuellement.

### 2. Quels paramètres réseau peuvent être distribués automatiquement ?

- L'adresse IP.
- Le masque de sous-réseau.
- La passerelle.
- Le serveur DNS.
- Le nom de domaine DNS.

### 3. Quels problèmes DHCP permet-il d'éviter ?

- Les conflits d'adresses IP.
- Les erreurs de configuration réseau.
- Les mauvaises configurations DNS.
- La perte de temps liée à la configuration manuelle.

### 4. Quel est l'impact d'un mauvais DNS distribué par DHCP ?

Les clients peuvent perdre la capacité de localiser
les contrôleurs de domaine. Cela peut provoquer des
problèmes d'authentification, d'application des GPO
et d'accès aux ressources du domaine.

---

# Conclusion

Ce laboratoire m'a permis de comprendre l'importance
du DNS et du DHCP dans une infrastructure Active Directory.

J'ai installé et configuré un serveur DHCP qui attribue
automatiquement les paramètres réseau à CLIENT01.

J'ai également vérifié les enregistrements DNS dynamiques,
les baux DHCP et la communication avec le contrôleur
de domaine.

La démonstration avec le DNS 8.8.8.8 m'a permis de comprendre
pourquoi Active Directory a besoin du serveur DNS interne.

Les 13 exercices pratiques ont été réalisés.
CLIENT01 était déjà membre du domaine avant ce laboratoire.

L'infrastructure DNS, DHCP et Active Directory
fonctionne correctement.
