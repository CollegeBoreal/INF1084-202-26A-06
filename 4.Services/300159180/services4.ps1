# Arrêter le service DFSR
Write-Host "Arret du service DFSR..."
Stop-Service -Name DFSR

# Vérifier l'état après l'arrêt
Get-Service -Name DFSR

# Redémarrer le service DFSR
Write-Host "Redemarrage du service DFSR..."
Start-Service -Name DFSR

# Vérifier l'état final
Get-Service -Name DFSR
