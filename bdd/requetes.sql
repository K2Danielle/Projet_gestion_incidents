-- TD2 · Gestion des incidents du parc informatique · Corrigé des 5 besoins
-- Prérequis : la base chargée avec td2.sql (création + jeu d'essai).
-- Sous chaque requête : le résultat attendu, puis les erreurs fréquentes avec leur message exact.

USE db_incidents;

-- =====================================================================
-- Besoin 1 · Hugo : historique du poste PC-B12-02          -> 7 lignes
-- Chemin : ordinateur -> incident -> utilisateur ; incident -> classement -> type_incident
-- =====================================================================
SELECT i.id_incident, i.date_incident, u.nom, u.prenom, t.libelle AS type_incident
FROM ordinateur o
JOIN incident i      ON i.num_serie = o.num_serie
JOIN utilisateur u   ON u.id_utilisateur = i.id_utilisateur
JOIN classement c    ON c.id_incident = i.id_incident
JOIN type_incident t ON t.id_type = c.id_type
WHERE o.nom = 'PC-B12-02'
ORDER BY i.date_incident, t.libelle;
-- 5 incidents, 7 lignes : les incidents 5 et 10 ont deux types chacun.
-- Erreur fréquente 1 : SELECT nom sans préfixe -> ERROR 1052 (23000): Column 'nom' in field list is ambiguous
--   (ordinateur et utilisateur ont toutes deux une colonne nom).
-- Erreur fréquente 2 : oubli de classement et type_incident -> 5 lignes, mais sans le type de panne demandé.

-- =====================================================================
-- Besoin 2 · Sofia : types proposés en attente + validation  -> 3 lignes
-- =====================================================================
SELECT t.id_type, t.libelle, COUNT(c.id_incident) AS nb_incidents
FROM type_incident t
LEFT JOIN classement c ON c.id_type = t.id_type
WHERE t.repertorie = FALSE
GROUP BY t.id_type, t.libelle
ORDER BY nb_incidents DESC;
-- 7 Batterie ne charge plus 3 · 8 Imprimante introuvable 2 · 9 Pas d'internet 1
-- LEFT JOIN : un type proposé jamais utilisé apparaîtrait quand même, avec 0 incident.

-- Avant
SELECT id_type, libelle, repertorie FROM type_incident WHERE id_type IN (7, 8);
UPDATE type_incident SET repertorie = TRUE WHERE id_type IN (7, 8);
-- Query OK, 2 rows affected · Rows matched: 2  Changed: 2  Warnings: 0
-- Après : repertorie = 1 pour 7 et 8 ; le type 9 reste à 0 (doublon de « Pas de connexion réseau »)
SELECT id_type, libelle, repertorie FROM type_incident WHERE id_type IN (7, 8);
-- Cet UPDATE modifie la base : relancez td2.sql pour la remettre dans son état initial.


-- Avec la règle RG10 (choix de cette correction), Sofia voit aussi qui a proposé chaque type et depuis quand.
-- LEFT JOIN utilisateur : un type sans auteur resterait dans la liste.
SELECT t.id_type, t.libelle, t.date_proposition, u.nom, u.prenom,
       COUNT(c.id_incident) AS nb_incidents
FROM type_incident t
LEFT JOIN utilisateur u ON u.id_utilisateur = t.id_proposeur
LEFT JOIN classement c  ON c.id_type = t.id_type
WHERE t.repertorie = FALSE
GROUP BY t.id_type, t.libelle, t.date_proposition, u.nom, u.prenom
ORDER BY t.date_proposition;
-- Après la validation de 7 et 8 ci-dessus : 1 ligne, 9 Pas d'internet 2026-11-03 Diallo Moussa 1.
-- Sur la base fraîchement chargée : 3 lignes, avec Rossi Paolo pour 7 (2026-09-15) et 8 (2026-10-13).

-- =====================================================================
-- Besoin 3 · Mme Ferreira : fréquence des types                -> 9 lignes
-- =====================================================================
SELECT t.libelle, COUNT(*) AS nb_incidents
FROM type_incident t
JOIN classement c ON c.id_type = t.id_type
GROUP BY t.id_type, t.libelle
ORDER BY nb_incidents DESC, t.libelle;
-- Écran noir 4 · Ne s'allume pas 4 · Batterie 3 · Lenteur 3 · Clavier 2 · Imprimante 2 · Réseau 2 · DVD 1 · Pas d'internet 1
-- Total 22 > 18 incidents : un incident à deux types compte deux fois (c'est voulu ici).

-- =====================================================================
-- Besoin 4 · Sofia : postes avec au moins 3 incidents         -> 2 lignes
-- =====================================================================
SELECT o.nom, o.description, COUNT(*) AS nb_incidents, MAX(i.date_incident) AS dernier_incident
FROM ordinateur o
JOIN incident i ON i.num_serie = o.num_serie
GROUP BY o.num_serie, o.nom, o.description
HAVING COUNT(*) >= 3
ORDER BY nb_incidents DESC;
-- PC-B12-02 5 2026-11-05 · PORT-CDI-01 3 2026-10-20
-- Erreur fréquente 1 : condition dans le WHERE
--   ... WHERE COUNT(*) >= 3 GROUP BY ...  -> ERROR 1111 (HY000): Invalid use of group function
-- Erreur fréquente 2 : jointure inutile avec classement -> on compte des lignes (incident, type) :
--   PC-ADM-01 3, PC-B12-02 7, PORT-CDI-01 4 : faux, PC-ADM-01 n'a que 2 incidents.

-- =====================================================================
-- Besoin 5 · Hugo : qui prévenir pour le PC-B12-02            -> 3 lignes
-- =====================================================================
SELECT u.nom, u.prenom, ca.libelle AS categorie, u.email, u.telephone
FROM ordinateur o
JOIN utilisation ut ON ut.num_serie = o.num_serie
JOIN utilisateur u  ON u.id_utilisateur = ut.id_utilisateur
JOIN categorie ca   ON ca.id_categorie = u.id_categorie
WHERE o.nom = 'PC-B12-02'
ORDER BY u.nom, u.prenom;
-- Diallo Moussa · Martin Léa (n°1) · Nguyen Thomas
-- Erreur fréquente : SELECT nom, prenom ... sans alias
--   -> ERROR 1052 (23000): Column 'nom' in field list is ambiguous   (ordinateur.nom et utilisateur.nom)
-- Erreur de raisonnement : partir de incident au lieu de utilisation -> on obtient ceux qui ont SIGNALÉ
--   un incident (Martin, Nguyen, Diallo : même liste ici par hasard), pas ceux qui UTILISENT le poste.
