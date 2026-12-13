
oki maintenat fais le readme comme le derniere readme qui contient des photos dans lab nested
Réfléchi pendant 42s

C'est fait ! ✅ J'ai préparé ton README du projet 7 – DNS et DHCP dans Active Directory, comme celui du laboratoire Nested Hyper-V, avec tes 10 véritables captures d'écran intégrées directement sous les explications.
📄 Version avec les images directement visibles

Télécharger le README Projet 7 (HTML)⁠
Ouvre-le dans ton navigateur pour voir le texte et toutes les captures, puis copier-coller le contenu.
📦 Version pour GitHub

Télécharger le README Projet 7 (ZIP)⁠
Contient le README.md et le dossier des captures d'écran.
Contenu du README

    Architecture de ton laboratoire personnalisé.

    Vérification et résolution DNS.

    Localisation du contrôleur de domaine.

    Installation et autorisation du serveur DHCP.

    Configuration de la plage DHCP.

    Attribution automatique de l'adresse IP.

    Vérification des baux DHCP.

    Intégration de CLIENT01 au domaine.

    Enregistrement DNS dynamique.

    Conclusion du laboratoire.

J'ai rédigé les explications à la première personne, comme dans ton précédent README, avec tes commandes PowerShell et tes résultats réels. Les exercices non réalisés sont également signalés.

Je te conseille la version HTML pour copier-coller : les photos sont déjà intégrées, pas seulement des liens vers les images.
README_Projet7.htmlHTML
mais quand je copie et coller je trouve juste le texte ya pas des images

Le problème vient du copier-coller : certaines plateformes récupèrent uniquement le texte et ignorent les images intégrées dans le fichier HTML.

Je peux te proposer une autre solution pour conserver toutes tes véritables captures d'écran.

Tu veux coller ton README où exactement ?

    GitHub

    Microsoft Word

    Moodle

    OneNote

    Une autre plateforme

Dis-moi laquelle. Je vais adapter ton README du projet 7 pour que le texte et les captures d'écran s'affichent ensemble, comme dans ton laboratoire Nested Hyper-V.
Pièce jointe utilisateur
ici

Ah d'accord, tu veux le mettre directement dans GitHub, dans ton dossier 7.DNS/300159463/README.MD.

Je vois aussi que tu as déjà un dossier images à gauche. C'est très bien.

Le problème est que tu as copié le texte depuis la version HTML, alors que GitHub utilise le format Markdown pour afficher les captures d'écran.
Voici comment faire

    Reste sur la page GitHub que tu viens de me montrer.

    Clique dans la zone de texte.

    Fais Ctrl + A pour sélectionner tout le contenu du README.

    Remplace-le par le contenu du fichier Markdown, et non celui du fichier HTML.

    Clique sur Preview pour vérifier que les images apparaissent.

    Clique sur Commit changes pour enregistrer.

Voici les fichiers à utiliser

    README.md à copier dans GitHub⁠

    Dossier ZIP contenant les 10 captures et le README⁠

Attention : mon README utilise un dossier nommé captures, alors que ton dossier GitHub s'appelle images.

Pour que les photos apparaissent, décompresse le ZIP et téléverse le dossier captures dans ton dossier 300159463.

Tu dois obtenir cette structure :

 7.DNS

 300159463

 README.MD

 captures
01-1.png
02-1.png
03-1.png
04-1.png
05-1.png
06-1.png
07-1.png
08-1.png
08-2.png
09-1.png

Je n'ai pas encore vérifié le contenu de ton dossier images sur GitHub.

Clique sur la petite flèche à gauche du dossier images et envoie-moi une capture. Si tes photos sont déjà dedans, on pourra simplement adapter les chemins du README sans téléverser les images une deuxième fois.
README.mdDocument
Projet 7 – DNS et DHCP dans Active Directory

INF1084 – Collège Boréal | Étudiant : 300159463

Objectif : comprendre le rôle du DNS dans Active Directory et automatiser la configuration réseau de CLIENT01 avec DHCP.
Architecture
Élément	Configuration
Serveur parent	SRV300159463 – 10.7.237.224
Réseau privé	172.16.23.0/24
Passerelle NAT	172.16.23.1
Contrôleur de domaine / DNS / DHCP	DC300159463 – 172.16.23.10
Domaine	DC300159463.local
Client	CLIENT01 – 172.16.23.100 (DHCP)
Plage DHCP	172.16.23.100 à 172.16.23.200
1. Vérification de la configuration DNS

Sur CLIENT01, j’ai vérifié la configuration statique initiale. Le DNS pointe vers le contrôleur de domaine (172.16.23.10).
ipconfig /all

Configuration initiale de CLIENT01
2. Résolution DNS du domaine

La résolution du domaine retourne 172.16.23.10. Le DNS interne fonctionne.
Resolve-DnsName DC300159463.local

Résolution du domaine
3. Localisation du contrôleur de domaine

La commande retourne le contrôleur de domaine et son adresse 172.16.23.10. Les indicateurs LDAP et KDC sont présents.
nltest /dsgetdc:DC300159463.local

Localisation réussie du contrôleur
4. Installation du rôle DHCP

Sur DC300159463, j’ai installé le rôle DHCP et ses outils. Le résultat Success est True.
Install-WindowsFeature DHCP -IncludeManagementTools

Installation réussie de DHCP
5. Autorisation et configuration DHCP

J’ai autorisé le serveur DHCP dans Active Directory, créé la plage LAB et configuré les options réseau. La plage est active, de 172.16.23.100 à 172.16.23.200, avec une durée de bail de huit jours.
Add-DhcpServerInDC
Add-DhcpServerv4Scope -Name LAB -StartRange 172.16.23.100 -EndRange 172.16.23.200 -SubnetMask 255.255.255.0
Set-DhcpServerv4OptionValue -Router 172.16.23.1 -DnsServer 172.16.23.10 -DnsDomain DC300159463.local
Get-DhcpServerv4Scope

Plage DHCP active et options configurées
6. Attribution automatique sur CLIENT01

J’ai activé DHCP sur la carte Ethernet et renouvelé l’adresse. CLIENT01 a reçu 172.16.23.100, le masque 255.255.255.0 et la passerelle 172.16.23.1. Le DNS et le serveur DHCP sont à 172.16.23.10.
Set-NetIPInterface -InterfaceAlias Ethernet -AddressFamily IPv4 -Dhcp Enabled
Set-DnsClientServerAddress -InterfaceAlias Ethernet -ResetServerAddresses
ipconfig /renew
ipconfig /all

Adresse automatique reçue
7. Vérification des baux et du DNS

Sur le contrôleur de domaine, le bail de CLIENT01 est actif. La zone DNS contient les enregistrements SRV de LDAP et Kerberos. CLIENT01 n’apparaissait pas encore dans la zone.
Get-DhcpServerv4Lease -ScopeId 172.16.23.0
Get-DnsServerResourceRecord -ZoneName DC300159463.local

Bail actif et enregistrements DNS
8. Intégration de CLIENT01 au domaine

La vérification initiale a retourné False. J’ai donc joint CLIENT01 au domaine avec les identifiants de l’administrateur du domaine. Après redémarrage, le résultat True confirme l’intégration.
(Get-WmiObject Win32_ComputerSystem).PartOfDomain
Add-Computer -DomainName DC300159463.local -Credential Administrator@DC300159463.local -Restart
# Après redémarrage :
(Get-WmiObject Win32_ComputerSystem).PartOfDomain

Avant intégration : False

Après intégration : True
9. Vérification finale du DNS dynamique

Après l’intégration, j’ai demandé l’enregistrement DNS sur CLIENT01, puis vérifié la zone sur le serveur. L’enregistrement A de CLIENT01 apparaît avec l’adresse 172.16.23.100 et un TTL de 20 minutes.
# Sur CLIENT01
ipconfig /registerdns
# Sur DC300159463
Get-DnsServerResourceRecord -ZoneName DC300159463.local -Name CLIENT01

Enregistrement DNS dynamique réussi
Conclusion

Active Directory utilise DNS pour localiser les contrôleurs de domaine et les services LDAP et Kerberos. DHCP distribue automatiquement les adresses IP, le masque, la passerelle et le DNS, ce qui réduit les erreurs de configuration. Un DNS public ne connaît pas la zone privée du domaine. Le client a reçu un bail DHCP, rejoint le domaine et enregistré son adresse dans DNS.
Limites du laboratoire

Version courte : la démonstration de panne DNS avec 8.8.8.8, la requête SRV dédiée depuis le client et le test final de libération/renouvellement du bail n’ont pas été documentés comme réalisés. L’intégration au domaine a été effectuée manuellement avec Add-Computer, et non automatiquement par DHCP. Les commandes présentées décrivent la procédure utilisée ou sa forme explicite ; les captures montrent les résultats réellement obtenus.


