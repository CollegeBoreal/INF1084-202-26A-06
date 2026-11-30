. C:\Scripts\bootstrap.ps1

# Nom de la GPO
$GPOName = "MapSharedFolder"

# Creer la GPO et la lier a l'OU Students
New-GPO -Name $GPOName
$OU = "OU=Students,DC=$netbiosName,DC=local"
New-GPLink -Name $GPOName -Target $OU

# Lecteur reseau
$DriveLetter = "Z:"
$SharePath = "\\$serverName\SharedResources"

# Script logon
$ScriptFolder = "C:\Scripts"
$ScriptPath = "$ScriptFolder\MapDrive-Z.bat"
if (-not (Test-Path $ScriptFolder)) { New-Item -ItemType Directory -Path $ScriptFolder }
$scriptContent = "net use $DriveLetter $SharePath /persistent:no"
Set-Content -Path $ScriptPath -Value $scriptContent

# Lier le script logon a la GPO
Set-GPRegistryValue -Name $GPOName `
                    -Key "HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System" `
                    -ValueName "LogonScript" `
                    -Type String `
                    -Value $ScriptPath

# Ajout : le script dans NETLOGON et associe aux membres de Students
Copy-Item $ScriptPath "C:\Windows\SYSVOL\sysvol\$domainName\scripts\MapDrive-Z.bat" -Force
Get-ADGroupMember -Identity Students | ForEach-Object { Set-ADUser -Identity $_ -ScriptPath "MapDrive-Z.bat" }
