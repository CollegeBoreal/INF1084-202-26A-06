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












