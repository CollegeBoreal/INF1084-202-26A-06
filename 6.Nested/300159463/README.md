
# INF1084 – Configuration d'un domaine Active Directory avec Hyper-V

**Collège Boréal**  
**Numéro étudiant :** 300159463  
**Cours :** INF1084

## 1. Objectif du laboratoire

L'objectif de ce laboratoire est de mettre en place une infrastructure réseau virtualisée avec Hyper-V, d'installer un contrôleur de domaine Active Directory, de configurer le service DNS et de préparer un ordinateur client Windows 11 pour son intégration au domaine.

## 2. Architecture du réseau

| Équipement | Nom | Adresse IP |
|---|---|---|
| Serveur principal | SRV300159463 | 10.7.237.224 |
| Passerelle NAT | LAB | 172.16.23.1 |
| Contrôleur de domaine | DC300159463 | 172.16.23.10 |
| Ordinateur client | CLIENT01 | 172.16.23.20 |

- Domaine : DC300159463.local
- Réseau privé : 172.16.23.0/24
- Masque : 255.255.255.0
- Commutateur virtuel : LAB
- NAT : LABNAT
- Serveur DNS : 172.16.23.10

## 3. Création du commutateur virtuel Hyper-V

Sur le serveur principal SRV300159463, j'ai créé un commutateur virtuel interne nommé LAB afin de permettre la communication entre les machines virtuelles.

```powershell
New-VMSwitch -Name LAB -SwitchType Internal
```

## 4. Configuration du réseau NAT

J'ai configuré une adresse IP sur l'interface virtuelle LAB et créé un réseau NAT pour permettre aux machines virtuelles d'accéder à Internet.

```powershell
New-NetIPAddress -InterfaceAlias "vEthernet (LAB)" -IPAddress 172.16.23.1 -PrefixLength 24

New-NetNat -Name LABNAT -InternalIPInterfaceAddressPrefix 172.16.23.0/24
```

## 5. Création du contrôleur de domaine

J'ai créé une machine virtuelle nommée DC300159463 dans Hyper-V.

| Paramètre | Configuration |
|---|---|
| Nom | DC300159463 |
| Génération | 2 |
| Mémoire RAM | 4 Go |
| Processeurs | 2 |
| Disque virtuel | 60 Go |
| Commutateur | LAB |
| Système d'exploitation | Windows Server 2022 |

J'ai téléchargé le fichier ISO de Windows Server et effectué l'installation du système d'exploitation.

![Installation de Windows Server](images/01-installation-server.png)

## 6. Configuration du nom et de l'adresse IP du serveur

J'ai renommé le serveur avec la commande suivante :

```powershell
Rename-Computer -NewName "DC300159463" -Restart
```

Après le redémarrage, j'ai configuré une adresse IP statique.

```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 172.16.23.10 -PrefixLength 24 -DefaultGateway 172.16.23.1

Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 172.16.23.10
```

J'ai vérifié la configuration réseau avec les commandes suivantes :

```powershell
hostname
ipconfig /all
ping 172.16.23.1
```

La communication avec la passerelle a réussi avec une perte de paquets de 0 %.

![Configuration réseau du serveur](images/02-configuration-ip.png)

## 7. Installation du rôle Active Directory Domain Services

J'ai installé le rôle AD DS ainsi que les outils d'administration.

```powershell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
```

Au début, la commande ne fonctionnait pas dans PowerShell 32 bits. J'ai résolu ce problème en utilisant Windows PowerShell 64 bits en mode administrateur.

L'installation du rôle s'est terminée avec succès.

## 8. Création de la forêt et du domaine

J'ai configuré le serveur comme contrôleur de domaine pour créer une nouvelle forêt Active Directory.

- Domaine DNS : DC300159463.local
- Nom NetBIOS utilisé : LAB300159463
- Service DNS : installé

Lors de la configuration, j'ai rencontré un conflit avec le nom NetBIOS DC300159463, car ce nom était déjà utilisé. J'ai choisi un nom NetBIOS différent pour résoudre ce problème.

Après le redémarrage, j'ai vérifié le domaine et la forêt avec les commandes suivantes :

```powershell
Get-ADDomain
Get-ADForest
```

La forêt et le domaine DC300159463.local ont été créés avec succès.

![Vérification de la forêt Active Directory](images/03-foret-ad.png)

## 9. Création des unités organisationnelles

J'ai créé une unité organisationnelle principale nommée OU300159463.

```powershell
New-ADOrganizationalUnit -Name OU300159463
```

Ensuite, j'ai créé quatre unités organisationnelles à l'intérieur de cette OU.

```powershell
$p = "OU=OU300159463,DC=DC300159463,DC=local"

New-ADOrganizationalUnit -Name Students -Path $p
New-ADOrganizationalUnit -Name Groups -Path $p
New-ADOrganizationalUnit -Name Workstations -Path $p
New-ADOrganizationalUnit -Name Servers -Path $p
```

La structure obtenue est la suivante :

```text
DC300159463.local
└── OU300159463
    ├── Students
    ├── Groups
    ├── Workstations
    └── Servers
```

Pour vérifier la création des OU, j'ai utilisé :

```powershell
Get-ADOrganizationalUnit -Filter * | ft Name
```

Toutes les unités organisationnelles demandées apparaissent dans le résultat.

![Création des unités organisationnelles](images/04-unites-organisationnelles.webp)

## 10. Préparation du serveur Hyper-V

Je suis retourné sur le serveur principal SRV300159463 pour préparer la création de l'ordinateur client.

J'ai vérifié le nom du serveur, l'espace disque disponible et les fichiers ISO.

```powershell
hostname
Get-PSDrive C
Get-ChildItem "$HOME\Downloads" -Filter *.iso
```

L'espace disque disponible était de 84,39 Go au moment de la vérification.

![Vérification du serveur principal](images/05-serveur-principal.png)

## 11. Création de la machine virtuelle CLIENT01

J'ai créé une nouvelle machine virtuelle destinée à recevoir Windows 11.

```powershell
New-VM -Name CLIENT01 -Generation 2 -MemoryStartupBytes 4GB -NewVHDPath "C:\VMs\CLIENT01.vhdx" -NewVHDSizeBytes 60GB -SwitchName LAB

Set-VMProcessor -VMName CLIENT01 -Count 2

Add-VMDvdDrive -VMName CLIENT01

Get-VM CLIENT01
```

| Paramètre | Configuration |
|---|---|
| Nom | CLIENT01 |
| Génération | 2 |
| Mémoire RAM | 4 Go |
| Processeurs | 2 |
| Disque virtuel | 60 Go |
| Commutateur | LAB |

![Création de CLIENT01](images/06-creation-client.webp)

## 12. Téléchargement et configuration de Windows 11

J'ai téléchargé le fichier ISO de Windows 11 depuis le site de Microsoft.

Le fichier téléchargé est :

```text
Windows11_Client_x64_en-us_26300_9457.iso
```

J'ai attaché le fichier ISO à la machine virtuelle.

```powershell
Set-VMDvdDrive -VMName CLIENT01 -Path "$HOME\Downloads\Windows11_Client_x64_en-us_26300_9457.iso"

Set-VMFirmware -VMName CLIENT01 -FirstBootDevice (Get-VMDvdDrive -VMName CLIENT01)

Set-VMFirmware -VMName CLIENT01 -EnableSecureBoot On
```

J'ai également activé le TPM virtuel.

```powershell
Set-VMKeyProtector -VMName CLIENT01 -NewLocalKeyProtector

Enable-VMTPM -VMName CLIENT01
```

J'ai vérifié les paramètres de sécurité et le lecteur DVD.

```powershell
Get-VMSecurity -VMName CLIENT01

Get-VMDvdDrive -VMName CLIENT01
```

Le résultat TpmEnabled : True confirme que le TPM est activé.

![Configuration du TPM et du fichier ISO](images/07-configuration-tpm.png)

## 13. Résolution du problème de démarrage

Lors du premier démarrage de CLIENT01, j'ai rencontré une erreur Hyper-V UEFI :

```text
The boot loader failed.
No operating system was loaded.
```

![Erreur de démarrage Hyper-V](images/08-erreur-demarrage.png)

Pour identifier la cause du problème, j'ai vérifié le chemin du fichier ISO ainsi que les paramètres du firmware.

```powershell
Get-VMDvdDrive -VMName CLIENT01 | fl Path

Get-VMFirmware -VMName CLIENT01 | fl SecureBoot,SecureBootTemplate,BootOrder
```

![Vérification du firmware](images/09-verification-firmware.webp)

J'ai ensuite monté le fichier ISO pour vérifier son contenu.

```powershell
$iso = (Get-VMDvdDrive -VMName CLIENT01).Path

Mount-DiskImage -ImagePath $iso

Get-DiskImage -ImagePath $iso | Get-Volume

$lettre = (Get-DiskImage -ImagePath $iso | Get-Volume).DriveLetter

Get-ChildItem "${lettre}:\"
```

J'ai confirmé la présence des dossiers boot, efi et sources ainsi que des fichiers de démarrage.

![Vérification du contenu ISO](images/10-verification-iso.webp)

Finalement, j'ai réussi à démarrer l'installation en ouvrant la console Hyper-V avant de démarrer la machine virtuelle et en appuyant rapidement sur une touche pour démarrer depuis le DVD.

## 14. Installation de Windows 11

J'ai lancé l'installation de Windows 11 sur CLIENT01.

À l'étape de la clé de produit, j'ai poursuivi l'installation sans saisir de clé.

![Installation de Windows 11](images/11-cle-produit.png)

J'ai sélectionné le disque virtuel de 60 Go et laissé Windows créer automatiquement les partitions nécessaires.

![Sélection du disque virtuel](images/12-disque-client.webp)

L'installation s'est poursuivie jusqu'à la configuration initiale de Windows 11.

## 15. Configuration réseau de CLIENT01

Pendant la configuration initiale, Windows 11 ne détectait pas de connexion Internet, car le réseau privé ne dispose pas de serveur DHCP.

J'ai ouvert l'invite de commandes avec Shift + F10, puis les paramètres réseau avec :

```cmd
ncpa.cpl
```

J'ai configuré manuellement les paramètres IPv4 suivants :

| Paramètre | Valeur |
|---|---|
| Adresse IP | 172.16.23.20 |
| Masque de sous-réseau | 255.255.255.0 |
| Passerelle par défaut | 172.16.23.1 |
| Serveur DNS | 172.16.23.10 |

## 16. Vérification de la connectivité réseau

J'ai testé la communication avec le contrôleur de domaine.

```cmd
ping 172.16.23.10
```

Le résultat indique que les quatre paquets ont été reçus avec une perte de 0 %.

![Communication avec le contrôleur de domaine](images/13-ping-dc.webp)

J'ai également testé la connexion Internet et la résolution DNS.

```cmd
ping 8.8.8.8

nslookup DC300159463.local

nslookup microsoft.com
```

Résultats obtenus :

- Connexion Internet fonctionnelle.
- Perte de paquets de 0 %.
- Résolution du domaine vers 172.16.23.10.
- Résolution du nom microsoft.com réussie.
- Communication entre CLIENT01 et le contrôleur de domaine fonctionnelle.

![Vérification Internet et DNS](images/14-verification-dns.webp)

## 17. Configuration initiale de CLIENT01

J'ai configuré le nom de l'ordinateur Windows 11 avec le nom CLIENT01.

![Nom de l'ordinateur client](images/15-nom-client.webp)

J'ai choisi la configuration professionnelle afin de préparer l'intégration au domaine Active Directory.

J'ai ensuite utilisé l'option Domain join instead pour créer un compte local.

![Création du compte local](images/16-compte-local.webp)

La configuration initiale de Windows 11 s'est terminée et l'écran de verrouillage est apparu.

![Windows 11 installé](images/17-windows11.webp)

## 18. Intégration de CLIENT01 au domaine

La dernière étape consiste à intégrer CLIENT01 au domaine DC300159463.local.

Dans PowerShell en mode administrateur sur CLIENT01, la commande à exécuter est :

```powershell
Add-Computer -DomainName DC300159463.local -Credential LAB300159463\Administrator -Restart
```

Après le redémarrage, la vérification de l'appartenance au domaine pourra être effectuée avec :

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name,Domain,PartOfDomain
```

Sur le contrôleur de domaine, la commande suivante permettra de vérifier la présence du client dans Active Directory :

```powershell
Get-ADComputer -Identity CLIENT01
```

**État : intégration au domaine à confirmer.**

## 19. Difficultés rencontrées et solutions

| Problème rencontré | Solution |
|---|---|
| Impossible de copier-coller dans la VM | Saisie manuelle des commandes |
| Commande Install-WindowsFeature non reconnue | Utilisation de PowerShell 64 bits |
| Conflit du nom NetBIOS | Utilisation d'un nom NetBIOS différent |
| Erreur de démarrage Hyper-V UEFI | Vérification de l'ISO et démarrage depuis la console Hyper-V |
| Absence de connexion Internet sur CLIENT01 | Configuration manuelle de l'adresse IPv4 |
| Configuration initiale demandant un compte professionnel | Création d'un compte local avec Domain join instead |

## 20. État du laboratoire

- [x] Création du commutateur virtuel LAB
- [x] Configuration du NAT
- [x] Création du contrôleur de domaine
- [x] Installation de Windows Server
- [x] Configuration des adresses IP
- [x] Installation du rôle AD DS
- [x] Création de la forêt et du domaine
- [x] Configuration du DNS
- [x] Création des unités organisationnelles
- [x] Création de CLIENT01
- [x] Installation de Windows 11
- [x] Vérification de la connectivité réseau
- [ ] Intégration de CLIENT01 au domaine
- [ ] Vérification finale de l'appartenance au domaine

## 21. Conclusion

Ce laboratoire m'a permis de mettre en pratique la virtualisation avec Hyper-V, la configuration d'un réseau privé avec NAT, l'installation d'un contrôleur de domaine Active Directory et la configuration du service DNS.

J'ai également appris à créer des unités organisationnelles, à installer Windows 11 dans une machine virtuelle et à résoudre différents problèmes liés au démarrage et à la connectivité réseau.

Les tests effectués confirment que CLIENT01 communique avec le contrôleur de domaine et dispose d'un accès à Internet. Il reste à finaliser et à vérifier son intégration au domaine Active Directory.

---

**Réalisé par :** Étudiant 300159463  
**Collège Boréal – INF1084**
