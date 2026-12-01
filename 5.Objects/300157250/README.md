# INF1084 — Laboratoire : Partage de ressources et RDP via PowerShell

**Identifiant :** 300157250  
**Date des vérifications :** 1 décembre 2026

## Objectif

Configurer un partage réseau, son mappage par GPO et un accès RDP réservé aux utilisateurs autorisés du domaine.

| Machine | Rôle | Adresse IP |
|---|---|---|
| SRV01 | Contrôleur de domaine | 172.16.12.1 |
| CLIENT01 | Serveur membre de test | 172.16.12.2 |

Les commandes ci-dessous documentent principalement les vérifications, et non un historique complet des commandes de création.

## 1. Domaine et forêt

**Machine :** SRV01

```powershell
Get-ADDomain | Format-List DNSRoot,NetBIOSName,DomainMode,DistinguishedName
Get-ADForest | Format-List Name,ForestMode
```

**Résultat :** Le domaine et la forêt sont DC300157250.local. Le nom NetBIOS est DC300157250AD. Les niveaux fonctionnels sont Windows Server 2016.

![1. Domaine et forêt](images/01-domaine.webp)

## 2. Contrôleur de domaine

**Machine :** SRV01

```powershell
Get-ADDomainController | Format-List Name,HostName,IPv4Address,Domain,Forest,IsGlobalCatalog
Get-Service NTDS,DNS,KDC,Netlogon
```

**Résultat :** SRV01 utilise 172.16.12.1 et est catalogue global. Les quatre services sont Running.

![2. Contrôleur de domaine](images/02-controleur.webp)

## 3. OU et groupe Students

**Machine :** SRV01

```powershell
Get-ADOrganizationalUnit -Filter 'Name -eq "Students"' | Format-List Name,DistinguishedName
Get-ADGroup -Identity Students | Format-List Name,GroupScope,GroupCategory
```

**Résultat :** L’OU Students existe. Le groupe Students est un groupe de sécurité global.

![3. OU et groupe Students](images/03-ou-groupe-students.webp)

## 4. Utilisateurs

**Machine :** SRV01

```powershell
Get-ADUser -SearchBase "OU=Students,DC=DC300157250,DC=local" -Filter * | Format-Table Name,SamAccountName,Enabled
Get-ADGroupMember -Identity Students | Format-Table Name,SamAccountName,ObjectClass
```

**Résultat :** Etudiant1 et Etudiant2 sont activés, placés dans l’OU Students et membres du groupe Students.

![4. Utilisateurs](images/04-utilisateurs-students.webp)

## 5. Partage SMB et NTFS

**Machine :** SRV01

```powershell
Test-Path C:\SharedResources
Get-SmbShare -Name SharedResources
Get-SmbShareAccess -Name SharedResources
icacls C:\SharedResources
```

**Résultat :** Le partage existe. Students et Domain Admins ont Full au niveau SMB. Students a Modify au niveau NTFS ; SYSTEM et Administrators ont Full. Les droits effectifs des étudiants sont donc limités par NTFS.

![5. Partage SMB et NTFS](images/05-partage-permissions.webp)

## 6. GPO MapSharedFolder

**Machine :** SRV01

```powershell
Get-GPO -Name "MapSharedFolder" | Format-List DisplayName,GpoStatus,Id
Get-GPInheritance -Target "OU=Students,DC=DC300157250,DC=local" | Select-Object -ExpandProperty GpoLinks
```

**Résultat :** La GPO est activée et liée à l’OU Students.

![6. GPO MapSharedFolder](images/06-gpo-mapsharedfolder.webp)

## 7. Lecteur réseau Z:

**Machine :** SRV01

```powershell
$gpo = Get-GPO -Name "MapSharedFolder"
$path = "\\DC300157250.local\SYSVOL\DC300157250.local\Policies\{$($gpo.Id)}\User\Preferences\Drives\Drives.xml"
Test-Path $path
Get-Content $path
```

**Résultat :** Le fichier XML existe. La préférence Drive Maps utilise l’action Update, la lettre Z: et un mappage persistant vers le partage. Cette méthode diffère du script de connexion proposé dans le laboratoire.

![7. Lecteur réseau Z:](images/07-configuration-lecteur-z.webp)

## 8. Machine membre et réseau

**Machine :** SRV01

```powershell
Get-ADComputer -Identity CLIENT01 | Format-List Name,DNSHostName,Enabled,DistinguishedName
Test-NetConnection 172.16.12.2 -Port 3389
```

**Résultat :** CLIENT01 est enregistré dans Active Directory. Le test TCP 3389 depuis 172.16.12.1 via vEthernet (LAB) réussit. Le rapport de la capture 12 confirme le statut Member Server.

![8. Machine membre et réseau](images/08-integration-client-domaine.webp)

## 9. Activation RDP

**Machine :** CLIENT01

```powershell
Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name fDenyTSConnections
Get-Service TermService
Get-NetFirewallRule -DisplayGroup "Remote Desktop" | Format-Table DisplayName,Enabled,Direction,Action
```

**Résultat :** La valeur fDenyTSConnections est 0, TermService est Running et les règles entrantes RDP User Mode TCP et UDP sont activées. La règle Shadow n’est pas nécessaire au test.

![9. Activation RDP](images/09-configuration-rdp.webp)

## 10. Autorisations RDP

**Machine :** CLIENT01

```powershell
Get-LocalGroupMember -Group "Remote Desktop Users"
secedit /export /cfg C:\rdp-rights.inf /areas USER_RIGHTS
Select-String -Path C:\rdp-rights.inf -Pattern "SeRemoteInteractiveLogonRight"
```

**Résultat :** Students appartient au groupe local Remote Desktop Users. Le droit de connexion RDP est attribué aux groupes Administrators (SID 544) et Remote Desktop Users (SID 555). Students bénéficie de ce droit indirectement.

![10. Autorisations RDP](images/10-autorisations-rdp.webp)

## 11. Test positif

**Machine :** CLIENT01 — Etudiant1

```powershell
hostname
whoami
net use
```

**Résultat :** La session utilise le compte du domaine Etudiant1. Le lecteur Z: affiche OK et le message Test de partage reussi apparaît. La capture ne montre pas la commande exacte du test de fichier.

![11. Test positif](images/11-connexion-rdp-etudiant1.webp)

## 12. Application effective de la GPO

**Machine :** CLIENT01 — Etudiant1

```powershell
gpresult /r
```

**Résultat :** MapSharedFolder figure parmi les GPO appliquées. Le compte appartient à Students et Remote Desktop Users. REMOTE INTERACTIVE LOGON confirme la session distante.

![12. Application effective de la GPO](images/12-application-gpo.webp)

## 13. Test négatif RDP

**Machine :** SRV01 — client Bureau à distance

```powershell
mstsc /v:172.16.12.2
```

**Résultat :** Le compte TestRDP est activé et la capture indique Domain Users. Le message de refus de connexion distante correspond au résultat attendu pour un compte non autorisé. La commande mstsc est donnée comme méthode de reproduction ; elle n’est pas visible dans la capture.

![13. Test négatif RDP](images/13-refus-connexion-rdp.webp)

## Bilan et éléments à vérifier avant la remise

- Le domaine, les utilisateurs, le partage, la GPO et les tests RDP sont documentés par les captures.
- Le refus RDP du compte non autorisé est le résultat attendu.
- Le nom réel du domaine diffère du modèle avec numéro d’instance dans les consignes.
- Le mappage utilise les préférences GPO plutôt que le script de connexion proposé ; les droits RDP sont attribués indirectement par le groupe local.
- Vérifier la présence et le contenu des scripts demandés `bootstrap.ps1`, `utilisateurs1.ps1` et `utilisateurs2.ps1`. Ils ne sont pas fournis dans les captures et ne sont pas inclus dans cette archive.
- Ne pas publier de mots de passe ni de clés dans Git.
