
# DNS et DHCP dans une infrastructure Active Directory
# 300152004

Étape 1 Configuration DNS du client
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/01-config-dns-client.png?raw=true" />
Sur `CLIENT01`, je lance `ipconfig /all` pour vérifier la configuration réseau. Le client a l'adresse `172.16.17.20`, la passerelle `172.16.17.1` et le serveur DNS `172.16.17.10`, qui est mon contrôleur de domaine. À ce stade, `DHCP Enabled` est à `No` : l'adresse est encore configurée manuellement.

Étape 2 Résolution du domaine et enregistrements SRV
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/02-resolution-dns-srv.png?raw=true" />
Avec `Resolve-DnsName DC300152004.local`, j'obtiens un enregistrement de type A qui pointe vers `172.16.17.10`. Avec `Resolve-DnsName _ldap._tcp.dc._msdcs.DC300152004.local -Type SRV`, j'obtiens un enregistrement SRV qui retourne le serveur `dc300152004.dc300152004.local`, dont l'adresse est `172.16.17.10`. Cet enregistrement est nécessaire pour que les clients trouvent automatiquement le service LDAP et les contrôleurs de domaine, et sans lui un client ne pourrait pas localiser le domaine pour ouvrir une session.

Étape 3 Localisation du contrôleur de domaine
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/03-nltest-dc.png?raw=true" />
Je lance `nltest /dsgetdc:DC300152004.local`, qui trouve le contrôleur de domaine `\\DC300152004.DC300152004.local` à l'adresse `\\172.16.17.10` et se termine avec succès. Les indicateurs retournés montrent que ce serveur fournit notamment LDAP, Kerberos (`KDC`) et le catalogue global (`GC`).

Étape 4 Démonstration : casser le DNS
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/04-dns-casse.png?raw=true" />
Je remplace le DNS du client par `8.8.8.8` avec `Set-DnsClientServerAddress` (après avoir corrigé une faute de frappe dans le nom du paramètre), puis je vide le cache avec `Clear-DnsClientCache`. `nltest /dsgetdc:DC300152004.local` échoue alors avec l'erreur `1355 ERROR_NO_SUCH_DOMAIN`, car le DNS de Google ne connaît pas mon domaine privé et ne peut pas fournir les enregistrements SRV qui permettent de localiser le contrôleur de domaine. `Resolve-DnsName` retourne tout de même une réponse, mais avec un TTL de 30 secondes au lieu de 600 : elle ne vient donc probablement pas du DNS Active Directory, et ce résultat ne suffit pas pour ouvrir une session de domaine. L'ouverture de session, les GPO et l'accès aux ressources du domaine dépendent donc du DNS.

Étape 5 Réparer le DNS
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/05-dns-repare.png?raw=true" />
Je remets le DNS du client à `172.16.17.10` avec `Set-DnsClientServerAddress` et je vide de nouveau le cache. `Resolve-DnsName DC300152004.local` retourne `172.16.17.10` avec un TTL de 600, et `nltest /dsgetdc:DC300152004.local` réussit de nouveau : le client retrouve son contrôleur de domaine.

Étape 6 Installation et configuration de DHCP sur le contrôleur de domaine
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/06-config-dhcp-dc.png?raw=true" />
Sur `DC300152004`, j'installe le rôle avec `Install-WindowsFeature DHCP -IncludeManagementTools`, puis j'autorise le serveur dans Active Directory avec `Add-DhcpServerInDC` (adresse `172.16.17.10`). Je crée l'étendue `lab` avec la plage `172.16.17.100` à `172.16.17.200` et le masque `255.255.255.0`. Enfin, je configure avec `Set-DhcpServerv4OptionValue` les options distribuées aux clients : la passerelle `172.16.17.1`, le DNS `172.16.17.10` et le nom de domaine `DC300152004.local`..

Étape 7 Activation de DHCP sur CLIENT01
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/07-activation-dhcp-client.png?raw=true" />
Sur `CLIENT01`, j'active DHCP sur la carte réseau avec `Set-NetIPInterface -InterfaceAlias "Ethernet" -Dhcp Enabled`, puis je renouvelle l'adresse avec `ipconfig /renew`. Le client reçoit l'adresse `172.16.17.100`, le masque `255.255.255.0` et la passerelle `172.16.17.1`, ainsi que le suffixe DNS `DC300152004.local`.

Étape 8 Vérification de la configuration reçue
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/08-config-recue-client.png?raw=true" />
Avec `ipconfig /all`, je confirme que `DHCP Enabled` est maintenant à `Yes`. Le serveur DHCP est `172.16.17.10`, le bail est valide jusqu'au 9 décembre 2026, la passerelle est `172.16.17.1` et le serveur DNS reste `172.16.17.10`. Toute la configuration réseau est donc distribuée automatiquement.

Étape 9 Baux DHCP et enregistrements DNS dynamiques
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/09-baux-dns-dynamique.png?raw=true" />
Sur le contrôleur de domaine, `Get-DhcpServerv4Lease -ScopeId 172.16.17.0` montre un bail actif : l'adresse `172.16.17.100` est attribuée à `CLIENT01`, dont l'identifiant est son adresse MAC `00-15-5d-ed-11-1a` et dont le nom DNS est `CLIENT01.DC300152004.local`. Avec `Get-DnsServerResourceRecord`, je trouve aussi un enregistrement A pour `CLIENT01` dans la zone `DC300152004.local`. Il a été créé automatiquement par l'enregistrement dynamique du client, sans que je l'ajoute à la main, ce qui montre le lien entre DHCP et DNS. Son adresse est toutefois encore `172.16.17.20`, l'ancienne adresse statique, et son horodatage date du 16 novembre : il n'a pas encore été mis à jour avec l'adresse reçue par DHCP.

Étape 10 Réinitialisation du client
<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/10-release-renew-client.png?raw=true" />
Sur `CLIENT01`, `ipconfig /release` libère l'adresse IPv4, puis `ipconfig /renew` en obtient une nouvelle : le client récupère `172.16.17.100`, avec le même masque et la même passerelle.

<img width="3840" height="2877" alt="225547c6-30d0-4d3c-9def-288f2ce3d170" src="https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/7.DNS/300152004/images/11-bail-apres-renew.png?raw=true" />
Sur le contrôleur de domaine, je lance d'abord par erreur `ipconfig /release` et `ipconfig /renew` : ces commandes échouent, car la carte du serveur a une adresse statique et non une adresse DHCP. `Get-DhcpServerv4Lease` montre ensuite que le bail de `CLIENT01` est toujours actif pour `172.16.17.100`, mais que sa date d'expiration est passée de 11 h 30 à 11 h 41 le 9 décembre : l'adresse est restée la même et le bail a été renouvelé.
