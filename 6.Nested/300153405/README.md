# Laboratoire 6 — Hyper-V imbriqué et Active Directory

**Cours :** INF1084 — Administration Windows  
**Numéro étudiant :** 300153405  
**Numéro dans la liste de participation :** 8  
**Environnement :** Windows Server 2022, Hyper-V, PowerShell, AD DS et DNS  
**Laboratoire :** 6.Nested

## 🔑 Informations de connexion

Les comptes ci-dessous concernent les deux machines virtuelles créées pour ce laboratoire.

| Machine / session | Nom d'utilisateur | Mot de passe |
|---|---|---|
| Contrôleur de domaine `DC300153405` | `DOM300153405\Administrator` | `Infra@2024` |
| `CLIENT01` — administrateur du domaine | `DOM300153405\Administrator` | `Infra@2024` |
| `CLIENT01` — administrateur local | `CLIENT01\Administrator` | `Pass123!` |
| `CLIENT01` — utilisateur du domaine | `DOM300153405\Etudiant1` | `Pass123!` |

**Serveur parent :** `SRV300153405` (`10.7.237.209`)  
**Domaine DNS :** `DC300153405.local`  
**Nom NetBIOS du nouveau domaine :** `DOM300153405`

Pour vérifier le compte étudiant, j'ouvre la console Hyper-V de `CLIENT01` depuis le serveur parent, puis j'ouvre une session Windows avec `DOM300153405\Etudiant1`.

## 🎯 Objectif du laboratoire

Dans ce laboratoire, j'ai mis en place ma propre infrastructure Active Directory à l'intérieur du serveur Windows qui m'a été attribué. J'ai utilisé Hyper-V pour créer deux machines virtuelles sur un réseau interne : un contrôleur de domaine hébergeant AD DS et DNS, puis une machine cliente intégrée à ce nouveau domaine.

L'objectif final est de disposer d'une forêt indépendante et de vérifier qu'un utilisateur créé dans Active Directory peut ouvrir une session sur la machine cliente avec ses identifiants du domaine.

## 🏗️ Architecture et plan d'adressage

Mon numéro dans la [liste de participation](../.scripts/Participation.md) est **8**. J'ai donc adapté le plan d'adressage du laboratoire en utilisant le réseau `172.16.8.0/24`.

| Élément | Configuration |
|---|---|
| Réseau du collège | `10.7.236.0/23` |
| Serveur parent Hyper-V | `SRV300153405` |
| Adresse du serveur parent | `10.7.237.209` |
| Commutateur virtuel | `LAB` — Internal |
| Réseau privé | `172.16.8.0/24` |
| Masque de sous-réseau des VM | `255.255.255.0` |
| Passerelle / interface `vEthernet (LAB)` | `172.16.8.1` |
| NAT | `LABNAT` |
| Contrôleur de domaine | `DC300153405` — `172.16.8.10` |
| Serveur DNS du domaine | `172.16.8.10` |
| Machine cliente | `CLIENT01` — `172.16.8.20` |
| Forêt et domaine AD DS | `DC300153405.local` |
| Nom NetBIOS | `DOM300153405` |

```text
Réseau du collège (10.7.236.0/23)
               │
SRV300153405 — 10.7.237.209
               │ Hyper-V
               │ LABNAT / vEthernet (LAB) : 172.16.8.1
               │
       LAB — 172.16.8.0/24 (Internal)
               │
       ┌───────┴─────────────────────┐
       │                             │
DC300153405                       CLIENT01
172.16.8.10                       172.16.8.20
AD DS + DNS                       DNS : 172.16.8.10
DC300153405.local                 Membre du domaine
```

Les deux VM sont hébergées sur le même serveur parent et connectées au même commutateur interne. Le NAT fournit une passerelle vers l'extérieur ; le client utilise le DNS du contrôleur de domaine pour accéder aux services Active Directory.

---

## 1. Vérification préalable de Hyper-V

**Environnement :** serveur parent `SRV300153405` — PowerShell administrateur.

Avant de créer mes machines virtuelles, j'ai vérifié la disponibilité du rôle Hyper-V :

```powershell
Get-WindowsFeature Hyper-V
```

**Résultat :** le rôle est déjà présent (`Installed`). Il n'était donc pas nécessaire de l'installer de nouveau.

![01 — Vérification du rôle Hyper-V](images/01-hyper-v.png)

> Cette vérification préalable correspond à ma préparation du laboratoire. Le README du professeur commence ses exercices numérotés à l'exercice 2.

## 2. Exercice 2 — Création du réseau privé

**Environnement :** serveur parent `SRV300153405`.

J'ai créé un commutateur virtuel interne appelé `LAB`. Il permet aux deux machines virtuelles de communiquer entre elles et avec le serveur parent, sans les connecter directement au réseau physique du collège.

```powershell
New-VMSwitch -Name "LAB" -SwitchType Internal
```

**Résultat :** le commutateur `LAB` a été créé avec le type `Internal`.

![02 — Création du commutateur LAB](images/02-commutateur-lab.png)

## 3. Exercice 3 — Configuration de la passerelle NAT

**Environnement :** serveur parent `SRV300153405`.

### 3.1 Attribution de l'adresse IP de la passerelle

J'ai attribué l'adresse `172.16.8.1/24` à l'interface virtuelle créée par le commutateur `LAB`.

```powershell
New-NetIPAddress `
    -IPAddress 172.16.8.1 `
    -PrefixLength 24 `
    -InterfaceAlias "vEthernet (LAB)"
```

![03 — Configuration de la passerelle](images/03-adresse-passerelle.png)

### 3.2 Vérification de l'adresse IPv4

J'ai effectué une vérification complémentaire afin de confirmer que l'adresse IP est utilisable.

```powershell
Get-NetIPAddress -InterfaceAlias "vEthernet (LAB)" -AddressFamily IPv4
```

**Résultat :** `IPAddress : 172.16.8.1`, `PrefixLength : 24` et `AddressState : Preferred`.

![04 — Vérification de l'état Preferred](images/04-verification-passerelle.png)

### 3.3 Création du NAT

J'ai ensuite créé `LABNAT` pour le réseau privé `172.16.8.0/24`.

```powershell
New-NetNat `
    -Name LABNAT `
    -InternalIPInterfaceAddressPrefix 172.16.8.0/24
```

**Résultat :** le NAT est créé et actif (`Active : True`).

![05 — Création du NAT LABNAT](images/05-labnat.png)

## 4. Exercice 4 — Création et configuration du contrôleur de domaine

### 4.1 Choix du stockage des machines virtuelles

**Environnement :** serveur parent `SRV300153405`.

J'ai vérifié les volumes disponibles avant de créer les disques virtuels.

```powershell
Get-Volume | Select-Object DriveLetter, DriveType, FileSystem, SizeRemaining
```

Le lecteur `D:` de mon serveur correspond à un lecteur DVD. J'ai donc adapté le chemin proposé dans le laboratoire en utilisant le lecteur `C:` pour enregistrer les disques virtuels.

![06 — Vérification des volumes C et D](images/06-volumes.png)

```powershell
New-Item -Path "C:\VMs" -ItemType Directory -Force
```

### 4.2 Création de la VM DC300153405

```powershell
New-VM `
    -Name DC300153405 `
    -Generation 2 `
    -MemoryStartupBytes 4GB `
    -NewVHDPath "C:\VMs\DC300153405.vhdx" `
    -NewVHDSizeBytes 60GB `
    -SwitchName LAB
```

| Paramètre | Valeur |
|---|---|
| Génération | 2 |
| Mémoire au démarrage | 4 Go |
| Capacité maximale du disque VHDX | 60 Go |
| Commutateur | `LAB` |

**Résultat :** la VM `DC300153405` a été créée. Hyper-V affiche `Operating normally`.

![07 — Création du dossier et de la VM du contrôleur de domaine](images/07-creation-vm-dc.png)

### 4.3 Installation de Windows Server 2022

J'ai réutilisé l'image ISO de Windows Server 2022 Datacenter téléchargée depuis Azure Education lors d'une session précédente. Le fichier est disponible sur mon serveur parent dans `C:\ISO`.

J'ai associé cette image au lecteur DVD virtuel, puis défini ce lecteur comme premier périphérique de démarrage.

```powershell
Add-VMDvdDrive `
    -VMName "DC300153405" `
    -Path "C:\ISO\en-us_windows_server_2022_updated_july_2023_x64_dvd_541692c3.iso"

Set-VMFirmware `
    -VMName "DC300153405" `
    -FirstBootDevice (Get-VMDvdDrive -VMName "DC300153405")
```

![08 — Association de l'ISO et configuration du démarrage](images/08-iso-dc.png)

```powershell
Start-VM -Name "DC300153405"
```

J'ai ouvert la console de la VM, démarré sur l'image ISO et installé Windows Server 2022 Datacenter avec son interface graphique. À la fin de l'installation, j'ai défini le mot de passe du compte `Administrator`.

![09 — Configuration du compte Administrator à la fin de l'installation](images/09-installation-dc.png)

![10 — Première ouverture de session sur le nouveau serveur](images/10-premiere-session-dc.png)

### 4.4 Configuration réseau du futur contrôleur de domaine

**Environnement :** VM `DC300153405` — PowerShell administrateur.

J'ai identifié la carte réseau virtuelle :

```powershell
Get-NetAdapter
```

Le résultat indique que l'interface `Ethernet` est active (`Up`).

![11 — Identification de la carte Ethernet](images/11-adaptateur-dc.png)

J'ai configuré une adresse IP statique et la passerelle du réseau privé :

```powershell
New-NetIPAddress `
    -InterfaceAlias "Ethernet" `
    -IPAddress 172.16.8.10 `
    -PrefixLength 24 `
    -DefaultGateway 172.16.8.1
```

![12 — Attribution de l'adresse IPv4 du contrôleur](images/12-ip-dc.png)

J'ai vérifié l'état de cette adresse :

```powershell
Get-NetIPAddress -InterfaceAlias "Ethernet" -AddressFamily IPv4
```

**Résultat :** `172.16.8.10/24` avec l'état `Preferred`.

![13 — Vérification de l'adresse du DC](images/13-verification-ip-dc.png)

Enfin, j'ai configuré le serveur pour qu'il utilise sa propre adresse comme serveur DNS :

```powershell
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 172.16.8.10
```

![14 — Configuration du DNS du DC](images/14-dns-dc.png)

### 4.5 Renommage du serveur Windows

Le nom de la VM dans Hyper-V étant distinct du nom de l'ordinateur Windows, j'ai renommé le système d'exploitation.

```powershell
Rename-Computer -NewName "DC300153405" -Restart
```

Après le redémarrage, j'ai vérifié le nom de la machine :

```powershell
hostname
```

**Résultat :** `DC300153405`.

![15 — Vérification du nom du contrôleur](images/15-hostname-dc.png)

## 5. Exercice 5 — Installation d'Active Directory

**Environnement :** `DC300153405` — PowerShell administrateur.

J'ai installé le rôle Active Directory Domain Services (AD DS) avec les outils de gestion nécessaires à l'administration du domaine.

```powershell
Install-WindowsFeature `
    AD-Domain-Services `
    -IncludeManagementTools
```

**Résultat :** `Success : True`, `Restart Needed : No`, `Exit Code : Success`. Le rôle AD DS est installé.

![16 — Installation du rôle Active Directory Domain Services](images/16-installation-ad-ds.png)

## 6. Exercice 6 — Création de la forêt Active Directory

**Environnement :** `DC300153405`.

### 6.1 Adaptation du nom NetBIOS

Le nom DNS prévu pour ma forêt est `DC300153405.local`. Lors de la vérification des conditions de promotion du contrôleur de domaine, Windows a indiqué que le nom NetBIOS `DC300153405` était déjà utilisé. J'ai donc conservé le nom DNS prévu et choisi un autre nom NetBIOS : `DOM300153405`.

Ce changement permet de distinguer mon nouveau domaine de l'environnement existant du serveur parent. Le nom du contrôleur reste `DC300153405`.

J'ai vérifié les conditions d'installation avec le nouveau nom NetBIOS :

```powershell
Test-ADDSForestInstallation `
    -DomainName "DC300153405.local" `
    -DomainNetbiosName "DOM300153405"
```

**Résultat :** `Operation completed successfully` et `Status : Success`.

![17 — Validation des conditions avec le nouveau nom NetBIOS](images/17-validation-netbios.png)

### 6.2 Promotion du serveur et installation du DNS

J'ai créé la forêt indépendante et installé le serveur DNS en même temps :

```powershell
Install-ADDSForest `
    -DomainName "DC300153405.local" `
    -DomainNetbiosName "DOM300153405" `
    -InstallDNS
```

J'ai saisi le mot de passe demandé pour le mode de restauration des services d'annuaire (DSRM), puis confirmé l'opération. Le serveur a redémarré à la fin de la promotion.

![18 — Création de la forêt et installation du DNS](images/18-installation-foret.png)

### 6.3 Vérification du domaine et de la forêt

Après le redémarrage, j'ai ouvert une session avec `DOM300153405\Administrator` et vérifié le domaine :

```powershell
whoami
Get-ADDomain
```

| Propriété | Résultat observé |
|---|---|
| Identité | `dom300153405\administrator` |
| DNSRoot | `DC300153405.local` |
| Forest | `DC300153405.local` |
| NetBIOSName | `DOM300153405` |
| DomainMode | `Windows2016Domain` |

![19 — Vérification du domaine et de la forêt](images/19-get-addomain.png)

### 6.4 Vérification du contrôleur de domaine

```powershell
Get-ADDomainController
```

Le résultat confirme le contrôleur `DC300153405`, son adresse IPv4 `172.16.8.10`, son système Windows Server 2022 Datacenter ainsi que son rôle de catalogue global (`IsGlobalCatalog : True`).

![20 — Vérification du contrôleur de domaine](images/20-get-addomaincontroller.png)

### 6.5 Vérification des services AD DS et DNS

```powershell
Get-Service NTDS,DNS
Get-DnsServerZone
```

Les deux services sont en cours d'exécution (`Running`). Les zones `DC300153405.local` et `_msdcs.DC300153405.local` sont présentes et intégrées à Active Directory.

![21 — Services AD DS et DNS et zones DNS](images/21-verification-ad-dns.png)

La forêt est maintenant opérationnelle et prête à accueillir les objets du domaine.

## 7. Exercice 7 — Création de la structure Active Directory

**Environnement :** `DC300153405`.

J'ai organisé les objets du domaine à l'aide des unités organisationnelles (OU). J'ai commencé par créer mon OU principale :

```powershell
New-ADOrganizationalUnit `
    -Name "OU300153405"
```

![22 — Création de l'OU principale](images/22-ou-principale.png)

J'ai ensuite créé les quatre sous-OU demandées dans le laboratoire :

```powershell
New-ADOrganizationalUnit `
    -Name "Students" `
    -Path "OU=OU300153405,DC=DC300153405,DC=local"

New-ADOrganizationalUnit `
    -Name "Groups" `
    -Path "OU=OU300153405,DC=DC300153405,DC=local"

New-ADOrganizationalUnit `
    -Name "Workstations" `
    -Path "OU=OU300153405,DC=DC300153405,DC=local"

New-ADOrganizationalUnit `
    -Name "Servers" `
    -Path "OU=OU300153405,DC=DC300153405,DC=local"
```

**Résultat :** les quatre commandes ont été exécutées sans erreur.

![23 — Création des quatre unités organisationnelles](images/23-sous-ou.png)

La structure créée est la suivante :

```text
DC300153405.local
└── OU300153405
    ├── Students      (comptes étudiants)
    ├── Groups        (groupes)
    ├── Workstations  (postes de travail)
    └── Servers       (serveurs)
```

## 8. Exercice 8 — Création et configuration de CLIENT01

### 8.1 Création de la deuxième machine virtuelle

**Environnement :** retour sur le serveur parent `SRV300153405` — PowerShell administrateur.

J'ai créé la VM `CLIENT01` en utilisant le même commutateur interne et le même dossier de stockage que le contrôleur de domaine.

```powershell
New-VM `
    -Name CLIENT01 `
    -Generation 2 `
    -MemoryStartupBytes 4GB `
    -NewVHDPath "C:\VMs\CLIENT01.vhdx" `
    -NewVHDSizeBytes 60GB `
    -SwitchName LAB
```

**Résultat :** la VM `CLIENT01` a été créée avec le statut `Operating normally`.

![24 — Création de la VM CLIENT01](images/24-creation-client.png)

### 8.2 Installation de Windows sur CLIENT01

J'ai utilisé le même fichier ISO de Windows Server 2022 que pour la première VM.

```powershell
Add-VMDvdDrive `
    -VMName "CLIENT01" `
    -Path "C:\ISO\en-us_windows_server_2022_updated_july_2023_x64_dvd_541692c3.iso"

Set-VMFirmware `
    -VMName "CLIENT01" `
    -FirstBootDevice (Get-VMDvdDrive -VMName "CLIENT01")
```

![25 — Association de l'image ISO à CLIENT01](images/25-iso-client.png)

J'ai démarré la machine virtuelle depuis Hyper-V et installé Windows. J'ai ensuite défini le mot de passe de son administrateur local, distinct du compte administrateur du domaine.

![26 — Configuration du compte administrateur local](images/26-installation-client.png)

### 8.3 Renommage du système Windows

**Environnement :** `CLIENT01` — PowerShell administrateur.

```powershell
Rename-Computer -NewName "CLIENT01" -Restart
```

Après le redémarrage, j'ai vérifié le nom de l'ordinateur et l'identité du compte local :

```powershell
whoami
hostname
```

**Résultat :** `client01\administrator` et `CLIENT01`.

![27 — Identification de CLIENT01 avant la jonction au domaine](images/27-hostname-client.png)

### 8.4 Configuration réseau du client

J'ai identifié la carte réseau, puis attribué une adresse IP statique à `CLIENT01` :

```powershell
Get-NetAdapter

New-NetIPAddress `
    -InterfaceAlias "Ethernet" `
    -IPAddress 172.16.8.20 `
    -PrefixLength 24 `
    -DefaultGateway 172.16.8.1
```

![28 — Configuration de l'IPv4 du client](images/28-ip-client.png)

J'ai configuré le DNS du client pour utiliser mon contrôleur de domaine. Ce paramètre est nécessaire à la résolution des noms et à la découverte du domaine Active Directory.

```powershell
Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 172.16.8.10

Get-NetIPConfiguration -InterfaceAlias "Ethernet"
```

| Paramètre vérifié | Valeur |
|---|---|
| IPv4Address | `172.16.8.20` |
| IPv4DefaultGateway | `172.16.8.1` |
| DNSServer | `172.16.8.10` |

![29 — Vérification de la configuration réseau de CLIENT01](images/29-reseau-client.png)

## 9. Exercice 9 — Jonction de CLIENT01 au domaine

**Environnement :** `CLIENT01` — PowerShell administrateur.

J'ai intégré le client à mon nouveau domaine avec le compte administrateur du domaine. J'ai utilisé `DOM300153405` dans l'identifiant, conformément au nom NetBIOS choisi lors de la création de la forêt.

```powershell
Add-Computer `
    -DomainName DC300153405.local `
    -Credential DOM300153405\Administrator `
    -Restart
```

J'ai saisi les identifiants du domaine dans la fenêtre d'authentification. La machine a ensuite redémarré.

![30 — Jonction de CLIENT01 au domaine](images/30-jonction-domaine.png)

### Vérification de la connexion au domaine

Après le redémarrage, j'ai ouvert une session sur `CLIENT01` avec `DOM300153405\Administrator` et exécuté :

```powershell
whoami
hostname
```

**Résultat obtenu :**

```text
dom300153405\administrator
CLIENT01
```

La connexion avec le compte du domaine est réussie. `CLIENT01` peut utiliser l'authentification Active Directory de mon nouveau domaine.

![31 — Connexion de l'administrateur du domaine sur CLIENT01](images/31-session-admin-domaine.png)

## 10. Tâche complémentaire — Création et test d'un utilisateur Active Directory

À la demande du professeur, en complément des exercices du README officiel, j'ai créé un compte utilisateur standard afin de vérifier qu'une personne sans privilèges administratifs peut également ouvrir une session sur `CLIENT01`.

### 10.1 Création de l'utilisateur Etudiant1

**Environnement :** `DC300153405` — PowerShell administrateur.

J'ai créé l'utilisateur `Etudiant1` dans l'OU `Students`, à l'intérieur de mon OU principale. Il s'agit d'un compte du domaine, et non d'un compte local sur `CLIENT01`.

```powershell
New-ADUser `
    -Name "Etudiant1" `
    -SamAccountName "Etudiant1" `
    -UserPrincipalName "Etudiant1@DC300153405.local" `
    -Path "OU=Students,OU=OU300153405,DC=DC300153405,DC=local" `
    -AccountPassword (Read-Host "Mot de passe" -AsSecureString) `
    -Enabled $true
```

J'ai saisi le mot de passe du compte à l'invite PowerShell. La commande a été exécutée sans erreur.

![32 — Création de l'utilisateur Etudiant1](images/32-creation-etudiant1.png)

### 10.2 Vérification du compte

```powershell
Get-ADUser -Identity "Etudiant1"
```

| Propriété | Résultat observé |
|---|---|
| Name | `Etudiant1` |
| SamAccountName | `Etudiant1` |
| ObjectClass | `user` |
| Enabled | `True` |
| UserPrincipalName | `Etudiant1@DC300153405.local` |
| DistinguishedName | `CN=Etudiant1,OU=Students,OU=OU300153405,DC=DC300153405,DC=local` |

Le compte est correctement créé, activé et placé dans l'OU `Students`.

![33 — Vérification du compte Etudiant1](images/33-verification-etudiant1.png)

### 10.3 Test de connexion à CLIENT01

**Environnement :** `CLIENT01` — console Hyper-V en mode de session de base.

J'ai ouvert une session Windows avec le compte `DOM300153405\Etudiant1`. J'ai ensuite lancé PowerShell dans la session de l'utilisateur et exécuté les commandes suivantes :

```powershell
hostname
whoami
```

**Résultat obtenu :**

```text
CLIENT01
dom300153405\etudiant1
```

Le chemin de la session PowerShell est `C:\Users\Etudiant1`. Le test confirme que le compte créé sur le contrôleur de domaine fonctionne sur la VM cliente.

![34 — Test final réussi avec Etudiant1 sur CLIENT01](images/34-session-etudiant1.png)

Le compte est resté un utilisateur standard ; je ne lui ai pas attribué de privilèges administratifs. Le test a été réalisé au moyen de la console Hyper-V, sans configuration RDP supplémentaire sur CLIENT01.

---

## Résultats du laboratoire

| Objectif | Résultat |
|---|---|
| Hyper-V disponible sur le serveur parent | ✅ Installé |
| Commutateur interne `LAB` | ✅ Créé |
| Passerelle `172.16.8.1/24` | ✅ Adresse Preferred |
| NAT `LABNAT` | ✅ Actif |
| Contrôleur de domaine à `172.16.8.10` | ✅ Configuré |
| Forêt `DC300153405.local` | ✅ Créée |
| Services AD DS et DNS | ✅ Running |
| OU principale et quatre sous-OU | ✅ Créées |
| `CLIENT01` à `172.16.8.20` | ✅ Configuré |
| Connexion sur CLIENT01 avec l'administrateur du domaine | ✅ Réussie |
| Compte `Etudiant1` dans Students | ✅ Créé et activé |
| Connexion sur CLIENT01 avec Etudiant1 | ✅ Réussie |

## Conclusion

Ce laboratoire m'a permis de mettre en pratique la virtualisation imbriquée et l'administration d'une infrastructure Active Directory indépendante. J'ai créé un réseau interne avec sa passerelle NAT, installé mon propre contrôleur de domaine et configuré une deuxième VM comme machine cliente.

J'ai adapté les chemins de stockage aux volumes disponibles sur mon serveur et choisi un nom NetBIOS distinct pour mon nouveau domaine. Enfin, j'ai validé le fonctionnement de l'authentification en ouvrant une session sur `CLIENT01` avec l'administrateur du domaine, puis avec l'utilisateur standard `Etudiant1` créé dans l'OU `Students`.

Le résultat final démontre que ma machine cliente peut utiliser les services de mon contrôleur de domaine et que l'authentification centralisée fonctionne dans mon architecture Hyper-V.

**Références du laboratoire :** [Consignes du professeur](../README.md) · [Liste de participation](../.scripts/Participation.md)
