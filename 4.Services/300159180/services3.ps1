# Créer le dossier de destination s'il n'existe pas
New-Item -Path "C:\Logs" -ItemType Directory -Force | Out-Null

# Exporter les 50 derniers événements du journal Directory Service
Get-WinEvent -LogName "Directory Service" -MaxEvents 50 |
    Export-Csv -Path "C:\Logs\ADLogs.csv" -NoTypeInformation

# Confirmer la création du fichier
Write-Host "Exportation terminee : C:\Logs\ADLogs.csv"
