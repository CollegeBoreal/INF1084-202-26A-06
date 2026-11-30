# Laboratoire 2 - Gestion des services et utilisateurs

**Nom :** Touadjni Islem  
**ID :** 300159195  
**Cours :** INF1084 - Administration Windows  
**Environnement :** Windows Server 2022, PowerShell

---

## Objectif

L’objectif de ce laboratoire est de créer un compte utilisateur local sur Windows Server 2022 à l’aide de PowerShell, puis de lui attribuer des privilèges d’administration.

Les vérifications réalisées permettent de confirmer :

- que le serveur fonctionne sous Windows Server 2022 ;
- que le serveur est dans un environnement `WORKGROUP` ;
- que le compte local `300159195` a bien été créé ;
- que le compte est activé ;
- que le compte a été ajouté au groupe local des administrateurs.

---

## 1. Environnement du serveur

Le laboratoire a été réalisé dans un environnement Windows Server 2022.

La capture suivante montre le Server Manager de l’environnement utilisé initialement.

<img width="1600" height="900" alt="WhatsApp Image 2026-11-30 at 9 47 58 AM" src="https://github.com/user-attachments/assets/e2e0e0ab-acbe-45ea-88a8-4bcd70d4d030" />

Afin d’ajouter les preuves PowerShell manquantes au travail remis, les mêmes vérifications ont ensuite été reproduites sur un Windows Server 2022 en environnement `WORKGROUP`.

Pour vérifier la version du système et la configuration du serveur avec PowerShell, les commandes suivantes ont été utilisées :

```powershell
Get-CimInstance Win32_OperatingSystem | Select-Object Caption

Get-CimInstance Win32_ComputerSystem |
Select-Object Name,Domain,DomainRole
```

La vérification confirme notamment :

```text
Microsoft Windows Server 2022 Standard Evaluation

Domain     : WORKGROUP
DomainRole : 2
```

Le serveur n’étant pas configuré comme contrôleur de domaine Active Directory, le compte demandé dans ce laboratoire est un **utilisateur local**.

---

## 2. Création de l'utilisateur local

Les variables suivantes ont été utilisées pour définir l’identifiant et le nom complet de l’utilisateur :

```powershell
$ID = "300159195"
$Nom = "Touadjni Islem"
```

Le mot de passe a été saisi de façon sécurisée avec :

```powershell
$password = Read-Host "Entrez le mot de passe pour $ID" -AsSecureString
```

Le compte local a ensuite été créé avec la commande :

```powershell
New-LocalUser -Name $ID -FullName $Nom -Password $password
```

---

## 3. Vérification de la création du compte

Après la création, la commande suivante a été utilisée pour vérifier le compte :

```powershell
Get-LocalUser -Name $ID |
Select-Object Name,FullName,Enabled
```

Le résultat confirme que :

- le compte `300159195` existe ;
- le nom complet est `Touadjni Islem` ;
- le compte est activé avec `Enabled = True`.

<img width="1330" height="719" alt="WhatsApp Image 2026-11-30 at 9 39 50 AM" src="https://github.com/user-attachments/assets/54c24e35-8589-4360-83c6-40ac2ff354e4" />

Cette capture constitue la preuve de la création et de l’activation du compte local.

---

## 4. Attribution des droits d'administration

Pour récupérer le groupe local des administrateurs sans dépendre de la langue du système, son SID a été utilisé :

```powershell
$adminGroup = Get-LocalGroup -SID "S-1-5-32-544"
```

Le compte `300159195` a ensuite été ajouté à ce groupe :

```powershell
Add-LocalGroupMember -Group $adminGroup.Name -Member "300159195"
```

---

## 5. Vérification de l'appartenance au groupe Administrateurs

La commande suivante permet de vérifier que le compte fait bien partie du groupe local des administrateurs :

```powershell
Get-LocalGroupMember -Group $adminGroup.Name |
Where-Object {$_.Name -match "300159195"}
```

Le résultat affiche notamment :

```text
User    TEMPLATE_VM\\300159195    Local
```

Cela confirme que l’utilisateur local `300159195` a bien été ajouté au groupe des administrateurs.

<img width="1190" height="288" alt="WhatsApp Image 2026-11-30 at 9 44 43 AM" src="https://github.com/user-attachments/assets/95f0a02e-07bb-4661-8d36-6d3b70aff582" />

---

## Résultats

| Vérification | Résultat |
|---|---|
| Windows Server 2022 | Réussi |
| Environnement WORKGROUP | Réussi |
| Création du compte `300159195` | Réussi |
| Nom complet `Touadjni Islem` | Réussi |
| Compte activé | Réussi |
| Ajout au groupe Administrateurs | Réussi |

---

## Conclusion

Ce laboratoire m’a permis de créer et de gérer un utilisateur local sur Windows Server 2022 avec PowerShell.

Le compte `300159195` a été créé avec le nom complet `Touadjni Islem`, puis sa présence et son état actif ont été vérifiés avec `Get-LocalUser`.

Enfin, le compte a été ajouté au groupe local des administrateurs et cette appartenance a été confirmée avec `Get-LocalGroupMember`.

Les captures ajoutées montrent directement les commandes exécutées ainsi que leurs résultats et permettent de vérifier les différentes étapes du travail.
