# Laboratoire Active Directory — 300159463

## Informations du laboratoire

- **Étudiant :** 300159463
- **Système :** Windows Server 2022
- **Serveur :** SRV300159463
- **Domaine :** DC300159463.local
- **Nom NetBIOS :** DC300159463

## 1. Active Directory

Création de l'unité organisationnelle `Students`.

Création des utilisateurs :
- Etudiant1
- Etudiant2
- Etudiant3

Création des groupes de sécurité :
- Students
- RD-Users-DC300159463

## 2. Partage SMB

- **Dossier :** C:\SharedResources
- **Nom du partage :** SharedResources
- **Chemin réseau :** \\SRV300159463\SharedResources
- **Groupe Students :** autorisation de modification

## 3. Stratégies de groupe (GPO)

### MapSharedFolder

- Lecteur réseau : Z:
- Action : Update
- Chemin : \\SRV300159463\SharedResources
- Reconnexion : activée
- GPO liée à l'OU Students

### Allow-RDP-Users-DC300159463

GPO créée et liée à l'OU Students.

Le paramètre permettant les connexions Bureau à distance est activé dans la configuration ordinateur.

**Limitation :** le serveur est un contrôleur de domaine situé dans l'OU Domain Controllers. Cette GPO liée à Students ne configure donc pas le RDP du serveur.

## 4. Scripts PowerShell

- `bootstrap.ps1` : variables du laboratoire
- `utilisateurs1.ps1` : gestion des utilisateurs
- `utilisateurs2.ps1` : vérification du partage SMB et de la GPO

## 5. Tests réalisés

- Vérification des utilisateurs et des groupes Active Directory
- Vérification des permissions SMB et NTFS
- Vérification de l'accès réseau au partage depuis Administrator
- Vérification de la configuration du lecteur Z: dans la GPO
- Vérification de la syntaxe des scripts

## 6. Tests restant à effectuer

- Connexion automatique du lecteur Z: avec un compte étudiant
- Connexion RDP avec un compte étudiant sur une machine autorisée

## 7. images d'écran

Les preuves du laboratoire sont conservées dans le dossier `images`.
