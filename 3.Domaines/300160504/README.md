# Laboratoire 3 — Domaines et Active Directory

> INF1084-202 — Administration Windows | Collège Boréal
> Identifiant étudiant : `300160504`
> Date de vérification : 30 novembre 2026

## 1. Objectif du laboratoire

Installer et configurer un contrôleur de domaine Active Directory sur Windows Server 2022, entièrement avec PowerShell :

1. Renommer le serveur en `SRV300160504`.
2. Installer le rôle **AD DS** (Active Directory Domain Services).
3. Créer une nouvelle forêt et un nouveau domaine : `DC300160504.local`.
4. Vérifier que le domaine et la forêt sont bien en place.

Le serveur est accessible en Bureau à distance (RDP) à l'adresse `10.7.237.230`.

## 2. Questions théoriques

**1. Qu'est-ce qu'un domaine dans Active Directory ?**
C'est une unité logique d'administration qui regroupe des utilisateurs, des ordinateurs, des groupes et des ressources. Ils partagent la même base de données AD DS, la même politique de sécurité et la même authentification, gérée par un ou plusieurs contrôleurs de domaine. Dans ce laboratoire, le domaine est `DC300160504.local`.

**2. Quel est le rôle principal d'un contrôleur de domaine ?**
Le contrôleur de domaine (DC) héberge la base de données Active Directory, authentifie les utilisateurs et les ordinateurs, applique les stratégies de sécurité (GPO) et réplique les données avec les autres DC du domaine. C'est le cœur de l'infrastructure AD.

**3. Pourquoi le DNS est-il indispensable à Active Directory ?**
Le DNS permet de localiser les contrôleurs de domaine grâce aux enregistrements SRV, de résoudre les noms en adresses IP et de permettre aux clients de trouver les services AD DS (authentification, réplication). Sans DNS, Active Directory ne fonctionne pas correctement.

**4. Quelle est la différence entre une forêt et un arbre ?**

| Élément | Description |
|---------|-------------|
| Arbre | Ensemble de domaines liés hiérarchiquement (ex. : `sales.DC300160504.local` et `hr.DC300160504.local`). |
| Forêt | Ensemble d'un ou plusieurs arbres qui partagent le même schéma AD et la même configuration globale. |

**5. Que contient le dossier SYSVOL ?**
Le dossier `C:\Windows\SYSVOL` contient les scripts de connexion (`...\sysvol\<domaine>\scripts`), les fichiers des stratégies de groupe GPO (`...\sysvol\<domaine>\Policies`) et d'autres données synchronisées entre les contrôleurs de domaine.

**6. Quel service gère les connexions et l'authentification au domaine ?**
Le service **Active Directory Domain Services (AD DS)**. Il s'appuie sur **Kerberos** pour l'authentification sécurisée et sur **LDAP** pour accéder à l'annuaire et gérer les objets.

**7. Que fait le mot de passe DSRM ?**
Le mot de passe DSRM (Directory Services Restore Mode) permet d'accéder au mode de restauration d'Active Directory quand le domaine est en panne ou doit être réparé. C'est un mot de passe local au serveur DC, pas un compte du domaine.

**8. Quelle commande permet d'ouvrir la console « Active Directory Users and Computers » ?**
```powershell
Start-Process dsa.msc
```

## 3. Installation du contrôleur de domaine

### 3.1 Vérification du nom du serveur

Après avoir renommé le serveur avec la commande suivante (le serveur redémarre), je me reconnecte en Bureau à distance à `10.7.237.230` et je vérifie le nom de la machine.

```powershell
Rename-Computer -NewName "SRV300160504" -Restart
hostname
```

Le résultat affiche `SRV300160504` : le renommage a fonctionné.

![Vérification du nom du serveur avec hostname](images/01-hostname.png)

### 3.2 Installation du rôle AD DS

J'installe le rôle Active Directory Domain Services avec les outils de gestion.

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
```

Le tableau de résultat indique `Success : True`, `Restart Needed : No` et `Exit Code : Success` : le rôle est installé.

![Installation du rôle AD DS](images/02-install-adds.png)

### 3.3 Création de la forêt et du domaine

Je crée une nouvelle forêt avec le domaine `DC300160504.local` et j'installe le DNS en même temps.

```powershell
Install-ADDSForest `
    -DomainName "DC300160504.local" `
    -DomainNetbiosName "DC300160504" `
    -InstallDns:$true `
    -SafeModeAdministratorPassword (ConvertTo-SecureString "<mot_de_passe_DSRM>" -AsPlainText -Force) `
    -Force
```

- `-DomainName` : nom DNS du domaine.
- `-DomainNetbiosName` : nom court du domaine (15 caractères maximum).
- `-InstallDns:$true` : installe le service DNS avec le domaine.
- `-SafeModeAdministratorPassword` : mot de passe DSRM (le vrai mot de passe n'est pas affiché dans cette documentation).
- `-Force` : évite les demandes de confirmation.

Un avertissement jaune sur la cryptographie compatible avec Windows NT 4.0 s'affiche : c'est un message standard de Windows Server 2022, pas une erreur. Le serveur redémarre ensuite automatiquement.

![Création de la forêt avec Install-ADDSForest](images/03-install-foret.png)

## 4. Vérification

Après le redémarrage, je me reconnecte avec le compte `DC300160504\Administrator`.

### 4.1 Utilisateur connecté et domaine

```powershell
whoami
Get-ADDomain
```

`whoami` retourne `dc300160504\administrator`, ce qui confirme que je suis connecté au domaine. `Get-ADDomain` confirme les valeurs suivantes :

- `DNSRoot` : `DC300160504.local`
- `NetBIOSName` : `DC300160504`
- `Forest` : `DC300160504.local`
- `PDCEmulator`, `RIDMaster` et `InfrastructureMaster` : `SRV300160504.DC300160504.local`
- `DomainMode` : `Windows2016Domain`

![whoami et Get-ADDomain](images/04-whoami-get-addomain.png)

### 4.2 Forêt

```powershell
Get-ADForest
```

La forêt s'appelle `DC300160504.local`. Le serveur `SRV300160504.DC300160504.local` est à la fois catalogue global, maître de schéma et maître de nommage de domaine. Le mode de la forêt est `Windows2016Forest`.

![Get-ADForest](images/05-get-adforest.png)

### 4.3 Console Active Directory Users and Computers

```powershell
Start-Process dsa.msc
```

La console s'ouvre et affiche le domaine `DC300160504.local`.

![Console Active Directory Users and Computers](images/06-dsa-msc.png)

## 5. Conclusion

Avec trois commandes PowerShell (renommage, installation du rôle AD DS et création de la forêt), j'ai obtenu un contrôleur de domaine Active Directory fonctionnel avec DNS intégré. Les commandes `Get-ADDomain` et `Get-ADForest` ainsi que la console `dsa.msc` confirment que le domaine `DC300160504.local` est opérationnel sur le serveur `SRV300160504`.
