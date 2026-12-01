# TP 7.DNS — Yanis Belhadi (300160733)

## Laboratoire

Sur le parent SRV300160733 (10.7.237.231), j'ai exécuté `Get-VM`, `Get-VMNetworkAdapter -VMName CLIENT01,DC300160733`, `Get-VMSwitch`, `Get-NetIPAddress -AddressFamily IPv4`, `Get-NetNat -Name LABNAT` et `Get-ADDomainController -Filter *`. Les deux VM existantes sont raccordées au commutateur interne LAB. La passerelle est 172.16.30.1 et LABNAT couvre 172.16.30.0/24. La session RDP du parent est restée active.

Le DC invité annonçait 169.254.175.45. Le parent héberge un DC pour DC300160733.local sous le nom SRV300160733.DC300160733.local. Depuis CLIENT01, le DNS prévu à 172.16.30.10 n'a pas répondu. L'écran du DC invité attendait la connexion administrateur.

Après `Restart-VM CLIENT01 -Force` et le démarrage sur le DVD, Windows 11 a atteint le bureau. `Get-CimInstance Win32_ComputerSystem` a affiché DESKTOP-L3KJRNA, WORKGROUP et PartOfDomain = False. La jonction reste en attente du DC.

```powershell
Rename-NetAdapter -Name Ethernet -NewName LAB
Set-NetIPInterface -InterfaceAlias LAB -AddressFamily IPv4 -Dhcp Disabled
New-NetIPAddress -InterfaceAlias LAB -IPAddress 172.16.30.20 -PrefixLength 24 -DefaultGateway 172.16.30.1
Set-DnsClientServerAddress -InterfaceAlias LAB -ServerAddresses 172.16.30.10
```

![Configuration initiale de CLIENT01](images/01-client-initial.png)

Avant la configuration statique, le client utilisait 169.254.21.75.

## Exercice 1 — Vérifier la configuration DNS

`ipconfig /all` a affiché la carte LAB. Le DNS configuré est 172.16.30.10, confirmé après la démonstration avec `Get-DnsClientServerAddress -InterfaceAlias LAB -AddressFamily IPv4`.

## Exercice 2 — Résoudre le domaine

`Resolve-DnsName DC300160733.local -Type A -DnsOnly -QuickTimeout` a expiré depuis CLIENT01. L'adresse attendue est 172.16.30.10.

## Exercice 3 — Interroger le SRV

`Resolve-DnsName _ldap._tcp.dc._msdcs.DC300160733.local -Type SRV -DnsOnly -QuickTimeout` a expiré.

1. Aucun serveur n'a été retourné. Le résultat attendu est le nom DNS complet du DC sur le port LDAP 389.
2. Le SRV permet aux postes de trouver le service LDAP d'un contrôleur du domaine.
3. Sans ce SRV, la découverte du DC par DNS peut échouer et bloquer la jonction ou l'authentification en ligne.

## Exercice 4 — Localiser le DC et tester le DNS public

`nltest /dsgetdc:DC300160733.local /force` a été exécuté pour forcer la découverte du DC. Pour la démonstration, seules les adresses DNS de la carte LAB du client ont été modifiées.

```powershell
try {
    Set-DnsClientServerAddress -InterfaceAlias LAB -ServerAddresses 8.8.8.8
    ipconfig /flushdns
    Resolve-DnsName DC300160733.local -Type A -DnsOnly -QuickTimeout
    Resolve-DnsName _ldap._tcp.dc._msdcs.DC300160733.local -Type SRV -DnsOnly -QuickTimeout
    nltest /dsgetdc:DC300160733.local /force
}
finally {
    Set-DnsClientServerAddress -InterfaceAlias LAB -ServerAddresses 172.16.30.10
    ipconfig /flushdns
}
Get-DnsClientServerAddress -InterfaceAlias LAB -AddressFamily IPv4
Resolve-DnsName DC300160733.local -Type A -DnsOnly -QuickTimeout
nltest /dsgetdc:DC300160733.local /force
```

Avec 8.8.8.8, les requêtes ont renvoyé une erreur de nom DNS et `nltest` a renvoyé `1355 ERROR_NO_SUCH_DOMAIN`. Le retour à 172.16.30.10 a été confirmé sur la carte LAB. La résolution avec le DNS interne a de nouveau expiré.

1. Les enregistrements qui permettent la découverte du DC sont absents du DNS public.
2. La zone DC300160733.local est privée et reste hébergée dans le laboratoire.
3. Netlogon utilise DNS pour localiser les DC. Les clients utilisent également des SRV pour trouver LDAP et Kerberos.

![Démonstration DNS sur CLIENT01](images/02-dns.png)

## Exercice 5 — Installer DHCP

En attente de l'accès administrateur au DC invité. Commande prévue.

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

## Exercice 6 — Autoriser DHCP dans Active Directory

Autorisation et vérification en attente.

```powershell
Add-DhcpServerInDC -DnsName DC300160733.DC300160733.local -IPAddress 172.16.30.10
Get-DhcpServerInDC
```

## Exercice 7 — Créer l'étendue LAB

Création de l'étendue en attente.

```powershell
Add-DhcpServerv4Scope -Name LAB -StartRange 172.16.30.100 -EndRange 172.16.30.200 -SubnetMask 255.255.255.0 -State Active
```

## Exercice 8 — Configurer les options DHCP

Configuration prévue pour les options 003 (passerelle), 006 (DNS) et 015 (suffixe DNS).

```powershell
Set-DhcpServerv4OptionValue -ScopeId 172.16.30.0 -Router 172.16.30.1 -DnsServer 172.16.30.10 -DnsDomain DC300160733.local
Get-DhcpServerv4OptionValue -ScopeId 172.16.30.0
```

## Exercice 9 — Activer l'IPv4 et le DNS automatiques

En attente d'un serveur DHCP actif. La carte LAB utilise encore l'adresse statique de la démonstration.

```powershell
netsh interface ipv4 set address name="LAB" source=dhcp
Set-DnsClientServerAddress -InterfaceAlias LAB -ResetServerAddresses
ipconfig /renew LAB
```

## Exercice 10 — Vérifier les paramètres reçus

`ipconfig /all` reste à exécuter après obtention du bail. L'adresse attendue appartient à 172.16.30.100–172.16.30.200, avec le masque 255.255.255.0, la passerelle 172.16.30.1 et le DNS 172.16.30.10.

## Exercice 11 — Vérifier les baux

`Get-DhcpServerv4Lease -ScopeId 172.16.30.0` reste à exécuter sur le DC. L'adresse attribuée est inconnue. Le FQDN attendu après renommage et jonction est CLIENT01.DC300160733.local.

## Exercice 12 — Vérifier l'enregistrement DNS dynamique

`Get-DnsServerResourceRecord -ZoneName DC300160733.local -Name CLIENT01 -RRType A` reste à exécuter sur le DC pour comparer son adresse au bail.

1. Le poste apparaît dans la zone lorsqu'une mise à jour dynamique enregistre son nom et son adresse.
2. Le client Windows peut créer son enregistrement A. Le serveur DHCP peut aussi créer le A et le PTR selon la politique et l'option FQDN négociée. L'auteur effectif du A reste à vérifier.
3. DHCP attribue l'adresse et une mise à jour dynamique permet à DNS de publier l'association entre cette adresse et le nom.

## Exercice 13 — Libérer et renouveler le bail

En attente d'un premier bail. Le serveur peut rendre la même adresse après une libération.

```powershell
# Dans la console de CLIENT01
ipconfig /release LAB
ipconfig /renew LAB
ipconfig /all

# Sur le DC
Get-DhcpServerv4Lease -ScopeId 172.16.30.0
```

## Questions de réflexion

### DNS

1. **Pourquoi AD dépend-il du DNS ?** Les postes trouvent le DC et les services LDAP et Kerberos grâce au DNS. Ces services permettent la jonction, l'authentification et l'accès aux stratégies de groupe.
2. **Que contient la zone du domaine ?** Des enregistrements A et AAAA, des enregistrements d'autorité SOA et NS, et des enregistrements SRV pour les services du domaine, notamment sous _msdcs.
3. **Pourquoi les SRV sont-ils importants ?** Ils indiquent la cible, le port, la priorité et le poids d'un service pour permettre au client de le localiser.
4. **Pourquoi 8.8.8.8 ne remplace-t-il pas le DNS AD ?** Il résout les noms publics et ne dispose pas des enregistrements de la zone AD privée.

### DHCP

1. **Pourquoi DHCP simplifie-t-il l'administration ?** Une configuration centralisée distribue les mêmes paramètres à tous les postes de l'étendue lors de l'obtention d'un bail.
2. **Quels paramètres sont distribués ?** L'adresse IP, le masque, la passerelle, les DNS, le suffixe DNS et la durée du bail.
3. **Quels problèmes DHCP évite-t-il ?** Il réduit les erreurs manuelles, les conflits entre adresses gérées par l'étendue et les configurations incohérentes.
4. **Quel est l'impact d'un mauvais DNS distribué par DHCP ?** L'erreur touche les postes qui reçoivent ce DNS. La résolution des noms internes, la jonction, l'authentification et les GPO peuvent échouer.
