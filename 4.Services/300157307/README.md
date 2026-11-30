# TP Services — Windows Server 2022

## Objectif du TP

Ce TP a pour objectif de gérer et de vérifier les services liés à Active Directory à l'aide de PowerShell sur un serveur Windows Server 2022.

Les tâches réalisées sont :

- Lister les services liés à Active Directory et vérifier leur état.
- Consulter les événements liés à Active Directory.
- Exporter les événements dans un fichier CSV.
- Arrêter et redémarrer un service Windows.

**Serveur :** SRV300157307

**Domaine :** DC300157307.local

---

## Script 1 — Vérification des services Active Directory

Le premier script permet d'afficher les services liés à Active Directory et de vérifier leur état de fonctionnement.

Le script utilise `Get-Service` pour rechercher les services associés à Active Directory, notamment NTDS, ADWS, DFSR, Kdc, Netlogon et IsmServ.

Il affiche ensuite l'état de trois services principaux : NTDS, ADWS et DFSR.

### Script PowerShell

```powershell
Get-Service | Where-Object {
    $_.DisplayName -like "*Directory*" -or
    $_.Name -match "NTDS|ADWS|DFSR|Kdc|Netlogon|IsmServ"
} | Sort-Object DisplayName | Format-Table Status, Name, DisplayName -AutoSize

Get-Service -Name NTDS, ADWS, DFSR
```

### Résultat

Les services liés à Active Directory ont été affichés. Les services NTDS, ADWS et DFSR ont été vérifiés et leur état était `Running`.

<img width="889" height="501" alt="image" src="https://github.com/user-attachments/assets/bc6516dc-c63d-4de1-963e-87672a05fb23" />


---

## Script 2 — Consultation des événements Active Directory

Le deuxième script permet de consulter les événements liés à Active Directory.

Il utilise `Get-EventLog` pour afficher les 20 derniers événements du journal Directory Service et rechercher les événements Netlogon dans le journal System.

Il utilise également `Get-WinEvent` pour afficher les événements du journal Directory Service avec leur date, leur identifiant, leur niveau et leur message.

### Script PowerShell

```powershell
Get-EventLog -LogName "Directory Service" -Newest 20

Get-EventLog -LogName "System" -Newest 20 |
Where-Object { $_.Source -match "Netlogon" }

Get-WinEvent -LogName "Directory Service" -MaxEvents 20 |
Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize
```

### Résultat

Les événements du journal Directory Service ont été consultés à l'aide de PowerShell.

<img width="1117" height="1015" alt="image" src="https://github.com/user-attachments/assets/5760ef5c-7dcc-4e68-a0ca-a21601edc76b" />


---

## Script 3 — Export des événements dans un fichier CSV

Le troisième script permet d'exporter les 50 derniers événements du journal Directory Service dans un fichier CSV.

Le script vérifie d'abord si le dossier `C:\Logs` existe. S'il n'existe pas, il le crée.

Les événements sont ensuite exportés dans le fichier :

`C:\Logs\ADLogs.csv`

### Script PowerShell

```powershell
if (!(Test-Path "C:\Logs")) {
    New-Item -Path "C:\Logs" -ItemType Directory | Out-Null
}

Get-EventLog -LogName "Directory Service" -Newest 50 |
Export-Csv -Path "C:\Logs\ADLogs.csv" -NoTypeInformation
```

### Vérification

Le fichier CSV a été vérifié à l'aide de la commande :

```powershell
Get-Item C:\Logs\ADLogs.csv
```

Le contenu du fichier a ensuite été consulté :

```powershell
Import-Csv C:\Logs\ADLogs.csv | Select-Object -First 5
```

### Résultat

Le fichier `ADLogs.csv` a été créé dans le dossier `C:\Logs`. Son contenu a été vérifié avec PowerShell.

<img width="958" height="1031" alt="image" src="https://github.com/user-attachments/assets/440890da-9505-4baf-98dd-12b9ba903c11" />


---

## Script 4 — Arrêt et redémarrage du service DFSR

Le quatrième script permet de vérifier l'état initial du service DFSR, de l'arrêter temporairement et de le redémarrer.

Le service DFSR (DFS Replication) est utilisé pour la réplication des fichiers dans les environnements Windows.

### Script PowerShell

```powershell
Get-Service DFSR

Stop-Service DFSR

Start-Sleep -Seconds 3

Start-Service DFSR

Start-Sleep -Seconds 3

Get-Service DFSR
```

### Résultat

Le service DFSR était initialement en état `Running`.

Le service a été arrêté puis redémarré à l'aide des commandes `Stop-Service` et `Start-Service`.

La vérification finale a confirmé que le service DFSR était de nouveau en état `Running`.

<img width="961" height="1013" alt="image" src="https://github.com/user-attachments/assets/d6930276-5f8a-484f-904d-889e97381dae" />


---

## Conclusion

Ce TP m'a permis d'utiliser PowerShell pour vérifier les services liés à Active Directory, consulter les événements Windows, exporter les données dans un fichier CSV et effectuer l'arrêt et le redémarrage d'un service Windows.

Ces manipulations permettent de mieux comprendre la gestion et la vérification des services sur Windows Server 2022.

