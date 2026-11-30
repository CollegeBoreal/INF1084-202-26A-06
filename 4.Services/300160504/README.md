# Laboratoire 4 — Les services Windows et AD DS

> INF1084-202 — Administration Windows | Collège Boréal
> Identifiant étudiant : `300160504`
> Date de vérification : 30 novembre 2026

## 1. Objectif du laboratoire

Sur le contrôleur de domaine `SRV300160504` (domaine `DC300160504.local`), le but est de :

1. Lister les services Active Directory et leur état.
2. Afficher les événements d'un service AD.
3. Capturer les événements d'un service AD dans un fichier.
4. Arrêter puis redémarrer un service.

Les commandes sont regroupées dans quatre scripts PowerShell nommés `services1.ps1` à `services4.ps1`, stockés dans `C:\Scripts` sur le serveur. Les mêmes scripts sont disponibles dans le dossier [scripts](scripts/) de ce laboratoire.

## 2. Les services Active Directory

| Service | Nom du service | Rôle |
|---------|----------------|------|
| Active Directory Domain Services | `NTDS` | Base de données AD, gestion des objets (utilisateurs, groupes, ordinateurs) et des GPO. |
| Active Directory Web Services | `ADWS` | Gestion à distance de l'AD (PowerShell, ADUC). |
| DFS Replication | `DFSR` | Réplique le dossier SYSVOL entre les contrôleurs de domaine. |
| Kerberos Key Distribution Center | `kdc` | Fournit les tickets Kerberos pour l'authentification. |
| Netlogon | `Netlogon` | Authentification réseau et localisation des contrôleurs de domaine. |
| Intersite Messaging | `IsmServ` | Réplication des données AD entre les sites. |

**Dépendances :** NTDS est le cœur d'AD DS. Les services KDC, Netlogon, DFSR, ADWS et IsmServ dépendent tous de lui. Si KDC s'arrête, plus aucun ticket Kerberos n'est émis. Si DFSR s'arrête, la réplication de SYSVOL est bloquée. Si ADWS s'arrête, la gestion à distance est impossible.

## 3. Préparation

Je me connecte au serveur en Bureau à distance (`10.7.237.230`) avec le compte `DC300160504\Administrator`, puis j'ouvre PowerShell en administrateur. Les dossiers `C:\Scripts` (scripts) et `C:\Logs` (export des journaux) sont créés, puis les quatre scripts.

```powershell
New-Item -ItemType Directory -Path C:\Scripts, C:\Logs -Force
cd C:\Scripts
```

## 4. Script 1 — Lister les services AD (`services1.ps1`)

```powershell
# Lister tous les services lies a AD
Get-Service | Where-Object {
    $_.DisplayName -like "*Directory*" -or $_.Name -match "NTDS|ADWS|DFSR|kdc|Netlogon|IsmServ"
} | Sort-Object DisplayName

# Verifier l'etat d'un service specifique
Get-Service -Name NTDS, ADWS, DFSR
```

La première commande affiche les six services AD (`NTDS`, `ADWS`, `DFSR`, `IsmServ`, `Kdc`, `Netlogon`), tous à l'état **Running**. La deuxième commande vérifie l'état de `NTDS`, `ADWS` et `DFSR`, ce qui explique que ces trois services apparaissent une deuxième fois à la fin du résultat.

![Résultat de services1.ps1](images/01-services1.png)

## 5. Script 2 — Afficher les événements (`services2.ps1`)

```powershell
# Afficher les 20 derniers evenements lies a NTDS
Get-EventLog -LogName "Directory Service" -Newest 20

# Afficher les logs du systeme
Get-EventLog -LogName "System" -Newest 20 | Where-Object {$_.Source -eq "Netlogon"}

# Afficher les logs via le journal moderne (Event Viewer v2)
Get-WinEvent -LogName "Directory Service" -MaxEvents 20 | Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize
```

### 5.1 Journal « Directory Service » avec `Get-EventLog`

Les 20 derniers événements du journal Directory Service viennent de la source NTDS (General et ISAM). On y voit le démarrage d'Active Directory Domain Services et la défragmentation en ligne de la base de données. Deux avertissements (Warning) à 10:15 indiquent que la sécurité du serveur peut être améliorée.

![Get-EventLog sur Directory Service](images/02-services2-eventlog.png)

### 5.2 Journal « Directory Service » avec `Get-WinEvent`

La même information, présentée avec le journal moderne : date et heure, identifiant d'événement (par exemple 1000 : démarrage d'AD DS terminé), niveau et message.

![Get-WinEvent sur Directory Service](images/03-services2-winevent.png)

La deuxième commande (journal System filtré sur la source Netlogon) ne renvoie aucune ligne, car Netlogon n'a pas écrit d'événement récent dans ce journal.

## 6. Script 3 — Exporter les événements dans un fichier (`services3.ps1`)

```powershell
Get-WinEvent -LogName "Directory Service" -MaxEvents 50 | Export-Csv -Path "C:\Logs\ADLogs.csv" -NoTypeInformation
```

Le script exporte les 50 derniers événements dans `C:\Logs\ADLogs.csv`. Pour vérifier, je regarde que le fichier existe et j'affiche ses premières lignes :

```powershell
Get-Item C:\Logs\ADLogs.csv
Get-Content C:\Logs\ADLogs.csv -TotalCount 3
```

Le fichier `ADLogs.csv` fait environ 39 Ko. Il contient l'en-tête (Message, Id, Level, LogName, etc.) suivi des événements.

![Export des événements vers ADLogs.csv](images/04-services3-export-csv.png)

## 7. Script 4 — Arrêter et redémarrer un service (`services4.ps1`)

```powershell
Stop-Service -Name DFSR
(Get-Service -name DFSR).status
Start-Service -Name DFSR
```

Le script arrête le service DFSR, affiche son état (**Stopped**), puis le redémarre. Je vérifie ensuite avec `Get-Service -Name DFSR` : le service est de nouveau **Running**.

```powershell
Get-Service -Name DFSR
```

![Arrêt et redémarrage du service DFSR](images/05-services4-dfsr.png)

## 8. Conclusion

J'ai listé les services Active Directory, consulté les événements du journal Directory Service, exporté ces événements dans un fichier CSV et arrêté puis redémarré le service DFSR. Avant d'arrêter un service critique, il faut vérifier ses dépendances. Un arrêt de NTDS, de KDC ou de Netlogon peut bloquer l'authentification de tout le domaine.
