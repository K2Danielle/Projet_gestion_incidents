-- TD2 · Gestion des incidents du parc informatique · Campus Horizon
-- Script de référence : création de la base db_incidents et jeu d'essai.
-- Ce script repart de zéro : relancez-le pour remettre la base dans son état initial.
-- Chargement, dans le client mysql (mettez le nom de votre dépôt) :
--   SOURCE C:/projet/incidents-nom1-nom2/bdd/td2.sql;

DROP DATABASE IF EXISTS db_incidents;
CREATE DATABASE db_incidents CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_incidents;

-- Tables sans clé étrangère d'abord, puis celles qui les référencent.

CREATE TABLE categorie (
    id_categorie INT AUTO_INCREMENT PRIMARY KEY,
    libelle      VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE utilisateur (
    id_utilisateur INT AUTO_INCREMENT PRIMARY KEY,   -- homonymes possibles : nom + prénom ne suffisent pas
    nom            VARCHAR(50)  NOT NULL,
    prenom         VARCHAR(50)  NOT NULL,
    telephone      VARCHAR(20),
    email          VARCHAR(100) NOT NULL UNIQUE,
    id_categorie   INT NOT NULL,
    FOREIGN KEY (id_categorie) REFERENCES categorie (id_categorie)
);

CREATE TABLE ordinateur (
    num_serie   VARCHAR(20) PRIMARY KEY,             -- identifiant naturel, fourni par le constructeur
    nom         VARCHAR(30)  NOT NULL UNIQUE,
    description VARCHAR(255)
);

CREATE TABLE utilisation (
    id_utilisateur INT NOT NULL,
    num_serie      VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_utilisateur, num_serie),
    FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    FOREIGN KEY (num_serie)      REFERENCES ordinateur (num_serie)
);

CREATE TABLE type_incident (
    id_type          INT AUTO_INCREMENT PRIMARY KEY,
    libelle          VARCHAR(50) NOT NULL UNIQUE,
    repertorie       BOOLEAN NOT NULL DEFAULT FALSE,  -- FALSE : proposé, en attente du gestionnaire
    date_proposition DATE,                           -- RG10 (choix) : NULL pour les types d'origine
    id_proposeur     INT,                            -- PROPOSER (0,1) : NULL pour les types d'origine
    FOREIGN KEY (id_proposeur) REFERENCES utilisateur (id_utilisateur)
);

CREATE TABLE incident (
    id_incident    INT AUTO_INCREMENT PRIMARY KEY,
    date_incident  DATE NOT NULL,
    description    VARCHAR(255),
    num_serie      VARCHAR(20) NOT NULL,             -- CONCERNER (1,1) : l'ordinateur en cause
    id_utilisateur INT NOT NULL,                     -- SIGNALER (1,1) : qui a constaté l'incident
    FOREIGN KEY (num_serie)      REFERENCES ordinateur (num_serie),
    FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE TABLE classement (
    id_incident INT NOT NULL,
    id_type     INT NOT NULL,
    PRIMARY KEY (id_incident, id_type),
    FOREIGN KEY (id_incident) REFERENCES incident (id_incident),
    FOREIGN KEY (id_type)     REFERENCES type_incident (id_type)
);

-- Jeu d'essai

INSERT INTO categorie (libelle) VALUES
('Élève'), ('Enseignant'), ('Administratif'), ('Extérieur');

INSERT INTO utilisateur (nom, prenom, telephone, email, id_categorie) VALUES
('Martin',   'Léa',    '0601020304', 'lea.martin@campus-horizon.fr',   1),
('Martin',   'Léa',    '0611223344', 'lea.martin2@campus-horizon.fr',  1),
('Benali',   'Karim',  '0622334455', 'k.benali@campus-horizon.fr',     2),
('Dupuis',   'Claire', '0145678901', 'c.dupuis@campus-horizon.fr',     3),
('Nguyen',   'Thomas', '0633445566', 't.nguyen@campus-horizon.fr',     1),
('Rossi',    'Paolo',  NULL,         'p.rossi@formapro.example',       4),
('Lefebvre', 'Anne',   '0644556677', 'a.lefebvre@campus-horizon.fr',   2),
('Diallo',   'Moussa', '0655667788', 'm.diallo@campus-horizon.fr',     1);

INSERT INTO ordinateur (num_serie, nom, description) VALUES
('5CG1234ABC', 'PC-B12-01',   'Salle B12, poste enseignant'),
('5CG1234ABD', 'PC-B12-02',   'Salle B12, poste élève'),
('5CG1234ABE', 'PC-B12-03',   'Salle B12, poste élève'),
('PF3XK9L2',   'PORT-CDI-01', 'Portable de prêt du CDI'),
('PF3XK9L3',   'PORT-CDI-02', 'Portable de prêt du CDI'),
('MXL9087QW',  'PC-ADM-01',   'Accueil, poste administratif'),
('MXL9087QX',  'PC-ADM-02',   'Scolarité, poste administratif'),
('C02ZT7HJ',   'PC-LAB-01',   'Labo réseau, poste de test');

INSERT INTO utilisation (id_utilisateur, num_serie) VALUES
(3, '5CG1234ABC'), (7, '5CG1234ABC'),
(1, '5CG1234ABD'), (5, '5CG1234ABD'), (8, '5CG1234ABD'),
(2, '5CG1234ABE'), (5, '5CG1234ABE'), (8, '5CG1234ABE'),
(1, 'PF3XK9L2'),   (2, 'PF3XK9L2'),   (6, 'PF3XK9L2'),
(5, 'PF3XK9L3'),   (6, 'PF3XK9L3'),
(4, 'MXL9087QW'),
(4, 'MXL9087QX'),  (7, 'MXL9087QX'),
(3, 'C02ZT7HJ'),   (8, 'C02ZT7HJ');

INSERT INTO type_incident (libelle, repertorie) VALUES   -- types d'origine : ni date ni auteur
('Ne s''allume pas',          TRUE),
('Lecteur DVD HS',            TRUE),
('Écran noir',                TRUE),
('Lenteur excessive',         TRUE),
('Pas de connexion réseau',   TRUE),
('Clavier ou souris HS',      TRUE);

INSERT INTO type_incident (libelle, repertorie, date_proposition, id_proposeur) VALUES
('Batterie ne charge plus',   FALSE, '2026-09-15', 6),  -- proposé par Paolo Rossi avec l'incident 3
('Imprimante introuvable',    FALSE, '2026-10-13', 6),  -- proposé par Paolo Rossi avec l'incident 11
('Pas d''internet',           FALSE, '2026-11-03', 8);  -- proposé par Moussa Diallo avec l'incident 14

INSERT INTO incident (date_incident, description, num_serie, id_utilisateur) VALUES
('2026-09-08', 'Ne démarre plus après la coupure de courant',  '5CG1234ABD', 1),
('2026-09-10', 'Écran noir au démarrage, le ventilateur tourne', '5CG1234ABD', 5),
('2026-09-15', 'La batterie se vide en 20 minutes',            'PF3XK9L2',   6),
('2026-09-18', 'Très lent à l''ouverture des dossiers élèves',  'MXL9087QW',  4),
('2026-09-22', 'Ne s''allume plus, écran noir',                 '5CG1234ABD', 8),
('2026-09-25', 'Le tiroir du lecteur DVD ne s''ouvre plus',     '5CG1234ABC', 3),
('2026-10-01', 'Batterie HS, ne charge plus',                  'PF3XK9L2',   2),
('2026-10-02', 'Pas de réseau depuis ce matin',                'MXL9087QX',  4),
('2026-10-06', 'La souris ne répond plus',                     '5CG1234ABE', 2),
('2026-10-09', 'Lenteur, puis l''écran s''éteint',              '5CG1234ABD', 5),
('2026-10-13', 'Impossible d''imprimer depuis le portable',     'PF3XK9L3',   6),
('2026-10-15', 'Lenteur, puis plus de réseau',                 'MXL9087QW',  4),
('2026-10-20', 'Ne s''allume pas, même branché',                'PF3XK9L2',   1),
('2026-11-03', 'Pas d''internet en salle B12',                  '5CG1234ABE', 8),
('2026-11-05', 'Ne s''allume pas',                              '5CG1234ABD', 1),
('2026-11-12', 'L''imprimante du bureau n''apparaît plus',       'MXL9087QX',  7),
('2026-11-17', 'Écran noir pendant le cours',                  '5CG1234ABC', 7),
('2026-11-20', 'Plusieurs touches du clavier ne répondent plus', 'PF3XK9L3',  5);

INSERT INTO classement (id_incident, id_type) VALUES
(1, 1), (2, 3), (3, 7), (4, 4), (5, 1), (5, 3), (6, 2), (7, 7), (8, 5),
(9, 6), (10, 3), (10, 4), (11, 8), (12, 4), (12, 5), (13, 1), (13, 7),
(14, 9), (15, 1), (16, 8), (17, 3), (18, 6);
