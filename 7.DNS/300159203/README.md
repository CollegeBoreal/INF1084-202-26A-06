# TP – Pourquoi DNS et DHCP sont indispensables à Active Directory

**Nom :** Riadh Sahraoui  
**Numéro d'étudiant :** 300159203  
**Cours :** Administration des systèmes  
**Environnement :** Windows Server 2022 / Windows 10-11  

---
## 0. Informations de connexion pour la vérification

Les informations suivantes permettent d'ouvrir une session sur les machines virtuelles du laboratoire.

### Contrôleur de domaine – DC300159203

| Paramètre | Information |
|---|---|
| Nom de la machine | DC300159203 |
| Domaine | DC300159203.local |
| Nom d'utilisateur | `AD300159203\Administrator` |
| Mot de passe | Infra@2024 |

### Client – CLIENT01

| Paramètre | Information |
|---|---|
| Nom de la machine | CLIENT01 |
| Domaine | DC300159203.local |
| Nom d'utilisateur | `AD300159203\Administrator` |
| Mot de passe | Infra@2024 |

### Informations réseau

| Paramètre | Valeur |
|---|---|
| Contrôleur de domaine | 172.16.21.10 |
| Serveur DNS | 172.16.21.10 |
| Serveur DHCP | 172.16.21.10 |
| Passerelle | 172.16.21.1 |  

## 1. Introduction

Dans ce laboratoire, le but est de comprendre pourquoi les services DNS et DHCP sont importants dans un environnement Active Directory.

J'ai utilisé deux machines virtuelles : un serveur Windows Server 2022 qui fonctionne comme contrôleur de domaine et serveur DNS/DHCP, ainsi qu'un client Windows nommé CLIENT01.

Pendant ce laboratoire, j'ai vérifié le fonctionnement du DNS, simulé une panne DNS, corrigé le problème, installé et configuré le service DHCP, puis vérifié que le client recevait automatiquement ses paramètres réseau.

## 2. Objectifs du laboratoire

Les objectifs de ce laboratoire sont :

- Comprendre le rôle du DNS dans Active Directory.
- Vérifier les enregistrements DNS, notamment les enregistrements SRV.
- Comprendre comment un client trouve son contrôleur de domaine.
- Simuler une mauvaise configuration DNS et observer ses conséquences.
- Installer et configurer le service DHCP sur Windows Server.
- Créer une plage d'adresses IP et configurer les options DHCP.
- Configurer le client pour obtenir automatiquement une adresse IP.
- Vérifier le bail DHCP et l'enregistrement DNS du client.

## 3. Architecture du laboratoire

### 3.1 Machines utilisées

| Machine | Rôle | Adresse IP |
|---|---|---|
| DC300159203 | Contrôleur de domaine, DNS et DHCP | 172.16.21.10 |
| CLIENT01 | Client Windows membre du domaine | 172.16.21.100 (DHCP) |

### 3.2 Informations réseau

| Paramètre | Valeur |
|---|---|
| Nom du domaine | DC300159203.local |
| Nom NetBIOS | AD300159203 |
| Réseau | 172.16.21.0/24 |
| Masque | 255.255.255.0 |
| Passerelle | 172.16.21.1 |
| Serveur DNS | 172.16.21.10 |
| Serveur DHCP | 172.16.21.10 |
| Plage DHCP | 172.16.21.100 à 172.16.21.200 |

### 3.3 Schéma logique

```text
                 Réseau LAB
                172.16.21.0/24
                       |
                Passerelle/NAT
                  172.16.21.1
                       |
             +-------------------+
             |   DC300159203     |
             | Windows Server    |
             |                   |
             | Active Directory  |
             | DNS               |
             | DHCP              |
             | 172.16.21.10      |
             +-------------------+
                       |
                 Réseau LAB
                       |
             +-------------------+
             |     CLIENT01      |
             |   Windows Client  |
             |                   |
             | IP : DHCP         |
             | 172.16.21.100     |
             | DNS : 172.16.21.10|
             +-------------------+
```

## 4. Partie 1 – Vérification du service DNS

### 4.1 Vérification de la configuration réseau

J'ai commencé par vérifier la configuration réseau du client avec la commande :

```powershell
ipconfig /all
```

J'ai vérifié que le client utilisait le suffixe DNS du domaine et que son serveur DNS était bien le contrôleur de domaine `172.16.21.10`.

**Capture 01 – Vérification DNS**

<img width="534" height="372" alt="Screenshot 2026-12-02 141502" src="https://github.com/user-attachments/assets/5633caac-4180-43f0-8396-8d8808a3c788" />

### 4.2 Résolution du nom du domaine

Ensuite, j'ai utilisé la commande suivante :

```powershell
Resolve-DnsName DC300159203.local
```

Le résultat a retourné l'adresse IP `172.16.21.10`, ce qui confirme que le nom du domaine est correctement résolu par le DNS.

**Capture 02 – Résolution du nom DNS**

<img width="519" height="89" alt="image" src="https://github.com/user-attachments/assets/248b0c0e-4a23-4d0d-a5ea-b3684efaa37d" />


### 4.3 Vérification des enregistrements SRV

J'ai vérifié les enregistrements SRV avec cette commande :

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300159203.local -Type SRV
```

Le résultat a montré que le service LDAP utilise le contrôleur de domaine `DC300159203` sur le port `389`.

Les enregistrements SRV permettent aux ordinateurs de trouver automatiquement les services Active Directory.

**Capture 03 – Enregistrements SRV**

<img width="637" height="169" alt="Screenshot 2026-12-02 141623" src="https://github.com/user-attachments/assets/356f3bc5-9863-4b27-ba08-37f338559ba1" />


### 4.4 Localisation du contrôleur de domaine

J'ai utilisé la commande suivante :

```powershell
nltest /dsgetdc:DC300159203.local
```

Le résultat a confirmé que le client pouvait trouver le contrôleur de domaine à l'adresse `172.16.21.10`.

**Capture 04 – Localisation du contrôleur de domaine**

<img width="641" height="141" alt="Screenshot 2026-12-02 141658" src="https://github.com/user-attachments/assets/42334472-8449-4b24-b47b-baee763e7425" />


## 5. Partie 2 – Simulation d'une panne DNS

### 5.1 Modification du serveur DNS

Pour simuler un problème, j'ai remplacé temporairement le serveur DNS interne par le DNS public de Google (`8.8.8.8`).

Commande utilisée :

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 8.8.8.8
```

**Capture 05 – Modification du DNS**

<img width="617" height="23" alt="image" src="https://github.com/user-attachments/assets/7ff5422d-82bb-4a1c-a2a6-82883fc77b30" />


### 5.2 Vérification de l'échec DNS

J'ai ensuite essayé de résoudre le nom du domaine :

```powershell
Resolve-DnsName DC300159203.local
```

La résolution a échoué parce que le DNS public de Google ne connaît pas notre domaine privé `DC300159203.local`.

**Capture 06 – Échec de résolution DNS**

<img width="634" height="94" alt="Screenshot 2026-12-02 141825" src="https://github.com/user-attachments/assets/45f2d9d8-0ef1-4c3c-a8fb-7661ea64624e" />


### 5.3 Vérification de l'échec de localisation du contrôleur de domaine

Pour forcer une nouvelle recherche du contrôleur de domaine, j'ai utilisé :

```powershell
ipconfig /flushdns
nltest /dsgetdc:DC300159203.local /force
```

La commande a retourné une erreur indiquant que le domaine était introuvable.

Cela montre qu'un mauvais serveur DNS peut empêcher un client de trouver son contrôleur de domaine.

### 5.4 Correction du problème DNS

J'ai remis l'adresse du serveur DNS interne :

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 172.16.21.10
ipconfig /flushdns
nltest /dsgetdc:DC300159203.local /force
```

Après la correction, le client a réussi à retrouver le contrôleur de domaine.

**Capture 07 – Correction du DNS**

<img width="538" height="130" alt="Screenshot 2026-12-02 141955" src="https://github.com/user-attachments/assets/acd5f36d-1f52-4fe2-aef7-cb077c9ee85e" />


## 6. Partie 3 – Installation et configuration du DHCP

### 6.1 Installation du rôle DHCP

Sur le serveur `DC300159203`, j'ai installé le rôle DHCP avec la commande :

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

L'installation s'est terminée avec succès.

**Capture 08 – Installation du DHCP**

<img width="632" height="211" alt="Screenshot 2026-12-02 142052" src="https://github.com/user-attachments/assets/7d6f4d38-8265-4c6a-82a9-3f6df9dedb36" />


### 6.2 Autorisation du serveur DHCP dans Active Directory

J'ai autorisé le serveur DHCP dans Active Directory avec la commande :

```powershell
Add-DhcpServerInDC -DnsName "DC300159203.DC300159203.local" -IPAddress 172.16.21.10
```

J'ai ensuite vérifié son autorisation :

```powershell
Get-DhcpServerInDC
```

Le serveur DHCP apparaît dans la liste des serveurs autorisés.

**Capture 09 – Autorisation du serveur DHCP**

<img width="585" height="91" alt="Screenshot 2026-12-02 143016" src="https://github.com/user-attachments/assets/89c89cbc-df5f-4241-914e-2f12a016bbf3" />


### 6.3 Création de la plage d'adresses IP

J'ai créé une étendue DHCP nommée `LAB`, avec une plage allant de `172.16.21.100` à `172.16.21.200`.

Commande utilisée :

```powershell
Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.21.100 -EndRange 172.16.21.200 -SubnetMask 255.255.255.0
```

Pour vérifier la plage :

```powershell
Get-DhcpServerv4Scope
```

L'étendue a été créée avec succès et son état est actif.

**Capture 10 – Création de la plage DHCP**

<img width="638" height="116" alt="Screenshot 2026-12-02 143149" src="https://github.com/user-attachments/assets/72ef67ad-6165-4589-966d-5b929b26a4fc" />


### 6.4 Configuration des options DHCP

J'ai configuré les paramètres réseau que le serveur doit transmettre automatiquement aux clients.

**Passerelle :**

```powershell
Set-DhcpServerv4OptionValue -ScopeId 172.16.21.0 -Router 172.16.21.1
```

**Serveur DNS :**

```powershell
Set-DhcpServerv4OptionValue -ScopeId 172.16.21.0 -DnsServer 172.16.21.10
```

**Suffixe DNS :**

```powershell
Set-DhcpServerv4OptionValue -ScopeId 172.16.21.0 -DnsDomain "DC300159203.local"
```

J'ai vérifié les options avec :

```powershell
Get-DhcpServerv4OptionValue -ScopeId 172.16.21.0
```

Les résultats montrent que les bonnes informations réseau sont configurées.

**Capture 11 – Options DHCP**

<img width="638" height="116" alt="Screenshot 2026-12-02 143149" src="https://github.com/user-attachments/assets/2900b9c3-818d-4d07-bc8c-9788fbc28308" />


## 7. Partie 4 – Configuration du client DHCP

### 7.1 Activation de DHCP sur CLIENT01

Sur le client `CLIENT01`, j'ai activé l'obtention automatique de l'adresse IP :

```powershell
Set-NetIPInterface -InterfaceAlias "Ethernet" -Dhcp Enabled
```

J'ai également remis la configuration DNS automatique :

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
```

Ensuite, j'ai renouvelé l'adresse IP :

```powershell
ipconfig /release
ipconfig /renew
```

### 7.2 Vérification de la configuration reçue

J'ai utilisé la commande :

```powershell
ipconfig /all
```

Le client a reçu automatiquement les paramètres suivants :

| Paramètre | Valeur obtenue |
|---|---|
| Adresse IPv4 | 172.16.21.100 |
| Masque | 255.255.255.0 |
| Passerelle | 172.16.21.1 |
| Serveur DHCP | 172.16.21.10 |
| Serveur DNS | 172.16.21.10 |
| Suffixe DNS | DC300159203.local |

Le client utilise maintenant DHCP pour obtenir automatiquement sa configuration réseau.

**Capture 12 – Configuration DHCP du client**

<img width="638" height="172" alt="Screenshot 2026-12-02 143348" src="https://github.com/user-attachments/assets/ddb0bb57-d364-42db-a9eb-4ea59e6724ba" />


## 8. Partie 5 – Vérification du bail DHCP et du DNS dynamique

### 8.1 Vérification du bail DHCP

Sur le serveur, j'ai utilisé la commande :

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.21.0
```

Le résultat a montré que le client `CLIENT01` possède un bail DHCP actif avec l'adresse IP `172.16.21.100`.

**Capture 13 – Bail DHCP**

<img width="632" height="295" alt="Screenshot 2026-12-02 143541" src="https://github.com/user-attachments/assets/470ac8c2-94a8-4962-abcb-987b8458229d" />

### 8.2 Vérification de l'enregistrement DNS du client

J'ai ensuite vérifié les enregistrements de la zone DNS :

```powershell
Get-DnsServerResourceRecord -ZoneName "DC300159203.local"
```
<img width="637" height="313" alt="Screenshot 2026-12-02 143920" src="https://github.com/user-attachments/assets/63f8581c-a0d3-4c55-9bb5-084e704df75d" />


J'ai trouvé un enregistrement de type A pour `CLIENT01`, associé à l'adresse IP `172.16.21.100`.

Cela permet aux autres machines du réseau de retrouver le client à partir de son nom.

**Capture 14 – Enregistrement DNS dynamique**

<img width="620" height="92" alt="Screenshot 2026-12-02 143748" src="https://github.com/user-attachments/assets/383d6075-848f-413a-a6ec-11a0fac710f9" />


### 8.3 Renouvellement du bail DHCP

Pour terminer, j'ai renouvelé le bail DHCP sur le client :

```powershell
ipconfig /release
ipconfig /renew
ipconfig /all
```
<img width="509" height="571" alt="Screenshot 2026-12-02 144053" src="https://github.com/user-attachments/assets/4562bc19-b9f8-44cd-b018-970e14c124bb" />


Le client a obtenu de nouveau l'adresse `172.16.21.100`.

L'adresse est restée la même parce que le serveur DHCP peut attribuer à nouveau la même adresse au client. Le renouvellement ne signifie pas obligatoirement qu'une nouvelle adresse sera attribuée.

## 9. Questions de réflexion

### Partie DNS

**1. Pourquoi Active Directory dépend-il du DNS ?**

Active Directory utilise le DNS pour permettre aux ordinateurs de trouver le contrôleur de domaine et les différents services du réseau, comme LDAP et Kerberos.

**2. Quels types d'enregistrements trouve-t-on dans une zone DNS Active Directory ?**

On trouve des enregistrements A qui associent un nom à une adresse IP, ainsi que des enregistrements SRV qui permettent de localiser les services Active Directory.

**3. À quoi servent les enregistrements SRV ?**

Ils permettent aux clients de trouver automatiquement les services disponibles sur le réseau, comme LDAP, ainsi que les contrôleurs de domaine.

**4. Pourquoi un DNS public comme Google DNS ne peut-il pas remplacer le DNS interne ?**

Parce que Google DNS ne connaît pas notre domaine privé `DC300159203.local`. Il ne peut donc pas résoudre correctement les noms et les services de notre domaine Active Directory.

### Partie DHCP

**1. Quel est le rôle du DHCP dans un réseau ?**

Le DHCP permet d'attribuer automatiquement les paramètres réseau aux ordinateurs, sans devoir configurer chaque machine manuellement.

**2. Quels paramètres le DHCP peut-il fournir à un client ?**

Il peut fournir une adresse IP, un masque de sous-réseau, une passerelle, un serveur DNS et un suffixe DNS.

**3. Quels problèmes peuvent être évités avec DHCP ?**

Il permet d'éviter les conflits d'adresses IP et les erreurs de configuration manuelle. Il facilite aussi la gestion des ordinateurs sur le réseau.

**4. Que se passe-t-il si DHCP fournit une mauvaise adresse DNS ?**

Le client risque de ne pas pouvoir trouver le contrôleur de domaine ni les services Active Directory. Même si son adresse IP fonctionne, certaines fonctions du domaine peuvent échouer.

## 10. Conclusion

Ce laboratoire m'a permis de mieux comprendre l'importance du DNS et du DHCP dans un environnement Active Directory.

J'ai constaté que le DNS est indispensable pour retrouver le contrôleur de domaine et les services associés. La simulation avec Google DNS a montré qu'une mauvaise configuration DNS peut empêcher un client de localiser le domaine.

J'ai également installé et configuré DHCP afin que les clients puissent recevoir automatiquement leurs paramètres réseau. Finalement, j'ai vérifié que CLIENT01 recevait une adresse IP valide et que son nom était présent dans la zone DNS.

En conclusion, DNS et DHCP sont deux services complémentaires qui facilitent la gestion du réseau et assurent le bon fonctionnement d'un environnement Active Directory.

---
