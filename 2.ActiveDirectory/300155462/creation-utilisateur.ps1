# TP2 - A executer AVANT promotion AD sur le serveur de laboratoire autorise.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
if ((Get-CimInstance Win32_ComputerSystem).DomainRole -ge 4) {
    throw 'Ce serveur est deja un controleur de domaine : pas de compte local a creer.'
}
$name = '300155462'
if (Get-LocalUser -Name $name -ErrorAction SilentlyContinue) {
    throw 'Le compte existe deja. Verifier son etat avant toute modification.'
}
$password = Read-Host 'Saisir personnellement le mot de passe du compte etudiant' -AsSecureString
New-LocalUser -Name $name -FullName 'Zakaria Mamssi' -Description 'Laboratoire INF1084' -Password $password
$admins = Get-LocalGroup -SID 'S-1-5-32-544'
Add-LocalGroupMember -Group $admins -Member $name
Get-LocalUser $name | Select-Object Name, Enabled, Description
Get-LocalGroupMember -Group $admins
