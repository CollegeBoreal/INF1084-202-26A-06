# TP 5 – Objects

## Informations

- **Nom :** Djida Amara
- **Serveur :** SRV300157307
- **Domaine :** DC300157307.local
- **Dossier :** 5.Objects/300157307

---

## 1. Création des utilisateurs et du groupe

Un script PowerShell (`utilisateurs1.ps1`) a été utilisé pour automatiser la création des objets Active Directory.
<img width="479" height="509" alt="1" src="https://github.com/user-attachments/assets/5d1c0f73-b2da-4b5f-aead-f535a4397d93" />

Les opérations réalisées :

- Création de l'OU `Students`.
- Création du groupe `Students`.
- Création des utilisateurs `Etudiant1` et `Etudiant2`.
- Ajout des deux utilisateurs au groupe `Students`.

<img width="479" height="514" alt="2" src="https://github.com/user-attachments/assets/4de906c9-e68f-48f3-ba83-0cc64cb7cec7" />
.

---

## 2. Création du dossier partagé

Le dossier `C:\SharedResources` a été créé sur le serveur.

Les permissions suivantes ont été configurées :

- Permissions de partage accordées au groupe `Students`.
- Permissions NTFS accordées au groupe `Students` avec le droit de modification.

Commande utilisée pour les permissions NTFS :

```powershell
icacls C:\SharedResources /grant "DC300157307\Students:(OI)(CI)M"
```

Le partage réseau a été créé sous le nom `SharedResources`.

<img width="481" height="507" alt="3" src="https://github.com/user-attachments/assets/593e3ba8-fdc3-4da0-bdef-cac1bd467a8c" />


---

## 3. Configuration de la GPO

Une GPO nommée `MapSharedFolder` a été créée afin de configurer le mappage du lecteur réseau pour les utilisateurs de l'OU `Students`.

La GPO a été liée à l'OU suivante :

```text
OU=Students,DC=DC300157307,DC=local
```

<img width="481" height="505" alt="4" src="https://github.com/user-attachments/assets/8134b364-1c1e-43fe-964a-a92c2f269c4e" />


---

## 4. Script de connexion

Un script batch nommé `MapDrive.bat` a été utilisé pour mapper le partage réseau sur le lecteur `Z:`.

Contenu du script :

```bat
net use Z: \\SRV300157307\SharedResources /persistent:no
```

Le script est configuré dans la section Logon de la GPO `MapSharedFolder`.



---

## 5. Mise à jour des stratégies

La commande suivante a été exécutée afin de mettre à jour les stratégies de groupe :

```powershell
gpupdate /force
```

Les mises à jour des stratégies ordinateur et utilisateur se sont terminées avec succès.



---

## 6. Vérification du partage réseau

L'accès au partage a été testé avec le compte `Etudiant1`.

Commande utilisée :

```powershell
net use Z: \\SRV300157307\SharedResources /user:DC300157307\Etudiant1
```

L'accès au partage a été confirmé avec succès.



---

## Conclusion

Ce TP m'a permis de pratiquer la création et la gestion des objets Active Directory, la création d'un groupe et d'utilisateurs, la configuration des permissions NTFS et SMB, ainsi que la création et l'application d'une GPO permettant le mappage d'un lecteur réseau.

