
# Laboratoire – Active Directory
## Création d'un utilisateur avec des droits d'administration

**Cours :** Active Directory – Windows Server 2022  
**Serveur :** Windows Server 2022 Datacenter  
**Adresse IP du serveur :** 10.7.237.7  
**Rack :** 2  
**Unité :** 13  

### 1. Objectif du laboratoire

L'objectif de ce laboratoire est de configurer et de vérifier un environnement Active Directory sous Windows Server 2022, puis de créer un utilisateur disposant des droits d'administration du domaine à l'aide de PowerShell.

### 2. Environnement de travail

- Système d'exploitation : Windows Server 2022 Datacenter
- Service d'annuaire : Active Directory Domain Services (AD DS)
- Outil d'administration : Windows PowerShell
- Serveur : Contrôleur de domaine
- Utilisateur créé : 300157733

### 3. Configuration et réalisation

Les opérations réalisées durant ce laboratoire comprennent :

1. Vérification de la configuration du serveur.
2. Installation et configuration du service Active Directory Domain Services.
3. Configuration du domaine Active Directory.
4. Vérification du contrôleur de domaine.
5. Création d'un nouvel utilisateur avec PowerShell.
6. Ajout de l'utilisateur au groupe Domain Admins.
7. Vérification des droits d'administration.

### 4. Commandes PowerShell de vérification

**Vérification du domaine :**

```powershell
Get-ADDomain
```

**Vérification de la forêt :**

```powershell
Get-ADForest
```

**Vérification du contrôleur de domaine :**

```powershell
Get-ADDomainController -Filter *
```

**Vérification de l'utilisateur :**

```powershell
Get-ADUser -Identity "300157733"
```

**Vérification des groupes administratifs :**

```powershell
Get-ADPrincipalGroupMembership -Identity "300157733"
```

**Vérification des services Active Directory :**

```powershell
Get-Service NTDS,DNS,Netlogon,KDC
```

**Diagnostic du contrôleur de domaine :**

```powershell
dcdiag /q
```

### 5. Résultats attendus

Les vérifications permettent de confirmer :

- L'existence du domaine Active Directory.
- Le fonctionnement du contrôleur de domaine.
- L'existence du compte utilisateur créé.
- L'activation du compte utilisateur.
- L'appartenance de l'utilisateur au groupe Domain Admins.
- Le bon fonctionnement des services essentiels d'Active Directory.

### 6. Conclusion

Ce laboratoire m'a permis de mettre en pratique l'administration d'Active Directory avec PowerShell sous Windows Server 2022.

J'ai appris à vérifier la configuration d'un domaine, à gérer les comptes utilisateurs et à attribuer des privilèges administratifs.

Les commandes de vérification permettent de documenter et de confirmer la configuration réalisée.


<img width="1200" height="1600" alt="image" src="https://github.com/user-attachments/assets/d8682459-9e01-4408-b4d3-8d2b6cc58036" />

<img width="1200" height="1600" alt="image" src="https://github.com/user-attachments/assets/4c4fbb4e-ed0b-41f0-8949-787e97b548e8" />

<img width="1200" height="1600" alt="image" src="https://github.com/user-attachments/assets/0334c80b-0b94-4aa3-8825-fc25bab71761" />






