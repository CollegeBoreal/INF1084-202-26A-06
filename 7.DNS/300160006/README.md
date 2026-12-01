# 300160006
# Pourquoi DNS et DHCP sont indispensables à Active Directory

## Architecture du laboratoire

| Élément | Configuration |
|---|---|
| Serveur parent | SRV300160006 |
| Réseau privé | 172.16.27.0/24 |
| Passerelle NAT | 172.16.27.1 |
| Contrôleur de domaine | DC300160006 (172.16.27.10) |
| Client | CLIENT01 (172.16.27.20) |
| Domaine | DC300160006.local |

Les machines DC300160006 et CLIENT01 sont des machines virtuelles Hyper-V hébergées sur le serveur parent SRV300160006. Je les ai démarrées avec `Start-VM`, d'abord le contrôleur de domaine, puis le client. Je me suis connectée à CLIENT01 depuis le serveur parent avec PowerShell Direct et le compte `Administrator@DC300160006.local`.

```powershell
Start-VM -Name "DC300160006"
Start-VM -Name "CLIENT01"
$cred = Get-Credential -UserName "Administrator@DC300160006.local" -Message "Compte du domaine"
Enter-PSSession -VMName CLIENT01 -Credential $cred
hostname
```

La commande `hostname` affiche CLIENT01, ce qui confirme que je suis bien sur le client.

---

# Partie 1 : DNS (sur CLIENT01)

## Exercice 1 : Vérifier la configuration DNS du client

J'ai lancé `ipconfig /all` sur CLIENT01 pour vérifier les paramètres réseau du client.

```powershell
ipconfig /all
```

Le résultat montre l'adresse IP statique 172.16.27.20, la passerelle 172.16.27.1 et le serveur DNS 172.16.27.10, qui est le contrôleur de domaine. Le DHCP est désactivé (DHCP Enabled : No), ce qui est normal à ce stade, car l'adresse a été configurée manuellement.



## Exercice 2 : Vérifier la résolution DNS

J'ai testé la résolution du nom du domaine depuis CLIENT01.

```powershell
Resolve-DnsName DC300160006.local
```

Le DNS répond avec un enregistrement de type A qui associe DC300160006.local à l'adresse 172.16.27.10. Le client trouve donc bien le contrôleur de domaine grâce au DNS.

![alt images ](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/5599926594f98950e74b13e5194804f9213dc6aa/7.DNS/300160006/images/Screenshot%202026-12-01%20112453.png)

## Exercice 3 : Vérifier les enregistrements Active Directory

J'ai interrogé l'enregistrement SRV qui permet de localiser le service LDAP des contrôleurs de domaine.

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300160006.local -Type SRV
```

Le résultat retourne un enregistrement SRV qui pointe vers dc300160006.dc300160006.local, sur le port 389 (LDAP), avec l'adresse 172.16.27.10 dans la section Additional.

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/5366c5019ae217b6ab92d118189272a61643e75e/7.DNS/300160006/images/Screenshot%202026-12-01%20112545.png)


**Quel serveur est retourné ?**
Le contrôleur de domaine dc300160006.dc300160006.local (172.16.27.10), sur le port 389 (LDAP).

**Pourquoi cet enregistrement est-il nécessaire ?**
Il permet au client de trouver automatiquement le contrôleur de domaine et son service LDAP, sans connaître à l'avance son nom ni son adresse.

**Que se passerait-il s'il était absent ?**
Le client ne pourrait pas localiser de contrôleur de domaine. Il ne pourrait donc ni joindre le domaine, ni ouvrir de session, ni appliquer les GPO.

## Exercice 4 : Localiser un contrôleur de domaine

J'ai utilisé `nltest` pour demander à CLIENT01 de localiser un contrôleur de domaine.

```powershell
nltest /dsgetdc:DC300160006.local
```

Le résultat affiche `DC: \\DC300160006.DC300160006.local` et `Address: \\172.16.27.10`. Le nom du domaine et de la forêt est DC300160006.local, et le site est Default-First-Site-Name. Les drapeaux (Flags) indiquent que ce serveur est PDC, GC, DS, LDAP, KDC et DNS_DC : il fournit donc l'annuaire, LDAP, Kerberos (KDC), le catalogue global et le DNS. La commande s'est terminée avec succès.

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/8b2bf9c161058cdafc707ec21d7713b160e43aa0/7.DNS/300160006/images/Screenshot%202026-12-01%20113109.png)

## Démonstration : casser le DNS

J'ai remplacé temporairement le DNS de CLIENT01 par 8.8.8.8 (Google DNS), qui ne connaît pas mon domaine.

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 8.8.8.8
Clear-DnsClientCache
Get-DnsClientServerAddress -InterfaceAlias "Ethernet" -AddressFamily IPv4
```

J'ai ensuite testé la résolution et la localisation du contrôleur de domaine.

```powershell
Resolve-DnsName DC300160006.local
nltest /dsgetdc:DC300160006.local
```

**Pourquoi la recherche échoue-t-elle ?**
Le client interroge un serveur DNS qui n'a pas la zone du domaine. Il ne peut donc pas trouver l'adresse du contrôleur de domaine ni les enregistrements SRV.

**Pourquoi Google DNS ne connaît-il pas mon domaine ?**
DC300160006.local est un domaine privé interne. Il n'existe que sur mon serveur DNS et il n'est pas publié sur Internet.

**Quel service AD dépend du DNS ?**
La localisation des contrôleurs de domaine (enregistrements SRV), donc LDAP, Kerberos, l'ouverture de session et les GPO.

## Réparer le DNS

J'ai remis l'adresse du DNS du contrôleur de domaine sur CLIENT01.

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "172.16.27.10"
Clear-DnsClientCache
Resolve-DnsName DC300160006.local
nltest /dsgetdc:DC300160006.local
```

**Résultat :** 

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/764173cf22e2e0166d8c4497192fbe548f2dc8a2/7.DNS/300160006/images/Screenshot%202026-12-01%20114033.png)![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/3941e66d90f2e36c2243a338e2f547b32a964725/7.DNS/300160006/images/Screenshot%202026-12-01%20114040.png)


# Partie 2 : DHCP

Pour cette partie, je suis sortie de la session CLIENT01 avec `exit`, puis je me suis connectée au contrôleur de domaine.

```powershell
exit
Enter-PSSession -VMName DC300160006 -Credential $cred
hostname
```

## Exercice 5 : Installer DHCP (sur le DC)

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

**Résultat :** (à compléter : Success = True)

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/e7ba7452168c35a7dc3f9217ada9fd7a7362237c/7.DNS/300160006/images/Screenshot%202026-12-01%20114708.png)

## Exercice 6 : Autoriser le serveur DHCP

J'ai autorisé le serveur DHCP dans Active Directory, en utilisant le nom complet (FQDN) du contrôleur de domaine.

```powershell
Add-DhcpServerInDC -DnsName "DC300160006.DC300160006.local" -IPAddress 172.16.27.10
Get-DhcpServerInDC
```

**Résultat :** 

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/0e77cd60608b338d7ebdc60ab9859161c60ca162/7.DNS/300160006/images/Screenshot%202026-12-01%20115238.png)

## Exercice 7 : Créer une plage DHCP

```powershell
Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.27.100 -EndRange 172.16.27.200 -SubnetMask 255.255.255.0
Get-DhcpServerv4Scope
```

La plage distribue les adresses de 172.16.27.100 à 172.16.27.200.

**Résultat :** 

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/1d24bbd48cd670c9dd4dffa17d85f7f8a2a64a30/7.DNS/300160006/images/Screenshot%202026-12-01%20115622.png)


## Exercice 8 : Configurer les options DHCP

J'ai configuré la passerelle, le DNS et le nom de domaine distribués aux clients.

```powershell
Set-DhcpServerv4OptionValue -ScopeId 172.16.27.0 -Router 172.16.27.1
Set-DhcpServerv4OptionValue -ScopeId 172.16.27.0 -DnsServer 172.16.27.10
Set-DhcpServerv4OptionValue -ScopeId 172.16.27.0 -DnsDomain DC300160006.local
Get-DhcpServerv4OptionValue -ScopeId 172.16.27.0
```

**Résultat :** (à compléter)

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/e3e525f3624c2412797b06bf9a439384a1e9610a/7.DNS/300160006/images/Screenshot%202026-12-01%20115635.png)

## Exercice 9 : Activer DHCP sur CLIENT01

Je suis revenue sur CLIENT01.

```powershell
exit
Enter-PSSession -VMName CLIENT01 -Credential $cred
```

J'ai activé le DHCP sur la carte réseau, retiré l'ancienne adresse statique et renouvelé l'adresse.

```powershell
Set-NetIPInterface -InterfaceAlias "Ethernet" -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
Remove-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 172.16.27.20 -Confirm:$false
Remove-NetRoute -InterfaceAlias "Ethernet" -NextHop 172.16.27.1 -Confirm:$false
ipconfig /renew
```

![alt images ](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/79f89085e06cf0c3c2624fdf2ce3cd9dd4e0c8e9/7.DNS/300160006/images/Screenshot%202026-12-01%20120501.png)![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/10b179785a91e343ec4a14105a0263c2828764a5/7.DNS/300160006/images/Screenshot%202026-12-01%20120629.png)

## Exercice 10 : Vérifier la configuration reçue

```powershell
ipconfig /all
```

**Résultat :** 

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/1b7043815b178af339dfc159e6817ae02c046e51/7.DNS/300160006/images/Screenshot%202026-12-01%20120651.png)

## Exercice 11 : Vérifier les baux DHCP (sur le DC)

```powershell
exit
Enter-PSSession -VMName DC300160006 -Credential $cred
Get-DhcpServerv4Lease -ScopeId 172.16.27.0
```

**Quelle adresse a été attribuée à CLIENT01 ?** (à compléter)

**Quel est son nom DNS ?** (à compléter, par exemple CLIENT01.DC300160006.local)

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/ee2fe08c7339ce419a464dfaf111985b2b107e1a/7.DNS/300160006/images/Screenshot%202026-12-01%20122240.png)

## Exercice 12 : Vérifier les enregistrements DNS dynamiques

```powershell
Get-DnsServerResourceRecord -ZoneName DC300160006.local | Where-Object HostName -like "CLIENT01*"
```

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/42ee810519becbd6dc51c423df5fef8d5ce1e665/7.DNS/300160006/images/Screenshot%202026-12-01%20122302.png)

**Pourquoi CLIENT01 apparaît-il dans le DNS ?**
Son adresse est enregistrée dynamiquement dans la zone du domaine, ce qui permet de le joindre par son nom.

**Qui a créé cet enregistrement ?**
Le client lui-même, ou le serveur DHCP en son nom.

**Quel lien existe-t-il entre DHCP et DNS ?**
Le DHCP attribue l'adresse, puis le nom de la machine et cette adresse sont inscrits dans le DNS. Le DNS reste ainsi à jour sans intervention manuelle.

## Exercice 13 : Réinitialiser CLIENT01

Sur CLIENT01, j'ai libéré puis redemandé une adresse.

```powershell
exit
Enter-PSSession -VMName CLIENT01 -Credential $cred
ipconfig /release
ipconfig /renew
```

Ensuite, sur le DC, j'ai vérifié le bail.

```powershell
exit
Enter-PSSession -VMName DC300160006 -Credential $cred
Get-DhcpServerv4Lease -ScopeId 172.16.27.0
```

**Le bail a-t-il changé ?** (à compléter : souvent, le client récupère la même adresse)

![alt images](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/adb80474fbbe5b4f27ef3cdbd86c9ac05f5d164d/7.DNS/300160006/images/Screenshot%202026-12-01%20123002.png)

---
## Questions de réflexion
DNS

Pourquoi Active Directory dépend-il du DNS ? Le client utilise le DNS pour trouver le contrôleur de domaine, Kerberos et LDAP.

Que contient la zone DNS du domaine ? Des enregistrements A, des enregistrements SRV, et les machines et services du domaine.

Pourquoi les enregistrements SRV sont-ils importants ? Ils permettent aux clients de localiser automatiquement les services (LDAP, Kerberos, contrôleurs de domaine).

Pourquoi 8.8.8.8 ne peut-il pas remplacer le DNS d'Active Directory ? Il ne connaît pas la zone interne du domaine.

## DHCP

Pourquoi DHCP simplifie-t-il l'administration réseau ? La configuration est centralisée et automatique, sans configurer chaque ordinateur à la main.

Quels paramètres réseau peuvent être distribués automatiquement ? L'adresse IP, le masque, la passerelle, le DNS et le nom de domaine.

Quels problèmes DHCP permet-il d'éviter ? Les conflits d'adresses IP, les mauvais DNS ou passerelles, et les erreurs humaines.

Quel est l'impact d'un mauvais DNS distribué par DHCP ? Tous les clients sont touchés : ils ne trouvent plus le domaine et ne peuvent plus ouvrir de session.


# Tableau récapitulatif

| Élément | Configuration | Vérification |
|---|---|---|
| Machine client | CLIENT01 (VM Hyper-V) | hostname |
| DNS du client | 172.16.27.10 | ipconfig /all |
| Résolution du domaine | DC300160006.local = 172.16.27.10 | Resolve-DnsName |
| Enregistrement SRV LDAP | dc300160006.dc300160006.local, port 389 | Resolve-DnsName -Type SRV |
| Localisation du DC | \\DC300160006.DC300160006.local (172.16.27.10) | nltest /dsgetdc |
| DNS cassé | 8.8.8.8 : la résolution et nltest échouent | Resolve-DnsName, nltest |
| DNS réparé | 172.16.27.10 : tout fonctionne | Resolve-DnsName, nltest |
| Serveur DHCP | Installé et autorisé sur DC300160006 | Get-DhcpServerInDC |
| Plage DHCP | LAB : 172.16.27.100 à 172.16.27.200 | Get-DhcpServerv4Scope |
| Options DHCP | Passerelle 172.16.27.1, DNS 172.16.27.10, domaine DC300160006.local | Get-DhcpServerv4OptionValue |
| Client en DHCP | CLIENT01 reçoit une adresse automatiquement | ipconfig /all |
| Baux DHCP | Bail de CLIENT01 | Get-DhcpServerv4Lease |
| DNS dynamique | Enregistrement de CLIENT01 dans la zone | Get-DnsServerResourceRecord |

---

# Conclusion

Ce laboratoire m'a montré qu'une infrastructure Microsoft repose sur trois services : Active Directory, le DNS et le DHCP. Le DNS permet aux clients de localiser le contrôleur de domaine grâce aux enregistrements SRV : quand j'ai remplacé le DNS par 8.8.8.8, la résolution du domaine et nltest ont échoué. Le DHCP distribue automatiquement l'adresse IP, la passerelle et le DNS, ce qui évite les erreurs de configuration manuelle, et il inscrit les machines dans le DNS.

Sans DNS, Active Directory ne fonctionne pas. Sans DHCP, l'administration devient manuelle. Avec DNS, DHCP et AD DS, on obtient une infrastructure Windows complète.
