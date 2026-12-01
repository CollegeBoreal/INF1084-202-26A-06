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

## Tableau récapitulatif (étapes réalisées)

| Élément | Configuration | Vérification |
|---|---|---|
| Machine client | CLIENT01 (VM Hyper-V) | hostname |
| DNS du client | 172.16.27.10 | ipconfig /all |
| Résolution du domaine | DC300160006.local = 172.16.27.10 | Resolve-DnsName |
| Enregistrement SRV LDAP | dc300160006.dc300160006.local, port 389 | Resolve-DnsName -Type SRV |
