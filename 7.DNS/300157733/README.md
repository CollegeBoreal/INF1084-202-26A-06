
Rapport de laboratoire 7 : DNS et DHCP
Nom : Mouhamad Al Bachir Konate
Cours : INF1084
Laboratoire : 7.DNS
Sujet : Configuration et vérification des services DNS et DHCP
TOUT  EQUIPEMENT ONT TOUS LE MEME MOT DE PASSE QUI EST :Infra@2024


1. Objectif
L'objectif de ce laboratoire était de vérifier le fonctionnement du DNS dans Active Directory, d'installer et de configurer un serveur DHCP, puis de permettre à CLIENT01 d'obtenir automatiquement une adresse IP.

2. Configuration du réseau
Élément	Configuration
Contrôleur de domaine	DC300157733
Domaine	DC300157733.local
Adresse IP du DC	172.16.17.10
Réseau privé	172.16.17.0/24
Passerelle	172.16.17.1
Client	CLIENT01
Serveur DNS	172.16.17.10
3. Vérification du DNS (exercices 1 à 4)
Sur CLIENT01, les commandes suivantes ont été utilisées :



ipconfig /all


Resolve-DnsName DC300157733.local


Resolve-DnsName _ldap._tcp.dc._msdcs.DC300157733.local -Type SRV


nltest /dsgetdc:DC300157733.local
Résultat : Le client a réussi à localiser le contrôleur de domaine à l'adresse 172.16.17.10. Les enregistrements Active Directory ont également été vérifiés.

Démonstration : Casser DNS
Le DNS du client a été temporairement remplacé par 8.8.8.8 pour tester la résolution du domaine.

Cette manipulation permet de comprendre pourquoi Active Directory nécessite un serveur DNS interne.

Le DNS correct 172.16.17.10 a ensuite été rétabli.

4. Installation et configuration DHCP (exercices 5 à 8)
Le rôle DHCP a été installé sur DC300157733.

Installation :



Install-WindowsFeature DHCP -IncludeManagementTools
Autorisation du serveur :



Add-DhcpServerInDC -DnsName DC300157733.local -IPAddress 172.16.17.10
Création de la plage DHCP :



Add-DhcpServerv4Scope -Name "LAB" -StartRange 172.16.17.100 -EndRange 172.16.17.200 -SubnetMask 255.255.255.0
 
Configuration des options :



Set-DhcpServerv4OptionValue -Router 172.16.17.1


Set-DhcpServerv4OptionValue -DnsServer 172.16.17.10


Set-DhcpServerv4OptionValue -DnsDomain DC300157733.local
 
5. Configuration du client (exercices 9 et 10)
DHCP a été activé sur CLIENT01.

Commandes utilisées :



Set-NetIPInterface -InterfaceAlias "Ethernet" -Dhcp Enabled


ipconfig /renew


ipconfig /all
Problème rencontré
Au début, CLIENT01 ne recevait pas d'adresse IP automatiquement.

Le problème provenait de la configuration réseau du contrôleur de domaine, qui possédait deux adresses IP :

10.7.237.7
172.16.17.10
Après avoir supprimé l'ancienne adresse et redémarré le service DHCP, le client a obtenu une adresse automatiquement.

Résultat obtenu
Paramètre	Valeur
Adresse IP	172.16.17.100
Masque	255.255.255.0
Passerelle	172.16.17.1
DHCP	Activé
Serveur DHCP	172.16.17.10
DNS	172.16.17.10
6. Vérification des baux et du DNS (exercices 11 et 12)
Vérification des baux DHCP :



Get-DhcpServerv4Lease -ScopeId 172.16.17.0
 
Résultat :



IPAddress     : 172.16.17.100
HostName      : WIN-B8MJQC6VGBJ
AddressState  : Active
Vérification des enregistrements DNS :



Get-DnsServerResourceRecord -ZoneName "DC300157733.local"
L'enregistrement DNS du client a été retrouvé dans la zone du domaine.

7. Renouvellement DHCP (exercice 13)
Les commandes suivantes ont été exécutées sur CLIENT01 :



ipconfig /release


ipconfig /renew
Le client a conservé son adresse IP 172.16.17.100.

La vérification sur le serveur DHCP a confirmé que le bail était toujours actif.

8. Questions de réflexion
DNS
Pourquoi Active Directory dépend-il du DNS ?

Active Directory utilise DNS pour localiser les contrôleurs de domaine et permettre l'authentification des utilisateurs.

Que contient la zone DNS du domaine ?

Elle contient les enregistrements des ordinateurs, des contrôleurs de domaine et des services Active Directory.

Pourquoi les enregistrements SRV sont-ils importants ?

Ils permettent aux clients de localiser les services Active Directory, notamment LDAP et Kerberos.

Pourquoi Google DNS ne peut-il pas remplacer le DNS Active Directory ?

Parce que Google DNS ne possède pas les enregistrements internes du domaine DC300157733.local.

DHCP
Pourquoi DHCP simplifie-t-il l'administration réseau ?

Il attribue automatiquement les paramètres réseau aux ordinateurs.

Quels paramètres peuvent être distribués automatiquement ?

Adresse IP
Masque de sous-réseau
Passerelle
Serveur DNS
Nom de domaine DNS
Quels problèmes DHCP permet-il d'éviter ?

Il réduit les erreurs de configuration manuelle et les risques de conflits d'adresses IP.

Quel est l'impact d'un mauvais DNS distribué par DHCP ?

Les clients peuvent rencontrer des problèmes de résolution de noms, d'authentification et d'accès aux ressources Active Directory.

9. Conclusion
Ce laboratoire m'a permis de comprendre le fonctionnement des services DNS et DHCP dans un environnement Active Directory.

J'ai installé et configuré DHCP, corrigé un problème de configuration réseau et réussi à attribuer automatiquement l'adresse IP 172.16.17.100 à CLIENT01.

Les vérifications ont confirmé le bon fonctionnement du DNS, du serveur DHCP et du renouvellement des baux.

Le laboratoire 7 a été réalisé avec succès.








EXERCICE1
<img width="751" height="537" alt="image" src="https://github.com/user-attachments/assets/bb8e2aff-5e53-4ebb-8d0f-85854639690f" />


EXERCICE 2 
<img width="717" height="192" alt="image" src="https://github.com/user-attachments/assets/95ac0948-97de-4f2c-9836-259cc880326e" />

Exercice 3 - Réponses

Quel serveur est retourné ?

Le contrôleur de domaine DC300157733.local est retourné par les enregistrements SRV.

Pourquoi cet enregistrement est-il nécessaire ?

L'enregistrement SRV permet aux ordinateurs du domaine de localiser automatiquement le contrôleur de domaine Active Directory pour l'authentification, LDAP, Kerberos et les stratégies de groupe (GPO).

Que se passerait-il s'il était absent ?

Les clients ne pourraient pas trouver le contrôleur de domaine. La jonction au domaine, l'ouverture de session et plusieurs services Active Directory échoueraient.
<img width="813" height="505" alt="image" src="https://github.com/user-attachments/assets/7eebb745-0c2b-43df-917a-c922a6b60d4a" />

<img width="885" height="555" alt="image" src="https://github.com/user-attachments/assets/e9625403-7d4d-4e40-8f20-ee9c8c2bc836" />

EXERCICE 4

<img width="713" height="472" alt="image" src="https://github.com/user-attachments/assets/7f6bbaf2-7590-4c0a-80ae-4315a7c7bd4a" />

Conclusion :

Le contrôleur de domaine a été localisé avec succès. Cela confirme que le DNS fonctionne correctement et que les services Active Directory sont accessibles depuis CLIENT01.

Démonstration : Casser DNS

Pourquoi la recherche échoue-t-elle ?

La recherche échoue lorsque le client utilise un serveur DNS qui ne possède pas les enregistrements du domaine Active Directory.

Pourquoi Google DNS (8.8.8.8) ne connaît-il pas votre domaine ?

Le domaine DC300157733.local est un domaine privé interne. Il n'est pas publié sur Internet. Les serveurs DNS publics comme Google DNS ne possèdent donc pas les enregistrements de ce domaine.

Quel service Active Directory dépend du DNS ?

Active Directory Domain Services (AD DS) dépend du DNS pour localiser les contrôleurs de domaine, les services LDAP, Kerberos et les enregistrements SRV.

<img width="970" height="510" alt="image" src="https://github.com/user-attachments/assets/3313f4f7-9296-4d58-abfb-9114ae69366c" />

Réparer DNS
<img width="810" height="173" alt="image" src="https://github.com/user-attachments/assets/f617d9b4-52c6-47f4-804a-4c9eec145769" />

EXERCICE 5

<img width="767" height="138" alt="image" src="https://github.com/user-attachments/assets/f3b8e538-105a-47af-9b1c-dcda309154cb" />


Exercice 6
<img width="896" height="307" alt="image" src="https://github.com/user-attachments/assets/50567fc7-c7f5-4560-86d7-264845725656" />


Exercice 7 - Créer la plage DHCP

<img width="937" height="432" alt="image" src="https://github.com/user-attachments/assets/91902a8b-74be-498f-97ea-5ad1336132a8" />


Exercice 8 - Configurer les options DHCP

<img width="887" height="430" alt="image" src="https://github.com/user-attachments/assets/2d349978-1f36-4b05-a5f0-6e69145bea6f" />

Exercice 9 - Activer DHCP sur CLIENT01


<img width="577" height="242" alt="image" src="https://github.com/user-attachments/assets/5574ea16-9fd4-478f-a0f0-1b23080d091e" />

Exercice 10 

<img width="801" height="618" alt="image" src="https://github.com/user-attachments/assets/5a4d1db2-cf88-4a55-b869-82f9287b7916" />

Exercice 11 : Vérifier les baux DHCP

<img width="875" height="206" alt="image" src="https://github.com/user-attachments/assets/812c8ffb-6cdf-4fc7-bca7-1ef627b163af" />


🧪 Exercice 12 : Vérifier les enregistrements DNS dynamiques


<img width="1242" height="617" alt="image" src="https://github.com/user-attachments/assets/455e61b4-33b5-4261-8df6-cd558861440a" />



Exercice 13 : Réinitialiser CLIENT01

<img width="656" height="212" alt="image" src="https://github.com/user-attachments/assets/fd0c0762-0e8c-4e02-aa54-fb9a723005a2" />

<img width="597" height="248" alt="image" src="https://github.com/user-attachments/assets/db9b9bbd-29a2-408a-bd05-c88d29c73826" />


<img width="882" height="627" alt="image" src="https://github.com/user-attachments/assets/d9351aa0-26a6-4523-9616-fc605df15d2f" />

<img width="865" height="193" alt="image" src="https://github.com/user-attachments/assets/fe63e9a4-721f-4f09-9d06-3a7b383dcfac" />












