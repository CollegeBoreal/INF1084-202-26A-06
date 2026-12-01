# 🌐 Pourquoi DNS et DHCP sont indispensables à Active Directory

**Nom :** Touadjni Islem  
**Numéro étudiant :** 300159195  
**Cours :** INF1084 — Administration Windows  
**Environnement :** Windows Server 2022, Hyper-V, Active Directory, DNS, DHCP, PowerShell

---

## 🔐 Informations de connexion

Pour ouvrir une session sur CLIENT01 :

- **Utilisateur :** `Etudiant1`
- **Mot de passe :** `Floro@1234`
- **Connexion :** sélectionner **Other user**, puis entrer les informations ci-dessus.

---

## 🎯 Objectif

Ce mini-laboratoire permet de comprendre pourquoi Active Directory dépend du DNS et comment DHCP simplifie la configuration réseau des postes clients.

Les vérifications réalisées permettent notamment de :

- vérifier la configuration DNS de CLIENT01 ;
- résoudre le nom du domaine ;
- vérifier les enregistrements SRV d'Active Directory ;
- localiser le contrôleur de domaine ;
- observer les conséquences d'un mauvais serveur DNS ;
- installer et configurer DHCP ;
- distribuer automatiquement les paramètres réseau ;
- vérifier les baux DHCP ;
- vérifier les enregistrements DNS dynamiques.

---

# 🏗️ Architecture du laboratoire

L'environnement utilisé est composé des machines virtuelles suivantes :

- **Serveur parent :** SRV300159195
- **Adresse du serveur parent :** 10.7.237.221
- **Réseau privé :** 172.16.20.0/24
- **Passerelle :** 172.16.20.1
- **Contrôleur de domaine :** DC300159195
- **IP du contrôleur de domaine :** 172.16.20.10
- **Domaine :** DC300159195.local
- **Client :** CLIENT01

<img width="1600" height="1067" alt="Image_1_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/812bbbae-c4b4-4f17-9a48-41ba203f0fb6" />


Le contrôleur de domaine utilisé a été vérifié avec PowerShell :

```powershell
hostname
Get-ADDomain | Select-Object DNSRoot
Get-NetIPAddress -AddressFamily IPv4 |
Where-Object {$_.IPAddress -like "172.16.20.*"} |
Select-Object IPAddress,PrefixLength,InterfaceAlias
```

Le résultat confirme :

```text
Nom : DC300159195
Domaine : DC300159195.local
IP : 172.16.20.10
```

<img width="1064" height="759" alt="Image_2_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/ce9c41a2-6264-4312-ac12-7beb1287a935" />

---

# 🤔 Pourquoi Active Directory a besoin du DNS ?

Lorsqu'un ordinateur doit utiliser Active Directory, il doit pouvoir localiser le contrôleur de domaine ainsi que les services nécessaires à l'authentification.

Le DNS permet notamment de retrouver :

- le contrôleur de domaine ;
- LDAP ;
- Kerberos ;
- les enregistrements SRV ;
- les ressources associées au domaine.

Sans une configuration DNS correcte, le client peut avoir des difficultés à localiser le domaine et ses services.

---

# 🧪 Exercice 1 — Vérifier la configuration DNS du client

Sur **CLIENT01**, la configuration réseau initiale a été vérifiée avec :

```powershell
ipconfig /all
```

La configuration obtenue était :

```text
Nom : CLIENT01
IPv4 : 172.16.20.20
Masque : 255.255.255.0
Passerelle : 172.16.20.1
DNS : 172.16.20.10
Domaine : DC300159195.local
```

<img width="982" height="859" alt="Image_3_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/dccc5495-b929-4c3d-85e7-1450f790484f" />

Le serveur DNS utilisé par le client est donc bien le contrôleur de domaine `172.16.20.10`.

---

# 🧪 Exercice 2 — Vérifier la résolution DNS

Depuis CLIENT01 :

```powershell
Resolve-DnsName DC300159195.local
```

Résultat :

```text
DC300159195.local
172.16.20.10
```

<img width="995" height="229" alt="Image_4_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/36565e50-329b-4a50-bc07-79b7ee5a5e33" />

La résolution fonctionne correctement. Le nom du domaine est associé à l'adresse IP du contrôleur de domaine.

---

# 🧪 Exercice 3 — Vérifier les enregistrements Active Directory

La présence de l'enregistrement SRV LDAP a été vérifiée avec :

```powershell
Resolve-DnsName `
    _ldap._tcp.dc._msdcs.DC300159195.local `
    -Type SRV
```

<img width="974" height="365" alt="Image_5_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/72443a2b-7ed3-42e3-8626-86569d3bbe5d" />

### Réponses

**1. Quel serveur est retourné ?**

```text
dc300159195.dc300159195.local
Adresse IP : 172.16.20.10
```

**2. Pourquoi cet enregistrement est-il nécessaire ?**

L'enregistrement SRV permet aux clients de localiser automatiquement le contrôleur de domaine et le service LDAP.

**3. Que se passerait-il s'il était absent ?**

Le client pourrait ne plus réussir à localiser correctement le contrôleur de domaine et les services Active Directory.

---

# 🧪 Exercice 4 — Localiser un contrôleur de domaine

Commande utilisée :

```powershell
nltest /dsgetdc:DC300159195.local
```

Le résultat retourne :

```text
DC : \\DC300159195.DC300159195.local
Address : \\172.16.20.10
The command completed successfully
```

<img width="971" height="408" alt="Image_6_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/c11c834e-1127-407e-90df-9ef070695c71" />

Le client est donc capable de localiser correctement son contrôleur de domaine.

---

# 💥 Démonstration — Casser DNS

Afin de démontrer l'importance du DNS Active Directory, le DNS de CLIENT01 a temporairement été remplacé par Google DNS :

```powershell
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 8.8.8.8
```

Puis :

```powershell
Resolve-DnsName DC300159195.local
```

La résolution échoue :

```text
DNS name does not exist
```

<img width="980" height="387" alt="Image_7_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/80fec235-8fb7-4bcc-b2d3-c06983d05e7d" />

Le test suivant a également été effectué :

```powershell
nltest /dsgetdc:DC300159195.local
```

<img width="980" height="303" alt="Image_8_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/2b2e74a4-0337-4a38-aa77-98e07fdf8f29" />

Dans cette session, `nltest` réussit encore à retourner le contrôleur de domaine, alors que la résolution DNS directe avec `Resolve-DnsName` échoue.

### Questions

**1. Pourquoi la recherche DNS échoue-t-elle ?**

Parce que `8.8.8.8` ne connaît pas la zone DNS interne `DC300159195.local`.

**2. Pourquoi Google DNS ne connaît-il pas notre domaine ?**

Parce que `DC300159195.local` est un domaine interne et n'est pas publié dans le DNS public.

**3. Quel service Active Directory dépend du DNS ?**

Active Directory Domain Services dépend du DNS pour localiser les contrôleurs de domaine et les services comme LDAP et Kerberos.

---

# ✅ Réparer DNS

Le serveur DNS correct a ensuite été réinstallé :

```powershell
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 172.16.20.10
```

Vérification :

```powershell
Get-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -AddressFamily IPv4
```

Puis :

```powershell
Resolve-DnsName DC300159195.local
```

La résolution fonctionne de nouveau :

```text
DC300159195.local → 172.16.20.10
```

<img width="979" height="387" alt="Image_9_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/2e7f2420-4bdd-4b86-9774-bbd2b132d92a" />

Le contrôleur de domaine est également retrouvé :

```powershell
nltest /dsgetdc:DC300159195.local
```

<img width="977" height="406" alt="Image_10_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/c7b2b800-ec11-441f-8446-b317f0d737fd" />

---

# 📦 Pourquoi DHCP est-il important ?

Sans DHCP, la configuration IP doit être réalisée manuellement sur chaque ordinateur.

Cela augmente les risques :

- conflits d'adresses IP ;
- mauvais DNS ;
- mauvaise passerelle ;
- erreurs de configuration ;
- perte de temps.

DHCP permet au contraire de centraliser et d'automatiser cette configuration.

---

# 🧪 Exercice 5 — Installer DHCP

Sur `DC300159195` :

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

Résultat :

```text
Success : True
Exit Code : Success
Feature Result : DHCP Server, DHCP Server Tools
```

<img width="978" height="255" alt="Image_11_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/814a1276-2dda-4e28-a994-2847682534c5" />

Le rôle DHCP est correctement installé.

---

# 🧪 Exercice 6 — Autoriser le serveur DHCP

Commande utilisée :

```powershell
Add-DhcpServerInDC `
    -DnsName DC300159195.local `
    -IPAddress 172.16.20.10
```

<img width="982" height="205" alt="Image_12_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/81d89f9f-0910-4f1f-b88d-07d70fc50e68" />

Le serveur DHCP est maintenant autorisé dans Active Directory.

---

# 🧪 Exercice 7 — Créer une plage DHCP

La plage DHCP utilisée est :

```text
172.16.20.100 → 172.16.20.200
```

Commande :

```powershell
Add-DhcpServerv4Scope `
    -Name "LAB" `
    -StartRange 172.16.20.100 `
    -EndRange 172.16.20.200 `
    -SubnetMask 255.255.255.0
```

<img width="981" height="137" alt="Image_13_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/14eb045f-17b0-427a-98ac-b10a7c97c34e" />

---

# 🧪 Exercice 8 — Configurer les options DHCP

Les options suivantes ont été configurées :

```powershell
Set-DhcpServerv4OptionValue -Router 172.16.20.1

Set-DhcpServerv4OptionValue -DnsServer 172.16.20.10

Set-DhcpServerv4OptionValue -DnsDomain DC300159195.local
```

Vérification :

```powershell
Get-DhcpServerv4OptionValue
```

Résultat :

```text
003 Router          : 172.16.20.1
006 DNS Servers     : 172.16.20.10
015 DNS Domain Name : DC300159195.local
```

<img width="982" height="277" alt="Image_14_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/7eafecbf-b07b-4ece-98d6-1c5cb656ce2f" />

---

# 🧪 Exercice 9 — Activer DHCP sur CLIENT01

DHCP a été activé sur l'interface Ethernet de CLIENT01 :

```powershell
Set-NetIPInterface `
    -InterfaceAlias "Ethernet" `
    -AddressFamily IPv4 `
    -Dhcp Enabled
```

La configuration obtenue a ensuite été vérifiée :

```powershell
Get-NetIPAddress `
    -InterfaceAlias "Ethernet" `
    -AddressFamily IPv4 |
Select-Object IPAddress,PrefixLength,PrefixOrigin,SuffixOrigin,AddressState
```

Résultat :

```text
IPAddress    : 172.16.20.100
PrefixLength : 24
PrefixOrigin : Dhcp
SuffixOrigin : Dhcp
AddressState : Preferred
```

<img width="992" height="202" alt="Image_15_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/50a5cdbb-434f-4920-99cd-35094c9a162e" />

Cette vérification confirme que l'adresse du client provient maintenant du serveur DHCP.

---

# 🧪 Exercice 10 — Vérifier la configuration reçue

Commande :

```powershell
ipconfig /all
```

CLIENT01 reçoit automatiquement :

```text
IPv4            : 172.16.20.100
Masque          : 255.255.255.0
Passerelle      : 172.16.20.1
Serveur DHCP    : 172.16.20.10
Serveur DNS     : 172.16.20.10
Suffixe DNS     : DC300159195.local
DHCP Enabled    : Yes
```

<img width="992" height="696" alt="Image_16_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/2e1f8783-836c-463d-b6eb-5ae2a7a87939" />

La configuration DHCP est donc correcte.

---

# 🧪 Exercice 11 — Vérifier les baux DHCP

Sur le contrôleur de domaine :

```powershell
Get-DhcpServerv4Lease
```

Scope utilisé :

```text
172.16.20.0
```

Résultat :

```text
IPAddress    : 172.16.20.100
ScopeId      : 172.16.20.0
HostName     : CLIENT01
AddressState : Active
```

<img width="963" height="368" alt="Image_17_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/2db12723-d033-4633-97b8-0022b36f3e6e" />

### Questions

**Quelle adresse a été attribuée à CLIENT01 ?**

```text
172.16.20.100
```

**Quel est son nom DNS ?**

```text
CLIENT01
```

---

# 🧪 Exercice 12 — Vérifier les enregistrements DNS dynamiques

Commande :

```powershell
Get-DnsServerResourceRecord `
    -ZoneName DC300159195.local
```

Le résultat contient :

```text
CLIENT01    A    172.16.20.100
```

<img width="977" height="562" alt="Image_18_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/fcbd4153-8a23-41ca-89dd-35c5f654276d" />

### Questions

**1. Pourquoi CLIENT01 apparaît-il dans DNS ?**

Parce que son nom et son adresse IP ont été enregistrés dynamiquement dans la zone DNS du domaine.

**2. Qui a créé cet enregistrement ?**

L'enregistrement a été créé automatiquement grâce au mécanisme de mise à jour dynamique DNS.

**3. Quel lien existe-t-il entre DHCP et DNS ?**

DHCP fournit la configuration IP au client et DNS permet d'associer le nom du client à son adresse IP.

---

# 🧪 Exercice 13 — Réinitialiser CLIENT01

L'adresse DHCP a été libérée :

```powershell
ipconfig /release
```

Puis une adresse a été redemandée :

```powershell
ipconfig /renew
```

CLIENT01 reçoit de nouveau :

```text
IPv4       : 172.16.20.100
Masque     : 255.255.255.0
Passerelle : 172.16.20.1
DNS Suffix : DC300159195.local
```

<img width="938" height="511" alt="Image_19_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/3a5c5917-fa7b-4ebe-a1d5-bde9c57943ac" />

Le bail a ensuite été vérifié sur le serveur :

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.20.0
```

Résultat :

```text
172.16.20.100
CLIENT01
Active
```

<img width="982" height="169" alt="Image_20_ 2026-12-01 at 8 41 49 AM" src="https://github.com/user-attachments/assets/a02e0468-8c29-4872-9dab-fed36980251a" />

### Le bail a-t-il changé ?

L'adresse IP est restée `172.16.20.100`. Le client a renouvelé son bail DHCP et celui-ci est toujours actif.

---

# 🎓 Questions de réflexion

## DNS

### 1. Pourquoi Active Directory dépend-il du DNS ?

Active Directory utilise DNS pour localiser les contrôleurs de domaine et les services nécessaires comme LDAP et Kerberos.

### 2. Que contient la zone DNS du domaine ?

Elle contient notamment des enregistrements `A`, `NS`, `SOA` et `SRV` utilisés par les machines et les services Active Directory.

### 3. Pourquoi les enregistrements SRV sont-ils importants ?

Ils indiquent aux clients où se trouvent les services Active Directory, notamment LDAP, Kerberos et les contrôleurs de domaine.

### 4. Pourquoi 8.8.8.8 ne peut-il pas remplacer le DNS Active Directory ?

Parce que Google DNS ne possède pas les enregistrements de la zone interne `DC300159195.local`.

---

## DHCP

### 1. Pourquoi DHCP simplifie-t-il l'administration réseau ?

Parce qu'il distribue automatiquement la configuration réseau aux clients à partir d'un serveur central.

### 2. Quels paramètres réseau peuvent être distribués automatiquement ?

DHCP peut distribuer notamment :

```text
Adresse IP
Masque de sous-réseau
Passerelle
Serveur DNS
Nom de domaine
```

### 3. Quels problèmes DHCP permet-il d'éviter ?

Il réduit les erreurs de configuration manuelle, les conflits d'adresses IP et les erreurs de DNS ou de passerelle.

### 4. Quel est l'impact d'un mauvais DNS distribué par DHCP ?

Le client peut ne plus réussir à localiser correctement le contrôleur de domaine et les services Active Directory.

---

# 🏆 Conclusion

Ce laboratoire a permis de vérifier concrètement le fonctionnement conjoint d'Active Directory, du DNS et de DHCP.

Le DNS permet aux clients de localiser le domaine, le contrôleur de domaine et les services Active Directory grâce notamment aux enregistrements SRV.

DHCP permet de distribuer automatiquement aux clients leur adresse IP, la passerelle, le serveur DNS et le domaine.

La configuration finale de CLIENT01 confirme que l'infrastructure fonctionne correctement :

```text
CLIENT01
   │
   │ DHCP
   ▼
172.16.20.100
   │
   │ DNS : 172.16.20.10
   ▼
DC300159195.local
   │
   ▼
Active Directory
```

Les tests de résolution DNS, de localisation du contrôleur de domaine, de bail DHCP et d'enregistrement DNS dynamique confirment le bon fonctionnement de l'environnement.
