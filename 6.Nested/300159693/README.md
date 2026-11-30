# RAPPORT FINAL – INF1084
## Configuration de la virtualisation imbriquée (Nested Virtualization) avec Hyper-V

**Étudiant :** Mekaouche Mazigh  
**Cours :** INF1084 – Administration Windows  
**Environnement :** Windows Server 2022 Datacenter  
**Technologie :** Hyper-V  
**Date :** 30 novembre 2026

---

### 1. Introduction

Dans le cadre du cours INF1084 – Administration Windows, ce travail consiste à mettre en place et à tester la virtualisation imbriquée (Nested Virtualization) à l'aide de Hyper-V.

La virtualisation imbriquée permet d'exécuter un hyperviseur à l'intérieur d'une machine virtuelle. Elle permet donc de créer et de gérer d'autres machines virtuelles depuis un système Windows Server déjà virtualisé.

### 2. Objectifs du travail

Les objectifs principaux sont :

- Comprendre le fonctionnement de la virtualisation imbriquée.
- Utiliser Hyper-V pour gérer les machines virtuelles.
- Configurer l'environnement Windows Server 2022.
- Vérifier la possibilité de créer une machine virtuelle à l'intérieur d'un environnement virtualisé.
- Utiliser PowerShell pour administrer Hyper-V.

### 3. Environnement de travail

Le travail a été réalisé avec les éléments suivants :

| Élément | Configuration |
|---|---|
| Système d'exploitation | Windows Server 2022 Datacenter |
| Hyperviseur | Hyper-V |
| Domaine Active Directory | DC300159693.local |
| Nom NetBIOS | DC300159693 |
| Contrôleur de domaine | SRV300159693 |
| Machine virtuelle de test | TEST-HYPERV |
| Génération de la VM | Génération 2 |
| Mémoire de démarrage | 1 Go |

### 4. Réalisation du travail

**Étape 1 : Vérification de l'environnement**

Nous avons commencé par vérifier l'environnement Windows Server 2022 et la présence des outils nécessaires à l'administration Hyper-V.

Nous avons conservé la configuration Active Directory existante, sans recréer la forêt ni modifier le domaine.

**Étape 2 : Configuration de la virtualisation imbriquée**

La virtualisation imbriquée permet d'exposer les extensions de virtualisation matérielle à une machine virtuelle afin qu'elle puisse elle-même utiliser Hyper-V.

La commande PowerShell utilisée pour exposer ces extensions est :

```powershell
Set-VMProcessor -VMName "NOM-DE-LA-VM" -ExposeVirtualizationExtensions $true
```

Cette commande doit être exécutée depuis l'hyperviseur externe, lorsque la machine virtuelle concernée est arrêtée.

**Étape 3 : Création d'une machine virtuelle de test**

Nous avons utilisé PowerShell pour créer une machine virtuelle nommée TEST-HYPERV.

Commande exécutée :

```powershell
New-VM -Name TEST-HYPERV -Generation 2 -MemoryStartupBytes 1GB
```

La création de la machine virtuelle s'est effectuée avec succès.

La machine virtuelle a été créée en génération 2 avec une mémoire de démarrage de 1 Go.

**Étape 4 : Vérification de la machine virtuelle**

Nous avons utilisé les commandes suivantes :

```powershell
Get-VM
```

Cette commande permet de consulter la liste des machines virtuelles.

```powershell
Get-VM -Name TEST-HYPERV
```

Cette commande permet de vérifier les informations de la machine virtuelle de test.

**Étape 5 : Suppression de la machine virtuelle de test**

Après les vérifications, nous avons supprimé la machine virtuelle temporaire avec la commande :

```powershell
Remove-VM -Name TEST-HYPERV -Force
```

Cette opération permet de nettoyer l'environnement après le test.

### 5. Résultats obtenus

Les résultats du travail sont les suivants :

- L'environnement Windows Server 2022 a été utilisé pour les opérations.
- La configuration Active Directory existante a été conservée.
- La création de la machine virtuelle TEST-HYPERV a réussi.
- La machine virtuelle a été créée en génération 2 avec 1 Go de mémoire.
- Les commandes PowerShell ont permis de gérer et de vérifier la machine virtuelle.
- La machine virtuelle temporaire a ensuite été supprimée.

### 6. Difficultés rencontrées

Pendant le travail, une difficulté est apparue lors de l'arrêt de la machine virtuelle DC300159693.

Le message affiché indiquait que le service d'intégration Shutdown n'était pas disponible.

Hyper-V proposait alors d'effectuer un arrêt forcé de la machine virtuelle.

Cette situation nous a permis de comprendre la différence entre un arrêt normal du système invité et un arrêt forcé effectué depuis l'hyperviseur.

### 7. Conclusion

Ce travail nous a permis de découvrir et de pratiquer la virtualisation imbriquée avec Hyper-V dans un environnement Windows Server 2022.

Nous avons appris à utiliser PowerShell pour créer, consulter, configurer et supprimer des machines virtuelles.

La création de la machine virtuelle TEST-HYPERV a été réalisée avec succès. Cette expérience nous a permis de mieux comprendre le fonctionnement de Hyper-V et l'administration des environnements virtualisés.

La virtualisation imbriquée constitue une technologie importante pour les laboratoires informatiques, les environnements de test et l'apprentissage de l'administration des serveurs Windows.

**Fin du rapport.**
