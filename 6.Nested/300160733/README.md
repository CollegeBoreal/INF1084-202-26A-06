# TP 6.Nested — 300160733

**Étudiant** Yanis Belhadi

## État du laboratoire

| Élément | Configuration | Résultat vérifié |
|---|---|---|
| Serveur parent | `SRV300160733`, `10.7.237.231` | Adresse confirmée sur `Ethernet`. La session RDP est restée active lors des contrôles. |
| Hyper-V imbriqué | Windows Server 2022 Datacenter | Rôle installé, service `vmms` actif et démarrage de la VM enfant confirmé par le signal de vie Hyper-V. |
| Ressources initiales | 4 processeurs logiques | Environ 14 Gio de RAM utilisable, dont 9,2 Gio libres, et 78 Gio libres sur `C:` avant installation du client. |
| Commutateur | `LAB`, interne | Commutateur existant réutilisé. |
| Passerelle | `172.16.30.1/24` | Adresse à l’état `Preferred` sur `vEthernet (LAB)`. |
| NAT | `LABNAT`, `172.16.30.0/24` | NAT actif pour le nouveau préfixe. |
| Contrôleur | `DC300160733` | VM existante de génération 2, 4 Gio de RAM et disque de 60 Gio. Démarrage confirmé. |
| Client | `CLIENT01` | VM créée sur `LAB`, génération 2, 4 Gio de RAM, 2 vCPU, disque dynamique de 64 Gio et TPM virtuel activé. |

Deux ISO Windows Server 2022 étaient déjà présentes dans `C:\VMs\300160733`. Le lecteur DVD du DC pointait vers `SERVER2022_AUTOBOOT.iso`. La VM existante `SRV01` était arrêtée et attachée au commutateur `External`.

## Commandes exécutées sur le parent

```powershell
hostname
Get-NetIPAddress -AddressFamily IPv4
quser
Get-WindowsFeature Hyper-V
Get-Service vmms
Get-VM
Get-VM | Get-VMNetworkAdapter
Get-VM | Get-VMDvdDrive
Get-VM | Get-VMHardDiskDrive | Get-VHD
Get-VMSwitch
Get-NetNat
Get-CimInstance Win32_OperatingSystem
Get-CimInstance Win32_Processor
Get-PSDrive -PSProvider FileSystem
Start-VM -Name DC300160733
```

Le réseau interne utilisait initialement `172.16.17.0/24`. La migration a ciblé le commutateur interne et son NAT.

```powershell
New-NetIPAddress -InterfaceAlias 'vEthernet (LAB)' -IPAddress 172.16.30.1 -PrefixLength 24
Remove-NetNat -Name LABNAT -Confirm:$false
New-NetNat -Name LABNAT -InternalIPInterfaceAddressPrefix 172.16.30.0/24
Remove-NetIPAddress -InterfaceAlias 'vEthernet (LAB)' -IPAddress 172.16.17.1 -Confirm:$false
Get-NetIPAddress -InterfaceAlias 'vEthernet (LAB)' -AddressFamily IPv4
Get-NetNat -Name LABNAT
Get-NetRoute -DestinationPrefix '0.0.0.0/0'
quser
```

```powershell
$folder = 'C:\VMs\300160733'
New-VM -Name CLIENT01 -Generation 2 -MemoryStartupBytes 4GB -Path $folder `
    -NewVHDPath (Join-Path $folder 'CLIENT01.vhdx') -NewVHDSizeBytes 64GB -SwitchName LAB
Set-VMProcessor -VMName CLIENT01 -Count 2
Set-VMKeyProtector -VMName CLIENT01 -NewLocalKeyProtector
Enable-VMTPM -VMName CLIENT01
Get-VM -Name DC300160733,CLIENT01
Get-VMSecurity -VMName CLIENT01
```

## Captures du laboratoire

Le panneau Windows affiche les résultats PowerShell obtenus sur le serveur parent.

![Passerelle LAB, commutateur interne et NAT actif](images/verification-parent.png)

La capture Hyper-V montre la console de la VM enfant après le démarrage.

![Écran de verrouillage de DC300160733](images/dc-console.png)

## Configuration et validations à terminer

Un ISO Windows 11 Entreprise LTSC en français a été identifié chez Microsoft. Le transfert complet reste à vérifier.

| Machine | Adresse | Passerelle | DNS |
|---|---|---|---|
| `DC300160733` | `172.16.30.10/24` | `172.16.30.1` | `172.16.30.10` |
| `CLIENT01` | `172.16.30.20/24` | `172.16.30.1` | `172.16.30.10` |

Le script PowerShell Direct lancé sur le parent attend l’authentification dans la VM enfant. L’installation des rôles AD DS et DNS, la création de la forêt `DC300160733.local` et les OU `OU300160733`, `Students`, `Groups`, `Workstations` et `Servers` restent à confirmer.

L’installation de Windows dans `CLIENT01`, la jonction au domaine et les tests suivants restent à valider depuis le client.

```powershell
Resolve-DnsName 'DC300160733.DC300160733.local' -Type A -Server 172.16.30.10
Resolve-DnsName '_ldap._tcp.dc._msdcs.DC300160733.local' -Type SRV -Server 172.16.30.10
Get-CimInstance Win32_ComputerSystem | Select-Object Name,Domain,PartOfDomain
Test-ComputerSecureChannel -Verbose
```

[Consignes du TP 6.Nested](https://github.com/CollegeBoreal/INF1084-202-26A-06/tree/main/6.Nested)
