# TP5 - Partage SMB et liaison de la GPO sur le DC du laboratoire.
#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
Import-Module ActiveDirectory
Import-Module GroupPolicy

$computer = Get-CimInstance Win32_ComputerSystem
if ($computer.DomainRole -lt 4 -or $computer.Domain -ne 'DC300155462.local' -or $computer.Name -ne 'SRV300155462') {
    throw 'Executer ce script sur SRV300155462 dans le domaine du laboratoire.'
}

$domain = Get-ADDomain
$studentOu = "OU=Students,$($domain.DistinguishedName)"
$studentGroup = Get-ADGroup -Identity 'Students'
$students = "$($domain.NetBIOSName)\$($studentGroup.SamAccountName)"
$admins = ([System.Security.Principal.SecurityIdentifier]'S-1-5-32-544').Translate(
    [System.Security.Principal.NTAccount]
).Value
Get-ADOrganizationalUnit -Identity $studentOu | Out-Null

$shareName = 'SharedResources'
$sharePath = 'C:\SharedResources'
$share = Get-SmbShare -Name $shareName -ErrorAction SilentlyContinue
if ($share -and $share.Path -ne $sharePath) {
    throw 'Un partage SharedResources pointe deja vers un autre dossier.'
}
if ($share) {
    $unexpected = Get-SmbShareAccess -Name $shareName | Where-Object {
        $_.AccessControlType -eq 'Allow' -and $_.AccountName -notin @($students, $admins)
    }
    if ($unexpected) { throw 'Verifier les autorisations existantes du partage avant de poursuivre.' }
}

New-Item -ItemType Directory -Path $sharePath -Force | Out-Null
$acl = Get-Acl -LiteralPath $sharePath
$rule = [System.Security.AccessControl.FileSystemAccessRule]::new(
    $studentGroup.SID, 'Modify', 'ContainerInherit, ObjectInherit', 'None', 'Allow'
)
$acl.SetAccessRule($rule)
Set-Acl -LiteralPath $sharePath -AclObject $acl

if ($share) {
    Grant-SmbShareAccess -Name $shareName -AccountName $students -AccessRight Change -Force | Out-Null
} else {
    New-SmbShare -Name $shareName -Path $sharePath -ChangeAccess $students -FullAccess $admins | Out-Null
}

$gpo = Get-GPO -Name 'MapSharedFolder' -ErrorAction SilentlyContinue
if (-not $gpo) { $gpo = New-GPO -Name 'MapSharedFolder' }
$link = (Get-GPInheritance -Target $studentOu).GpoLinks |
    Where-Object DisplayName -eq $gpo.DisplayName
if ($link) {
    Set-GPLink -Guid $gpo.Id -Target $studentOu -LinkEnabled Yes | Out-Null
} else {
    New-GPLink -Guid $gpo.Id -Target $studentOu -LinkEnabled Yes | Out-Null
}

Get-SmbShareAccess -Name $shareName
(Get-Acl -LiteralPath $sharePath).Access | Select-Object IdentityReference, FileSystemRights, AccessControlType
Get-GPO -Guid $gpo.Id
