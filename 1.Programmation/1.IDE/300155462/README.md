# TP1 — Git et environnement de développement

**Zakaria Mamssi — 300155462 — INF1084**

## État du travail

Dépôt récupéré et configuration Git locale effectuée. Le README est présent sur la branche GitHub `travaux-300155462-tp1-5`. Git `2.56.0.windows.4` et Visual Studio Code portable `1.149.0` pour Windows x64 ont été vérifiés le 7 décembre. Le dépôt distant a été vérifié par HTTPS. L’authentification SSH reste à valider avec une clé enregistrée sur GitHub.

## Objectif

Utiliser Git pour récupérer le dépôt du cours, créer mon dossier, enregistrer les modifications et les envoyer sur GitHub. Configurer ensuite une connexion SSH et Visual Studio Code.

## Manipulations réalisées le 17 novembre 2026

Git disponible : `2.56.0.windows.4`. Le dépôt est placé dans `Developer/INF1084-202-26A-06`.

```powershell
git -c http.sslBackend=openssl clone --filter=blob:none https://github.com/CollegeBoreal/INF1084-202-26A-06.git Developer/INF1084-202-26A-06
```

Le téléchargement a réussi, mais l'extraction initiale a échoué : un dossier d'un autre participant contient une espace finale, incompatible avec Windows. Une extraction sélective a permis de récupérer les consignes et de travailler seulement dans mon dossier. Aucun dossier d'un autre étudiant n'a été modifié.

```powershell
git config http.sslBackend openssl
git config user.name "Zakaria Mamssi"
git config user.email "300155462@monboreal.ca"
git switch -c travaux-300155462-tp1-5
```

La configuration est limitée à ce dépôt. Le moteur TLS OpenSSL résout l'erreur Schannel rencontrée sans désactiver la vérification des certificats.

## Configuration SSH

Générer une clé Ed25519 si aucune clé dédiée n’existe. Dans GitHub, ajouter le contenu du fichier `.pub` dans **Settings → SSH and GPG keys**. Vérifier l’empreinte officielle de l’hôte à la première connexion. Le message GitHub doit identifier le bon compte. Configurer ensuite l’URL SSH du dépôt.

```powershell
ssh-keygen -t ed25519 -C "300155462@monboreal.ca"
ssh -T git@github.com
git remote set-url origin git@github.com:CollegeBoreal/INF1084-202-26A-06.git
git remote -v
```

## Vérification GitHub du 1er décembre 2026

La branche distante contient le commit [`c5b6278`](https://github.com/CollegeBoreal/INF1084-202-26A-06/commit/c5b6278d3f6a2f8bf19c6cd9f33384306a4fa7da) et le fichier `1.Programmation/1.IDE/300155462/README.md`.

## Repères

`git add` prépare les modifications, `git commit` enregistre une version locale, `git pull` récupère et intègre le travail distant, et `git push` envoie les commits. Une clé privée ne doit jamais figurer dans ce dépôt.

[Consignes du TP](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/1.Programmation/1.IDE/README.md) · [Vérification SSH](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection) · [Empreintes GitHub](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/githubs-ssh-key-fingerprints)
