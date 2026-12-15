# Laboratoire 5 — Objets gérables par Active Directory

**Numéro étudiant :** 300151863  
**Cours :** INF1084  
**Système :** Windows Server 2022 Datacenter

## 1. Objectif

Ce laboratoire consiste à créer des objets Active Directory, configurer un partage SMB, mapper automatiquement un lecteur réseau avec une GPO et contrôler les accès au Bureau à distance (RDP).

## 2. Environnement de travail

| Élément | Configuration |
|---|---|
| Contrôleur de domaine | SRV300151863 |
| Domaine | DC300151863.local |
| Adresse IP principale | 10.7.237.207/23 |
| Adresse interne | 192.168.50.1/24 |
| VM membre | SRV01 |
| Adresse IP de SRV01 | 192.168.50.2/24 |
| DNS de SRV01 | 192.168.50.1 |
| Commutateur Hyper-V | Internal |
| OU | Students |
| Groupe | Students |
| Utilisateurs | Etudiant1 et Etudiant2 |

## 3. Préparation du fichier bootstrap.ps1

Le fichier bootstrap.ps1 contient les paramètres du domaine et permet de charger les modules Active Directory et GroupPolicy.

```powershell
. .\bootstrap.ps1
```

Le fichier est chargé par dot-sourcing afin de réutiliser ses variables dans les autres scripts.

## 4. Création des objets Active Directory et du partage SMB

Le script utilisateurs1.ps1 permet de :

- Créer l'OU Students.
- Créer le groupe de sécurité Students.
- Créer les utilisateurs Etudiant1 et Etudiant2.
- Ajouter les utilisateurs au groupe Students.
- Créer le dossier C:\SharedResources.
- Configurer le partage SMB et les permissions NTFS.

Exécution :

```powershell
.\utilisateurs1.ps1
```

Vérification :

```powershell
Get-ADOrganizationalUnit -Filter *
Get-ADGroupMember Students
Get-SmbShare -Name SharedResources
Get-SmbShareAccess -Name SharedResources
```

Les objets Active Directory et le partage ont été créés avec succès.


## 5. Création et configuration de la GPO

La GPO MapSharedFolder a été créée et liée à l'OU Students.

```powershell
New-GPO -Name "MapSharedFolder"
New-GPLink -Name "MapSharedFolder" -Target "OU=Students,DC=DC300151863,DC=local"
```


Le lecteur réseau a été configuré dans :

User Configuration > Preferences > Windows Settings > Drive Maps

| Paramètre | Valeur |
|---|---|
| Action | Update |
| Lettre | Z: |
| Libellé | SharedResources |
| Emplacement | \\SRV300151863.DC300151863.local\SharedResources |


## 6. Jonction de SRV01 au domaine

La VM SRV01 a été configurée sur le réseau interne Hyper-V.

L'adresse IP principale du contrôleur de domaine est restée inchangée.

La jonction au domaine a été effectuée avec PowerShell.

```powershell
Add-Computer -DomainName "DC300151863.local" -NewName "SRV01" -OUPath "OU=Students,DC=DC300151863,DC=local" -Credential (Get-Credential)
```

Après le redémarrage, les vérifications ont confirmé :

- Nom de la machine : SRV01.
- Domaine : DC300151863.local.
- PartOfDomain : True.
- Test-ComputerSecureChannel : True.


## 7. Activation du RDP

Le Bureau à distance a été activé sur SRV01.

```powershell
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0

Enable-NetFirewallRule -Name "RemoteDesktop-UserMode-In-TCP","RemoteDesktop-UserMode-In-UDP"
```

Le groupe Students a été ajouté au groupe local Remote Desktop Users.

```powershell
$GroupeRDP = Get-LocalGroup -SID "S-1-5-32-555"
Add-LocalGroupMember -Group $GroupeRDP.Name -Member "DC300151863\Students"
```


## 8. Test avec Etudiant1

L'utilisateur Etudiant1 a été utilisé pour tester les accès.

```powershell
whoami
hostname
gpupdate /target:user
gpresult /r /scope user
net use
```

La GPO MapSharedFolder est bien appliquée.

Un fichier Test.txt a été créé et lu dans le dossier partagé.

Le lecteur Z: était inaccessible dans PowerShell Direct. Une vérification dans la session RDP a ensuite confirmé son accessibilité.


## 9. Test avec un utilisateur hors du groupe Students

Un utilisateur TestHorsGroupe a été créé sans être ajouté au groupe Students.

Les tests ont confirmé le refus de connexion RDP et le refus d'accès au partage SMB.



## 10. Sauvegarde et importation de la GPO

La GPO MapSharedFolder a été sauvegardée avec Backup-GPO dans le dossier ModeleGPO.

Le script utilisateurs2.ps1 permet de réimporter la configuration avec Import-GPO et de gérer sa liaison à l'OU Students.

```powershell
.\utilisateurs2.ps1
Get-GPO -Name MapSharedFolder
```

Le lecteur Z: a été vérifié après la réimportation.


## 11. Bilan

| Vérification | Résultat |
|---|---|
| Création de l'OU Students | Réussie |
| Création du groupe Students | Réussie |
| Création des utilisateurs | Réussie |
| Partage SMB | Fonctionnel |
| Jonction au domaine | Réussie |
| Application de la GPO | Réussie |
| Lecteur Z: en session RDP | Accessible |
| Connexion RDP Etudiant1 | Autorisée |
| Connexion RDP TestHorsGroupe | Refusée |
| Accès SMB TestHorsGroupe | Refusé |
| Importation de la GPO | Réussie |

## 12. Difficultés rencontrées

La VM SRV01 possédait initialement une adresse IP automatique de type APIPA.

La configuration du réseau interne Hyper-V a permis de résoudre le problème de communication avec le contrôleur de domaine.

Le lecteur Z: était également inaccessible dans PowerShell Direct, mais son fonctionnement a été confirmé dans la session RDP.

La préférence Drive Maps a été configurée graphiquement, puis sauvegardée et réimportée avec PowerShell.

## 13. Conclusion

Ce laboratoire a permis de comprendre la gestion des objets Active Directory, des stratégies de groupe, des ressources partagées et des autorisations RDP.

Les tests ont permis de vérifier les accès des utilisateurs autorisés et le refus des accès pour un utilisateur hors du groupe Students.

## 14. Verification finale

![Verification finale du laboratoire](images/verification-finale.png)

## Vérification finale

![Vérification finale du laboratoire 5](images/verification-finale.png)
