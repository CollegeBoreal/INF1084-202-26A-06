# TP05 — Objets Active Directory

**Nom** — Yamna Cherif  
**Matricule** — 300160862  
**Domaine** — DC300160862.local

## Partage et groupe Students

Le partage `SharedResources` pointe vers `C:\SharedResources`.
Le groupe `Students` a le contrôle total sur le partage et contient
les comptes `Etudiant1` et `Etudiant2`.

<img width="1080" height="1440" alt="Droits sur le partage et membres du groupe Students" src="https://github.com/user-attachments/assets/f2cf5ef5-de49-4156-890d-c8682da881b0" />


## Stratégie de groupe

La GPO `MapSharedFolder` est liée à l’OU `Students` et son lien est actif.

<img width="1080" height="1440" alt="GPO MapSharedFolder liée et activée" src="https://github.com/user-attachments/assets/9ae804de-5d34-476c-a514-6b90c6b11acc" />


## Tests

- Lecteur Z avec Etudiant1 — [résultat observé]
- RDP avec un membre de Students — [résultat observé]
- RDP avec un compte hors de Students — [résultat observé]
