# Laboratoire PowerShell — Services Active Directory

## Objectifs

Ce laboratoire présente l'administration de services Active Directory avec PowerShell :

- Lister les services liés à Active Directory et consulter leur état.
- Afficher les événements des journaux Active Directory et Windows.
- Exporter des événements dans un fichier CSV.
- Arrêter puis redémarrer le service DFS Replication (DFSR).

## Environnement

- Windows Server 2022
- Windows PowerShell
- Serveur avec le rôle Active Directory Domain Services (AD DS)
- Exécution de PowerShell avec des privilèges administrateur

## Fichiers du laboratoire

| Fichier | Description |
|---|---|
| `services1.ps1` | Recherche les services associés à Active Directory et vérifie NTDS, ADWS et DFSR. |
| `services2.ps1` | Consulte les événements du journal Directory Service et les événements Netlogon du journal System. |
| `services3.ps1` | Exporte les 50 événements les plus récents de Directory Service vers `C:\Logs\ADLogs.csv`. |
| `services4.ps1` | Arrête DFSR, affiche son état, le redémarre et vérifie son état final. |
| `captures/` | Captures d'écran des étapes et des résultats du laboratoire. |

## Préparation

Ouvrir PowerShell en tant qu'administrateur, puis créer le dossier de travail :

```powershell
New-Item -Path "C:\Laboratoire_AD" -ItemType Directory -Force
Set-Location C:\Laboratoire_AD
```

Placer les quatre scripts dans ce dossier. Si l'exécution des scripts est bloquée par la stratégie locale, autoriser temporairement l'exécution pour la session PowerShell actuelle :

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

## Réalisation

### 1. Lister les services Active Directory — `services1.ps1`

```powershell
.\services1.ps1
```

Le script filtre les services dont le nom ou le nom d'affichage correspond à des composants AD, puis affiche l'état des services NTDS, ADWS et DFSR.

**Résultat observé :** les services NTDS, ADWS, DFSR, IsmServ, Kdc et Netlogon apparaissaient en état `Running` dans l'environnement de laboratoire.

![Capture 1 — Création du dossier de laboratoire]

<img width="951" height="751" alt="Capture d’écran1" src="https://github.com/user-attachments/assets/65a282c6-b647-4335-8fcf-f3b533201ceb" />


![Capture 2 — Résultat du script services1.ps1]

<img width="950" height="750" alt="2" src="https://github.com/user-attachments/assets/fc030f6e-87a3-4145-8a72-f4c76bb98cbc" />


### 2. Consulter les événements — `services2.ps1`

```powershell
.\services2.ps1
```

Le script affiche les 20 derniers événements du journal `Directory Service`, filtre les 20 derniers événements du journal `System` pour la source `Netlogon`, puis affiche les 20 événements récents de `Directory Service` avec `Get-WinEvent`.

**Remarque :** l'absence de résultat pour le filtre Netlogon signifie qu'aucun événement correspondant n'a été retourné parmi les 20 événements système consultés. Cela ne signifie pas nécessairement que le service Netlogon est en panne.

![Capture 3 — Consultation des événements AD]

<img width="956" height="833" alt="3" src="https://github.com/user-attachments/assets/fe9e5654-637e-482f-bbbf-9c6a230d9d81" />

### 3. Exporter les événements — `services3.ps1`

```powershell
.\services3.ps1
Get-ChildItem C:\Logs
```

Le script crée le dossier `C:\Logs` s'il n'existe pas, puis exporte les 50 événements les plus récents de `Directory Service` dans le fichier `C:\Logs\ADLogs.csv`.

**Résultat observé :** le fichier `ADLogs.csv` a été créé et sa présence a été vérifiée avec `Get-ChildItem`.

![Capture 4 — Exportation et vérification du fichier CSV]
<img width="956" height="834" alt="4" src="https://github.com/user-attachments/assets/6efb90ab-62ce-48e5-8841-0d7a2331955f" />




### 4. Arrêter et redémarrer DFSR — `services4.ps1`

```powershell
.\services4.ps1
```

Le script arrête le service DFSR, affiche son état, le redémarre, puis affiche son état final.

**Résultat observé :** le service est passé à `Stopped`, puis à `Running` après son redémarrage.

![Capture 5 — Arrêt et redémarrage de DFSR]

<img width="954" height="833" alt="capture 5" src="https://github.com/user-attachments/assets/810df1b1-3858-43da-a9a6-ed28ff78ea33" />

> **Attention :** DFSR participe notamment à la réplication de SYSVOL entre contrôleurs de domaine. N'arrêter ce service que dans un environnement de laboratoire ou pendant une fenêtre de maintenance autorisée. L'arrêt peut interrompre temporairement la réplication.

## Références — Abréviations

| Abréviation | Signification | Rôle résumé |
|---|---|---|
| DC | Domain Controller | Contrôleur de domaine qui authentifie les utilisateurs et ordinateurs du domaine. |
| AD DS | Active Directory Domain Services | Service d'annuaire qui gère les identités et les ressources du domaine. |
| NTDS | NT Directory Services | Service associé à la base de données Active Directory. |
| ADWS | Active Directory Web Services | Permet aux outils d'administration de communiquer avec AD via des services Web. |
| DFSR | Distributed File System Replication | Réplique des dossiers, notamment SYSVOL dans les environnements concernés. |
| KDC | Key Distribution Center | Composant Kerberos qui fournit les tickets d'authentification. |
| Netlogon | Netlogon service | Participe à l'authentification et à la localisation des contrôleurs de domaine. |
| GPO | Group Policy Object | Objet de stratégie utilisé pour configurer les utilisateurs et les ordinateurs. |
| OU | Organizational Unit | Conteneur logique pour organiser les objets Active Directory. |
| FSMO | Flexible Single Master Operations | Rôles spécialisés attribués à certains contrôleurs de domaine. |
| LDAP | Lightweight Directory Access Protocol | Protocole d'accès à l'annuaire. |
| SYSVOL | System Volume | Dossier partagé utilisé notamment pour les fichiers de stratégies et les scripts de domaine. |

## Conclusion

Ce laboratoire a permis d'utiliser PowerShell pour consulter les services Active Directory, examiner les journaux d'événements, exporter des événements dans un fichier CSV et contrôler l'arrêt puis le redémarrage du service DFSR. Les résultats ont été vérifiés dans Windows Server et documentés avec des captures d'écran.

