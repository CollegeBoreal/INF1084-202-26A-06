# Script : services2.ps1
# Objectif : Afficher les evenements d'un service AD

Write-Host "--- 20 derniers evenements de Directory Service ---" -ForegroundColor Cyan
Get-EventLog -LogName "Directory Service" -Newest 20

Write-Host "`n--- 20 derniers evenements lies a Netlogon (journal System) ---" -ForegroundColor Yellow
Get-EventLog -LogName "System" -Newest 20 | Where-Object { $_.Source -match "Netlogon" }

Write-Host "`n--- Affichage avec Get-WinEvent (format moderne) ---" -ForegroundColor Green
Get-WinEvent -LogName "Directory Service" -MaxEvents 20 | Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize