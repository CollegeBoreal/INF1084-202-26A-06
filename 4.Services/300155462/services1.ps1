# TP4 - Zakaria Mamssi - 300155462
# Executer sur le controleur de domaine du laboratoire.
$ErrorActionPreference = 'Stop'
Get-Service | Where-Object {
    $_.DisplayName -like '*Directory*' -or
    $_.Name -match '^(NTDS|ADWS|DFSR|Kdc|Netlogon|IsmServ)$'
} | Sort-Object DisplayName | Format-Table Status, Name, DisplayName -AutoSize
Get-Service -Name NTDS, ADWS, DFSR, Kdc, Netlogon, IsmServ |
    Sort-Object Name |
    Format-Table Status, Name, DisplayName -AutoSize
