INF1084 – Architecture Active Directory avec Hyper-V

Étudiant : Youcef Laziz

Matricule : 300160424

Cours : Administration Windows

Environnement : Windows Server 2022, Hyper-V et PowerShell

1. Introduction
   
Le but de ce laboratoire est de mettre en place une infrastructure indépendante avec un réseau privé, un contrôleur de domaine Active Directory et une machine cliente. Chaque machine est configurée selon le plan d’adressage attribué.

2. Plan d’adressage
   
Élément    	Configuration
Serveur parent:
	SRV300160424 (SRV28),
IP du serveur parent:
	10.7.237.229,
Commutateur interne:
	LAB,
Réseau privé:
	172.16.28.0/24,
Passerelle NAT:
	172.16.28.1,
Contrôleur de domaine:
    DC300160424 — 172.16.28.10,
Domaine AD DS:
	DC300160424.local,
Nom NetBIOS:
   AD300160424,
Client:
   CLIENT01 — 172.16.28.20,
DNS du DC et du client:
    172.16.28.10,

Les adresses de l’exemple du professeur ont été adaptées au réseau 28.

 3. Exercices 2 et 3 – Réseau privé et NAT
    
Sur le serveur parent, j’ai créé un commutateur interne LAB et une passerelle NAT pour le réseau privé.
New-VMSwitch -Name LAB -SwitchType Internal
New-NetIPAddress -IPAddress 172.16.28.1 -PrefixLength 24 -InterfaceAlias "vEthernet (LAB)"
New-NetNat -Name LABNAT -InternalIPInterfaceAddressPrefix 172.16.28.0/24

 <img width="943" height="472" alt="image" src="https://github.com/user-attachments/assets/8c94396f-dfa3-42fe-b76d-5b0d0060270e" />

Figure 1 — Vérification du commutateur LAB et du NAT actif.

<img width="886" height="473" alt="image" src="https://github.com/user-attachments/assets/4b534628-9a34-49f1-bfab-afdb71cecee2" />

Figure 2 — Vérification de la passerelle 172.16.28.1/24.

 4. Exercice 4 – Contrôleur de domaine

J’ai créé la VM DC300160424 avec 4 Go de RAM et un disque virtuel de 60 Go, puis installé Windows Server 2022. J’ai configuré son adresse IP statique et son DNS.
New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 172.16.28.10 -PrefixLength 24 -DefaultGateway 172.16.28.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 172.16.28.10

 <img width="916" height="472" alt="image" src="https://github.com/user-attachments/assets/17919082-061e-4ac4-8b54-9269b3635ea7" />

Figure 3 — Configuration IP du contrôleur de domaine.

5. Exercice 5 – Installation du rôle AD DS

Install-WindowsFeature AD-Domain-Services -IncludeManagementTools

<img width="963" height="473" alt="image" src="https://github.com/user-attachments/assets/effb7235-5d85-454a-bc46-02516d4fed81" />

Figure 4 — Installation du rôle AD DS réussie (Success : True).

 6. Exercice 6 – Création de la forêt
    
J’ai créé la forêt DC300160424.local avec le nom NetBIOS AD300160424. Après le redémarrage, j’ai vérifié le domaine et les services.
Install-ADDSForest -DomainName "DC300160424.local" -DomainNetbiosName "AD300160424"
Get-ADDomain
Get-Service NTDS,DNS,ADWS,Netlogon,KDC

 <img width="895" height="472" alt="image" src="https://github.com/user-attachments/assets/7accdcc6-78c7-4798-a35f-d5cbdf6dd060" />

Figure 5 — Informations de la forêt et du domaine.

 <img width="990" height="339" alt="image" src="https://github.com/user-attachments/assets/b7d4fdc9-a9ca-47cd-b9f4-f7d20f9c5905" />

Figure 6 — Les cinq services sont en cours d’exécution (Running).

 7. Exercice 7 – Structure Active Directory
    
J’ai créé une OU principale et quatre sous-OU pour organiser les objets Active Directory.
New-ADOrganizationalUnit -Name "OU300160424"
New-ADOrganizationalUnit -Name "Students" `
  -Path "OU=OU300160424,DC=DC300160424,DC=local"
New-ADOrganizationalUnit -Name "Groups" `
  -Path "OU=OU300160424,DC=DC300160424,DC=local"
New-ADOrganizationalUnit -Name "Workstations" `
  -Path "OU=OU300160424,DC=DC300160424,DC=local"
New-ADOrganizationalUnit -Name "Servers" `
  -Path "OU=OU300160424,DC=DC300160424,DC=local"

 <img width="948" height="472" alt="image" src="https://github.com/user-attachments/assets/010f0f03-4b62-4ff2-adae-5b75befd2b7a" />

Figure 7 — Les quatre sous-OU dans Active Directory Users and Computers.

 8. Exercice 8 – Création et configuration du client
    
J’ai créé CLIENT01 sur le commutateur LAB. Le disque C: a été utilisé car D: ne disposait pas d’espace libre. Windows Server 2022 a été installé comme système membre.
New-VM -Name CLIENT01 -Generation 2 -MemoryStartupBytes 4GB -NewVHDPath "C:\VMs\CLIENT01.vhdx" -NewVHDSizeBytes 60GB -SwitchName LAB

 <img width="900" height="473" alt="image" src="https://github.com/user-attachments/assets/f658285d-c087-4795-a176-9352939ff305" />

Figure 8 — Création de la machine virtuelle CLIENT01.

New-NetIPAddress -InterfaceAlias "Ethernet" -IPAddress 172.16.28.20 -PrefixLength 24 -DefaultGateway 172.16.28.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses 172.16.28.10

 <img width="970" height="472" alt="image" src="https://github.com/user-attachments/assets/a977943d-8581-42bd-95c3-5a5b77612d5f" />

Figure 9 — Configuration IP et DNS du client.

 9. Exercice 9 – Intégration au domaine
     
Avant de joindre le domaine, j’ai vérifié la communication avec le DC et la résolution DNS.
hostname
ping 172.16.28.10
nslookup DC300160424.local

 <img width="979" height="472" alt="image" src="https://github.com/user-attachments/assets/0a38d5fe-458b-4ef1-a77b-5b7bfbee961f" />

Figure 10 — Ping réussi sans perte et résolution DNS après un délai initial.

Add-Computer -DomainName DC300160424.local -Credential AD300160424\Administrator -Restart
Get-ComputerInfo | Select-Object CsName,CsDomain,CsPartOfDomain

 <img width="983" height="472" alt="image" src="https://github.com/user-attachments/assets/483c8bc6-c2e9-410d-999c-1796cfd033c1" />

Figure 11 — CLIENT01 appartient au domaine (CsPartOfDomain : True).

10. Conclusion

Dans ce laboratoire, j’ai configuré un réseau privé Hyper-V, installé Active Directory et créé les unités d’organisation demandées. J’ai ensuite configuré CLIENT01 et joint le domaine. Les vérifications montrent que le client communique avec le contrôleur de domaine et appartient au domaine DC300160424.local.

