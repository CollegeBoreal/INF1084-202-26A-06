# Informations personnelles
$studentNumber = 300159463
$studentInstance = 23

# Informations du domaine
$domainName = "DC300159463.local"
$netbiosName = "DC300159463"

# Informations Active Directory
$domainDN = (Get-ADDomain).DistinguishedName
$domainNetbios = (Get-ADDomain).NetBIOSName

# Objets du laboratoire
$GroupName = "Students"
$OUName = "Students"
$SharedFolder = "C:\SharedResources"
$GPOName = "MapSharedFolder"