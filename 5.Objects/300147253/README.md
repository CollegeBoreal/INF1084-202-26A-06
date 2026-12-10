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
<img width="960" height="540" alt="Capture 1" src="https://github.com/user-attachments/assets/8de63b85-81eb-4479-99b6-88b8458a881d" />
<img width="960" height="540" alt="Capture 2" src="https://github.com/user-attachments/assets/03fb146d-655a-487f-a648-3f52a8f43b13" />
<img width="960" height="540" alt="Capture 4" src="https://github.com/user-attachments/assets/f6da1564-2912-4832-9cf0-22d5ab476b25" />
<img width="960" height="540" alt="Capture 5" src="https://github.com/user-attachments/assets/2f585f74-08cb-44d3-8a81-264e4338f411" />
<img width="960" height="540" alt="Capture 8" src="https://github.com/user-attachments/assets/518e49a0-a131-493c-8acf-65b68d0f248a" />
<img width="960" height="539" alt="Capture 32" src="https://github.com/user-attachments/assets/889e376f-1c18-465f-8802-3c36424e6a63" />
<img width="959" height="539" alt="Capture 34" src="https://github.com/user-attachments/assets/4056bdc0-bd29-45ae-82c0-e7c0957e4957" />
<img width="960" height="540" alt="Capture 37" src="https://github.com/user-attachments/assets/617ddd0e-3e45-4a72-bea2-bbdb4d1d9dbf" />
<img width="960" height="540" alt="Capture 40" src="https://github.com/user-attachments/assets/aced2dd6-34a2-47be-b8a9-91201d621b8e" />
<img width="592" height="413" alt="Capture 45" src="https://github.com/user-attachments/assets/97e07af2-7057-467a-b087-660bf59374ad" />






