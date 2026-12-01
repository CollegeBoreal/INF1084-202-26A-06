# Laboratoire 7.DNS : DNS, DHCP et Active Directory

**Étudiant :** Kevin Mayele (300158085)  
**Cours :** INF1084, Administration Windows  
**Établissement :** Collège Boréal  
**Date :** 1 décembre 2026

## Objectif et architecture

Vérifier la dépendance d'Active Directory au DNS, démontrer une panne de localisation du domaine, installer DHCP et valider la distribution des paramètres réseau ainsi que la mise à jour DNS dynamique.

| Élément | Configuration |
|---|---|
| Hôte Hyper-V | SRV300158085 |
| Réseau | 172.16.18.0/24 |
| Passerelle NAT | 172.16.18.1 |
| Contrôleur de domaine, DNS et DHCP | DC300158085, 172.16.18.10 |
| Domaine | DC300158085.local |
| FQDN du DC | dc300158085.dc300158085.local |
| Client | CLIENT01 |
| IPv4 initiale / finale | 172.16.18.20 / 172.16.18.100 |
| Étendue DHCP | LAB, 172.16.18.100 à 172.16.18.200 (101 adresses) |
| Masque | 255.255.255.0 |
| Durée du bail | 8 jours |

```text
SRV300158085 (Hyper-V)
  Réseau privé 172.16.18.0/24
  |-- Passerelle NAT : 172.16.18.1
  |-- DC300158085 : 172.16.18.10 (AD DS, DNS, DHCP)
  |-- CLIENT01 : 172.16.18.20 -> 172.16.18.100 (DHCP)
```

Les commandes sont exécutées dans Windows PowerShell. Les opérations de modification nécessitent des droits administrateur. Les captures sont des preuves des résultats réels, et non des résultats simulés. [Énoncé du laboratoire](../README.md).


## Exercice 1 : Configuration DNS

**Machine :** CLIENT01

```powershell
ipconfig /all
```

Le client dispose de l’adresse statique 172.16.18.20, du masque /24, de la passerelle 172.16.18.1 et du DNS 172.16.18.10. DHCP est désactivé.

![01 configuration dns](captures/01_configuration_dns.webp)


## Exercice 2 : Résolution DNS

**Machine :** CLIENT01

```powershell
Resolve-DnsName DC300158085.local
```

Enregistrement A retourné : 172.16.18.10 ; TTL 600 secondes.

![02 resolution dns](captures/02_resolution_dns.webp)


## Exercice 3 : Enregistrements SRV

**Machine :** CLIENT01

```powershell
Resolve-DnsName _ldap._tcp.dc._msdcs.DC300158085.local -Type SRV
```

Le serveur retourné est dc300158085.dc300158085.local (172.16.18.10), port LDAP 389, priorité 0, poids 100, TTL 600 s. Cet enregistrement permet de découvrir le contrôleur de domaine proposant LDAP. Son absence peut empêcher la découverte du DC et perturber la jonction, l’authentification et les GPO.

![03 enregistrement srv](captures/03_enregistrement_srv.webp)


## Exercice 4 : Localisation du DC

**Machine :** CLIENT01

```powershell
nltest /dsgetdc:DC300158085.local
```

La commande se termine avec succès. Le DC est localisé à 172.16.18.10 dans Default-First-Site-Name. Les indicateurs incluent LDAP et KDC.

![04 localisation dc](captures/04_localisation_dc.webp)


## Démonstration : panne DNS

**Machine :** CLIENT01

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 8.8.8.8
ipconfig /all
ipconfig /flushdns
Resolve-DnsName DC300158085.local
nltest /dsgetdc:DC300158085.local
nltest /dsgetdc:DC300158085.local /force
```

Le DNS public a été configuré. Les premiers tests réussissent encore : une résolution locale de secours ou un cache de localisation peut expliquer ce comportement, sans preuve du mécanisme exact. La recherche forcée échoue avec **1355 (ERROR_NO_SUCH_DOMAIN)**. Le DNS public ne possède pas les enregistrements de la zone interne. AD DS dépend du DNS pour la découverte de ses contrôleurs et services LDAP/Kerberos.

![05 dns google](captures/05_dns_google.webp)

![06 tests dns cache](captures/06_tests_dns_cache.webp)

![07 echec localisation dc](captures/07_echec_localisation_dc.webp)

## Réparation DNS

La procédure prévue est :

```powershell
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 172.16.18.10
ipconfig /flushdns
Resolve-DnsName DC300158085.local
nltest /dsgetdc:DC300158085.local /force
```

La capture de cette restauration intermédiaire et des deux tests n'est pas disponible. La configuration correcte du DNS est toutefois confirmée ultérieurement à l'exercice 10, après activation de DHCP. Les tests de résolution et de localisation après restauration restent à documenter. Aucun résultat de ces tests n'est inventé.


## Exercice 5 : Installation DHCP

**Machine :** DC300158085

```powershell
Install-WindowsFeature DHCP -IncludeManagementTools
```

Success = True ; Exit Code = Success ; Restart Needed = No. Le rôle et ses outils sont installés.

![08 installation dhcp](captures/08_installation_dhcp.webp)


## Exercice 6 : Autorisation DHCP

**Machine :** DC300158085

```powershell
Add-DhcpServerInDC -DnsName DC300158085.DC300158085.local -IPAddress 172.16.18.10
Get-DhcpServerInDC
```

Le serveur est présent dans la liste des serveurs DHCP autorisés.

![09 autorisation dhcp](captures/09_autorisation_dhcp.webp)


## Exercice 7 : Étendue DHCP

**Machine :** DC300158085

```powershell
Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.18.100 -EndRange 172.16.18.200 -SubnetMask 255.255.255.0
Get-DhcpServerv4Scope
```

L’étendue LAB est active ; bail de 8 jours. Les adresses statiques du DC et de la passerelle sont hors plage.

![10 plage dhcp](captures/10_plage_dhcp.webp)


## Exercice 8 : Options DHCP

**Machine :** DC300158085

```powershell
Set-DhcpServerv4OptionValue -Router 172.16.18.1
Set-DhcpServerv4OptionValue -DnsServer 172.16.18.10
Set-DhcpServerv4OptionValue -DnsDomain DC300158085.local
Get-DhcpServerv4OptionValue
```

Options serveur confirmées : 003 Router = 172.16.18.1 ; 006 DNS Servers = 172.16.18.10 ; 015 DNS Domain Name = DC300158085.local.

![11 option passerelle](captures/11_option_passerelle.webp)

![12 option dns](captures/12_option_dns.webp)

![13 options dhcp](captures/13_options_dhcp.webp)


## Exercice 9 : Activation DHCP

**Machine :** CLIENT01

```powershell
Set-NetIPInterface -InterfaceAlias "Ethernet" -AddressFamily IPv4 -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ResetServerAddresses
ipconfig /renew
```

Le client reçoit 172.16.18.100. La réinitialisation du DNS permet de recevoir automatiquement l’option 006.

![14 activation dhcp](captures/14_activation_dhcp.webp)


## Exercice 10 : Configuration reçue

**Machine :** CLIENT01

```powershell
ipconfig /all
```

DHCP Enabled = Yes ; IPv4 = 172.16.18.100 ; masque = 255.255.255.0 ; passerelle = 172.16.18.1 ; DHCP et DNS = 172.16.18.10 ; suffixe = DC300158085.local. Bail obtenu le 1 décembre 2026 à 09:17:11, expiration le 9 décembre à 09:19:20 (horloge de la VM).

![15 configuration recue](captures/15_configuration_recue.webp)


## Exercice 11 : Baux DHCP

**Machine :** DC300158085

```powershell
Get-DhcpServerv4Lease -ScopeId 172.16.18.0
```

Bail actif pour 172.16.18.100, ClientId 00-15-5d-ed-11-19. Nom DNS attendu selon le suffixe confirmé : CLIENT01.DC300158085.local ; affichage tronqué dans la liste des baux.

![16 bail initial](captures/16_bail_initial.webp)


## Exercice 12 : DNS dynamique

**Machine :** DC300158085

```powershell
Get-DnsServerResourceRecord -ZoneName DC300158085.local
```

CLIENT01 possède un enregistrement A pointant vers 172.16.18.100, TTL 20 minutes, horodaté le 1 décembre 2026. Il apparaît grâce à la mise à jour dynamique du nom et de l’adresse. Le client ou DHCP peut effectuer cette mise à jour selon la configuration ; la capture ne permet pas d’identifier l’auteur exact. DHCP attribue l’adresse et DNS maintient la correspondance nom/adresse.

![17 dns dynamique](captures/17_dns_dynamique.webp)


## Exercice 13 : Réinitialisation du client

**Machine :** CLIENT01, puis DC300158085

```powershell
# CLIENT01
ipconfig /release
ipconfig /renew
# DC300158085
Get-DhcpServerv4Lease -ScopeId 172.16.18.0
```

L’adresse est libérée puis réattribuée à l’identique. Le bail reste actif et son expiration passe du 9 décembre 2026 à 09:19:20 à 09:34:50 (+15 min 30 s). Le bail a donc été renouvelé, sans changement d’adresse.

![18 liberation renouvellement](captures/18_liberation_renouvellement.webp)

![19 bail final](captures/19_bail_final.webp)

## Questions de réflexion

### DNS

1. **Pourquoi Active Directory dépend-il du DNS ?** Les clients s'en servent pour découvrir les contrôleurs de domaine et les services nécessaires à l'authentification et à l'accès aux ressources.
2. **Que contient la zone DNS du domaine ?** Des enregistrements A, NS, SOA et SRV, notamment LDAP, Kerberos et catalogue global, ainsi que les noms des hôtes enregistrés.
3. **Pourquoi les enregistrements SRV sont-ils importants ?** Ils indiquent le serveur et le port d'un service, avec sa priorité et son poids, afin de permettre sa découverte automatique.
4. **Pourquoi 8.8.8.8 ne remplace-t-il pas le DNS AD ?** Il ne connaît pas les enregistrements privés de notre domaine. Le test forcé a confirmé un échec de découverte du DC.

### DHCP

1. **Pourquoi simplifie-t-il l'administration ?** Il centralise l'attribution des adresses et des paramètres réseau, ce qui évite de configurer chaque poste manuellement.
2. **Quels paramètres distribue-t-il ?** Adresse IPv4, masque, passerelle, DNS, suffixe DNS et durée de bail.
3. **Quels problèmes évite-t-il ?** Il réduit les conflits d'adresses au sein de la plage gérée, les erreurs de saisie et les configurations incohérentes.
4. **Quel est l'impact d'un mauvais DNS distribué par DHCP ?** Les postes concernés peuvent ne plus trouver le DC, avec des conséquences sur la jonction, l'authentification et les GPO.

## Conclusion et limites

Les 13 exercices numérotés disposent de résultats observés. L'infrastructure distribue les paramètres réseau attendus et l'enregistrement A de CLIENT01 correspond au bail actif. Le test de panne forcée montre l'importance du DNS interne pour Active Directory. DHCP automatise la configuration réseau, mais ne joint pas à lui seul une machine au domaine : CLIENT01 était déjà membre du domaine avant ce laboratoire.

La restauration effective de l'adresse DNS est attestée à l'exercice 10 ; une capture de résolution DNS et de localisation forcée après restauration demeure à ajouter. Aucune nouvelle jonction au domaine ni test GPO post-restauration n'est attesté par les captures de ce laboratoire.
