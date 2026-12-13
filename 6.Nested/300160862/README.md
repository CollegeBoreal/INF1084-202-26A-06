# TP06 – Windows : Nested

**Nom et prénom :** Yamna Cherif  
**Matricule :** 300160862  
**Cours :** INF1084 – Administration Windows  
**Travail :** 6.Nested

## Introduction

Ce travail pratique consiste à mettre en place un laboratoire de virtualisation imbriquée avec Hyper-V. J’ai créé un réseau privé avec NAT, une machine virtuelle Windows Server 2022 jouant le rôle de contrôleur de domaine, une forêt Active Directory indépendante et une machine cliente nommée `CLIENT01`.

Le laboratoire est administré principalement avec Windows PowerShell. Les captures présentées dans ce document correspondent à mon propre environnement et à mon matricule.

## Objectifs

- Créer le commutateur Hyper-V interne `LAB`.
- Configurer un réseau privé et une passerelle NAT.
- Déployer le serveur `DC300160862`.
- Installer les rôles AD DS et DNS.
- Créer la forêt `DC300160862.local`.
- Organiser Active Directory avec des unités organisationnelles.
- Créer le groupe `Students` et les comptes `Etudiant1` et `Etudiant2`.
- Créer `CLIENT01`, puis préparer son intégration au domaine.

## Configuration du laboratoire

| Élément | Configuration |
|---|---|
| Serveur hôte assigné | `10.7.237.232` |
| Commutateur interne | `LAB` |
| Réseau privé | `172.16.31.0/24` |
| Passerelle NAT | `172.16.31.1` |
| Contrôleur de domaine | `DC300160862` |
| Adresse du contrôleur | `172.16.31.10` |
| Serveur DNS | `172.16.31.10` |
| Domaine AD DS | `DC300160862.local` |
| Client | `CLIENT01` |
| Adresse prévue du client | `172.16.31.20` |

## Architecture

```mermaid
flowchart TD
    H[Serveur hôte\n10.7.237.232] --> V[Hyper-V]
    V --> N[LAB + NAT\n172.16.31.0/24]
    N --> D[DC300160862\n172.16.31.10\nAD DS + DNS]
    N --> C[CLIENT01\n172.16.31.20]
```

---

## Exercice 2 – Création du réseau privé

Le commutateur interne `LAB` permet aux machines virtuelles du laboratoire de communiquer entre elles et avec l’interface virtuelle de l’hôte.

```powershell
New-VMSwitch -Name "LAB" -SwitchType Internal
Get-VMSwitch -Name "LAB"
```

### Captures de vérification

![Vérification initiale de l’environnement Hyper-V](images/capture-01.jpeg)

*Capture 01 – Vérification initiale de l’environnement Hyper-V sur le serveur assigné.*

![Configuration de l’interface vEthernet LAB](images/capture-02.jpeg)

*Capture 02 – Consultation de l’interface virtuelle `vEthernet (LAB)` et de son adresse privée.*

![Ouverture de l’environnement serveur](images/capture-03.jpeg)

*Capture 03 – Accès au serveur Windows utilisé comme hôte Hyper-V.*

![PowerShell sur le serveur hôte](images/capture-04.jpeg)

*Capture 04 – Ouverture de PowerShell pour administrer le laboratoire.*

![Vérifications réseau PowerShell](images/capture-05.jpeg)

*Capture 05 – Vérification des paramètres réseau depuis PowerShell.*

---

## Exercice 3 – Configuration de la passerelle NAT

L’interface virtuelle de l’hôte reçoit l’adresse `172.16.31.1/24`. Cette adresse agit comme passerelle du réseau privé. Le NAT permet ensuite aux machines imbriquées d’utiliser la connectivité de l’hôte.

```powershell
New-NetIPAddress `
    -IPAddress 172.16.31.1 `
    -PrefixLength 24 `
    -InterfaceAlias "vEthernet (LAB)"

New-NetNat `
    -Name "LABNAT" `
    -InternalIPInterfaceAddressPrefix "172.16.31.0/24"

Get-NetIPAddress -InterfaceAlias "vEthernet (LAB)"
Get-NetNat -Name "LABNAT"
```

![Test de connectivité externe](images/capture-06.jpeg)

*Capture 06 – Diagnostic de la connectivité avant la finalisation des paramètres réseau.*

![Premières commandes de diagnostic](images/capture-07.jpeg)

*Capture 07 – Messages PowerShell observés pendant le diagnostic.*

![Correction d’une commande DNS](images/capture-08.jpeg)

*Capture 08 – Première tentative de modification du DNS avec une syntaxe incorrecte.*

![Commande DNS corrigée](images/capture-09.jpeg)

*Capture 09 – Utilisation des paramètres `InterfaceAlias` et `ServerAddresses`.*

![Recherche d’assistance technique](images/capture-10.jpeg)

*Capture 10 – Recherche de la bonne procédure pendant la configuration.*

![Poursuite du diagnostic](images/capture-11.jpeg)

*Capture 11 – Poursuite du travail depuis le navigateur du serveur hôte.*

![Retour à Server Manager](images/capture-12.jpeg)

*Capture 12 – Retour aux outils d’administration du serveur.*

![Vérification DNS sur le serveur](images/capture-13.jpeg)

*Capture 13 – Consultation de la configuration DNS du serveur.*

![Syntaxe PowerShell DNS](images/capture-14.jpeg)

*Capture 14 – Correction de la commande `Set-DnsClientServerAddress`.*

---

## Exercice 4 – Création du contrôleur de domaine

La machine `DC300160862` a été créée en génération 2 avec 4 Go de mémoire, deux processeurs virtuels et un disque VHDX de 60 Go. Elle est reliée au commutateur `LAB`.

```powershell
$vmName = "DC300160862"

New-VM `
    -Name $vmName `
    -Generation 2 `
    -MemoryStartupBytes 4GB `
    -NewVHDPath "C:\Users\Public\Documents\Hyper-V\Virtual Hard Disks\DC300160862.vhdx" `
    -NewVHDSizeBytes 60GB `
    -SwitchName "LAB"

Set-VMProcessor -VMName $vmName -Count 2
Get-VM -Name $vmName
```

![Préparation de la machine virtuelle](images/capture-15.jpeg)

*Capture 15 – Préparation de la machine virtuelle du contrôleur de domaine.*

![Paramètres de la VM](images/capture-16.jpeg)

*Capture 16 – Consultation des paramètres de la VM dans Hyper-V.*

![Configuration du contrôleur](images/capture-17.jpeg)

*Capture 17 – Vérification de la configuration avant l’installation des rôles.*

---

## Exercice 5 – Installation d’Active Directory

Les rôles AD DS et DNS ont été installés sur `DC300160862`.

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
Install-WindowsFeature DNS -IncludeManagementTools
```

![Ajout des rôles et fonctionnalités](images/capture-18.jpeg)

*Capture 18 – Ouverture de l’assistant Add Roles and Features.*

![Sélection des rôles du serveur](images/capture-19.jpeg)

*Capture 19 – Sélection des rôles nécessaires au contrôleur de domaine.*

![Sélection de AD DS](images/capture-20.jpeg)

*Capture 20 – Activation du rôle Active Directory Domain Services.*

![Installation réussie](images/capture-21.jpeg)

*Capture 21 – Installation réussie de AD DS et des outils d’administration.*

![Notification de configuration](images/capture-22.jpeg)

*Capture 22 – Server Manager indique qu’une configuration supplémentaire est requise.*

---

## Configuration réseau du contrôleur

Le contrôleur de domaine utilise une adresse fixe. Son DNS préféré pointe vers lui-même, car Active Directory dépend du service DNS interne.

```powershell
New-NetIPAddress `
    -InterfaceAlias "Ethernet" `
    -IPAddress 172.16.31.10 `
    -PrefixLength 24 `
    -DefaultGateway 172.16.31.1

Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 172.16.31.10
```

![Ouverture des connexions réseau](images/capture-23.jpeg)

*Capture 23 – Ouverture des propriétés de la carte Ethernet.*

![Propriétés Ethernet](images/capture-24.jpeg)

*Capture 24 – Sélection du protocole IPv4.*

![Adresse IPv4 statique](images/capture-25.jpeg)

*Capture 25 – Configuration de `172.16.31.10/24`, de la passerelle et du DNS.*

---

## Exercice 6 – Création de la forêt

Le serveur a été promu comme premier contrôleur de la nouvelle forêt `DC300160862.local`.

```powershell
Install-ADDSForest `
    -DomainName "DC300160862.local" `
    -InstallDns:$true
```

Le mot de passe DSRM a été saisi de manière sécurisée et n’est pas reproduit dans ce document.

![Assistant de promotion](images/capture-26.jpeg)

*Capture 26 – Début de la configuration du nouveau domaine.*

![Options du contrôleur](images/capture-27.jpeg)

*Capture 27 – Configuration des options AD DS et DNS.*

![Redémarrage du serveur](images/capture-28.jpeg)

*Capture 28 – Redémarrage automatique après la promotion.*

![Écran de sécurité Windows](images/capture-29.jpeg)

*Capture 29 – Accès à l’écran de connexion après le redémarrage.*

![Authentification du domaine](images/capture-30.jpeg)

*Capture 30 – Première tentative d’authentification avec le compte du domaine.*

![Server Manager après promotion](images/capture-31.jpeg)

*Capture 31 – Server Manager s’ouvre correctement après la promotion.*

![Domaine affiché dans Local Server](images/capture-32.jpeg)

*Capture 32 – La page Local Server confirme le domaine `DC300160862.local`.*

---

## Exercice 7 – Structure Active Directory

Une unité d’organisation principale `OU300160862` a été créée. Elle contient les quatre sous-OU demandées : `Students`, `Groups`, `Workstations` et `Servers`.

```powershell
Import-Module ActiveDirectory

$base = "OU=OU300160862,DC=DC300160862,DC=local"

New-ADOrganizationalUnit -Name "OU300160862"

foreach ($name in @("Students","Groups","Workstations","Servers")) {
    if (-not (Get-ADOrganizationalUnit `
        -Filter "Name -eq '$name'" `
        -SearchBase $base `
        -SearchScope OneLevel `
        -ErrorAction SilentlyContinue)) {

        New-ADOrganizationalUnit `
            -Name $name `
            -Path $base `
            -ProtectedFromAccidentalDeletion $true
    }
}
```

![Ouverture de Active Directory Users and Computers](images/capture-33.jpeg)

*Capture 33 – Ouverture de la console Active Directory Users and Computers.*

![Conteneurs du domaine](images/capture-34.jpeg)

*Capture 34 – Affichage des conteneurs et unités d’organisation du domaine.*

![OU principale](images/capture-35.jpeg)

*Capture 35 – Présence de `OU300160862` et de ses sous-unités.*

![Création d’une sous-OU](images/capture-36.jpeg)

*Capture 36 – Création d’une unité d’organisation dans la structure demandée.*

![Structure AD obtenue](images/capture-37.jpeg)

*Capture 37 – Vérification visuelle de la structure Active Directory.*

### Correction et vérification avec PowerShell Direct

La sous-OU `Groups` avait d’abord été placée par erreur sous `Students`. Elle a été déplacée au bon niveau avec PowerShell. La vérification finale affiche les quatre sous-OU directement dans `OU300160862`.

```powershell
Enter-PSSession -VMName "DC300160862" -Credential (Get-Credential)

$base = "OU=OU300160862,DC=DC300160862,DC=local"
$wrong = "OU=Groups,OU=Students,$base"

if (Get-ADOrganizationalUnit -Identity $wrong -ErrorAction SilentlyContinue) {
    Set-ADOrganizationalUnit -Identity $wrong -ProtectedFromAccidentalDeletion $false
    Move-ADObject -Identity $wrong -TargetPath $base
    Set-ADOrganizationalUnit -Identity "OU=Groups,$base" -ProtectedFromAccidentalDeletion $true
}
```

![Console AD avant PowerShell](images/capture-38.jpeg)

*Capture 38 – Vérification de la structure avant de poursuivre avec PowerShell.*

![Première tentative PowerShell Direct](images/capture-39.jpeg)

*Capture 39 – Première tentative de connexion PowerShell Direct et message d’identifiants invalides.*

![Connexion PowerShell Direct réussie](images/capture-40.jpeg)

*Capture 40 – Connexion réussie à `DC300160862` avec le compte administrateur du domaine.*

![Création et correction des OU](images/capture-41.jpeg)

*Capture 41 – Création, déplacement et vérification des quatre sous-OU.*

---

## Groupe Students et comptes étudiants

Le groupe global de sécurité `Students` a été créé dans l’OU `Groups`. Les utilisateurs `Etudiant1` et `Etudiant2` ont été créés dans l’OU `Students`, activés, puis ajoutés au groupe.

```powershell
$groupsOU = "OU=Groups,$base"
$studentsOU = "OU=Students,$base"

New-ADGroup `
    -Name "Students" `
    -SamAccountName "Students" `
    -GroupScope Global `
    -GroupCategory Security `
    -Path $groupsOU

$password = Read-Host "Mot de passe temporaire" -AsSecureString

foreach ($user in @("Etudiant1","Etudiant2")) {
    New-ADUser `
        -Name $user `
        -SamAccountName $user `
        -UserPrincipalName "$user@DC300160862.local" `
        -Path $studentsOU `
        -AccountPassword $password `
        -Enabled $true `
        -ChangePasswordAtLogon $false

    Add-ADGroupMember -Identity "Students" -Members $user
}

Get-ADUser -SearchBase $studentsOU -Filter * |
    Select-Object Name,Enabled

Get-ADGroupMember "Students" |
    Select-Object Name,ObjectClass
```

![Utilisateurs et groupe Students](images/capture-42.jpeg)

*Capture 42 – Résultats PowerShell confirmant les comptes activés et les membres du groupe `Students`.*

---

## Exercice 8 – Création de CLIENT01

La VM `CLIENT01` a été créée en génération 2 avec 4 Go de mémoire, deux processeurs et un disque dynamique de 60 Go.

```powershell
$vmName = "CLIENT01"
$vhdPath = "C:\Users\Public\Documents\Hyper-V\Virtual Hard Disks\CLIENT01.vhdx"
$isoPath = "C:\Users\Public\Documents\WindowsServer2022.iso"

New-VM `
    -Name $vmName `
    -Generation 2 `
    -MemoryStartupBytes 4GB `
    -NewVHDPath $vhdPath `
    -NewVHDSizeBytes 60GB `
    -SwitchName "LAB"

Set-VMProcessor -VMName $vmName -Count 2
Set-VMMemory -VMName $vmName -DynamicMemoryEnabled $false

Add-VMDvdDrive -VMName $vmName -Path $isoPath
$dvd = Get-VMDvdDrive -VMName $vmName
Set-VMFirmware -VMName $vmName -FirstBootDevice $dvd

Get-VM -Name $vmName |
    Select-Object Name,State,Generation,MemoryAssigned
```

L’image ISO utilisée était déjà disponible sur le serveur du laboratoire :

```text
C:\Users\Public\Documents\WindowsServer2022.iso
```

![Création de CLIENT01](images/capture-43.jpeg)

*Capture 43 – Commandes PowerShell utilisées pour préparer CLIENT01.*

![Vérification de CLIENT01](images/capture-44.jpeg)

*Capture 44 – Vérification des ressources et de l’état de la machine virtuelle.*

![CLIENT01 éteinte](images/capture-45.jpeg)

*Capture 45 – La console Hyper-V confirme que CLIENT01 existe et qu’elle est éteinte.*

![Démarrage depuis le DVD](images/capture-46.jpeg)

*Capture 46 – Le message demande d’appuyer sur une touche pour démarrer depuis le DVD virtuel.*

![Démarrage PXE](images/capture-47.jpeg)

*Capture 47 – Le délai du DVD étant dépassé, la VM tente ensuite un démarrage PXE.*

![Nouvelle tentative de démarrage](images/capture-48.jpeg)

*Capture 48 – Nouvelle tentative de démarrage de CLIENT01 depuis l’image ISO.*

### Vérification du disque et de l’ISO

```powershell
Stop-VM -Name "CLIENT01" -TurnOff -Force -ErrorAction SilentlyContinue
Get-VM -Name "CLIENT01"
Get-VMHardDiskDrive -VMName "CLIENT01"
Get-VMDvdDrive -VMName "CLIENT01"
```

Les résultats confirment que le disque `CLIENT01.vhdx` et l’image `WindowsServer2022.iso` sont bien attachés à la machine virtuelle.

---

## Exercice 9 – Intégration prévue de CLIENT01 au domaine

L’installation et l’intégration finale de CLIENT01 restent à terminer. Après l’installation de Windows, la configuration attendue est la suivante :

```powershell
New-NetIPAddress `
    -InterfaceAlias "Ethernet" `
    -IPAddress 172.16.31.20 `
    -PrefixLength 24 `
    -DefaultGateway 172.16.31.1

Set-DnsClientServerAddress `
    -InterfaceAlias "Ethernet" `
    -ServerAddresses 172.16.31.10

Test-Connection 172.16.31.10
Resolve-DnsName DC300160862.local

Add-Computer `
    -DomainName "DC300160862.local" `
    -Credential (Get-Credential) `
    -Restart
```

Après le redémarrage, les commandes suivantes permettront de confirmer l’intégration :

```powershell
Get-CimInstance Win32_ComputerSystem |
    Select-Object Name,Domain,PartOfDomain

Get-ADComputer -Identity "CLIENT01"
```

Le résultat attendu pour `PartOfDomain` est `True`.

## État d’avancement

| Étape | État |
|---|---|
| Réseau privé LAB | ✅ Terminé |
| Passerelle NAT | ✅ Terminée |
| Création de DC300160862 | ✅ Terminée |
| Configuration IP du DC | ✅ Terminée |
| Installation AD DS et DNS | ✅ Terminée |
| Forêt DC300160862.local | ✅ Terminée |
| OU principale et sous-OU | ✅ Terminées |
| Groupe Students | ✅ Terminé |
| Etudiant1 et Etudiant2 | ✅ Créés et activés |
| Création de CLIENT01 | ✅ Terminée |
| Disque et ISO attachés | ✅ Vérifiés |
| Installation Windows sur CLIENT01 | ⏳ À terminer |
| Adresse 172.16.31.20 | ⏳ À configurer |
| Jonction au domaine | ⏳ À terminer |

## Difficultés rencontrées

- Certaines commandes PowerShell ont d’abord été saisies avec une syntaxe incorrecte, puis corrigées.
- La sous-OU `Groups` a été créée au mauvais emplacement, puis déplacée au bon niveau.
- La première connexion PowerShell Direct a échoué à cause des identifiants, puis la connexion a réussi avec le compte du domaine.
- La console de CLIENT01 ne capturait pas la touche demandée pour démarrer depuis le DVD. La VM poursuivait alors vers le démarrage PXE.

Ces difficultés ont permis d’utiliser des commandes de diagnostic et de vérifier précisément les paramètres Hyper-V, Active Directory, le disque VHDX et l’image ISO.

## Conclusion

Ce travail m’a permis de créer un environnement Hyper-V imbriqué avec un réseau privé isolé, une passerelle NAT, un contrôleur de domaine Windows Server 2022, les services AD DS et DNS ainsi qu’une structure Active Directory adaptée à mon matricule. Les unités organisationnelles, le groupe `Students` et les deux comptes étudiants sont opérationnels.

La machine virtuelle `CLIENT01` est créée et son support d’installation est correctement attaché. La dernière étape consiste à terminer l’installation de Windows, lui attribuer l’adresse `172.16.31.20` et la joindre au domaine `DC300160862.local`.
