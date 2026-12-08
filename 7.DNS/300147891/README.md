# TP – Configuration du serveur DNS (INF1084)

## 1. Configuration du serveur DNS

Le serveur DNS est hébergé sur SRV01, avec l'adresse IP `172.16.18.10`. Il assure la résolution des noms dans le domaine `DC300147891.local`.

## 2. Zone de recherche directe

Nous avons vérifié l'existence de la zone de recherche directe. Elle permet de traduire les noms des machines en adresses IP.

## 3. Zone de recherche inversée

Nous avons créé la zone `18.16.172.in-addr.arpa` pour le réseau `172.16.18.0/24`. Ensuite, nous avons ajouté un enregistrement PTR permettant de retrouver le nom du serveur à partir de son adresse IP.

## 4. Intégration du DNS avec le DHCP

Nous avons configuré le DHCP pour transmettre automatiquement aux clients l'adresse du serveur DNS, la passerelle et le nom du domaine. CLIENT01 a ainsi obtenu l'adresse IP `172.16.18.100`.

## 5. Tests et validation

Nous avons utilisé les commandes `nslookup` et `ipconfig /all` pour vérifier la configuration réseau et le fonctionnement de la résolution DNS depuis CLIENT01.

## 6. Conclusion

Les tests de résolution directe et inversée ont été réalisés avec succès. Le serveur DNS est fonctionnel et son intégration avec le DHCP a été validée.
