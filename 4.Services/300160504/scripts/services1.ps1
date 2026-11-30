# Lister tous les services lies a AD
Get-Service | Where-Object {
    $_.DisplayName -like "*Directory*" -or $_.Name -match "NTDS|ADWS|DFSR|kdc|Netlogon|IsmServ"
} | Sort-Object DisplayName

# Verifier l'etat d'un service specifique
Get-Service -Name NTDS, ADWS, DFSR
