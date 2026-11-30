# Créer le dossier Logs
New-Item -Path "C:\Logs" -ItemType Directory -Force

# Exporter les événements Active Directory dans un fichier CSV
Get-WinEvent -LogName "Directory Service" -MaxEvents 50 |
Export-Csv -Path "C:\Logs\ADLogs.csv" -NoTypeInformation

# Vérifier que le fichier existe
Test-Path "C:\Logs\ADLogs.csv"

# Afficher les 5 premières lignes du fichier CSV
Import-Csv "C:\Logs\ADLogs.csv" | Select-Object -First 5