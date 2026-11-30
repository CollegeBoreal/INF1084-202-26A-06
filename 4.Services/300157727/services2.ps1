# Afficher les 20 derniers événements du service d'annuaire
Get-WinEvent -LogName "Directory Service" -MaxEvents 20 |
Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize

# Afficher les événements Netlogon du journal System
Get-WinEvent -FilterHashtable @{
    LogName = "System"
    ProviderName = "NETLOGON"
} -MaxEvents 20 |
Format-Table TimeCreated, Id, LevelDisplayName, Message -AutoSize