# TP7 — DNS et DHCP dans le domaine Windows

**Zakaria Mamssi · 300155462 · INF1084**

## Résultat vérifié le 7 décembre 2026

![Requête DNS SRV depuis le serveur parent vers 172.16.10.10 et réponse LDAP sur le port 389](images/dns-srv-ldap-depuis-hote.jpg)

Depuis le serveur parent, une requête DNS adressée à `172.16.10.10` pour `_ldap._tcp.dc._msdcs.dc300155462.local` a renvoyé `srv300155462.dc300155462.local` et le port annoncé `389`.

| Paramètre | Valeur |
|---|---|
| Domaine | `dc300155462.local` |
| Réseau et masque | `172.16.10.0/24`, `255.255.255.0` |
| Adresse du contrôleur et DNS | `172.16.10.10` |
| Passerelle | `172.16.10.1` |
| Plage DHCP prévue | `172.16.10.100` à `172.16.10.200` |

Les contrôles supplémentaires depuis le serveur parent ont confirmé l’enregistrement `A` de `srv300155462.dc300155462.local` vers `172.16.10.10`, et les réponses `SRV` pour LDAP (`389`) et Kerberos (`88`). [Capture des trois réponses DNS](../../4.Services/300155462/images/services-tcp-et-dns.jpg)

Depuis `CLIENT01`, `ipconfig /renew` a signalé que le serveur DHCP n’était pas joignable et que la requête avait expiré. La carte `Ethernet` était connectée et le DHCP était activé. Elle a conservé l’adresse de secours `169.254.56.71`, sans passerelle IPv4 ni bail valide dans la plage prévue. La configuration du service DHCP et la liste des baux restent à vérifier sur `SRV01`.

![Renouvellement DHCP expiré sur CLIENT01 et adresse de secours 169.254.56.71](images/client01-dhcp-renouvellement.jpg)

## 1 à 4 — Vérifier le DNS depuis CLIENT01

Après ce test, j’ai appliqué l’adresse fixe `172.16.10.20/24` du TP6, la passerelle `172.16.10.1` et le DNS du labo `172.16.10.10`.

| Test effectué depuis CLIENT01 | Résultat |
| --- | --- |
| Enregistrement `A` de `dc300155462.local` | `172.16.10.10` |
| Enregistrement `A` de `srv300155462.dc300155462.local` | `172.16.10.10` |
| Enregistrement `SRV` de `_ldap._tcp.dc._msdcs.dc300155462.local` | `srv300155462.dc300155462.local`, port `389` |
| `nltest /dsgetdc:dc300155462.local /force` | Contrôleur trouvé à `172.16.10.10`, code de retour `0` |
| Connexion TCP au port LDAP `389` | Réussie |
| DNS temporaire `127.0.0.1` après vidage du cache | Échec de la requête `SRV` |
| DNS du labo rétabli à `172.16.10.10` | La même requête `SRV` a réussi |

![Configuration IPv4 de CLIENT01, résolution DNS, découverte du contrôleur et essai avec un mauvais DNS](images/client01-dns-ldap.jpg)

```powershell
ipconfig /all
Resolve-DnsName 'dc300155462.local' -Type A
Resolve-DnsName '_ldap._tcp.dc._msdcs.dc300155462.local' -Type SRV
nltest /dsgetdc:dc300155462.local
```

Pour la contre-épreuve, j’ai utilisé `127.0.0.1` comme résolveur temporaire afin de garder la requête concernant le domaine privé sur la VM. J’ai vidé le cache DNS avant chaque requête et rétabli `172.16.10.10` après le test. J’ai ensuite reproduit la contre-épreuve en interrogeant explicitement `127.0.0.1`, puis le DNS du labo. La capture présente cette seconde vérification.

## 5 à 8 — Installer et configurer DHCP

Sur le contrôleur du labo, exécuter [configurer-dhcp.ps1](configurer-dhcp.ps1) avec un compte autorisé. Le script installe le rôle, autorise le serveur dans le domaine, crée l’étendue puis configure la passerelle, le DNS et le suffixe. Les adresses fixes `.1` et `.10` sont hors de la plage distribuée. Le script affiche les valeurs après configuration.

## 9 à 13 — Valider le client et son bail

9. Dans les propriétés IPv4 de la carte reliée à `LAB`, sélectionner l’obtention automatique de l’adresse IP et du DNS. Depuis la console locale du client, exécuter `ipconfig /renew`.
10. Utiliser `ipconfig /all` pour relever l’adresse attribuée, le masque, la passerelle, le DNS, le serveur DHCP et l’heure d’expiration du bail.
11. Sur le serveur, exécuter `Get-DhcpServerv4Lease -ScopeId 172.16.10.0` et retrouver le bail de `CLIENT01`.
12. Sur le serveur, exécuter `Get-DnsServerResourceRecord -ZoneName dc300155462.local -Name CLIENT01 -RRType A`. Comparer l’adresse DNS à celle du bail.
13. Sur le client, exécuter `ipconfig /release`, puis `ipconfig /renew`. Comparer l’adresse et les heures du bail avant et après. Le serveur peut attribuer la même adresse au renouvellement.

## Questions de réflexion

### DNS

1. **Pourquoi Active Directory dépend du DNS** — Les postes cherchent un contrôleur de domaine pour s’authentifier, joindre le domaine et recevoir leurs stratégies.
2. **Contenu de la zone** — Les enregistrements `A` et éventuellement `AAAA` donnent les adresses. Les `SRV` décrivent les services. Les `SOA` et `NS` identifient l’autorité de la zone.
3. **Rôle des enregistrements SRV** — Ils donnent le nom de la machine et le port du service demandé, par exemple LDAP sur `389`. Ils indiquent aussi une priorité et un poids si plusieurs serveurs offrent le même service.
4. **Limite de 8.8.8.8** — Le résolveur public ne connaît pas les enregistrements de la zone privée. Le client du domaine interroge `172.16.10.10` pour les obtenir.

### DHCP

1. **Administration** — Une modification faite sur le serveur peut être distribuée aux clients lors du renouvellement de leur bail.
2. **Paramètres distribués** — Adresse, masque, passerelle, serveurs DNS, suffixe du domaine et durée du bail.
3. **Problèmes évités** — La gestion des baux limite les adresses en double et les erreurs de saisie. Les adresses fixes du routeur et du contrôleur restent en dehors de la plage.
4. **Effet d’un mauvais DNS** — Le client peut parfois atteindre Internet, mais échouer à trouver le contrôleur, à joindre le domaine ou à appliquer les GPO.

[Consignes du cours](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/README.md) · [Configuration DHCP dans Windows Server](https://learn.microsoft.com/en-us/windows-server/networking/technologies/dhcp/quickstart-install-configure-dhcp-server)
