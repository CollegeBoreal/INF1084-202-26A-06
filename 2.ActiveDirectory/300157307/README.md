# 💻 Création d'un utilisateur administrateur local — PowerShell

## 🎯 Objectif

L'objectif de ce laboratoire est de créer un utilisateur local à l'aide de PowerShell, puis de lui attribuer les droits d'administration en l'ajoutant au groupe local **Administrateurs**.

Les commandes PowerShell permettent de créer un compte utilisateur, de gérer les groupes locaux et de vérifier les droits attribués à l'utilisateur.

## Résumé

Ce laboratoire consiste à créer un nouvel utilisateur nommé `300157307` sur une machine Windows à l'aide de PowerShell.

La première étape consiste à créer un mot de passe sécurisé à l'aide de la commande `Read-Host` et de l'option `-AsSecureString`.

Ensuite, la commande `New-LocalUser` permet de créer le compte utilisateur local avec le mot de passe défini précédemment.

L'utilisateur est ensuite ajouté au groupe local **Administrateurs** à l'aide de la commande `Add-LocalGroupMember`.

Enfin, des commandes de vérification permettent de confirmer la création du compte, son activation et son appartenance au groupe des administrateurs locaux.

**Environnement utilisé :** Windows 10 Professionnel.

> **Remarque sur l'environnement :** Le laboratoire devait être réalisé sur Windows Server 2022. Cependant, le serveur Windows Server 2022 de mon environnement ne fonctionnait pas. J'ai donc réalisé les manipulations sur mon ordinateur Windows 10 Professionnel, en utilisant PowerShell et les commandes de gestion des utilisateurs locaux, afin de compléter les étapes de création du compte et d'attribution des droits d'administration locaux.

## 1. Créer le mot de passe

La commande `Read-Host` avec l'option `-AsSecureString` permet de saisir un mot de passe de manière sécurisée. Le mot de passe saisi n'est pas affiché dans la console.

```powershell
$Password = Read-Host "Entrez le mot de passe" -AsSecureString
```

## 2. Créer l'utilisateur

La commande `New-LocalUser` permet de créer un compte utilisateur local.

```powershell
New-LocalUser -Name "300157307" -Password $Password -FullName "Etudiant 300157307" -Description "Compte utilisateur local"
```

Le compte `300157307` a été créé avec succès et activé.

## 3. Ajouter l'utilisateur au groupe Administrateurs

La commande `Add-LocalGroupMember` permet d'ajouter l'utilisateur au groupe local **Administrateurs**.

```powershell
Add-LocalGroupMember -Group "Administrateurs" -Member "300157307"
```

Cette opération permet à l'utilisateur d'obtenir les privilèges d'administration locale sur la machine.

## 4. Vérifier les membres du groupe Administrateurs

La commande suivante permet d'afficher les membres du groupe local Administrateurs :

```powershell
Get-LocalGroupMember -Group "Administrateurs"
```

Le résultat confirme que l'utilisateur `300157307` apparaît dans la liste des membres du groupe Administrateurs.

## 5. Vérifier la création de l'utilisateur

La commande suivante permet de vérifier les informations du compte :

```powershell
Get-LocalUser -Name "300157307" | Select-Object Name,Enabled,FullName,Description
```

Le résultat confirme que le compte existe, qu'il est activé et que ses informations sont correctes.

## 6. Vérifier l'environnement

La commande suivante permet d'afficher le nom de la machine :

```powershell
hostname
```

La commande suivante permet de vérifier le système d'exploitation utilisé :

```powershell
Get-CimInstance Win32_OperatingSystem | Select-Object Caption
```

Les vérifications permettent de confirmer que les manipulations ont été réalisées sur la machine `DESKTOP-KN5C82G`, sous Microsoft Windows 10 Professionnel.

<img width="2000" height="1500" alt="Capture d’écran 2026-11-30 125227" src="https://github.com/user-attachments/assets/7cff721b-1873-4785-a4c9-68a57e986eb7" />


Les captures d'écran permettent de documenter les différentes étapes du laboratoire :

- La création de l'utilisateur avec `New-LocalUser`.
- L'ajout de l'utilisateur au groupe local Administrateurs.
- La vérification des membres du groupe Administrateurs.
- La vérification des informations du compte avec `Get-LocalUser`.
- La vérification du nom de la machine et du système d'exploitation.

## ✅ Résultat

- L'utilisateur local `300157307` a été créé.
- Le compte est activé.
- L'utilisateur a été ajouté au groupe local Administrateurs.
- L'appartenance au groupe a été vérifiée avec PowerShell.
- Les informations du compte ont été vérifiées.
- L'environnement utilisé a été identifié.

## Conclusion

Ce laboratoire m'a permis de pratiquer la gestion des utilisateurs locaux avec PowerShell. J'ai appris à créer un compte utilisateur, à lui attribuer des droits d'administration locale et à vérifier les résultats à l'aide de différentes commandes PowerShell.

Malgré le problème rencontré avec Windows Server 2022, j'ai pu réaliser les manipulations demandées sur Windows 10 Professionnel et vérifier la création du compte ainsi que son appartenance au groupe Administrateurs local.
