# utilisateurs2.ps1
# Laboratoire Active Directory - 300159463

. C:\ADLab\bootstrap.ps1

Write-Host "=== Verification du laboratoire ==="

# Verifier le dossier partage
if (Test-Path $SharedFolder) {
    Write-Host "Dossier SharedResources : OK"
} else {
    Write-Host "Dossier SharedResources : INTROUVABLE"
}

# Verifier le partage SMB
$share = Get-SmbShare -Name "SharedResources" -ErrorAction SilentlyContinue

if ($share) {
    Write-Host "Partage SMB : OK"
    Get-SmbShareAccess -Name "SharedResources"
} else {
    Write-Host "Partage SMB : INTROUVABLE"
}

# Verifier la GPO
$gpo = Get-GPO -Name $GPOName -ErrorAction SilentlyContinue

if ($gpo) {
    Write-Host "GPO MapSharedFolder : OK"
} else {
    Write-Host "GPO MapSharedFolder : INTROUVABLE"
}

# Verifier le groupe Students
Get-ADGroupMember -Identity "Students" |
    Select-Object Name, SamAccountName

Write-Host "=== Fin des verifications ==="