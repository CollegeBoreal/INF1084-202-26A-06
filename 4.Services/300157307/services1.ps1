# Script : services1.ps1
# Objectif : Lister les services AD et verifier leur etat

Write-Host "--- Liste des services lies a Active Directory ---" -ForegroundColor Cyan

Get-Service | Where-Object {
    $_.DisplayName -like "*Directory*" -or
    $_.Name -match "NTDS|ADWS|DFSR|Kdc|Netlogon|IsmServ"
} | Sort-Object DisplayName | Format-Table Status, Name, DisplayName -AutoSize

Write-Host "`n--- Etat detaille des services principaux ---" -ForegroundColor Yellow

Get-Service -Name NTDS, ADWS, DFSR