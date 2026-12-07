# TP3 — Domaine Active Directory

**Zakaria Mamssi — 300155462 — INF1084**

## État

L’assistant AD DS a confirmé la promotion de `SRV01` dans le domaine `dc300155462.local`. Le 7 décembre, le serveur parent a interrogé le DNS à `172.16.10.10`. L’enregistrement SRV LDAP a renvoyé `srv300155462.dc300155462.local` sur le port annoncé `389`. La connexion administrateur à la VM est à rétablir pour valider la forêt, les services et les partages depuis Windows.

## Vérification de l’annuaire depuis le serveur parent

Le 7 décembre, une requête LDAP de lecture sur `RootDSE` a retourné le même contexte pour le domaine courant et la racine de la forêt, `DC=dc300155462,DC=local`. Le contrôleur s’identifie avec le nom `SRV300155462.dc300155462.local`. Les niveaux fonctionnels du domaine et de la forêt valent `7`, ce qui correspond à Windows Server 2016. Les partages `SYSVOL` et `NETLOGON` restent à contrôler avec une session autorisée.

![Réponse de RootDSE avec le domaine, la racine de forêt et les niveaux fonctionnels](images/ldap-rootdse.jpg)

[Commande de vérification depuis le serveur parent](../../4.Services/300155462/verifier-depuis-hote.ps1)

## Environnement observé

La VM Hyper-V `SRV01`, hébergée dans mon serveur attribué, utilise Windows Server 2022. Son nom Windows initial est `TEMPLATE_VM`. Au premier contrôle, AD-Domain-Services n'était pas installé et la carte Ethernet, index 6, avait une adresse automatique `169.254.252.73`.

Le réseau de laboratoire préparé est `172.16.10.0/24`, avec passerelle `172.16.10.1` et adresse prévue du contrôleur `172.16.10.10`.

## Commandes lancées

```powershell
hostname
whoami
Get-NetIPConfiguration
Get-WindowsFeature AD-Domain-Services
New-NetIPAddress -InterfaceIndex 6 -IPAddress 172.16.10.10 -PrefixLength 24 -DefaultGateway 172.16.10.1
Install-WindowsFeature AD-Domain-Services -IncludeManagementTools
```

L’installation du rôle a retourné `Success: True`, `Restart Needed: No` et `Exit Code: Success`. La forêt et le DNS ont été configurés lors de la promotion décrite ci-dessous.

![Installation du rôle AD DS réussie](images/installation-ad.png)

## Configuration de la forêt sur SRV01

Le 1er décembre, le Gestionnaire de serveur indique que `SRV01` porte déjà le nom Windows `SRV300155462`. Son interface Ethernet utilise `172.16.10.10`, le rôle AD DS apparaît dans le menu et le serveur appartient encore à `WORKGROUP`.

![Nom du serveur, groupe de travail, adresse Ethernet et rôle AD DS](images/serveur-local.jpg)

L’assistant de configuration désigne `SRV300155462` comme premier contrôleur de la nouvelle forêt `dc300155462.local`. Le nom NetBIOS proposé est `DC300155462`. Le domaine et la forêt utilisent le niveau fonctionnel Windows Server 2016. Le serveur DNS et le catalogue global sont sélectionnés. L’assistant signale l’absence de zone parente pour la délégation DNS.

![Récapitulatif de la forêt, du domaine, du DNS et du catalogue global](images/options-foret.jpg)

![Contrôles préalables réussis sur SRV300155462 avant installation](images/prerequis-foret.jpg)

Pendant la promotion, l’assistant a affiché « Waiting for DNS installation to finish ».

![Installation du service DNS pendant la promotion de SRV01](images/promotion-dns.jpg)

À la fin de l’installation, l’onglet **Results** confirme que `SRV300155462` a été configuré comme contrôleur de domaine. Windows a ensuite annoncé le redémarrage automatique.

![Confirmation de la promotion par l’assistant Active Directory](images/promotion-reussie.jpg)

Après rétablissement de l’accès, [verification.ps1](verification.ps1) permet de relever le nom du domaine, celui de la forêt, les services démarrés et la présence des partages `SYSVOL` et `NETLOGON`.

[Consigne](https://github.com/CollegeBoreal/INF1084-202-26A-06/blob/main/3.Domaines/README.md)
