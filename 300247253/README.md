TP Active Directory – Gestion des objets
Étudiant : Ameur Azzeddine
Numéro étudiant : 300147253
Cours : INF1084 – Administration Windows
Serveur : SRV300147253
Domaine : DC300147253.local
1. Objectif du TP
Le but de ce travail est de gérer les utilisateurs et les groupes dans Active Directory, de configurer un dossier partagé, de préparer une stratégie de groupe (GPO) et de vérifier la connexion à distance.
2. Utilisateurs et groupes Active Directory
J'ai utilisé l'unité d'organisation Students et le groupe Students, qui contient les comptes Etudiant1 et Etudiant2.
Get-ADGroupMember -Identity "Students"
3. Création du dossier partagé
J'ai créé le dossier C:\SharedResources et configuré le partage réseau SharedResources.
Get-SmbShareAccess -Name "SharedResources"
Le résultat confirme que le groupe Students possède la permission Full au niveau du partage SMB.
4. Permissions NTFS
La commande suivante permet de vérifier les permissions NTFS du dossier partagé :
icacls "C:\SharedResources"
La lecture du fichier partagé a été confirmée. Les permissions NTFS exactes et l'écriture restent à vérifier.
5. Stratégie de groupe
J'ai créé la GPO MapSharedFolder pour le mappage du dossier partagé. Son état AllSettingsEnabled a été affiché dans PowerShell.
Get-GPO -Name "MapSharedFolder"
6. Lecteur réseau Z:
Le lecteur réseau prévu est Z: avec le chemin \\SRV300147253\SharedResources. Son mappage automatique dans la session étudiante reste à confirmer, ainsi que la liaison de la GPO à l'OU Students.
7. Connexion Bureau à distance
J'ai autorisé le compte Etudiant1 dans la stratégie Allow log on through Remote Desktop Services en conservant le groupe Administrators.

J'ai ensuite ouvert une session à distance et vérifié mon identité et le nom du serveur :
whoami
hostname
Résultats :
- Utilisateur : dc300147253\etudiant1
- Serveur : SRV300147253
8. Vérification du dossier partagé
Dans la session Etudiant1, j'ai exécuté les commandes suivantes :
Test-Path "\\SRV300147253\SharedResources"
Get-ChildItem "\\SRV300147253\SharedResources"
Get-Content "\\SRV300147253\SharedResources\Test-Etudiant1.txt"
Le résultat True confirme l'accès au dossier partagé. Le fichier Test-Etudiant1.txt a été affiché et lu avec succès.
9. Conclusion
Ce travail m'a permis de pratiquer la gestion des utilisateurs et des groupes Active Directory, le partage de dossiers, les stratégies de groupe et la connexion Bureau à distance. Les tests réalisés confirment la connexion du compte Etudiant1 et son accès en lecture aux ressources partagées.
