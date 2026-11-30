# Vérifier l'état initial du service DFSR
Get-Service -Name DFSR

# Arrêter le service DFSR
Stop-Service -Name DFSR

# Vérifier que le service est arrêté
Get-Service -Name DFSR

# Redémarrer le service DFSR
Start-Service -Name DFSR

# Vérifier que le service fonctionne
Get-Service -Name DFSR