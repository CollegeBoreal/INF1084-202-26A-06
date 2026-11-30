. C:\ADLab\bootstrap.ps1

$Users = @("Etudiant1", "Etudiant2", "Etudiant3")

foreach ($user in $Users) {

    $existingUser = Get-ADUser -Identity $user -ErrorAction SilentlyContinue

    if (-not $existingUser) {
        $password = Read-Host "Entrez le mot de passe pour $user" -AsSecureString

        New-ADUser -Name $user `
            -SamAccountName $user `
            -UserPrincipalName "$user@$((Get-ADDomain).DNSRoot)" `
            -Path "OU=Students,$domainDN" `
            -AccountPassword $password `
            -Enabled $true

        Write-Host "$user cree avec succes"
    }
    else {
        Write-Host "$user existe deja"
    }

    Add-ADGroupMember -Identity "Students" -Members $user
}