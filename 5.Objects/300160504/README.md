# Laboratoire 5 — Objets gérables par Active Directory

> INF1084-202 — Administration Windows | Collège Boréal
> Identifiant étudiant : `300160504`
> Date de vérification : 30 novembre 2026

## 1. Objectif du laboratoire

Sur le contrôleur de domaine `SRV300160504` (domaine `DC300160504.local`), réaliser uniquement avec PowerShell :

1. Créer un dossier partagé.
2. Créer une unité d'organisation (OU), un groupe et des utilisateurs AD.
3. Mapper automatiquement un lecteur réseau `Z:` avec une GPO.
4. Autoriser le RDP pour un groupe d'utilisateurs.
5. Tester avec un utilisateur du groupe et un utilisateur hors du groupe.

Le serveur est accessible en Bureau à distance à l'adresse `10.7.237.230`. Les scripts sont dans le dossier [scripts](scripts/).

## 2. Rappel : les objets AD et les GPO

Active Directory gère les utilisateurs, les groupes, les ordinateurs, les unités d'organisation (OU), les domaines, les forêts, les partages, les imprimantes et les GPO. Une **GPO** (Group Policy Object) est un ensemble de règles appliquées à tous les utilisateurs ou ordinateurs d'une OU. Dans ce laboratoire, la GPO `MapSharedFolder` est liée à l'OU `Students` : tous ses utilisateurs reçoivent le lecteur `Z:` sans rien faire.

## 3. Fichier d'informations : `bootstrap.ps1`

Le fichier `bootstrap.ps1` contient mes informations. Les autres scripts le chargent avec le dot-sourcing (`. C:\Scripts\bootstrap.ps1`).

```powershell
# vos informations
$studentNumber = 300160504

# les noms respectifs
$domainName = "DC$studentNumber.local"
$netbiosName = "DC$studentNumber"
$serverName = "SRV$studentNumber"
```

Le domaine de ce laboratoire est `DC300160504.local`, sans numéro d'instance. Le mot de passe de l'administrateur n'est pas écrit dans le fichier, car le dépôt est public.

![Contenu de bootstrap.ps1](images/01-bootstrap.png)

## 4. Dossier partagé, groupe et utilisateurs : `utilisateurs1.ps1`

Le script crée le dossier `C:\SharedResources`, l'OU `Students`, le groupe `Students`, les utilisateurs `Etudiant1` et `Etudiant2` (ajoutés au groupe) et le partage SMB `SharedResources` accessible au groupe. J'ai ajouté la création de l'OU, car l'énoncé lie la GPO à une OU qui n'existe pas encore, et j'y place le groupe et les utilisateurs pour que la GPO s'applique.

```powershell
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
```

Contenu du script (en deux parties) :

![utilisateurs1.ps1, première partie](images/02-utilisateurs1-script-1.png)

![utilisateurs1.ps1, deuxième partie](images/03-utilisateurs1-script-2.png)

Exécution : le dossier `C:\SharedResources` est créé et le partage `SharedResources` est en ligne (`ShareState : Online`).

![Exécution de utilisateurs1.ps1](images/04-utilisateurs1-execution.png)

Vérification : l'OU `Students` existe dans `DC300160504.local`, `Etudiant1` et `Etudiant2` sont membres du groupe `Students` et le partage `SharedResources` pointe vers `C:\SharedResources`.

```powershell
Get-ADOrganizationalUnit -Filter 'Name -eq "Students"' | Select-Object Name, DistinguishedName
Get-ADGroupMember -Identity Students | Select-Object Name, SamAccountName
Get-SmbShare -Name SharedResources
```

![Vérification de l'OU, du groupe et du partage](images/05-verification-objets.png)

## 5. GPO de mappage du lecteur réseau : `utilisateurs2.ps1`

Le script crée la GPO `MapSharedFolder`, la lie à l'OU `Students` et prépare un script de connexion qui monte `Z:` vers `\\SRV300160504\SharedResources`.

Deux corrections par rapport à l'énoncé :
- le fichier s'appelle `MapDrive-Z.bat` (un `:` n'est pas permis dans un nom de fichier Windows) ;
- le chemin du partage utilise le nom du serveur (`\\SRV300160504`) et non celui du domaine.

J'ai aussi ajouté les deux dernières lignes : le script est copié dans le dossier NETLOGON du domaine et associé aux membres de `Students` (attribut `ScriptPath`), ce qui permet à Windows de l'exécuter à la connexion.

```powershell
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
```

Contenu du script (en deux parties) :

![utilisateurs2.ps1, première partie](images/06-utilisateurs2-script-1.png)

![utilisateurs2.ps1, deuxième partie](images/07-utilisateurs2-script-2.png)

Exécution : la GPO `MapSharedFolder` est créée (`AllSettingsEnabled`), liée à `OU=Students,DC=DC300160504,DC=local`, puis modifiée par le paramètre de registre (la version utilisateur passe à 1).

![Exécution de utilisateurs2.ps1](images/08-utilisateurs2-execution.png)

Vérification avec `Get-GPO` et `Get-GPInheritance` : la GPO apparaît avec les deux GPO par défaut, et elle est bien liée à l'OU `Students`.

```powershell
Get-GPO -All | Format-Table DisplayName, Owner, GpoStatus, CreationTime
Get-GPInheritance -Target "OU=Students,DC=DC300160504,DC=local" | Select-Object -ExpandProperty GpoLinks
```

![Vérification de la GPO et de son lien](images/09-verification-gpo.png)

## 6. Activer le RDP pour le groupe `Students`

### 6.1 Première méthode : `secedit` local (celle de l'énoncé)

J'autorise le RDP et le pare-feu, puis j'ajoute le SID du groupe `Students` au droit `SeRemoteInteractiveLogonRight` (Allow log on through Remote Desktop Services) en exportant, modifiant puis réimportant la configuration de sécurité.

```powershell
# Autoriser RDP et le pare-feu
Set-ItemProperty -Path "HKLM:\System\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"

# Droit de connexion RDP pour le groupe Students
$sid = (Get-ADGroup Students).SID.Value
secedit /export /cfg C:\secpol.cfg
(Get-Content C:\secpol.cfg) -replace '^(SeRemoteInteractiveLogonRight\s*=.*)$', "`$1,*$sid" | Set-Content C:\secpol.cfg
secedit /import /cfg C:\secpol.cfg /db C:\secpol.sdb /overwrite
secedit /configure /db C:\secpol.sdb /cfg C:\secpol.cfg /areas USER_RIGHTS
Get-Content C:\secpol.cfg | Select-String SeRemoteInteractiveLogonRight
```

![Commandes secedit](images/10-rdp-secedit-commandes.png)

La vérification montre le SID de `Students` (`...-1104`) à côté de celui du groupe Administrators (`S-1-5-32-544`).

![Vérification du droit RDP avec secedit](images/11-rdp-secedit-verification.png)

### 6.2 Premier test : connexion refusée

En me connectant en `DC300160504\Etudiant1`, la connexion est refusée : « la connexion a été refusée, car le compte d'utilisateur n'est pas autorisé à ouvrir de session à distance ».

![Connexion d'Etudiant1 refusée](images/12-refus-rdp-1.png)

La raison : un contrôleur de domaine reçoit ses droits utilisateur de la stratégie **Default Domain Controllers Policy**, qui écrase le réglage local fait avec `secedit`.

### 6.3 Correction : modifier la stratégie du contrôleur de domaine (`utilisateurs3.ps1`)

Le script ajoute le SID de `Students` au droit `SeRemoteInteractiveLogonRight` directement dans le fichier de la stratégie `Default Domain Controllers Policy` (dans SYSVOL), augmente son numéro de version, puis force la mise à jour avec `gpupdate`.

```powershell
. C:\Scripts\bootstrap.ps1

# Default Domain Controllers Policy
$gpoId = "{6AC1786C-016F-11D2-945F-00C04FB984F9}"
$base  = "C:\Windows\SYSVOL\sysvol\$domainName\Policies\$gpoId"
$inf   = "$base\MACHINE\Microsoft\Windows NT\SecEdit\GptTmpl.inf"
$ini   = "$base\GPT.INI"
$sid   = (Get-ADGroup Students).SID.Value

# Ajouter Students a "Allow log on through Remote Desktop Services"
$txt = Get-Content $inf -Encoding Unicode
if (-not ($txt -match [regex]::Escape($sid))) {
    $txt = $txt -replace '^(SeRemoteInteractiveLogonRight\s*=.*)$', "`$1,*$sid"
    Set-Content -Path $inf -Value $txt -Encoding Unicode

    # Augmenter la version de la GPO pour que le changement soit applique
    $ver = [int](Select-String -Path $ini -Pattern '^Version=(\d+)').Matches[0].Groups[1].Value
    $new = $ver + 1
    (Get-Content $ini) -replace '^Version=\d+', "Version=$new" | Set-Content -Path $ini -Encoding ASCII
    Set-ADObject -Identity "CN=$gpoId,CN=Policies,CN=System,DC=$netbiosName,DC=local" -Replace @{versionNumber=$new}
}

gpupdate /force
```

![Contenu de utilisateurs3.ps1](images/13-utilisateurs3-script.png)

Après l'exécution, `gpupdate` réussit et le droit effectif affiche `Students,*S-1-5-32-544` : le groupe `Students` et les Administrators peuvent maintenant se connecter en RDP.

```powershell
secedit /export /cfg C:\secpol-verif.cfg
Get-Content C:\secpol-verif.cfg | Select-String SeRemoteInteractiveLogonRight
```

![Vérification du droit RDP dans la stratégie du DC](images/14-utilisateurs3-verification.png)

### 6.4 Deuxième test : toujours refusé

Le message de refus apparaît encore. Le droit de connexion ne suffit pas : le compte doit aussi appartenir au groupe **Remote Desktop Users**, qui donne accès au service RDP.

![Connexion d'Etudiant1 encore refusée](images/15-refus-rdp-2.png)

### 6.5 Ajout du groupe à `Remote Desktop Users`

```powershell
Add-ADGroupMember -Identity "Remote Desktop Users" -Members Students
Get-ADGroupMember -Identity "Remote Desktop Users" | Select-Object Name, objectClass
```

Le groupe `Students` fait maintenant partie de `Remote Desktop Users`.

![Students dans Remote Desktop Users](images/16-remote-desktop-users.png)

## 7. Tests

### 7.1 Utilisateur du groupe : Etudiant1

Je me connecte en Bureau à distance avec `DC300160504\Etudiant1` (mot de passe `Pass123!`). La connexion réussit. Dans PowerShell :

```powershell
whoami
net use
```

`whoami` retourne `dc300160504\etudiant1`, et `net use` montre le lecteur **Z:** mappé vers `\\SRV300160504\SharedResources` (statut `OK`) : la GPO et le script de connexion fonctionnent.

![Etudiant1 connecté avec le lecteur Z:](images/17-test-etudiant1.png)

### 7.2 Utilisateur hors du groupe : Etudiant3

Je crée un utilisateur `Etudiant3` qui n'est pas membre de `Students`, puis je vérifie que seuls `Etudiant1` et `Etudiant2` sont dans le groupe.

```powershell
New-ADUser -Name "Etudiant3" -SamAccountName "Etudiant3" -AccountPassword (ConvertTo-SecureString "Pass123!" -AsPlainText -Force) -Enabled $true
Get-ADUser Etudiant3 | Select-Object Name, SamAccountName, Enabled
Get-ADGroupMember -Identity Students | Select-Object Name
```

![Etudiant3 créé hors du groupe Students](images/18-etudiant3-hors-groupe.png)

Quand j'essaie de me connecter en RDP avec `DC300160504\Etudiant3`, la connexion est **refusée** : l'accès est bien réservé au groupe `Students`.

![Connexion d'Etudiant3 refusée](images/19-refus-etudiant3.png)

## 8. Conclusion

Avec PowerShell, j'ai créé un dossier partagé, une OU, un groupe et des utilisateurs AD, une GPO qui mappe automatiquement le lecteur `Z:` et un accès RDP réservé au groupe `Students`. Les tests confirment que `Etudiant1` (dans le groupe) se connecte et reçoit `Z:`, alors que `Etudiant3` (hors du groupe) est refusé. Sur un contrôleur de domaine, le droit RDP doit être donné dans la stratégie du domaine, et le groupe doit aussi appartenir à `Remote Desktop Users`.
