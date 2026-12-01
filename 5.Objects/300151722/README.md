
# Laboratoire 5 — Objets Active Directory, partage SMB, GPO et RDP

**Cours :** INF1084 — Administration Windows  
**Nom :** Oustani Islam  
**Numéro étudiant :** 300151722  
**Système :** Windows Server 2022 Datacenter  
**Domaine :** DC300151722.local

---

## Informations de connexion

| Élément | Configuration |
|---|---|
| Serveur principal | VM01 |
| Adresse IP principale | 10.7.237.206 |
| Contrôleur de domaine | DC300151722 |
| Adresse IP du contrôleur | 172.16.17.10 |
| Machine cliente | CLIENT01 |
| Adresse IP cliente | 172.16.17.20 |
| Domaine Active Directory | DC300151722.local |
| Nom NetBIOS | DC151722 |
| Administrateur du domaine | DC151722\Administrator |
| Utilisateur testé | DC151722\Etudiant1 |
| Compte de test RDP | VM01\LabRDP |
| Mot de passe utilisé pendant le laboratoire | Boreal@2026 |
| Mot de passe demandé par le professeur pour Etudiant1 | Pass123! — modification à effectuer |

> Remarque : les mots de passe ci-dessus sont des identifiants de laboratoire. Il faut éviter de publier des identifiants actifs dans un dépôt public.

---

## Objectif

L'objectif de ce laboratoire est de manipuler les objets Active Directory, de configurer un partage réseau SMB, une stratégie de groupe et de vérifier les accès à distance.

Les tâches principales sont :

- Vérifier le domaine Active Directory.
- Créer et gérer des unités d'organisation.
- Créer un mgroupe Students et des utilisateurs.
- Configurer un dossier partagé SMB.
- Créer et lier une GPO MapSharedFolder.
- Configurer automatiquement le lecteur réseau Z:.
- Vérifier les stratégies appliquées aux utilisateurs.
- Activer et tester Remote Desktop.
- Vérifier la communication entre les machines.

---

## 1. Architecture de l'environnement

| Élément | Configuration |
|---|---|
| Serveur Hyper-V | VM01 |
| IP de VM01 | 10.7.237.206 |
| Réseau privé | 172.16.17.0/24 |
| Passerelle NAT | 172.16.17.1 |
| Contrôleur de domaine | DC300151722 |
| IP du contrôleur | 172.16.17.10 |
| Client | CLIENT01 |
| IP du client | 172.16.17.20 |
| Domaine | DC300151722.local |
| NetBIOS | DC151722 |
| OU principale | OU300151722 |
| OU utilisateurs | Students |
| Partage SMB | SharedResources |
| Chemin réseau | \\10.7.237.206\SharedResources |
| Lecteur réseau | Z: |
| GPO | MapSharedFolder |

### Schéma de l'architecture

```text
VM01 — 10.7.237.206
│
├── Hyper-V
│   │
│   ├── DC300151722
│   │   ├── 172.16.17.10
│   │   ├── Active Directory
│   │   ├── DNS
│   │   └── DC300151722.local
│   │
│   └── CLIENT01
│       ├── 172.16.17.20
│       ├── Membre du domaine
│       └── Utilisateur Etudiant1
│
├── Partage SMB
│   ├── C:\SharedResources
│   └── \\10.7.237.206\SharedResources
│
└── Remote Desktop
    ├── Port TCP 3389
    └── Compte local VM01\LabRDP
```

VM01 est l'hôte Hyper-V du laboratoire et n'est pas membre du domaine Active Directory.

---

## 2. Vérification du domaine Active Directory

Sur DC300151722, les commandes suivantes ont été utilisées :

```powershell
Get-ADDomain
Get-ADForest
```

Résultat :

```text
DNSRoot     : DC300151722.local
NetBIOSName : DC151722
```

### Vérification des unités d'organisation

```powershell
Get-ADOrganizationalUnit -Filter * | Format-Table Name, DistinguishedName -AutoSize
```

Les unités d'organisation sont :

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

<img width="1060" height="1010" alt="Photo 1 - Active Directory" src="https://github.com/user-attachments/assets/f2f560da-a2b8-486e-a1ea-03ce41b45092" />

---

## 3. Création du groupe et des utilisateurs Active Directory

Un groupe Active Directory nommé Students a été préparé pour regrouper les comptes étudiants.

Les utilisateurs du laboratoire sont :

```text
Etudiant1
Etudiant2
```

### Vérification du groupe

```powershell
Get-ADGroup -Identity Students
```

### Vérification des utilisateurs

```powershell
Get-ADUser -Filter * -SearchBase "OU=Students,OU=OU300151722,DC=DC300151722,DC=local"
```

### Vérification des membres du groupe

```powershell
Get-ADGroupMember -Identity Students
```

Le compte Etudiant1 a été créé et activé avec succès.

### Vérification de connexion

Sur CLIENT01 :

```powershell
whoami
hostname
```

Résultat obtenu :

```text
dc151722\etudiant1
CLIENT01
```

Cela confirme que Etudiant1 peut ouvrir une session sur CLIENT01.

---

## 4. Création du partage SMB

Un dossier partagé a été configuré sur le serveur VM01.

### Emplacement du dossier

```text
C:\SharedResources
```

### Nom du partage

```text
SharedResources
```

### Création du dossier

```powershell
New-Item -Path "C:\SharedResources" -ItemType Directory -Force
```

### Configuration du partage

```powershell
New-SmbShare -Name "SharedResources" -Path "C:\SharedResources" -ReadAccess "Authenticated Users" -FullAccess "Administrators"
```

### Vérification du partage

```powershell
Get-SmbShare -Name SharedResources
```

Résultat :

```text
Name            Path
----            ----
SharedResources C:\SharedResources
```

### Vérification des permissions SMB

```powershell
Get-SmbShareAccess -Name SharedResources
```

Résultat obtenu :

| Compte ou groupe | Autorisation |
|---|---|
| Administrators | Full |
| Authenticated Users | Read |

Le partage existe et son état est Online.

### PHOTO 2 — CONFIGURATION DU PARTAGE SMB

<img width="1076" height="1006" alt="Photo 2 - Partage SMB" src="https://github.com/user-attachments/assets/f052de95-aa29-4695-a432-3ff32602a0a3" />

---

## 5. Vérification de l'accès SMB depuis CLIENT01

### Test de connectivité SMB

Depuis CLIENT01 :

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

Résultat initial :

```text
False
```

Le partage était accessible au niveau réseau, mais l'authentification utilisée n'était pas suffisante pour accéder aux fichiers.

### Connexion avec un compte local

Un compte local LabShare a été créé sur VM01 pour vérifier le partage.

Depuis CLIENT01 :

```powershell
net use Z: \\10.7.237.206\SharedResources /user:VM01\LabShare *
```

Après saisie du mot de passe correct :

```text
The command completed successfully.
```

### Vérification du lecteur Z:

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

Le partage SMB est désormais accessible depuis CLIENT01 avec l'authentification locale configurée.

### PHOTO 3 — CONFIGURATION INITIALE DU LECTEUR

<img width="1012" height="955" alt="Photo 3 - Lecteur réseau" src="https://github.com/user-attachments/assets/9ee4cc76-9b56-47a8-91fd-bc522ba3889e" />

### PHOTO 5 — CONNEXION SMB RÉUSSIE

<img width="982" height="530" alt="Photo 5 - Connexion SMB" src="https://github.com/user-attachments/assets/85e59775-5943-4cb9-8724-c90415f301c5" />

---

## 6. Création de la GPO MapSharedFolder

Une stratégie de groupe nommée MapSharedFolder a été créée pour le mappage du lecteur réseau Z:.

### Vérification de la GPO

Sur DC300151722 :

```powershell
Import-Module GroupPolicy
Get-GPO -Name "MapSharedFolder"
```

Résultat :

```text
DisplayName : MapSharedFolder
DomainName  : DC300151722.local
GpoStatus   : AllSettingsEnabled
```

### Liaison avec l'OU Students

```powershell
New-GPLink -Name "MapSharedFolder" -Target "OU=Students,OU=OU300151722,DC=DC300151722,DC=local"
```

La commande a permis de lier la GPO à l'OU Students.

### Vérification de la liaison

```powershell
Get-GPInheritance -Target "OU=Students,OU=OU300151722,DC=DC300151722,DC=local"
```

Résultat :

```text
Name     : students
GpoLinks : {MapSharedFolder}
```

La GPO est correctement liée et activée.

### PHOTO 6 — GPO MAPSHAREDFOLDER LIÉE À STUDENTS

\\\\\\\\\ PHOTO 6 — LIAISON DE LA GPO /////////

---

## 7. Configuration du lecteur réseau Z: avec Drive Maps

La stratégie MapSharedFolder a été configurée dans Group Policy Management Editor.

Chemin utilisé :

```text
User Configuration
└── Preferences
    └── Windows Settings
        └── Drive Maps
```

Dans Drive Maps, un lecteur réseau Z: a été ajouté.

### Paramètres

| Paramètre | Valeur |
|---|---|
| Action | Update |
| Location | \\10.7.237.206\SharedResources |
| Reconnect | Activé |
| Label as | SharedResources |
| Drive Letter | Z: |
| Connect as | Vide |

Cette configuration permet à la stratégie d'effectuer le mappage du lecteur Z: pour les utilisateurs concernés, sous réserve des autorisations et de l'authentification sur le serveur SMB.

### PHOTO 8 — CONFIGURATION GPO DRIVE MAPS

![Photo 8 - Configuration du lecteur Z](images/8.png)

---

## 8. Application de la GPO sur CLIENT01

Après avoir configuré MapSharedFolder, une session a été ouverte sur CLIENT01 avec le compte :

```text
DC151722\Etudiant1
```

### Actualisation des stratégies

```powershell
gpupdate /force
```

Résultats :

```text
Computer Policy update has completed successfully.
User Policy update has completed successfully.
```

### Vérification des stratégies appliquées

```powershell
gpresult /r
```

Dans la section USER SETTINGS :

```text
Applied Group Policy Objects
----------------------------
MapSharedFolder
```

Le résultat confirme que la GPO MapSharedFolder est appliquée à Etudiant1.

### PHOTO 10 — APPLICATION DE LA GPO MAPSHAREDFOLDER

\\\\\\\\\ PHOTO 10 — GPRESULT MAPSHAREDFOLDER /////////

---

## 9. Vérification finale du lecteur réseau Z:

Après une nouvelle connexion sur CLIENT01 avec Etudiant1, les commandes suivantes ont été exécutées :

```powershell
whoami
net use
Get-PSDrive Z
```

### Résultats

```text
dc151722\etudiant1
```

```text
Status  Local  Remote
------  -----  -------------------------------
OK      Z:     \\10.7.237.206\SharedResources
```

La commande Get-PSDrive Z retourne :

```text
Z  FileSystem  \\10.7.237.206\SharedResources
```

Le lecteur Z: est accessible après reconnexion.

La GPO est appliquée, mais une authentification SMB manuelle avec VM01\LabShare ayant été effectuée auparavant, le fonctionnement sans identifiants locaux préalablement enregistrés reste à vérifier.

### PHOTO 9 — VÉRIFICATION DU LECTEUR Z SUR CLIENT01

![Photo 9 - Lecteur Z connecté](images/9.png)

---

## 10. Configuration de Remote Desktop (RDP)

Remote Desktop a été configuré pour permettre l'accès à distance.

### Activation de RDP

Sur VM01 :

```powershell
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0
```

### Vérification

```powershell
Get-ItemPropertyValue -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections"
```

Résultat obtenu :

```text
0
```

Cette valeur confirme que Remote Desktop est activé.

### Vérification du service

```powershell
Get-Service TermService
```

Résultat :

```text
Status   Name
-------  -----------
Running  TermService
```

### Vérification du port RDP depuis CLIENT01

```powershell
Test-NetConnection 10.7.237.206 -Port 3389
```

Résultat :

```text
ComputerName     : 10.7.237.206
RemoteAddress    : 10.7.237.206
RemotePort       : 3389
SourceAddress    : 172.16.17.20
TcpTestSucceeded : True
```

Le port 3389 est accessible depuis CLIENT01.

### PHOTO 11 — TEST DU PORT RDP 3389

<img width="1111" height="388" alt="11" src="https://github.com/user-attachments/assets/b95b159e-9377-4678-8caa-d6c3a3bfdb74" />

---

## 11. Vérification des autorisations RDP

Sur VM01, les paramètres suivants ont été vérifiés :

```powershell
hostname
Get-LocalUser -Name Administrator
Get-Service TermService
```

Résultats :

```text
hostname : VM01
Administrator : Enabled
TermService : Running
```

### Vérification des groupes

```powershell
whoami /groups
```

Le compte Administrator appartient au groupe Administrators.

### Vérification des droits RDP

```powershell
secedit /export /cfg "$env:TEMP\rdp-rights.inf" /areas USER_RIGHTS
```

```powershell
Select-String -Path "$env:TEMP\rdp-rights.inf" -Pattern "SeRemoteInteractiveLogonRight|SeDenyRemoteInteractiveLogonRight"
```

Résultat obtenu :

```text
SeRemoteInteractiveLogonRight = *S-1-5-32-544,*S-1-5-32-555
```

Cela autorise les groupes Administrators et Remote Desktop Users à ouvrir une session RDP, sous réserve des autres politiques applicables.

---

## 12. Création du compte LabRDP et connexion réussie

Les premiers essais de connexion RDP avec les comptes Administrator et Etudiant1 ont échoué.

Les événements de sécurité Windows ont permis d'identifier :

```text
VM01\Administrator : 0xC000006A
DC151722\Etudiant1 : 0xC0000064
```

Le premier code indique un mot de passe incorrect et le second un compte non reconnu par VM01.

Pour vérifier RDP sans modifier l'administrateur principal, un compte local LabRDP a été créé sur VM01.

### Création du compte

```powershell
New-LocalUser -Name "LabRDP" -Password (Read-Host "Mot de passe LabRDP" -AsSecureString) -Description "Compte de test RDP laboratoire"
```

### Autorisation RDP

```powershell
Add-LocalGroupMember -Group "Remote Desktop Users" -Member "VM01\LabRDP"
```

### Connexion depuis CLIENT01

```powershell
mstsc /v:10.7.237.206
```

Identifiant utilisé :

```text
VM01\LabRDP
```

La connexion Bureau à distance a réussi.

### Vérification dans la session distante

```powershell
whoami
hostname
```

Résultats obtenus :

```text
vm01\labrdp
VM01
```

Ces résultats confirment l'ouverture d'une session RDP sur VM01 depuis CLIENT01.

### PHOTO 12 — CONNEXION RDP RÉUSSIE

<img width="1111" height="388" alt="11" src="https://github.com/user-attachments/assets/0743e306-441a-437b-a648-e647b1346629" />

**Résultat :** l'accès RDP au serveur VM01 fonctionne avec le compte local LabRDP.

---

## 13. Scripts PowerShell

Deux scripts ont été préparés pour les opérations du laboratoire.

### utilisateurs1.ps1

Ce script documente :

- La création des utilisateurs.
- La création du groupe Students.
- L'ajout des utilisateurs au groupe.
- La création du dossier partagé.
- La configuration du partage SMB.

[Consulter utilisateurs1.ps1](utilisateurs1.ps1)

### utilisateurs2.ps1

Ce script documente :

- La création de MapSharedFolder.
- La liaison de la GPO.
- La préparation d'un lecteur réseau Z:.

[Consulter utilisateurs2.ps1](utilisateurs2.ps1)

Les scripts initiaux contiennent certains anciens noms ou chemins. Ils doivent être adaptés à l'architecture actuelle avant une nouvelle exécution.

---

## 14. Résultats finaux

| Élément | Résultat |
|---|---|
| Domaine Active Directory | Vérifié |
| Contrôleur DC300151722 | Fonctionnel |
| CLIENT01 | Fonctionnel |
| OU Students | Vérifiée |
| Compte Etudiant1 | Activé |
| Connexion de Etudiant1 | Réussie |
| Partage SharedResources | Créé |
| Port SMB 445 | Accessible |
| Connexion au partage SMB | Réussie avec LabShare |
| GPO MapSharedFolder | Créée et liée |
| Application de la GPO | Confirmée |
| Lecteur Z: | Connecté |
| Lecteur Z: après reconnexion | Présent, statut OK |
| Service RDP | Running |
| Port RDP 3389 | Accessible |
| Compte LabRDP | Créé |
| Connexion RDP avec LabRDP | Réussie |
| Authentification directe de Etudiant1 sur VM01 | Non validée |
| Mot de passe Etudiant1 Pass123! | À configurer |

---

## Conclusion

Ce laboratoire m'a permis de pratiquer l'administration des objets Active Directory et des services réseau dans Windows Server 2022.

J'ai réussi à :

- Vérifier le domaine Active Directory.
- Gérer les unités d'organisation.
- Vérifier les utilisateurs et les groupes.
- Créer un partage SMB sur VM01.
- Tester la communication entre les machines.
- Configurer la GPO MapSharedFolder.
- Appliquer la stratégie à l'OU Students.
- Configurer le lecteur Z: avec Drive Maps.
- Vérifier l'accès au lecteur réseau sur CLIENT01.
- Activer et vérifier Remote Desktop.
- Établir une connexion RDP réussie de CLIENT01 vers VM01 avec LabRDP.

**Résultat final :** le domaine DC300151722.local fonctionne, la GPO MapSharedFolder est appliquée à Etudiant1, le lecteur Z: est accessible et une connexion RDP à VM01 a été validée avec LabRDP.

Il reste à aligner le mot de passe de Etudiant1 sur la consigne du professeur et à vérifier les éventuelles exigences d'authentification directe des utilisateurs du domaine sur VM01.
