Rapport explicatif – Installation et configuration d'un domaine Active Directory
Cours : Administration Windows
Identifiant étudiant : 300147253
Système d'exploitation : Windows Server 2022
Introduction
Dans le cadre de ce laboratoire, j'ai réalisé l'installation et la configuration d'un domaine Active Directory sur Windows Server 2022. L'objectif principal était de mettre en place un contrôleur de domaine permettant de centraliser la gestion des utilisateurs, des ordinateurs et des ressources d'un réseau informatique.
1. Renommage du serveur
La première étape consistait à renommer le serveur en utilisant la commande PowerShell Rename-Computer. J'ai attribué au serveur le nom SRV300147253, conformément aux consignes du professeur. Après le redémarrage, j'ai utilisé la commande hostname pour vérifier que le nouveau nom avait été appliqué correctement.
2. Installation du rôle Active Directory
Ensuite, j'ai vérifié l'installation du rôle Active Directory Domain Services (AD DS) avec la commande Get-WindowsFeature AD-Domain-Services. Le résultat indiquait Installed, ce qui confirmait que le rôle était déjà installé sur le serveur.
Ce service permet de gérer les utilisateurs, les groupes, les ordinateurs et les autorisations d'accès au sein d'un domaine Windows.
3. Création du domaine Active Directory
J'ai ensuite configuré une nouvelle forêt Active Directory avec le domaine DC300147253.local, en utilisant la commande Install-ADDSForest.
Cette opération a permis de promouvoir le serveur en contrôleur de domaine. J'ai également configuré un mot de passe DSRM, nécessaire pour accéder au mode de restauration des services d'annuaire.
Après l'installation, le serveur a redémarré afin d'appliquer les changements.
4. Installation du service DNS
Le service DNS est indispensable au bon fonctionnement d'Active Directory, car il permet aux ordinateurs de localiser les contrôleurs de domaine et les services d'authentification.
J'ai vérifié l'installation du rôle DNS avec la commande Get-WindowsFeature DNS. Le résultat affichait Installed, confirmant que le rôle DNS était correctement installé sur le serveur.
5. Vérification du domaine et de la forêt
Pour vérifier la configuration, j'ai exécuté les deux commandes PowerShell demandées par le professeur :
•	Get-ADDomain : permet d'afficher les informations du domaine Active Directory.
•	Get-ADForest : permet de vérifier les informations de la forêt Active Directory.
Les résultats ont confirmé que le domaine DC300147253.local avait été créé et que le serveur SRV300147253.DC300147253.local était reconnu comme contrôleur de domaine.
Le niveau fonctionnel du domaine et de la forêt était Windows Server 2016, ce qui est compatible avec Windows Server 2022.
Conclusion
Ce laboratoire m'a permis de comprendre les principales étapes de l'installation et de la configuration d'un domaine Active Directory sur Windows Server 2022.
J'ai réussi à renommer le serveur, à vérifier l'installation du rôle AD DS, à créer un domaine et une forêt Active Directory, ainsi qu'à confirmer l'installation du service DNS.
Les commandes de vérification ont fonctionné correctement et ont confirmé la création du domaine. Ce travail m'a permis de développer mes compétences en administration de serveurs Windows et de mieux comprendre le rôle d'Active Directory dans la gestion centralisée d'un réseau informatique.<img width="960" height="540" alt="Capture 1" src="https://github.com/user-attachments/assets/64b1034c-4a8e-418d-a3b0-dae5d9514f6c" />
<img width="960" height="540" alt="Capture 2" src="https://github.com/user-attachments/assets/f83ca6e1-01e4-4be9-9afc-734a1e4cea0d" />
<img width="960" height="540" alt="Capture 3" src="https://github.com/user-attachments/assets/6459e0f3-e248-49f0-9386-d604360e08b9" />
<img width="960" height="540" alt="Capture 5" src="https://github.com/user-attachments/assets/a88e649a-8fb7-4c6b-8fa5-cc299b0c9cd0" />
<img width="960" height="540" alt="Capture 6" src="https://github.com/user-attachments/assets/2159e15f-3aad-4b69-88f5-ffcd37b9fa30" />
<img width="960" height="540" alt="Capture 7" src="https://github.com/user-attachments/assets/af46646d-832a-44f6-a2dd-a4edcfb659ab" />
<img width="960" height="540" alt="Capture 8" src="https://github.com/user-attachments/assets/0092e59a-2ea9-4b1d-b1b8-6b4fda092f90" />
<img width="960" height="540" alt="Capture 9" src="https://github.com/user-attachments/assets/bace1d89-cc36-49c6-8fc1-1b798098ddd0" />
<img width="960" height="540" alt="Capture 10" src="https://github.com/user-attachments/assets/0b0f2941-657e-44c0-91f2-1da8846a5dc0" />
<img width="960" height="540" alt="Capture 11" src="https://github.com/user-attachments/assets/8b316bb2-63a6-480d-b7dd-c7465b8490e0" />











