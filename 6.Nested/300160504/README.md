# 🪆 6.Nested : réseau Hyper-V imbriqué (DC + client)

👤 Étudiant : **300160504** · 🖥️ Serveur parent : `SRV300160504` (10.7.237.230) · 🏢 Domaine imbriqué : `DC300160504.local`

## 🗺️ Plan d'adressage

| Élément | Valeur |
|---|---|
| Réseau privé (SRV29, donc `#` = 29) | `172.16.29.0/24` |
| Passerelle (NAT sur le serveur parent) | `172.16.29.1` |
| Contrôleur de domaine `DC300160504` | `172.16.29.10` |
| Client `CLIENT01` | `172.16.29.20` |
| DNS | `172.16.29.10` |
| Domaine / NetBIOS | `DC300160504.local` / `NESTED` |

Les commandes sont dans le dossier [`scripts/`](scripts/).

---

## 1️⃣ Vérifier les prérequis

Rôle Hyper-V installé, espace disque et mémoire disponibles sur le serveur parent.

![Prérequis Hyper-V](images/01-prerequis-hyperv.png)

Le lecteur `D:` contient le DVD d'installation de Windows Server 2022. Je crée `C:\VMs` pour stocker les disques des VM.

![DVD et dossier VMs](images/02-dvd-et-dossier-vms.png)

## 2️⃣ Réseau privé : commutateur interne + NAT

Un commutateur **interne** `LAB`, l'adresse de passerelle `172.16.29.1` sur l'hôte, puis un NAT pour que les VM puissent sortir.

```powershell
New-VMSwitch -Name LAB -SwitchType Internal
New-NetIPAddress -IPAddress 172.16.29.1 -PrefixLength 24 -InterfaceAlias "vEthernet (LAB)"
New-NetNat -Name LABNAT -InternalIPInterfaceAddressPrefix 172.16.29.0/24
```

![Switch et IP de passerelle](images/03-switch-lab-et-ip-passerelle.png)

![Vérification du switch](images/04-verification-switch.png)

![Création du NAT](images/05-nat-creation.png)

![Vérification du NAT](images/06-nat-verification.png)

## 3️⃣ Création de la VM `DC300160504`

### ⚠️ Premier essai (échec) : démarrage depuis une copie de l'ISO

Je n'avais pas de fichier ISO. J'ai copié le DVD `D:` vers `C:\VMs\WS2022.iso` avec un accès brut au lecteur, puis attaché ce fichier à la VM.

![Copie de l'ISO](images/07-copie-iso.png)

La VM n'a pas pu démarrer dessus : *« The boot loader failed »*, puis retour vers le réseau (PXE).

![Échec du démarrage](images/08-echec-demarrage-iso.png)

L'invite *« Press any key to boot from CD or DVD »* disparaît en quelques secondes et je n'arrivais pas à envoyer une touche à temps dans la console.

![Press any key / PXE](images/09-press-any-key-pxe.png)

### ✅ Solution : déployer l'image Windows directement dans le disque virtuel

Au lieu de démarrer sur le DVD, j'applique `install.wim` dans le VHDX avec **DISM**, puis je crée le démarrage UEFI avec `bcdboot`. C'est équivalent à une installation, sans l'invite « Press any key ».

Choix de l'édition : l'index **2** est *Windows Server 2022 Standard Evaluation (Desktop Experience)*.

```powershell
Get-WindowsImage -ImagePath D:\sources\install.wim | Select-Object ImageIndex, ImageName
```

![Éditions disponibles](images/10-choix-edition-wim.png)

Création de la VM (Génération 2, 4 Go, disque de 60 Go, switch `LAB`), partitionnement GPT, application de l'image et création du démarrage (script [`02-creer-vm.ps1`](scripts/02-creer-vm.ps1)) :

![DISM Apply-Image](images/11-dism-apply-image.png)

La VM démarre alors sur Windows.

![Premier démarrage](images/12-premier-demarrage-dc.png)

Configuration initiale (région, langue, clavier US, mot de passe Administrator) :

![Configuration initiale](images/13-oobe-dc.png)

![Server Manager de la VM](images/14-server-manager-dc.png)

> 🔑 Le mot de passe Administrator de la VM n'est volontairement pas écrit dans ce document.

## 4️⃣ IP statique et nom du DC (PowerShell Direct)

PowerShell Direct permet de configurer la VM depuis l'hôte, sans réseau.

### ⚠️ Obstacle : « The credential is invalid »

Mon clavier de session RDP est en français alors que la console de la VM est en US : le mot de passe saisi dans l'OOBE n'était pas celui que je pensais taper.

![Erreur credential](images/15-erreur-credential-invalide.png)

Correction : dans la console de la VM, ouvrir le **clavier visuel** (`osk`) et redéfinir le mot de passe avec `net user administrator <mot de passe>`, puis relancer la commande avec ce mot de passe.

### Configuration (script [`03-config-dc.ps1`](scripts/03-config-dc.ps1))

![IP configurée](images/16-ip-dc-configuree.png)

Vérification : nom `DC300160504`, IP `172.16.29.10/24`, DNS `172.16.29.10`, passerelle `172.16.29.1`. La VM `SRV01` (éteinte) existait déjà sur le serveur et n'a pas de rapport avec ce labo.

![Vérification IP](images/17-verification-ip-dc.png)

## 5️⃣ Installation d'Active Directory et création de la forêt

### ⚠️ Obstacle : nom NetBIOS déjà utilisé

Première tentative avec le nom NetBIOS `DC300160504` : refusée, car c'est aussi le **nom de l'ordinateur** de la VM (*« The NetBIOS name DC300160504 is already in use »*). La fonctionnalité AD DS, elle, s'était bien installée (`Success : True`).

![Erreur NetBIOS](images/18-install-adds-erreur-netbios.png)

### ✅ Correction

Le nom DNS reste `DC300160504.local`, mais le nom NetBIOS devient `NESTED`.

```powershell
Install-ADDSForest -DomainName "DC300160504.local" -DomainNetbiosName "NESTED" -InstallDns:$true `
    -SafeModeAdministratorPassword (ConvertTo-SecureString "MotDePasseDSRM123!" -AsPlainText -Force) -Force
```

`Operation completed successfully` : la forêt est créée. Les avertissements jaunes (cryptographie, délégation DNS) sont normaux pour un premier domaine isolé. La VM redémarre ensuite d'elle-même.

![Création de la forêt](images/19-creation-foret.png)

### Vérification du domaine

Avec le compte du domaine `NESTED\Administrator` :

![Vérification du domaine](images/20-verification-domaine.png)

Domaine et forêt `DC300160504.local`, NetBIOS `NESTED`, contrôleur `DC300160504.DC300160504.local` en `172.16.29.10`.

> ℹ️ Ce domaine porte le même nom que celui du serveur parent, mais il vit dans un réseau privé isolé (`172.16.29.0/24`) : il n'y a pas de conflit.

## 6️⃣ Structure d'unités d'organisation

`OU300160504` contient les sous-OU `Students`, `Groups`, `Workstations` et `Servers`.

![Unités d'organisation](images/21-unites-organisationnelles.png)

## 7️⃣ Création de la VM `CLIENT01`

Même méthode (DISM), avec 2 Go de mémoire pour ménager le serveur parent. Pas d'ISO Windows 10/11 disponible : le client utilise donc la même image Windows Server 2022.

![Création de CLIENT01](images/22-creation-client01.png)

![Configuration initiale de CLIENT01](images/23-oobe-client01.png)

La VM a démarré sur l'écran de connexion.

![CLIENT01 démarrée](images/24-client01-demarre.png)

---

## 📌 Résumé

| Élément | État |
|---|---|
| Switch `LAB` + NAT `172.16.29.0/24` | ✅ |
| VM `DC300160504` (172.16.29.10) | ✅ |
| Domaine `DC300160504.local` + forêt | ✅ |
| OU `OU300160504` + 4 sous-OU | ✅ |
| VM `CLIENT01` créée et démarrée | ✅ |
| IP de `CLIENT01` (172.16.29.20) et jonction au domaine | ⏳ à compléter |
