. C:\Scripts\bootstrap.ps1

# Chemin du dossier
$SharedFolder = "C:\SharedResources"
New-Item -Path $SharedFolder -ItemType Directory -Force

# OU Students (necessaire pour la GPO)
$OU = "OU=Students,DC=$netbiosName,DC=local"
New-ADOrganizationalUnit -Name "Students" -Path "DC=$netbiosName,DC=local"

# Groupe AD
$GroupName = "Students"
New-ADGroup -Name $GroupName -GroupScope Global -Path $OU -Description "Users allowed RDP and shared folder access"

# Utilisateurs AD ajoutes au groupe
$Users = @("Etudiant1","Etudiant2")
foreach ($user in $Users) {
    New-ADUser -Name $user -SamAccountName $user -Path $OU -AccountPassword (ConvertTo-SecureString "Pass123!" -AsPlainText -Force) -Enabled $true
    Add-ADGroupMember -Identity $GroupName -Members $user
}

# Partage du dossier avec le groupe
New-SmbShare -Name "SharedResources" -Path $SharedFolder -FullAccess "$netbiosName\$GroupName"
