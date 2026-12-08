# TP05 — Objets Active Directory

**Nom** — Yamna Cherif  
**Matricule** — 300160862  
**Domaine** — DC300160862.local

## Partage et groupe Students

Le partage `SharedResources` pointe vers `C:\SharedResources`.
Le groupe `Students` a le contrôle total sur le partage et contient
les comptes `Etudiant1` et `Etudiant2`.

![Partage et membres du groupe Students](images/01-partage-students.png)

## Stratégie de groupe

La GPO `MapSharedFolder` est liée à l’OU `Students` et son lien est actif.

![Lien de la GPO sur l’OU Students](images/02-gpo-students.png)

## Tests

- Lecteur Z avec Etudiant1 — [résultat observé]
- RDP avec un membre de Students — [résultat observé]
- RDP avec un compte hors de Students — [résultat observé]
