# Script : services3.ps1
# Objectif : Exporter les evenements AD dans un fichier CSV

if (!(Test-Path "C:\Logs")) {
    New-Item -Path "C:\Logs" -ItemType Directory | Out-Null
    Write-Host "Le dossier C:\Logs a ete cree." -ForegroundColor Yellow
}

Write-Host "Exportation des derniers evenements Directory Service vers C:\Logs\ADLogs.csv..." -ForegroundColor Cyan

Get-EventLog -LogName "Directory Service" -Newest 50 | Export-Csv -Path "C:\Logs\ADLogs.csv" -NoTypeInformation

Write-Host "Exportation terminee avec succes !" -ForegroundColor Green