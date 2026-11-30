# 🌐 Pourquoi DNS et DHCP sont indispensables à Active Directory

## 🎯 Objectif

Comprendre pourquoi **Active Directory dépend entièrement du DNS** et pourquoi **DHCP simplifie énormément l'administration des postes clients**.

À la fin de ce laboratoire, vous serez capable de :

- ✅ Expliquer le rôle du DNS dans Active Directory
- ✅ Comprendre les conséquences d'un DNS mal configuré
- ✅ Installer et configurer un serveur DHCP
- ✅ Distribuer automatiquement les paramètres réseau aux clients
- ✅ Vérifier l'enregistrement dynamique DNS
- ✅ Joindre automatiquement des clients au domaine

---

# 🏗️ Architecture du laboratoire

Chaque étudiant possède :

```text
172.16.#️⃣.0/24
```

| Élément | Configuration |
|----------|----------|
| 🖥️ Serveur parent | SRV🆔 |
| 🌐 Réseau privé | 172.16.#️⃣.0/24 |
| 🚪 Passerelle NAT | 172.16.#️⃣.1 |
| 🏢 Contrôleur de domaine | DC🆔 |
| 📍 IP DC | 172.16.#️⃣.10 |
| 💻 Client | CLIENT01 |
| 📍 IP Client | 172.16.#️⃣.20 |
| 🌲 Domaine | DC🆔.local |

---

# 🤔 Pourquoi Active Directory a besoin du DNS ?

Lorsqu'un utilisateur ouvre une session dans Active Directory, le client doit trouver :

- 🌲 Le contrôleur de domaine
- 🔑 Le service Kerberos
- 📂 Le service LDAP
- 📜 Les stratégies de groupe (GPO)
- 👥 Les ressources du domaine

Pour cela, Windows utilise le DNS.

---

## Sans DNS

Le client ne sait pas où se trouve :

```text
DC300151722.local
```

Par conséquent :

❌ Impossible de joindre le domaine

❌ Impossible d'ouvrir une session

❌ Impossible d'appliquer les GPO

❌ Impossible d'accéder aux ressources réseau

---

## Avec DNS

Le client demande :

```text
Où se trouve le domaine DC300151722.local ?
```

Le DNS répond :

```text
DC300151722.local
172.16.17.10
```

Le client contacte alors le contrôleur de domaine.

---

# 🔍 Les enregistrements SRV

Le DNS Active Directory contient des enregistrements spéciaux :

```text
_ldap._tcp.dc._msdcs
```

Ces enregistrements permettent aux clients de trouver automatiquement :

- ✅ LDAP
- ✅ Kerberos
- ✅ Les contrôleurs de domaine

---

# 🧪 Exercice 1 - Vérifier la configuration DNS du client

Sur CLIENT01 :

```powershell
ipconfig /all
```

Vérifier :

```text
DNS Servers . . . . . :
172.16.#️⃣.10
```

---

# 🧪 Exercice 2 - Vérifier la résolution DNS

Depuis CLIENT01 :

```powershell
Resolve-DnsName DC🆔.local
```

Résultat attendu :

```text
Name      : DC300151722.local
IPAddress : 172.16.17.10
```

---

# 🧪 Exercice 3 - Vérifier les enregistrements Active Directory

```powershell
Resolve-DnsName `
    _ldap._tcp.dc._msdcs.DC300151722.local `
    -Type SRV
```

Questions :

1. Quel serveur est retourné ?
2. Pourquoi cet enregistrement est-il nécessaire ?
3. Que se passerait-il s'il était absent ?

---

# 🧪 Exercice 4 - Localiser un contrôleur de domaine

```powershell
nltest /dsgetdc:DC300151722.local
```

Résultat attendu :

```text
DC: \\DC300151722.local
Address: \\172.16.17.10
```

---

# 💥 Démonstration : Casser DNS

Modifier temporairement le DNS du client :

```text
8.8.8.8
```

Tester :

```powershell
Resolve-DnsName DC300151722.local
```

Puis :

```powershell
nltest /dsgetdc:DC300151722.local
```

Questions :

1. Pourquoi la recherche échoue-t-elle ?
2. Pourquoi Google DNS ne connaît-il pas votre domaine ?
3. Quel service AD dépend du DNS ?

---

# ✅ Réparer DNS

Réinstaller :

```text
172.16.#️⃣.10
```

Puis tester :

```powershell
Resolve-DnsName DC300151722.local
```

et :

```powershell
nltest /dsgetdc:DC300151722.local
```

---

# 🚪 Pourquoi DHCP est-il important ?

Sans DHCP :

Chaque machine doit être configurée manuellement.

Exemple :

```text
Adresse IP : 172.16.17.20
Masque : 255.255.255.0
Passerelle : 172.16.17.1
DNS : 172.16.17.10
```

Pour 100 ordinateurs :

```text
100 configurations manuelles
```

---

## Risques d'une configuration manuelle

❌ Conflits d'adresses IP

❌ Mauvais DNS

❌ Mauvaise passerelle

❌ Erreurs humaines

❌ Temps perdu

---

## Avantages de DHCP

✅ Attribution automatique des adresses

✅ Attribution automatique du DNS

✅ Attribution automatique de la passerelle

✅ Administration centralisée

✅ Réduction des erreurs

---

# 🧪 Exercice 5 - Installer DHCP

Sur DC🆔 :

```powershell
Install-WindowsFeature `
    DHCP `
    -IncludeManagementTools
```

---

# 🧪 Exercice 6 - Autoriser le serveur DHCP

```powershell
Add-DhcpServerInDC `
    -DnsName DC300151722.local `
    -IPAddress 172.16.17.10
```

---

# 🧪 Exercice 7 - Créer une plage DHCP

```powershell
Add-DhcpServerv4Scope `
    -Name "LAB" `
    -StartRange 172.16.17.100 `
    -EndRange 172.16.17.200 `
    -SubnetMask 255.255.255.0
```

---

# 🧪 Exercice 8 - Configurer les options DHCP

Passerelle :

```powershell
Set-DhcpServerv4OptionValue `
    -Router 172.16.17.1
```

DNS :

```powershell
Set-DhcpServerv4OptionValue `
    -DnsServer 172.16.17.10
```

Nom de domaine :

```powershell
Set-DhcpServerv4OptionValue `
    -DnsDomain DC300151722.local
```

---

# 🧪 Exercice 9 - Activer DHCP sur CLIENT01

Activer DHCP :

```powershell
Set-NetIPInterface `
    -Dhcp Enabled
```

Puis renouveler l'adresse :

```powershell
ipconfig /renew
```

---

# 🧪 Exercice 10 - Vérifier la configuration reçue

```powershell
ipconfig /all
```

Vérifier :

```text
Adresse IP : 172.16.17.xxx
Passerelle : 172.16.17.1
DNS : 172.16.17.10
```

---

# 🧪 Exercice 11 - Vérifier les baux DHCP

Sur DC🆔 :

```powershell
Get-DhcpServerv4Lease
```

Que voyez-vous ?

- Quelle adresse a été attribuée à CLIENT01 ?
- Quel est son nom DNS ?

---

# 🧪 Exercice 12 - Vérifier les enregistrements DNS dynamiques

```powershell
Get-DnsServerResourceRecord `
    -ZoneName DC300151722.local
```

Chercher :

```text
CLIENT01
```

Questions :

1. Pourquoi apparaît-il dans DNS ?
2. Qui a créé cet enregistrement ?
3. Quel lien existe-t-il entre DHCP et DNS ?

---

# 🧪 Exercice 13 - Réinitialiser CLIENT01

Libérer l'adresse :

```powershell
ipconfig /release
```

Obtenir une nouvelle adresse :

```powershell
ipconfig /renew
```

Vérifier :

```powershell
Get-DhcpServerv4Lease
```

Le bail a-t-il changé ?

---

# 🎓 Questions de réflexion

## DNS

1. Pourquoi Active Directory dépend-il du DNS ?
2. Que contient la zone DNS du domaine ?
3. Pourquoi les enregistrements SRV sont-ils importants ?
4. Pourquoi 8.8.8.8 ne peut-il pas remplacer votre DNS Active Directory ?

---

## DHCP

1. Pourquoi DHCP simplifie-t-il l'administration réseau ?
2. Quels paramètres réseau peuvent être distribués automatiquement ?
3. Quels problèmes DHCP permet-il d'éviter ?
4. Quel est l'impact d'un mauvais DNS distribué par DHCP ?

---

# 🏆 Conclusion

Une infrastructure Microsoft moderne repose sur trois services fondamentaux :

```text
           Active Directory
                   ▲
                   │
                   │
                  DNS
                   ▲
                   │
                   │
                 DHCP
```

### 🌲 Active Directory

- Authentification
- Groupes
- Utilisateurs
- GPO

### 🌐 DNS

- Localisation des contrôleurs de domaine
- Résolution de noms
- Enregistrements SRV

### 🚪 DHCP

- Attribution automatique des adresses IP
- Distribution du DNS
- Distribution de la passerelle

---

## ✅ À retenir

Sans DNS :

```text
Active Directory ne fonctionne pas.
```

Sans DHCP :

```text
L'administration devient manuelle.
```

Avec DNS + DHCP + AD DS :

```text
Infrastructure Windows moderne complète.
```

🚀 C'est exactement le modèle utilisé dans la majorité des environnements Microsoft en entreprise.
