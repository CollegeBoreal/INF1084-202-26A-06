# TP 5 – Objects

## Informations

- **Nom :** Djida Amara
- **Serveur :** SRV300157307
- **Domaine :** DC300157307.local
- **Dossier :** 5.Objects/300157307

---

## 1. Création des utilisateurs et du groupe

Un script PowerShell (`utilisateurs1.ps1`) a été utilisé pour automatiser la création des objets Active Directory.

Les opérations réalisées :

- Création de l'OU `Students`.
- Création du groupe `Students`.
- Création des utilisateurs `Etudiant1` et `Etudiant2`.
- Ajout des deux utilisateurs au groupe `Students`.

<img width="479" height="509" alt="1" src="https://github.com/user-attachments/assets/182c1a6d-5327-484d-a175-1a5d8bfba392" />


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

<img width="479" height="514" alt="2" src="https://github.com/user-attachments/assets/8fb72445-0afd-4326-b1d0-4a03f44dc026" />


---

## 3. Configuration de la GPO

Une GPO nommée `MapSharedFolder` a été créée afin de configurer le mappage du lecteur réseau pour les utilisateurs de l'OU `Students`.

La GPO a été liée à l'OU suivante :

```text
OU=Students,DC=DC300157307,DC=local
```

<img width="481" height="507" alt="3" src="https://github.com/user-attachments/assets/ac072a42-dd7f-468c-91d7-872c6c45932d" />


---

## 4. Script de connexion

Un script batch nommé `MapDrive.bat` a été utilisé pour mapper le partage réseau sur le lecteur `Z:`.

Contenu du script :

```bat
net use Z: \\SRV300157307\SharedResources /persistent:no
```

Le script est configuré dans la section Logon de la GPO `MapSharedFolder`.


<img width="481" height="505" alt="4" src="https://github.com/user-attachments/assets/e6db86a9-fc93-4e40-8daf-d24e202970cc" />

---

## 5. Mise à jour des stratégies

La commande suivante a été exécutée afin de mettre à jour les stratégies de groupe :

```powershell
gpupdate /force
```

Les mises à jour des stratégies ordinateur et utilisateur se sont terminées avec succès.

<img width="742" height="139" alt="image" src="https://github.com/user-attachments/assets/b6260c3f-a876-4f11-bbf0-9eac67ca58b2" />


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
