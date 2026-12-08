# TP2 — Compte Windows et administration

**Zakaria Mamssi — 300155462 — INF1084**

## État

Le script crée le compte et vérifie son appartenance au groupe Administrateurs. La création et l’ouverture de session restent à valider sur le serveur Windows autorisé pour le TP 2.

## Objectif

Créer un compte portant mon numéro étudiant sur Windows Server et vérifier son appartenance au groupe Administrateurs avec PowerShell.

## Procédure préparée

[creation-utilisateur.ps1](creation-utilisateur.ps1) vérifie que le serveur n'est pas déjà un contrôleur de domaine et que le compte n'existe pas. Il demande un mot de passe par saisie masquée, crée le compte puis l'ajoute au groupe identifié par le SID `S-1-5-32-544`. Ce SID permet de fonctionner avec un Windows anglais ou français.

Le script doit être exécuté sur le serveur autorisé pour l'exercice, avant sa promotion en contrôleur de domaine. La consigne mentionne un serveur partagé : son utilisation doit être distinguée de la VM personnelle attribuée pour les exercices suivants.

```powershell
.\creation-utilisateur.ps1
Get-LocalUser -Name '300155462' | Select-Object Name, Enabled, SID
Get-LocalGroupMember -SID 'S-1-5-32-544' |
    Where-Object SID -eq (Get-LocalUser -Name '300155462').SID
```

## Vérification attendue

Le compte doit apparaître comme activé dans la première commande et comme membre dans la seconde. Ouvrir ensuite une session avec `.\300155462` sur ce même serveur et exécuter `whoami`. La sortie doit montrer le nom du serveur suivi de `\300155462`.

[Consigne](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/2.ActiveDirectory/README.md)
