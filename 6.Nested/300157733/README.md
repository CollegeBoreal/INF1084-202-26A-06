Rapport de laboratoire 6 - NESTED

TOUT  EQUIPEMENT ONT TOUS LE MEME MOT DE PASSE QUI EST :Infra@2024

Nom : Mouhamad Al Bachir Konate
 Cours : INF1084

Objectif

L'objectif de ce laboratoire était de mettre en place une infrastructure Active Directory dans un environnement Hyper‑V comprenant un contrôleur de domaine, un client Windows et un réseau privé.

Configuration réalisée
Réseau privé
Réseau : 172.16.17.0/24
Passerelle : 172.16.17.1
NAT : LABNAT
Contrôleur de domaine
Nom : DC300157733
Domaine : DC300157733.local
Nom NetBIOS : DC300157
Adresse IP : 172.16.17.10
DNS : 172.16.17.10
Client
Nom : CLIENT01
Adresse IP : 172.16.17.20
Passerelle : 172.16.17.1
DNS : 172.16.17.10
Installation d'Active Directory

Le rôle Active Directory Domain Services a été installé et une nouvelle forêt a été créée.

PowerShell
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
PowerShell
Install-ADDSForest -DomainName "DC300157733.local" -DomainNetbiosName "DC300157"
Structure Active Directory

Une unité d'organisation principale a été créée :

Plain Text
OU300157733

Les sous-unités suivantes ont été ajoutées :

Students
Groups
Workstations
Servers
Ajout du client au domaine

Le poste CLIENT01 a été joint au domaine avec la commande suivante :

PowerShell
Add-Computer -DomainName DC300157733.local -Credential DC300157\Administrator -Restart

Le client a redémarré avec succès et a intégré le domaine.

Vérification

Les commandes suivantes ont confirmé le bon fonctionnement de l'infrastructure :

PowerShell
Get-ADDomain
PowerShell
Resolve-DnsName DC300157733.local
PowerShell
nltest /dsgetdc:DC300157733.local
 

Résultat :

Plain Text
DC : \\DC300157733.local
Adresse : \\172.16.17.10
 
Test d'authentification

Une connexion a été effectuée sur CLIENT01 avec le compte administrateur du domaine.

Plain Text
Utilisateur : DC300157\Administrator

La connexion a réussi, ce qui confirme que le client communique correctement avec Active Directory.

Conclusion

Le laboratoire a été réalisé avec succès. Un contrôleur de domaine Active Directory, un serveur DNS, un réseau privé Hyper‑V et un client membre du domaine ont été configurés. Le domaine DC300157733.local fonctionne correctement et l'authentification avec le compte DC300157\Administrator a été validée sur CLIENT01.
<img width="1536" height="2048" alt="image" src="https://github.com/user-attachments/assets/521f267d-e5df-47fa-8bd8-269639430175" />

<img width="1536" height="2048" alt="image" src="https://github.com/user-attachments/assets/5c48d98c-68a0-4365-b385-89fbb2457665" />

<img width="1536" height="2048" alt="image" src="https://github.com/user-attachments/assets/beff0da0-f9d6-4ac8-b666-16912e4023d5" />

<img width="1536" height="2048" alt="image" src="https://github.com/user-attachments/assets/d2bf65d2-0100-4839-9290-65c5aa6c3833" />


<img width="1536" height="2048" alt="image" src="https://github.com/user-attachments/assets/8c38488a-9dce-4e0b-980a-c9ca4af62ef9" />

<img width="737" height="677" alt="image" src="https://github.com/user-attachments/assets/9ee3d56a-9dc5-4bf7-a477-a87e0e7d8580" />
<img width="753" height="710" alt="image" src="https://github.com/user-attachments/assets/cc86b83f-916f-4f26-842c-a1f19a2bb494" />

<img width="750" height="623" alt="image" src="https://github.com/user-attachments/assets/461d899b-06bc-45db-b17a-231cc73de9f4" />


