# TP4 - Arret et remise en service de DFSR, uniquement sur le DC du laboratoire.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$computer = Get-CimInstance Win32_ComputerSystem
if ($computer.DomainRole -lt 4 -or $computer.Domain -ne 'DC300155462.local' -or $computer.Name -ne 'SRV300155462') {
    throw 'Ce script doit etre execute sur le controleur de domaine du laboratoire de Zakaria.'
}
$service = Get-Service DFSR
if ($service.Status -ne 'Running') {
    throw 'DFSR doit etre Running avant cet exercice. Diagnostiquer son etat initial.'
}
try {
    Stop-Service DFSR
    (Get-Service DFSR).WaitForStatus('Stopped', [TimeSpan]::FromSeconds(30))
    Get-Service DFSR
} finally {
    Start-Service DFSR
    (Get-Service DFSR).WaitForStatus('Running', [TimeSpan]::FromSeconds(30))
    Get-Service DFSR
}
