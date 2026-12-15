# Laboratoire 4 - Les services Windows et AD DS

**NumÃ©ro Ã©tudiant :** 300151863  
**SystÃ¨me :** Windows Server 2022 Datacenter  
**Serveur :** SRV300151863  
**Domaine :** DC300151863.local

## Objectif

L'objectif de ce laboratoire est de gÃ©rer les services Active Directory, consulter les Ã©vÃ©nements, exporter les journaux dans un fichier CSV et effectuer l'arrÃªt et le redÃ©marrage d'un service avec PowerShell.

## 1. Lister les services Active Directory

### Script : services1.ps1

```powershell
Get-Service | Where-Object {
    $_.DisplayName -like "*Directory*" -or $_.Name -match "NTDS|ADWS|DFSR|kdc|Netlogon|IsmServ"
} | Sort-Object DisplayName

Get-Service -Name NTDS, ADWS, DFSR
```

ExÃ©cution :

```powershell
.\services1.ps1
```

Tous les services Active Directory sont en cours d'exÃ©cution (Running).

![Services Active Directory](images/services1.png)

## 2. Afficher les Ã©vÃ©nements Active Directory

### Script : services2.ps1

```powershell
Get-EventLog -LogName "Directory Service" -Newest 20

Get-EventLog -LogName "System" -Newest 20 | Where-Object {$_.Source -eq "Netlogon"}

Get-WinEvent -LogName "Directory Service" -MaxEvents 20 | Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize
```

ExÃ©cution :

```powershell
.\services2.ps1
```

Les Ã©vÃ©nements du journal Directory Service ont Ã©tÃ© affichÃ©s avec succÃ¨s.

![Ã‰vÃ©nements Active Directory](images/services2.png)

## 3. Exporter les Ã©vÃ©nements dans un fichier CSV

### Script : services3.ps1

```powershell
if (!(Test-Path "C:\Logs")) {
    New-Item -ItemType Directory -Path "C:\Logs"
}

Get-WinEvent -LogName "Directory Service" -MaxEvents 50 | Export-Csv -Path "C:\Logs\ADLogs.csv" -NoTypeInformation
```

ExÃ©cution et vÃ©rification :

```powershell
.\services3.ps1
Get-Item C:\Logs\ADLogs.csv
(Import-Csv C:\Logs\ADLogs.csv).Count
```

RÃ©sultats :

- Fichier : C:\Logs\ADLogs.csv
- Taille : 38 114 octets
- Nombre d'Ã©vÃ©nements exportÃ©s : 50

![Exportation des Ã©vÃ©nements](images/services3.webp)

## 4. ArrÃªter et redÃ©marrer le service DFSR

### Script : services4.ps1

```powershell
Stop-Service -Name DFSR -ErrorAction Stop

try {
    (Get-Service -Name DFSR).Status
} finally {
    Start-Service -Name DFSR
}

Get-Service -Name DFSR
```

ExÃ©cution :

```powershell
.\services4.ps1
```

Le service DFSR a Ã©tÃ© arrÃªtÃ© puis redÃ©marrÃ© avec succÃ¨s.

| Action | RÃ©sultat |
|---|---|
| ArrÃªt du service | Stopped |
| RedÃ©marrage du service | Running |

![ArrÃªt et redÃ©marrage de DFSR](images/services4.webp)

## 5. VÃ©rification finale

```powershell
Get-Service NTDS,ADWS,DFSR,KDC,Netlogon,IsmServ
```

| Service | Ã‰tat |
|---|---|
| NTDS | Running |
| ADWS | Running |
| DFSR | Running |
| KDC | Running |
| Netlogon | Running |
| IsmServ | Running |

![VÃ©rification finale](images/services5-verification.webp)

## Conclusion

Ce laboratoire a permis de gÃ©rer les services Active Directory avec PowerShell, de consulter les Ã©vÃ©nements et d'exporter 50 Ã©vÃ©nements dans un fichier CSV.

Le service DFSR a Ã©tÃ© arrÃªtÃ© puis redÃ©marrÃ© avec succÃ¨s. La vÃ©rification finale confirme que tous les services Active Directory vÃ©rifiÃ©s sont actifs.
