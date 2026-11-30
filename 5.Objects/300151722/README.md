
# Laboratoire 5 — Objets Active Directory, partage SMB, GPO et RDP

**Cours :** INF1084 — Administration Windows  
**Nom :** Oustani Islam  
**Numéro étudiant :** 300151722  
**Environnement :** Windows Server 2022 Datacenter  
**Domaine :** DC300151722.local

## Informations de connexion

| Élément | Configuration |
|---|---|
| Serveur principal | VM01 |
| Adresse IP principale | 10.7.237.206 |
| Contrôleur de domaine | DC300151722 |
| Nom NetBIOS | DC151722 |
| Machine cliente | CLIENT01 |
| Compte administrateur du domaine | DC151722\Administrator |
| Utilisateur testé | DC151722\Etudiant1 |
| Mot de passe du laboratoire | Boreal@2026 |

---

## Objectif

L'objectif de ce laboratoire est de manipuler les objets Active Directory et de configurer les services réseau dans un environnement Windows Server 2022.

Les principales tâches sont :

- Vérifier le domaine Active Directory.
- Créer des unités d'organisation (OU).
- Créer un groupe Active Directory Students.
- Créer des comptes utilisateurs.
- Configurer un partage SMB.
- Créer une stratégie de groupe (GPO).
- Configurer le lecteur réseau Z: avec Drive Maps.
- Activer et vérifier Remote Desktop (RDP).
- Vérifier l'accès depuis CLIENT01.

---

## 1. Architecture de l'environnement

| Élément | Configuration |
|---|---|
| Serveur Hyper-V | VM01 |
| Adresse IP de VM01 | 10.7.237.206 |
| Contrôleur de domaine | DC300151722 |
| IP du contrôleur | 172.16.17.10 |
| Machine cliente | CLIENT01 |
| IP du client | 172.16.17.20 |
| Domaine | DC300151722.local |
| Nom NetBIOS | DC151722 |
| OU principale | OU300151722 |
| OU des utilisateurs | Students |
| Dossier partagé | C:\SharedResources |
| Partage SMB | \\10.7.237.206\SharedResources |
| Lecteur réseau | Z: |
| GPO | MapSharedFolder |

### Schéma de l'architecture

```text
VM01 — 10.7.237.206
│
├── Hyper-V
│   │
│   ├── DC300151722
│   │   ├── IP : 172.16.17.10
│   │   ├── Domaine : DC300151722.local
│   │   └── Active Directory + DNS
│   │
│   └── CLIENT01
│       ├── IP : 172.16.17.20
│       └── Membre du domaine
│
└── Partage SMB
    ├── C:\SharedResources
    ├── \\10.7.237.206\SharedResources
    └── Lecteur réseau Z:
```

VM01 est le serveur principal Hyper-V et n'est pas membre du domaine Active Directory. Le contrôleur de domaine est une machine virtuelle distincte.

---

## 2. Vérification du domaine Active Directory

Sur DC300151722, les commandes suivantes permettent de vérifier le domaine :

```powershell
Get-ADDomain
Get-ADForest
```

Résultats :

```text
DNSRoot     : DC300151722.local
NetBIOSName : DC151722
```

### Vérification des unités d'organisation

```powershell
Get-ADOrganizationalUnit -Filter * | Format-Table Name, DistinguishedName -AutoSize
```

Les unités d'organisation configurées sont :

- OU300151722
- Students
- Groups
- Workstations
- Servers

Le chemin de l'OU Students est :

```text
OU=Students,OU=OU300151722,DC=DC300151722,DC=local
```

### PHOTO 1 — VÉRIFICATION ACTIVE DIRECTORY

<img width="1060" height="1010" alt="1" src="https://github.com/user-attachments/assets/f2f560da-a2b8-486e-a1ea-03ce41b45092" />

---

## 3. Création du groupe et des utilisateurs Active Directory

Le groupe Active Directory Students permet de regrouper les utilisateurs du laboratoire.

Les comptes prévus sont :

```text
Etudiant1
Etudiant2
```

### Vérification du groupe

```powershell
Get-ADGroup -Identity "Students"
```

### Vérification des utilisateurs

```powershell
Get-ADUser -Filter * -SearchBase "OU=Students,OU=OU300151722,DC=DC300151722,DC=local"
```

### Vérification des membres du groupe

```powershell
Get-ADGroupMember -Identity "Students"
```

Le compte Etudiant1 a été créé et vérifié dans l'OU Students avec l'état Enabled : True.

### Connexion de Etudiant1

La connexion avec le compte :

```text
DC151722\Etudiant1
```

a été effectuée avec succès depuis CLIENT01.

Commandes utilisées :

```powershell
whoami
hostname
```

Résultat :

```text
dc151722\etudiant1
CLIENT01
```

---

## 4. Création du dossier partagé SMB

Le professeur vérifie le partage situé sur VM01 à l'adresse :

```text
\\10.7.237.206\SharedResources
```

Le dossier a été créé sur VM01 avec PowerShell.

### Création du dossier

```powershell
New-Item -Path "C:\SharedResources" -ItemType Directory -Force
```

### Création du partage SMB

```powershell
New-SmbShare -Name "SharedResources" -Path "C:\SharedResources" -ReadAccess "Authenticated Users" -FullAccess "Administrators"
```

### Vérification

```powershell
Get-SmbShare -Name SharedResources
Get-SmbShareAccess -Name SharedResources
Test-Path "C:\SharedResources"
```

Résultats obtenus :

```text
Name            Path
----            ----
SharedResources C:\SharedResources
```

Les autorisations SMB configurées sont :

| Groupe | Autorisation |
|---|---|
| Administrators | Full |
| Authenticated Users | Read |

Le partage existe et son état est Online.

### PHOTO 2 — CRÉATION DU PARTAGE SMB

<img width="1076" height="1006" alt="2" src="https://github.com/user-attachments/assets/f052de95-aa29-4695-a432-3ff32602a0a3" />

---

## 5. Vérification de l'accès SMB depuis CLIENT01

J'ai vérifié la communication entre CLIENT01 et VM01.

### Test du port SMB

```powershell
Test-NetConnection 10.7.237.206 -Port 445
```

Résultat :

```text
TcpTestSucceeded : True
```

Le port SMB 445 est accessible.

### Premier test du partage

```powershell
Test-Path "\\10.7.237.206\SharedResources"
```

Le premier test a retourné False, indiquant que le partage n'était pas accessible avec l'authentification utilisée.

### Connexion avec un compte local de VM01

Pour vérifier l'accès, un compte local nommé LabShare a été utilisé.

```powershell
net use Z: \\10.7.237.206\SharedResources /user:VM01\LabShare *
```

Après saisie du mot de passe, la connexion a réussi.

### Vérification du lecteur

```powershell
Get-PSDrive Z
dir Z:\
```

Résultat :

```text
Name  Provider    Root
----  --------    ----
Z     FileSystem  \\10.7.237.206\SharedResources
```

Le dossier partagé est accessible depuis CLIENT01.

### PHOTO 3 — ANCIENNE CONFIGURATION DU LECTEUR

<img width="1012" height="955" alt="3" src="https://github.com/user-attachments/assets/9ee4cc76-9b56-47a8-91fd-bc522ba3889e" />

### PHOTO 5 — PREMIÈRE CONNEXION SMB RÉUSSIE

<img width="982" height="530" alt="Connexion SMB" src="https://github.com/user-attachments/assets/85e59775-5943-4cb9-8724-c90415f301c5" />

---

## 6. Création de la GPO MapSharedFolder

Une stratégie de groupe nommée MapSharedFolder a été utilisée pour configurer le lecteur réseau Z:.

### Vérification de la GPO

Sur DC300151722 :

```powershell
Import-Module GroupPolicy
Get-GPO -Name "MapSharedFolder"
```

La commande a confirmé que la GPO existait déjà.

Résultats :

```text
DisplayName : MapSharedFolder
DomainName  : DC300151722.local
GpoStatus   : AllSettingsEnabled
```

### Liaison à l'OU Students

La GPO a été liée à l'OU Students avec PowerShell :

```powershell
New-GPLink -Name "MapSharedFolder" -Target "OU=Students,OU=OU300151722,DC=DC300151722,DC=local"
```

### Vérification

```powershell
Get-GPInheritance -Target "OU=Students,OU=OU300151722,DC=DC300151722,DC=local"
```

Résultat obtenu :

```text
Name     : students
GpoLinks : {MapSharedFolder}
```

La stratégie est liée à l'OU Students et la liaison est activée.

---

## 7. Configuration du lecteur Z: dans Drive Maps

La stratégie MapSharedFolder a été configurée dans Group Policy Management Editor.

Chemin :

```text
User Configuration
└── Preferences
    └── Windows Settings
        └── Drive Maps
            └── Z:
```

### Paramètres configurés

| Paramètre | Valeur |
|---|---|
| Action | Update |
| Location | \\10.7.237.206\SharedResources |
| Reconnect | Activé |
| Label as | SharedResources |
| Drive Letter | Z: |
| Connect as | Non renseigné |

### PHOTO 8 — CONFIGURATION DE LA GPO DRIVE MAPS

<img width="663" height="566" alt="PHOTO 8 - Configuration Drive Maps" src="https://github.com/user-attachments/assets/b042b52c-6e31-4f76-be86-eeee2ad26478" />

La capture montre la configuration du lecteur réseau Z: dans la GPO MapSharedFolder.

---

## 8. Application de la GPO sur CLIENT01

Après la configuration, j'ai ouvert une session sur CLIENT01 avec :

```text
DC151722\Etudiant1
```

### Actualisation des stratégies

```powershell
gpupdate /force
```

Résultat :

```text
Computer Policy update has completed successfully.
User Policy update has completed successfully.
```

### Vérification des stratégies appliquées

```powershell
gpresult /r
```

Dans la section Applied Group Policy Objects, la stratégie suivante apparaît :

```text
MapSharedFolder
```

Cela confirme que la GPO est appliquée à l'utilisateur Etudiant1.

### PHOTO 10 — VÉRIFICATION DE GPO MAPSHAREDFOLDER

\\\\\\\\\ PHOTO 10 — GPO MAPSHAREDFOLDER APPLIQUÉE /////////

---

## 9. Vérification finale du lecteur réseau Z:

Après une nouvelle ouverture de session avec Etudiant1 sur CLIENT01, les commandes suivantes ont été exécutées :

```powershell
whoami
hostname
net use
Get-PSDrive Z
```

Résultats :

```text
Utilisateur : dc151722\etudiant1
Machine     : CLIENT01

Status  Local  Remote
------  -----  -------------------------------
OK      Z:     \\10.7.237.206\SharedResources
```

La commande Get-PSDrive Z confirme également :

```text
Z:  FileSystem  \\10.7.237.206\SharedResources
```

Le lecteur réseau Z: est accessible après reconnexion avec Etudiant1.

Une connexion manuelle avec les identifiants locaux VM01\LabShare avait cependant été réalisée auparavant. Il reste à confirmer le fonctionnement sur une session sans identifiants SMB préalablement enregistrés pour valider entièrement l'authentification automatique.

### PHOTO 9 — VÉRIFICATION DU LECTEUR Z SUR CLIENT01

<img width="1005" height="558" alt="PHOTO 9 - Vérification du lecteur Z" src="https://github.com/user-attachments/assets/55f08bae-d2f8-4cbc-8e72-2b77974c3b69" />

---

## 10. Configuration de Remote Desktop (RDP)

Remote Desktop permet de se connecter à une machine à distance.

### Activation de RDP

```powershell
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0
```

### Vérification

```powershell
Get-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections"
```

Résultat attendu lorsque RDP est activé :

```text
fDenyTSConnections : 0
```

### Activation du pare-feu RDP

```powershell
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"
```

### Vérification

```powershell
Get-NetFirewallRule -DisplayGroup "Remote Desktop" | Select-Object DisplayName, Enabled
```

### Autorisation de Etudiant1 sur CLIENT01

Sur CLIENT01, le compte Etudiant1 a été ajouté au groupe Remote Desktop Users.

```powershell
Add-LocalGroupMember -Group "Remote Desktop Users" -Member "DC151722\Etudiant1"
```

Vérification :

```powershell
Get-LocalGroupMember -Group "Remote Desktop Users"
```

Résultat :

```text
DC151722\Etudiant1
```

Le service Remote Desktop Services a été vérifié :

```powershell
Get-Service TermService
```

Résultat :

```text
Status  Name
------- -----------
Running TermService
```

L'utilisateur Etudiant1 a ensuite réussi à ouvrir une session sur CLIENT01.

Le test RDP demandé par le professeur vers VM01 (10.7.237.206) doit être validé séparément.

### PHOTO 4 — CONFIGURATION RDP

<img width="1037" height="972" alt="4" src="https://github.com/user-attachments/assets/9a2332f9-3589-482e-a84f-c2eaeedb80b3" />

---

## 11. Scripts PowerShell

Deux scripts sont présents dans le dépôt GitHub.

### utilisateurs1.ps1

Ce script documente :

- La création des utilisateurs.
- La création du groupe Students.
- L'ajout des utilisateurs au groupe.
- La création d'un dossier partagé.
- La configuration d'un partage SMB.

[Consulter utilisateurs1.ps1](utilisateurs1.ps1)

### utilisateurs2.ps1

Ce script documente :

- La création de la GPO MapSharedFolder.
- La liaison avec une OU.
- La préparation d'un script pour le lecteur Z:.

[Consulter utilisateurs2.ps1](utilisateurs2.ps1)

Les scripts initiaux utilisaient certains anciens chemins, notamment SRV300151722 et une OU Students directement sous le domaine. La configuration actuelle vérifiée est celle décrite dans ce README. Les anciens scripts doivent être adaptés avant toute nouvelle exécution.

---

## 12. Résultats du laboratoire

| Élément | Résultat |
|---|---|
| Domaine Active Directory | Vérifié |
| Contrôleur DC300151722 | Fonctionnel |
| Machine CLIENT01 | Fonctionnelle |
| OU Students | Vérifiée |
| Compte Etudiant1 | Créé et activé |
| Connexion Etudiant1 | Réussie |
| Partage SMB SharedResources | Créé |
| Connexion SMB port 445 | Réussie |
| Lecteur Z: | Accessible |
| GPO MapSharedFolder | Créée et liée |
| GPO appliquée à Etudiant1 | Confirmée |
| Lecteur Z: après reconnexion | Présent, statut OK |
| Remote Desktop sur CLIENT01 | Configuré |
| Accès RDP à VM01 par le professeur | À confirmer |

---

## Conclusion

Ce laboratoire m'a permis de mieux comprendre l'administration des objets Active Directory et des ressources réseau sous Windows Server 2022.

J'ai pu :

- Vérifier le domaine Active Directory.
- Utiliser les unités d'organisation.
- Vérifier les utilisateurs et les groupes.
- Configurer un partage SMB sur VM01.
- Tester l'accès au partage depuis CLIENT01.
- Créer et lier une stratégie de groupe.
- Configurer le lecteur Z: avec Drive Maps.
- Vérifier l'application de la GPO avec gpresult.
- Vérifier l'accès au lecteur réseau après reconnexion.
- Configurer les autorisations RDP sur CLIENT01.

**Résultat final :** le domaine DC300151722.local fonctionne, la GPO MapSharedFolder est appliquée à Etudiant1, et le lecteur Z: est accessible depuis CLIENT01.

La vérification de l'accès RDP au serveur principal VM01 reste à compléter selon les exigences du professeur.
