# Rapport de laboratoire
## Administration des services Windows et Active Directory (AD DS)

**Nom et prénom :** Azzeddine Ameur  
**Numéro étudiant :** 300147253  
**Établissement :** Collège Boréal  
**Programme :** Techniques des systèmes informatiques  
**Cours :** INF1084 – Administration Windows  
**Date :** 1er décembre 2026

### 1. Introduction

Ce laboratoire a pour objectif de comprendre le fonctionnement et l'administration des services Windows associés à Active Directory. Le travail a été réalisé sur Windows Server à l'aide de PowerShell, en suivant les consignes du professeur.

### 2. Objectifs du laboratoire

- Identifier les principaux services Active Directory.
- Vérifier leur état de fonctionnement.
- Consulter les journaux d'événements Windows.
- Exporter les événements dans un fichier CSV.
- Arrêter et redémarrer le service DFSR.

### 3. Réalisation du travail

**Partie 1 – Vérification des services Active Directory (services1.ps1)**

J'ai créé et exécuté un script PowerShell permettant de vérifier les services NTDS, ADWS, DFSR, KDC, Netlogon et IsmServ. Les résultats obtenus confirment que les six services sont actifs et affichent l'état Running.

**Partie 2 – Consultation des journaux d'événements (services2.ps1)**

J'ai utilisé les commandes Get-EventLog et Get-WinEvent pour consulter les journaux Active Directory. Les résultats affichent les dates, les identifiants, les niveaux et les messages des événements enregistrés sur le serveur.

**Partie 3 – Exportation des événements (services3.ps1)**

J'ai exporté les 50 derniers événements Active Directory dans le fichier ADLogs.csv, situé dans le dossier C:\Logs. La vérification a confirmé la création du fichier et la présence des 50 événements demandés.

**Partie 4 – Arrêt et redémarrage du service DFSR (services4.ps1)**

J'ai effectué l'arrêt du service DFSR à l'aide de la commande Stop-Service, puis vérifié son état Stopped. Ensuite, j'ai redémarré le service avec Start-Service. La vérification finale confirme que le service est de nouveau actif avec l'état Running.

### 4. Résultats obtenus

| Script | Résultat obtenu |
|---|---|
| services1.ps1 | Six services actifs |
| services2.ps1 | Journaux d'événements affichés |
| services3.ps1 | 50 événements exportés |
| services4.ps1 | Arrêt et redémarrage réussis |

### 5. Difficultés rencontrées et solutions

Durant le laboratoire, j'ai rencontré quelques difficultés liées à la création et à l'enregistrement des scripts PowerShell. J'ai résolu ces problèmes en utilisant les commandes Set-Content et Add-Content. Ces corrections ont permis d'exécuter les quatre scripts et d'obtenir les résultats attendus.

### 6. Conclusion

Ce laboratoire m'a permis de renforcer mes compétences en administration Windows Server et en gestion des services Active Directory. J'ai appris à utiliser PowerShell pour surveiller les services, consulter les journaux, exporter des événements
et gérer le service DFSR. Les résultats obtenus démontrent la réussite des manipulations réalisées et l'importance de PowerShell dans l'administration des systèmes informatiques.
<img width="960" height="540" alt="Capture 1" src="https://github.com/user-attachments/assets/050c7818-0334-4e26-b3d7-0fc1b6744308" />
<img width="959" height="539" alt="Capture 2" src="https://github.com/user-attachments/assets/4fca322a-06e4-42ba-8eab-6e09c24a299d" />
<img width="960" height="540" alt="Capture 3" src="https://github.com/user-attachments/assets/7a8f9044-b767-451d-8f8d-14a97ae6e6a6" />
<img width="959" height="540" alt="Capture 4" src="https://github.com/user-attachments/assets/ceab8ac3-6ee9-41af-942e-96b25ceb4eee" />
<img width="960" height="540" alt="Capture 5" src="https://github.com/user-attachments/assets/1d0bdbe4-8dcb-465e-8565-4d5f7be84b67" />
<img width="959" height="540" alt="Capture 6" src="https://github.com/user-attachments/assets/fc102c1f-2080-4b61-bf77-1b024a75a4ba" />
<img width="959" height="540" alt="Capture 7" src="https://github.com/user-attachments/assets/0a82eadd-d37d-4eec-933f-bd35b8eb808d" />
<img width="959" height="538" alt="Capture 8" src="https://github.com/user-attachments/assets/e7b18be0-2a26-4ee8-8c04-7cb90c730fab" />









