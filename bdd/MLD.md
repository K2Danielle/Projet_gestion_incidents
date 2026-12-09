# MLD · TD2 Gestion des incidents

Clé primaire en **gras**, clé étrangère précédée de `#`, `*` = obligatoire (NOT NULL).

- categorie(**id_categorie** INT, libelle VARCHAR(30)\* unique)
- utilisateur(**id_utilisateur** INT, nom VARCHAR(50)\*, prenom VARCHAR(50)\*, telephone VARCHAR(20), email VARCHAR(100)\* unique, #id_categorie INT\*)
- ordinateur(**num_serie** VARCHAR(20), nom VARCHAR(30)\* unique, description VARCHAR(255))
- utilisation(**#id_utilisateur** INT\*, **#num_serie** VARCHAR(20)\*)
- type_incident(**id_type** INT, libelle VARCHAR(50)\* unique, repertorie BOOLEAN\*, date_proposition DATE, #id_proposeur INT)
- incident(**id_incident** INT, date_incident DATE\*, description VARCHAR(255), #num_serie VARCHAR(20)\*, #id_utilisateur INT\*)
- classement(**#id_incident** INT\*, **#id_type** INT\*)

`date_proposition` et `#id_proposeur` viennent de la règle RG10, un choix de cette correction : elles sont facultatives, car les types d'origine n'ont pas d'auteur. Voir `MCD.md`.

Le script `td2.sql` crée ces 7 tables dans cet ordre : d'abord celles sans clé étrangère, puis celles qui les référencent.
