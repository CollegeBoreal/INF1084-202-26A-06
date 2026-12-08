# TP6 — Hyper-V imbriqué et domaine Active Directory

**Zakaria Mamssi — 300155462 — INF1084**

## Objectif

Créer un réseau privé dans Hyper-V, y déployer un contrôleur de domaine Windows Server 2022, puis joindre `CLIENT01` à la forêt `DC300155462.local`.

## Plan du laboratoire

| Élément | Configuration prévue |
| --- | --- |
| Serveur attribué | `SRV10` — `10.7.237.211` |
| Commutateur interne | `LAB` |
| Réseau privé | `172.16.10.0/24` |
| Passerelle et NAT | `172.16.10.1` — `LABNAT` |
| Contrôleur de domaine | VM `SRV01`, nom Windows `SRV300155462` — `172.16.10.10/24` |
| Client | `CLIENT01` — `172.16.10.20/24` |
| DNS du client | `172.16.10.10` |
| Domaine | `DC300155462.local` |

## Vérification sur le serveur parent le 7 décembre 2026

Le serveur parent a répondu au Bureau à distance. Hyper-V affiche `lab` comme commutateur interne. La passerelle `172.16.10.1/24` est à l’état `Preferred`, et `labnat` est actif pour `172.16.10.0/24`. La VM `SRV01` est en cours d’exécution. Sa carte est connectée à `lab` et présente `172.16.10.10`. Une requête DNS adressée à cette IP pour `_ldap._tcp.dc._msdcs.DC300155462.local` a retourné `srv300155462.dc300155462.local` sur le port LDAP annoncé `389`.

Dans Hyper-V, `CLIENT01` est une VM de génération 2, avec 4 Gio de mémoire, un disque dynamique de 60 Gio à `C:\VMs\CLIENT01.vhdx` et une carte reliée à `LAB`. Le média du laboratoire, monté sur le lecteur DVD du serveur parent, a fourni l’image Windows Server 2022 Standard Evaluation avec interface graphique. L’image a été appliquée au disque de `CLIENT01`. La création des fichiers de démarrage UEFI a réussi. Hyper-V indique `Running` après le lancement du premier démarrage.

![Console PowerShell du serveur parent avec LABNAT actif et les cartes de SRV01 et CLIENT01 reliées à lab](images/hyper-v-labnat.jpg)

Le premier démarrage a atteint l’assistant Windows. La région Canada a été sélectionnée. Après l’acceptation de la licence et le choix du mot de passe local, la console Windows a atteint l’écran de connexion du compte `Administrator`.

![Premier démarrage de CLIENT01 dans Hyper-V, sur l’écran de configuration de Windows Server](images/premier-demarrage-client01.jpg)

### Contrôles réseau après le premier démarrage

| Contrôle depuis le serveur parent | Résultat |
| --- | --- |
| `Get-VM CLIENT01` | VM en cours d’exécution, état `Operating normally` |
| `Get-VMNetworkAdapter -VMName CLIENT01` | Carte reliée à `lab`, état `Ok` |
| Adresses signalées par Hyper-V | IPv4 de secours `169.254.56.71` (APIPA). Aucune IPv4 du réseau `172.16.10.0/24` observée. |
| `Get-VMIntegrationService CLIENT01` | Signal de présence et échange de données actifs, état `OK` |

![Sortie PowerShell du serveur parent avec l’état Hyper-V et l’adresse IPv4 de secours de CLIENT01](images/client01-etat-reseau-hyperv.jpg)

## État des manipulations

Dans la VM `SRV01`, le serveur Windows nommé `SRV300155462` a été promu premier contrôleur du domaine `dc300155462.local`. La connexion administrateur du domaine est bloquée par un mot de passe refusé. Hyper-V indique zéro point de contrôle pour `SRV01`. [Capture de la promotion réussie](../../3.Domaines/300155462/images/promotion-reussie.jpg)

| Étape | Vérification ou manipulation | Résultat |
| --- | --- | --- |
| Réseau privé | `LAB` de type interne, passerelle `Preferred` et NAT `labnat` actif. | Vérifié sur le serveur parent |
| Contrôleur | Vérifier l’adresse, le domaine et la forêt. | Adresse, réponse DNS et racine de forêt vérifiées depuis le parent. Partages à contrôler avec une session autorisée. |
| Organisation AD | Sur le DC, exécuter [structure-ad.ps1](structure-ad.ps1) pour créer `OU300155462` et ses sous-OU `Students`, `Groups`, `Workstations` et `Servers`. | À valider depuis une session sur le DC |
| Client | Configurer `172.16.10.20/24` et le DNS `172.16.10.10`, puis joindre le domaine. | Connexion locale, adresse fixe et découverte du contrôleur validées. Le client est dans `WORKGROUP` et la jonction reste à effectuer. |

## Configuration et validation de CLIENT01

Après le renouvellement DHCP infructueux, j’ai configuré `172.16.10.20/24`, la passerelle `172.16.10.1` et le DNS `172.16.10.10` sur l’interface `Ethernet`. Depuis la VM, `Resolve-DnsName` a résolu le contrôleur de domaine et `nltest /dsgetdc:dc300155462.local /force` l’a trouvé. La connexion TCP au port LDAP `389` a réussi. [Relevé côté client](../../7.DNS/300155462/images/client01-dns-ldap.jpg)

Après redémarrage, Windows affiche bien le nom `CLIENT01`. L’IPv4 `172.16.10.20/24` et le DNS `172.16.10.10` sont toujours en place. La requête SRV LDAP réussit toujours depuis le client. Hyper-V voit les deux VM en cours d’exécution sur le commutateur interne `LAB`, avec `DhcpGuard` désactivé sur les deux cartes au moment du contrôle.

![Vérification du nom Windows de CLIENT01, de son adresse et de la résolution LDAP après redémarrage](images/client01-apres-redemarrage.jpg)

Le client est encore dans `WORKGROUP` (`PartOfDomain = False`). La jonction nécessite un compte du domaine autorisé.

### Commandes de configuration et de jonction

Les commandes ci-dessous utilisent l’alias `Ethernet`. La jonction à l’unité d’organisation suppose que celle-ci existe et que le compte a les droits requis.

```powershell
$interface = Get-NetAdapter -Name 'Ethernet'
New-NetIPAddress -InterfaceIndex $interface.ifIndex -IPAddress 172.16.10.20 -PrefixLength 24 -DefaultGateway 172.16.10.1
Set-DnsClientServerAddress -InterfaceIndex $interface.ifIndex -ServerAddresses '172.16.10.10'
Resolve-DnsName -Type SRV '_ldap._tcp.dc._msdcs.dc300155462.local'
$domainAccount = Get-Credential -UserName 'DC300155462\Administrator' -Message 'Compte autorisé à joindre le domaine'
Add-Computer -DomainName 'dc300155462.local' -OUPath 'OU=Workstations,OU=OU300155462,DC=dc300155462,DC=local' -Credential $domainAccount -Restart
```

Après redémarrage, `Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain` doit indiquer `CLIENT01`, `dc300155462.local` et `True`. Dans une session avec un compte du domaine, `whoami` affiche le domaine suivi du nom du compte.

[Consignes du TP6](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/6.Nested/README.md) · [Grille de participation](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/6.Nested/.scripts/Participation.md)
