# Projet gestion des incidents

Base de données de gestion des incidents du parc informatique du Campus Horizon (BTS SIO).
Ce dépôt sert d'exemple pour la séance « Git et GitHub : travailler à plusieurs sur un dépôt ».

## Binôme

- Membre A : Prénom Nom
- Membre B : Prénom Nom

## Contenu

```
bdd/
├── td2.sql        création de la base db_incidents et jeu d'essai
├── requetes.sql   les 5 besoins, corrigés
├── MCD.md         règles de gestion et MCD
├── MCD.svg        schéma du MCD
└── MLD.md         MLD du TD2
```

## Charger la base du TD2

Cloner le dépôt dans `C:\projets`, puis dans le client mysql :

```sql
SOURCE C:/projets/Projet_gestion_incidents/bdd/td2.sql;
```

Vérifier :

```sql
USE db_incidents;
SHOW TABLES;   -- 7 tables
```

## Règle de travail

Synchroniser avant de commencer, puis Commit et Synchroniser quand on a fini.
Un commit = une modification cohérente, avec un message clair.
