Laboratoire 3 — Domaines Active Directory
Numéro étudiant : 300151863
Système : Windows Server 2022 Datacenter
Objectif
Installer et configurer un contrôleur de domaine Active Directory avec PowerShell, puis vérifier le domaine, la forêt et le service DNS.
1. Renommage du serveur
Le serveur VM01, accessible à l’adresse 10.7.237.207, a été renommé à l’aide de la commande suivante :
Rename-Computer -NewName "SRV300151863" -Restart
Après le redémarrage, le nom du serveur a été vérifié :
hostname
Résultat : SRV300151863.
2. Vérification du rôle AD DS
Le rôle Active Directory Domain Services était déjà installé sur le serveur. Son installation a été confirmée avec :
Get-WindowsFeature AD-Domain-Services
![Installation AD DS](images/01-serveur-ad-ds.png)
 
3. Création du domaine et de la forêt
La commande suivante a permis de créer une nouvelle forêt Active Directory avec DNS intégré :
Install-ADDSForest -DomainName "DC300151863.local" -DomainNetbiosName "DC300151863" -InstallDns:$true -SafeModeAdministratorPassword (Read-Host "Entrez le mot de passe DSRM" -AsSecureString) -Force
Le mot de passe DSRM a été saisi de manière sécurisée. Il sert au mode de restauration d’Active Directory et n’est pas publié dans cette documentation.
4. Vérification du domaine et de la forêt
Après la promotion du serveur, les commandes suivantes ont été exécutées :
Get-ADDomain
Get-ADForest
Vérification du domaine
![Get-ADDomain](images/02-get-addomain.png)
 
Vérification de la forêt
![Get-ADForest](images/03-get-adforest.png)
 
Les résultats confirment les informations suivantes :
Élément	Résultat
Serveur	SRV300151863
Adresse IP principale	10.7.237.207
Domaine	DC300151863.local
Nom NetBIOS	DC300151863
Forêt	DC300151863.local
Catalogue global	SRV300151863.DC300151863.local
Niveau fonctionnel du domaine et de la forêt	Windows Server 2016


5. Vérification du DNS
Get-WindowsFeature DNS
Get-Service DNS
Get-DnsServerZone
Resolve-DnsName SRV300151863.DC300151863.local
Le rôle DNS est installé et le service est en cours d’exécution (Running). Les zones DC300151863.local et _msdcs.DC300151863.local sont intégrées à Active Directory.

La résolution du nom du serveur retourne son adresse principale 10.7.237.207, ainsi que deux adresses automatiques supplémentaires (169.254.73.139 et 169.254.45.188). Ces enregistrements restent à vérifier avant l’intégration de machines clientes au domaine.
6. Diagnostic du contrôleur de domaine
dcdiag /test:Advertising /test:Services /test:NetLogons
Test	Résultat
Connectivity	Passed
Advertising	Passed
Services	Passed
NetLogons	Passed


Conclusion
Le serveur a été configuré comme contrôleur de domaine Active Directory. La création du domaine et de la forêt DC300151863.local a été confirmée par PowerShell. Le service DNS est opérationnel et les tests de diagnostic exécutés sont réussis. Les enregistrements DNS supplémentaires devront être vérifiés avant les prochains laboratoires.