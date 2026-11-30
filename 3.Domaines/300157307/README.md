# 3. Domaines

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de vérifier le fonctionnement d'un domaine Windows avec Active Directory Domain Services (AD DS). Les vérifications permettent d'examiner le domaine, la forêt, le contrôleur de domaine, les utilisateurs et ordinateurs Active Directory ainsi que le service DNS.

## 2. Identification du serveur

Pour commencer, le nom du serveur a été vérifié à l'aide de la commande suivante dans PowerShell :

```powershell
hostname
```

Cette commande permet d'afficher le nom de l'ordinateur utilisé.

**Résultat :** `SRV300157307`

<img width="1800" height="1000" alt="image" src="https://github.com/user-attachments/assets/577f87ea-69f1-4eed-949d-72e6bd050637" />


## 3. Vérification de l'appartenance au domaine

La commande suivante permet de vérifier si le serveur est membre d'un domaine et d'afficher les informations correspondantes :

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain
```

Le résultat confirme que le serveur `SRV300157307` est membre du domaine `DC300157307.local`.

La valeur `PartOfDomain` est `True`, ce qui confirme l'appartenance au domaine.

<img width="928" height="155" alt="image" src="https://github.com/user-attachments/assets/8e4808f0-3fab-41a6-81af-b7e3755e2fdf" />


## 4. Vérification des rôles Windows Server

Les rôles Active Directory Domain Services et DNS ont été vérifiés avec la commande suivante :

```powershell
Get-WindowsFeature AD-Domain-Services, DNS
```

Cette commande permet de vérifier si les rôles AD DS et DNS sont installés sur le serveur.

<img width="936" height="218" alt="image" src="https://github.com/user-attachments/assets/f1a3a33c-a3a3-49d4-a0a6-92501794e97b" />


## 5. Vérification du domaine Active Directory

Pour vérifier les informations du domaine, la commande suivante a été exécutée :

```powershell
Get-ADDomain
```

Cette commande permet d'afficher les informations relatives au domaine Active Directory.

Les informations vérifiées sont :

- Nom DNS du domaine : `DC300157307.local`
- Nom NetBIOS : `DC300157307`
- Contrôleur de domaine : `SRV300157307`
- Niveau fonctionnel du domaine : `Windows2016Domain`

<img width="931" height="840" alt="image" src="https://github.com/user-attachments/assets/82850a8d-9c0d-4640-94de-927177cdb1ef" />


## 6. Vérification de la forêt Active Directory

La commande suivante a été utilisée pour vérifier les informations de la forêt :

```powershell
Get-ADForest
```

Cette commande permet de consulter les informations de la forêt Active Directory.

Les informations obtenues confirment :

- Nom de la forêt : `DC300157307.local`
- Domaine racine : `DC300157307.local`
- Mode de la forêt : `Windows2016Forest`
- Catalogue global : `SRV300157307.DC300157307.local`

<img width="858" height="486" alt="image" src="https://github.com/user-attachments/assets/ccd231a4-edd6-42a3-983e-d7c0db58fb9b" />


## 7. Vérification d'Active Directory Users and Computers

La console Active Directory Users and Computers a été ouverte avec la commande suivante :

```powershell
dsa.msc
```

Cette console permet de gérer les objets du domaine, notamment les utilisateurs, les groupes et les ordinateurs.

Le domaine `DC300157307.local` a été affiché dans la console.

<img width="390" height="45" alt="image" src="https://github.com/user-attachments/assets/8c3ddfa6-77af-4f76-8224-cefdd069b171" />


### 7.1 Vérification des contrôleurs de domaine

Dans la console Active Directory Users and Computers, le dossier `Domain Controllers` a été ouvert.

Le serveur `SRV300157307` apparaît dans ce dossier, ce qui confirme qu'il est enregistré comme contrôleur de domaine.

<img width="1600" height="1000" alt="image" src="https://github.com/user-attachments/assets/97a8ab61-0b48-4ab7-ac30-fcb97f39a4f4" />


## 8. Vérification du service DNS

Le service DNS a été vérifié avec la commande suivante :

```powershell
Get-Service DNS
```

Le résultat indique que le service DNS est en état `Running`.

Cela confirme que le service DNS est démarré sur le serveur.

<img width="535" height="119" alt="image" src="https://github.com/user-attachments/assets/9c15ea65-ace9-4f33-9def-c360d1e5ef44" />


## 9. Vérification des zones DNS

La commande suivante a été utilisée pour afficher les zones DNS présentes sur le serveur :

```powershell
Get-DnsServerZone
```

Les zones suivantes ont été vérifiées :

- `DC300157307.local`
- `_msdcs.DC300157307.local`
- `0.in-addr.arpa`
- `127.in-addr.arpa`
- `255.in-addr.arpa`

Les zones `DC300157307.local` et `_msdcs.DC300157307.local` sont des zones principales intégrées à Active Directory.

<img width="917" height="287" alt="image" src="https://github.com/user-attachments/assets/69e58682-0537-4030-8b85-8f2b5ce22426" />


## 10. Diagnostic du contrôleur de domaine

Un diagnostic du contrôleur de domaine a été effectué avec la commande suivante :

```powershell
dcdiag
```

Cette commande permet de vérifier différents éléments du fonctionnement du contrôleur de domaine, notamment la connectivité, les services Active Directory, les références, le DNS et les composants du domaine.

Les tests affichés dans le résultat ont réussi (`passed test`), notamment :

- Connectivity
- Advertising
- SysVolCheck
- NetLogons
- Services
- Replications
- RidManager
- MachineAccount
- SystemLog
- VerifyReferences
- LocatorCheck
- Intersite

Les vérifications des partitions de la forêt et du domaine ont également réussi.

<img width="912" height="931" alt="image" src="https://github.com/user-attachments/assets/03a24058-da82-4677-8708-aef9eb0ed9be" />


## 11. Conclusion

Les vérifications effectuées ont permis de confirmer le bon fonctionnement de l'environnement Active Directory.

Le domaine `DC300157307.local`, la forêt Active Directory, le contrôleur de domaine `SRV300157307` ainsi que le service DNS ont été vérifiés.

Les diagnostics effectués avec la commande `dcdiag` ont montré que les tests affichés sont réussis.

L'environnement est donc fonctionnel pour les opérations de gestion d'un domaine Windows.
