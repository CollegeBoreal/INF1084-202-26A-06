# INF1084 — Laboratoire Active Directory et Hyper-V

**Matricule :** 300157250  
**Date :** 3 décembre 2026

## 1. Objectif

L'objectif de ce laboratoire est de mettre en place un réseau privé virtualisé avec Hyper-V, de créer un contrôleur de domaine Active Directory avec DNS, d'organiser les unités organisationnelles et de joindre une machine cliente au domaine.

## Architecture réseau

| Élément | Configuration |
| --- | --- |
| Serveur hôte | SRV01 |
| Adresse du serveur hôte | 10.7.237.213 |
| Commutateur virtuel | LAB (Internal) |
| NAT | LABNAT |
| Réseau privé | 172.16.12.0/24 |
| Passerelle | 172.16.12.1 |
| Contrôleur de domaine | DC300157250 — 172.16.12.10 |
| Client | CLIENT01 — 172.16.12.20 |
| Domaine DNS | DC300157250.local |
| NetBIOS de la nouvelle forêt | BOREAL50 |
| DNS du client | 172.16.12.10 |

```mermaid
graph TD
    A[SRV01 - Hyper-V] --> B[LAB / LABNAT - 172.16.12.1]
    B --> C[DC300157250 - 172.16.12.10]
    B --> D[CLIENT01 - 172.16.12.20]
```

## 2. Exercice 2 — Commutateur virtuel LAB

Sur SRV01, j'ai configuré un commutateur interne nommé LAB pour relier les machines virtuelles au réseau privé.

Commande de vérification :

```powershell
Get-VMSwitch
```

**Résultat :** le commutateur LAB est de type Internal.

![Commutateur LAB](images/02-switch-lab.png)

## 3. Exercice 3 — Configuration NAT

Le NAT LABNAT utilise le réseau 172.16.12.0/24. L'interface virtuelle de l'hôte utilise l'adresse 172.16.12.1.

Commandes de vérification sur SRV01 :

```powershell
Get-NetNat
Get-NetIPAddress -InterfaceAlias "vEthernet (LAB)" -AddressFamily IPv4
```

**Résultat :** LABNAT est actif et la passerelle est configurée.

![Configuration NAT](images/03-nat.png)

## 4. Exercice 4 — Création du contrôleur de domaine

J'ai préparé une machine virtuelle de génération 2 nommée DC300157250 avec Windows Server 2022, 4 Go de RAM et un disque virtuel de 60 Go.

Commandes de vérification sur SRV01 :

```powershell
Get-VM -Name DC300157250
Get-VMHardDiskDrive -VMName DC300157250 | Get-VHD | Select-Object Size
```

**Résultat :** la machine est en fonctionnement, avec 4096 Mo de RAM et un disque de 64424509440 octets (60 Gio, affichés comme 60 GB par Windows).

![Contrôleur de domaine](images/04-creation-dc.png)

## 5. Exercice 5 — Installation du rôle AD DS

Sur DC300157250, j'ai installé le rôle Active Directory Domain Services.

```powershell
Get-WindowsFeature AD-Domain-Services
```

**Résultat :** le rôle AD DS est installé (`Installed`).

![Installation AD DS](images/05-ad-ds.png)

## 6. Exercice 6 — Création de la forêt

J'ai créé une nouvelle forêt Active Directory sur DC300157250.

Commande d'installation utilisée :

```powershell
Install-ADDSForest -DomainName "DC300157250.local" -DomainNetbiosName "BOREAL50"
```

Commandes de vérification :

```powershell
Get-ADForest -Server localhost
Get-ADDomain -Server localhost
```

**Résultat :** la forêt et le domaine DC300157250.local existent sur le nouveau contrôleur. Leur niveau fonctionnel est Windows Server 2016 et le nom NetBIOS est BOREAL50.

![Forêt et domaine](images/06-foret.png)

## 7. Exercice 7 — Unités organisationnelles

J'ai créé une unité organisationnelle principale et quatre sous-unités destinées à organiser les ressources du domaine.

```text
OU300157250
├── Students
├── Groups
├── workstations
└── Servers
```

Commande de vérification :

```powershell
Get-ADOrganizationalUnit -Filter * -Server localhost | Select-Object Name
```

**Résultat :** les cinq OU personnalisées sont présentes. L'OU Domain Controllers est créée par défaut par Active Directory.

![Unités organisationnelles](images/07-ou.png)

## 8. Exercice 8 — Configuration de CLIENT01

La machine CLIENT01 est une VM de génération 2 disposant de 4 Go de RAM et d'un disque virtuel de 60 Go. Elle utilise l'adresse 172.16.12.20, la passerelle 172.16.12.1 et le DNS 172.16.12.10.

Commandes de vérification sur SRV01 :

```powershell
Get-VM -Name CLIENT01
Get-VMHardDiskDrive -VMName CLIENT01 | Get-VHD | Select-Object Size
```

**Résultat :** CLIENT01 fonctionne normalement avec 4096 Mo de RAM et 60 Go de capacité virtuelle.

![Configuration CLIENT01](images/08-client.png)

## 9. Exercice 9 — Jonction au domaine

J'ai retiré CLIENT01 de l'ancien domaine, redémarré la machine, configuré le DNS vers le nouveau contrôleur puis joint CLIENT01 à la nouvelle forêt.

Commandes de vérification sur CLIENT01 :

```powershell
Get-CimInstance Win32_ComputerSystem | Select-Object Name,Domain,PartOfDomain
Test-ComputerSecureChannel -Server DC300157250.DC300157250.local
```

**Résultat :** CLIENT01 affiche le domaine DC300157250.local et le test de relation de confiance avec le nouveau contrôleur renvoie `True`. La colonne PartOfDomain est vide dans la capture à cause d'une faute de saisie du nom de propriété ; le test de confiance est néanmoins concluant.

![Jonction au domaine](images/09-domaine.png)

## 10. Validation finale

Le disque de CLIENT01, initialement de 64 Go, a été réduit à 60 Go après exportation de la VM, vérification du VHDX sauvegardé et réorganisation de la partition de récupération. Windows Recovery a ensuite été réactivé.

Commandes de vérification sur CLIENT01 :

```powershell
Get-Disk
reagentc /info
Test-ComputerSecureChannel
```

| Test | Résultat observé |
| --- | --- |
| Taille du disque | 60 Go |
| État du disque | Healthy / Online |
| Windows Recovery | Enabled |
| Relation de confiance | True |

![Validation finale](images/10-validation.png)

## Conclusion

Les exercices techniques 2 à 9 ont été réalisés et leurs résultats principaux sont documentés. Le réseau privé, la nouvelle forêt, les unités organisationnelles et la jonction de CLIENT01 ont été mis en place. Le disque de CLIENT01 respecte désormais la capacité demandée.

### Points restant à traiter

- L'ancienne forêt sur SRV01 existe toujours et porte le même nom DNS que la nouvelle. Sa suppression ou sa migration nécessite l'autorisation du professeur, une sauvegarde appropriée et la vérification des dépendances existantes.
- La participation n'a pas encore été vérifiée.
- L'export de CLIENT01 est conservé sur le disque de SRV01 ; le VHDX a passé Test-VHD, mais une restauration complète n'a pas été testée.
