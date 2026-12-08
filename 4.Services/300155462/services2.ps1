# TP4 - Journaux AD - Windows PowerShell 5.1
$ErrorActionPreference = 'Stop'
Get-EventLog -LogName 'Directory Service' -Newest 20
Get-EventLog -LogName System -Newest 20 | Where-Object Source -eq 'Netlogon'
# Un filtre vide indique seulement l'absence de Netlogon parmi ces 20 evenements.
Get-WinEvent -LogName 'Directory Service' -MaxEvents 20 |
    Format-Table TimeCreated, Id, LevelDisplayName, Message -Wrap
