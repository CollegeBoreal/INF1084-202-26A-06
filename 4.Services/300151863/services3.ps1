if (!(Test-Path "C:\Logs")) { New-Item -ItemType Directory -Path "C:\Logs" }; Get-WinEvent -LogName "Directory Service" -MaxEvents 50 | Export-Csv -Path "C:\Logs\ADLogs.csv" -NoTypeInformation
