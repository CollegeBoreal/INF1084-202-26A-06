# Amadou Barry
# ID : 300147891
# TP – Configuration du serveur DNS (INF1084)

## 1. Configuration du serveur DNS

Le serveur DNS est hébergé sur SRV01, avec l'adresse IP `172.16.18.10`. Il assure la résolution des noms dans le domaine `DC300147891.local`.


## 2. Zone de recherche directe

Nous avons vérifié l'existence de la zone de recherche directe. Elle permet de traduire les noms des machines en adresses IP.

## 3. Zone de recherche inversée

Nous avons créé la zone `18.16.172.in-addr.arpa` pour le réseau `172.16.18.0/24`. Ensuite, nous avons ajouté un enregistrement PTR permettant de retrouver le nom du serveur à partir de son adresse IP.

<img width="1107" height="260" alt="Capture d&#39;écran 2026-12-08 092621" src="https://github.com/user-attachments/assets/a71176f3-077a-4de7-988e-c535ff07e5e0" />

<img width="1091" height="321" alt="Capture d&#39;écran 2026-12-08 092020" src="https://github.com/user-attachments/assets/f8dd4358-f245-4486-abc4-788b0ee2a9b7" />



## 4. Intégration du DNS avec le DHCP

Nous avons configuré le DHCP pour transmettre automatiquement aux clients l'adresse du serveur DNS, la passerelle et le nom du domaine. CLIENT01 a ainsi obtenu l'adresse IP `172.16.18.100`.

<img width="892" height="160" alt="Capture d&#39;écran 2026-12-08 094902" src="https://github.com/user-attachments/assets/7b2a8e23-872b-4052-812e-fa50d9f5bac0" />


## 5. Tests et validation

Nous avons utilisé les commandes `nslookup` et `ipconfig /all` pour vérifier la configuration réseau et le fonctionnement de la résolution DNS depuis CLIENT01.

<img width="995" height="140" alt="Capture d&#39;écran 2026-12-08 092903" src="https://github.com/user-attachments/assets/4156a528-6335-4ec4-a822-f72fc0edc437" />

<img width="995" height="140" alt="Capture d&#39;écran 2026-12-08 092903" src="https://github.com/user-attachments/assets/625a4d99-2501-4291-b66d-03c9c2209973" />
<img width="902" height="515" alt="Capture d&#39;écran 2026-12-08 095245" src="https://github.com/user-attachments/assets/ccf30ab3-e5c5-4e32-8211-a9d518fe5c90" />

<img width="1031" height="175" alt="Capture d&#39;écran 2026-12-08 095911" src="https://github.com/user-attachments/assets/1247527e-7bbd-4d8c-83c0-229959c998cd" />



## 6. Conclusion

Les tests de résolution directe et inversée ont été réalisés avec succès. Le serveur DNS est fonctionnel et son intégration avec le DHCP a été validée.
Nom Etudiant1
Mot de pass Boreal2026@
