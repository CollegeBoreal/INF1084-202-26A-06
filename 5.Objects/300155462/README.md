# TP5 — Objets AD, partage, GPO et accès distant

**Zakaria Mamssi — 300155462 — INF1084**

## État

La forêt personnelle existe. Les scripts préparent les comptes, le partage et la liaison de la GPO. Il faut une session sur le contrôleur de domaine pour les exécuter et un `CLIENT01` joint au domaine pour valider l’accès.

## Objectif

Organiser les utilisateurs dans l'OU Students, gérer leur accès avec le groupe Students, proposer un partage réseau et monter automatiquement le lecteur Z: par GPO. Vérifier aussi l'accès RDP sur la machine membre.

## 1. OU, groupe et utilisateurs

[bootstrap.ps1](bootstrap.ps1) contrôle le nom du domaine, crée l'OU et le groupe de sécurité global Students, puis Etudiant1 et Etudiant2. Les mots de passe sont demandés par saisie masquée et ne sont pas enregistrés dans le dépôt.

```powershell
.\bootstrap.ps1
Get-ADGroupMember Students
Get-ADUser Etudiant1 -Properties Enabled,DistinguishedName
Get-ADUser Etudiant2 -Properties Enabled,DistinguishedName
```

## 2. Partage prévu

Exécuter [partage-gpo.ps1](partage-gpo.ps1) après `bootstrap.ps1`. Le script crée le dossier `C:\SharedResources` et le partage SMB `SharedResources`. Le groupe Students obtient `Change` sur le partage et `Modify` sur le dossier NTFS. Le script affiche les deux listes d’autorisations pour vérifier le résultat.

## 3. Lecteur Z: par GPO

Le script crée la GPO `MapSharedFolder` et la lie à l’OU Students. Ouvrir cette GPO dans Gestion de stratégie de groupe. Dans **Configuration utilisateur → Préférences → Paramètres Windows → Mappages de lecteurs**, ajouter un mappage avec l’action **Mettre à jour**, la lettre `Z:`, le chemin `\\srv300155462.dc300155462.local\SharedResources` et l’option **Reconnecter**. Dans une session d’Etudiant1, exécuter `gpupdate /target:user /force`, puis rouvrir la session et vérifier `net use Z:`.

## 4. Accès distant

Depuis la console de `CLIENT01` joint au domaine, ajouter Students au groupe local Utilisateurs du Bureau à distance. Activer le Bureau à distance dans les paramètres système en gardant l’authentification au niveau du réseau. Vérifier que la règle de pare-feu s’applique au profil Domaine, que la stratégie de sécurité autorise le groupe et qu’aucun refus explicite ne le bloque.

```powershell
Add-LocalGroupMember -SID 'S-1-5-32-555' -Member 'DC300155462\Students'
Get-LocalGroupMember -SID 'S-1-5-32-555'
```

## 5. Tests de validation

| Test | Preuve attendue | État |
| --- | --- | --- |
| OU et groupe | Objets AD et liste des deux membres | À faire |
| Partage | Droits SMB et NTFS | À faire |
| Application GPO | `gpresult /r` depuis une session étudiante | À faire |
| Mappage | `net use` et lecteur Z: visible | À faire |
| Accès autorisé | Création et lecture d'un fichier test | À faire |
| Accès refusé | Compte standard hors Students refusé, hors autre autorisation | À faire |
| RDP | Connexion étudiante à la machine membre | À faire |

[Consignes](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/5.Objects/README.md)
