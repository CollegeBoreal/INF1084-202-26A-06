# Script : services4.ps1
# Objectif : Arreter et redemarrer un service AD

Write-Host "--- Etat initial du service DFSR ---" -ForegroundColor Cyan
Get-Service DFSR

Write-Host "`n--- Arret du service DFSR ---" -ForegroundColor Yellow
Stop-Service DFSR

Start-Sleep -Seconds 3

Write-Host "`n--- Redemarrage du service DFSR ---" -ForegroundColor Green
Start-Service DFSR

Start-Sleep -Seconds 3

Write-Host "`n--- Etat final du service DFSR ---" -ForegroundColor Cyan
Get-Service DFSR