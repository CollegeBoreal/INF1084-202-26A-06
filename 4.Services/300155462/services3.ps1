# TP4 - Exporter puis relire les evenements.
$ErrorActionPreference = 'Stop'
New-Item -Path 'C:\Logs' -ItemType Directory -Force | Out-Null
Get-WinEvent -LogName 'Directory Service' -MaxEvents 50 |
    Select-Object TimeCreated, Id, LevelDisplayName, ProviderName, Message |
    Export-Csv -Path 'C:\Logs\ADLogs.csv' -NoTypeInformation -Encoding UTF8
Get-Item 'C:\Logs\ADLogs.csv' | Select-Object FullName, Length, LastWriteTime
Import-Csv 'C:\Logs\ADLogs.csv' | Measure-Object
