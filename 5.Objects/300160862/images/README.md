# TP05 — Objets Active Directory

**Nom** — Yamna Cherif  
**Matricule** — 300160862  
**Domaine** — DC300160862.local

## Partage et groupe Students

Le partage `SharedResources` pointe vers `C:\SharedResources`.
Le groupe `Students` a le contrôle total sur le partage et contient
les comptes `Etudiant1` et `Etudiant2`.

<img width="1080" height="1440" alt="Droits sur le partage et membres du groupe Students" src="https://github.com/user-attachments/assets/d1b8647b-236f-4e83-879d-0a9c85240a15" />


## Stratégie de groupe

La GPO `MapSharedFolder` est liée à l’OU `Students` et son lien est actif.

<img width="1080" height="1440" alt="GPO MapSharedFolder liée et activée" src="https://github.com/user-attachments/assets/f189376f-b7e4-4d3f-aeda-c3655b556036" />


## Tests

- Lecteur Z avec Etudiant1 — [résultat observé]
- RDP avec un membre de Students — [résultat observé]
- RDP avec un compte hors de Students — [résultat observé]
