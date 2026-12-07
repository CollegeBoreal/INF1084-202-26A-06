# TP4 — Services Windows et Active Directory

**Zakaria Mamssi — 300155462 — INF1084**

## État du travail

Les quatre scripts sont prêts. Les résultats des journaux, l’export CSV et l’arrêt suivi du redémarrage de DFSR restent à mesurer sur le contrôleur de domaine.

## Objectif et fichiers

| Fichier | Travail demandé |
| --- | --- |
| [services1.ps1](services1.ps1) | Trier les services AD et afficher NTDS, ADWS et DFSR |
| [services2.ps1](services2.ps1) | Consulter les événements Directory Service et Netlogon |
| [services3.ps1](services3.ps1) | Exporter jusqu'à 50 événements en CSV puis vérifier le fichier |
| [services4.ps1](services4.ps1) | Arrêter DFSR puis le remettre en marche |

## Exécution prévue

Ouvrir Windows PowerShell en administrateur sur le contrôleur de domaine du laboratoire, puis lancer les quatre scripts dans l'ordre. Le rôle AD DS doit être installé et le serveur promu au préalable.

```powershell
.\services1.ps1
.\services2.ps1
.\services3.ps1
.\services4.ps1
```

Le troisième script crée `C:\Logs` si nécessaire et vérifie le CSV après export. Le quatrième exige que DFSR soit initialement démarré et utilise `finally` pour tenter sa remise en marche même si une erreur survient pendant l'exercice.

## Explications

NTDS gère l'annuaire, ADWS permet son administration avec les outils compatibles, et DFSR assure notamment la réplication de SYSVOL. Les événements permettent de diagnostiquer les problèmes et le CSV conserve les données examinées.

Le filtrage Netlogon demandé porte sur les vingt derniers événements du journal System : une sortie vide ne prouve pas que Netlogon n'a jamais généré d'événement.

## Résultats à relever après exécution

- État des services et nom du serveur.
- Événements Directory Service réellement obtenus.
- Présence du CSV et nombre de lignes exportées.
- DFSR à l'état Stopped puis Running.

[Consignes du TP](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/4.Services/README.md)
