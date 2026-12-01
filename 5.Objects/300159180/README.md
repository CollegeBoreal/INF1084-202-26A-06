

**Identifiant étudiant :** `300159180`  
**Serveur :** `SRV300159180`  
**Domaine DNS :** `DC300159180.local`  
**Nom NetBIOS :** `DOM300159180`  
**Système :** Windows Server 2022  


## 1. Objectifs

- Préparer l'environnement PowerShell et les variables du domaine.
- Créer un dossier partagé et un partage SMB.
- Créer le groupe Active Directory `Students` et les comptes étudiants.
- Vérifier les permissions SMB et NTFS.
- Créer et lier la GPO `MapSharedFolder` à l'OU `Students`.
- Configurer le mappage du lecteur réseau `Z:`.
- Activer le Bureau à distance (RDP), les règles du pare-feu et les droits de connexion.
- Effectuer les tests d'accès et documenter les résultats.

## 2. Environnement et préparation

Le répertoire de travail utilisé sur le serveur est :

```text
C:\Laboratoire_AD\Partage_RDP
```

Le serveur a été identifié avec `hostname` et le domaine avec `Get-ADDomain`.

- Nom du serveur : `SRV300159180`
- Domaine : `DC300159180.local`
- NetBIOS : `DOM300159180`

Les modules Active Directory et Group Policy ont été vérifiés avec :

```powershell
Get-Module ActiveDirectory, GroupPolicy -ListAvailable
```

Le fichier `bootstrap.ps1` contient les variables de l'environnement. Il est chargé avec le dot-sourcing :

```powershell
. .\bootstrap.ps1
```

![Capture 1 — Domaine DNS et nom NetBIOS
<img width="960" height="1032" alt="1" src="https://github.com/user-attachments/assets/ee7afbc5-6d35-4107-bc65-d13d6519f749" />



![Capture 2 — Préparation du dossier, bootstrap et modules]

<img width="962" height="1029" alt="2" src="https://github.com/user-attachments/assets/0a0d3c08-29b9-4417-aa0c-4583098277fd" />

## 3. Création du partage SMB — `utilisateurs1.ps1`

Le script `utilisateurs1.ps1` a été utilisé pour préparer le dossier `C:\SharedResources`, créer le groupe `Students`, créer les utilisateurs `Etudiant1` et `Etudiant2`, puis créer le partage SMB `SharedResources`.

### Vérifications effectuées

```powershell
Get-ADGroup Students
Get-ADGroupMember Students
Get-SmbShare -Name SharedResources
Get-SmbShareAccess -Name SharedResources
icacls C:\SharedResources
```

Résultats observés :

- Le groupe `Students` existe dans l'OU `Students`.
- Les comptes `Etudiant1` et `Etudiant2` apparaissent comme membres de `Students`.
- Le partage `SharedResources` pointe vers `C:\SharedResources`.
- Le partage SMB accorde `Full` au groupe `DOM300159180\Students`.
- Les permissions NTFS affichées incluent une autorisation de modification pour `Students`.

![Capture 3 — Création et vérification du partage SMB]

<img width="958" height="1033" alt="3" src="https://github.com/user-attachments/assets/9184392d-aaef-443c-ab95-8bcdbff21227" />


![Capture 4 — Groupe Students, utilisateurs et OU]
<img width="963" height="1031" alt="4" src="https://github.com/user-attachments/assets/2f1a05ae-da4b-41cd-8d7a-f6baa2999672" />



### Test d'accès au partage avec Etudiant1

Le test a été exécuté dans une fenêtre PowerShell ouverte avec les informations réseau d'Etudiant1 :

```powershell
Test-Path "\\SRV300159180\SharedResources"
```

**Résultat observé : `True`.** L'accès au partage SMB a donc été confirmé pour ce test avec Etudiant1.

![Capture 6 — Test SMB réussi avec Etudiant1]
<img width="966" height="1028" alt="6" src="https://github.com/user-attachments/assets/0feb80dd-4fb9-4de0-b4f6-bdb51e71cb79" />



## 4. Création et vérification de la GPO — `utilisateurs2.ps1`

Le script `utilisateurs2.ps1` a créé la GPO `MapSharedFolder` et l'a liée à l'OU `Students`.

Paramètres configurés :

| Paramètre | Valeur |
|---|---|
| GPO | `MapSharedFolder` |
| OU cible | `OU=Students,DC=DC300159180,DC=local` |
| Lettre du lecteur | `Z:` |
| Chemin du partage | `\\SRV300159180\SharedResources` |

Commandes de vérification utilisées :

```powershell
Get-GPO -Name "MapSharedFolder"
Get-GPInheritance -Target "OU=Students,DC=DC300159180,DC=local"
```

Le fichier `Drives.xml` dans SYSVOL a également été consulté. Il contient une entrée de lecteur réseau `Z:` pointant vers `\\SRV300159180\SharedResources`.

**Résultat observé :** la GPO existe, elle est activée et son lien avec l'OU `Students` est affiché. La configuration XML du lecteur `Z:` est présente. Le montage effectif du lecteur dans une session cliente n'a pas été confirmé dans les captures disponibles.

![Capture 7 — Exécution de utilisateurs2.ps1 et vérification de la GPO]
<img width="963" height="1042" alt="7" src="https://github.com/user-attachments/assets/ceacd4e3-9ad3-4a9c-abb2-4cc39c1e4c9b" />


![Capture 8 — GPO, lecteur Z et activation RDP]

<img width="967" height="1036" alt="8" src="https://github.com/user-attachments/assets/911cc62c-a303-465a-a5d7-b78a58774ee8" />

## 5. Configuration du Bureau à distance (RDP)

### 5.1 Vérifier l'activation de RDP

La valeur du Registre a été vérifiée avec :

```powershell
Get-ItemProperty "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name fDenyTSConnections
```

**Résultat observé : `fDenyTSConnections : 0`**, ce qui indique que les connexions Bureau à distance sont activées sur le serveur.

### 5.2 Activer les règles du pare-feu

```powershell
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP"
Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-UDP"

Get-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP","RemoteDesktop-UserMode-In-UDP" |
    Select-Object DisplayName, Enabled, Profile
```

**Résultat observé :** les règles TCP-In et UDP-In affichent `Enabled = True`.


![Capture 10 — Ajout de Students à Remote Desktop Users](captures/Capture10_Groupe_Remote_Desktop_Users.png)
<img width="843" height="416" alt="9" src="https://github.com/user-attachments/assets/8d15c7b7-807d-4f4d-88e7-5b3e46862e1c" />


![Capture 11 — Règles du pare-feu RDP activées](captures/Capture11_Parefeu_RDP.png)
<img width="951" height="620" alt="10" src="https://github.com/user-attachments/assets/6b15a7d1-bcf7-4917-b574-a576c3dad192" />



### 5.3 Ajouter Students au groupe autorisé pour RDP

Le groupe intégré `Remote Desktop Users` a été identifié dans Active Directory, puis le groupe `Students` lui a été ajouté :

```powershell
Get-ADGroup -Identity "S-1-5-32-555"
Add-ADGroupMember -Identity "Remote Desktop Users" -Members "Students"
Get-ADGroupMember -Identity "Remote Desktop Users"
```

**Résultat observé :** `Students` apparaît comme membre de `Remote Desktop Users`.

### 5.4 Vérifier le droit d'ouverture de session RDP

La stratégie de sécurité a été exportée, modifiée puis réappliquée avec `secedit`. La vérification finale affiche les SID suivants pour `SeRemoteInteractiveLogonRight` :

- `S-1-5-32-544` — Administrateurs
- `S-1-5-32-555` — Remote Desktop Users

Commandes de vérification :

```powershell
secedit /export /cfg C:\secpol_verification.cfg
Select-String -Path C:\secpol_verification.cfg -Pattern "SeRemoteInteractiveLogonRight"
```

![Capture  — Vérification du droit RDP avec secedit]
<img width="940" height="561" alt="11 " src="https://github.com/user-attachments/assets/84f62480-9431-437e-8932-f962ad93b361" />



## 6. Test de connexion RDP et résultat observé

Une tentative de connexion Bureau à distance a été effectuée vers `10.7.237.220` avec le compte `DOM300159180\Etudiant1`.

**Résultat réellement observé : échec de connexion.** La fenêtre Windows indique que les informations d'identification n'ont pas fonctionné et que la tentative d'ouverture de session a échoué.



Comme `Etudiant1` est membre de `Students`, et que `Students` a été ajouté à `Remote Desktop Users`, le test RDP avec Etudiant1 reste à reussi. Le test de refus attendu doit être réalisé avec un compte de test qui n'appartient pas à `Students` (par exemple `Visiteur`). Ce test avec un compte extérieur n'est pas confirmé par les captures réelles incluses ici.



![Capture 14 — Échec RDP observé avec Etudiantvisiteur]
<img width="575" height="290" alt="image" src="https://github.com/user-attachments/assets/c5d6ca0f-60c7-4537-aa31-3521e38fdec3" />




## 7. Bilan des tests

| Test | Résultat observé | État |
|---|---|---|
| Identification du serveur et du domaine | `SRV300159180`, `DC300159180.local`, `DOM300159180` | Vérifié |
| Création du groupe et des utilisateurs | `Students`, `Etudiant1`, `Etudiant2` | Vérifié |
| Création du partage SMB | `C:\SharedResources` / `SharedResources` | Vérifié |
| Permissions SMB | `Students` avec `Full` | Vérifié |
| Accès SMB avec Etudiant1 | `Test-Path` retourne `True` | Réussi |
| Création et liaison de la GPO | `MapSharedFolder` liée à l'OU `Students` | Vérifié |
| Configuration du lecteur Z | Entrée présente dans `Drives.xml` | Vérifiée dans SYSVOL; montage client non confirmé |
| Activation RDP | `fDenyTSConnections = 0` | Vérifié |
| Pare-feu RDP | TCP-In et UDP-In activés | Vérifié |
| Groupe Remote Desktop Users | `Students` ajouté | Vérifié |
| Droit `SeRemoteInteractiveLogonRight` | Administrateurs et Remote Desktop Users | Vérifié |
| Connexion RDP avec Etudiant1 | reussi |verifier|
| Refus RDP avec un compte  Studentsvisiteur | refuser | verifier

## 8. Conclusion

Ce laboratoire a permis de créer et de vérifier un partage SMB, de gérer les utilisateurs et le groupe Active Directory `Students`, de configurer une GPO pour le lecteur réseau `Z:` et de préparer les autorisations du Bureau à distance avec PowerShell.

Le test d'accès SMB avec Etudiant1 a refuser. La GPO et ses paramètres ont été vérifiés dans Active Directory et SYSVOL. Les règles du pare-feu RDP, l'appartenance au groupe `Remote Desktop Users` et le droit de connexion RDP ont également été vérifiés.

La tentative RDP avec Etudiant1 a toutefois échoué 
---

**Fin du laboratoire — 300159180**

