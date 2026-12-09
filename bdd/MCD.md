# MCD · TD2 Gestion des incidents

![MCD du TD2 : 5 entités et 6 associations](MCD.svg)

Identifiants soulignés. PROPOSER et `date_proposition` viennent de la règle RG10, expliquée plus bas.

## Règles de gestion

- **RG1** Un utilisateur appartient à une et une seule catégorie. Une catégorie regroupe zéro, un ou plusieurs utilisateurs.
- **RG2** Deux utilisateurs peuvent avoir le même nom et le même prénom : ni l'un ni l'autre ne peut servir d'identifiant.
- **RG3** Un ordinateur est identifié par son numéro de série. Son nom sur le réseau est unique, sa description fait 255 caractères au plus.
- **RG4** Un utilisateur utilise un ou plusieurs ordinateurs. Un ordinateur est utilisé par un ou plusieurs utilisateurs.
- **RG5** Un incident concerne un et un seul ordinateur. Un ordinateur peut avoir zéro, un ou plusieurs incidents.
- **RG6** Un incident est signalé par un et un seul utilisateur, à une date. Un utilisateur peut signaler zéro, un ou plusieurs incidents.
- **RG7** Un incident relève d'un ou plusieurs types (« Ne s'allume pas » et « Écran noir », par exemple). Un type peut être utilisé par zéro, un ou plusieurs incidents.
- **RG8** Un type d'incident est soit répertorié, soit proposé. Un type proposé par un utilisateur reste proposé tant que la gestionnaire de parc ne l'a pas validé.
- **RG9** Deux types d'incidents ne peuvent pas avoir le même libellé.
- **RG10** *(choix de cette correction)* Un type proposé par un utilisateur garde la date de sa proposition et son auteur. Les types répertoriés dès l'origine n'en ont pas. Une fois validé, le type les conserve.

## Les associations

| Association | Cardinalités | Nature | Règle |
|---|---|---|---|
| APPARTENIR | UTILISATEUR 1,1 — 0,n CATEGORIE | 1 vers n | RG1 |
| UTILISER | UTILISATEUR 1,n — 1,n ORDINATEUR | n vers n | RG4 |
| CONCERNER | INCIDENT 1,1 — 0,n ORDINATEUR | 1 vers n | RG5 |
| SIGNALER | INCIDENT 1,1 — 0,n UTILISATEUR | 1 vers n | RG6 |
| CLASSER | INCIDENT 1,n — 0,n TYPE_INCIDENT | n vers n | RG7 |
| PROPOSER | TYPE_INCIDENT 0,1 — 0,n UTILISATEUR | 1 vers n | RG10 |

## RG10 : pourquoi ce choix

Le cahier des charges ne demande pas qui a proposé un type, ni quand. Si vous ne l'avez pas modélisé, votre MCD n'est pas faux : il répond au cahier des charges.

Nous l'avons ajouté pour Sofia. Pour valider un type proposé, elle doit pouvoir demander à son auteur ce qu'il voulait dire, et savoir depuis quand le type attend.

**Pourquoi 0,1 ?** Les six types de départ (« Ne s'allume pas », « Écran noir »…) ont été répertoriés par le service informatique : personne ne les a proposés.

**Pourquoi la date sur TYPE_INCIDENT ?** Pour la même raison que la date de l'incident est sur INCIDENT et pas sur SIGNALER : un type n'est proposé qu'une fois. La mettre sur l'association PROPOSER est aussi juste, et donne le même MLD.

**Pourquoi ne pas retrouver l'auteur avec le premier incident classé dans ce type ?** Sur le jeu d'essai, cela marche aujourd'hui. Mais cette déduction est fragile :

- `date_incident` n'a pas d'heure : avec deux incidents le même jour, on ne sait pas lequel a proposé le type ;
- si Sofia reclasse ou supprime le premier incident (signalement en double, mauvais type), le « premier » change. Pour le type 7, la déduction désigne alors Léa Martin au lieu de Paolo Rossi ;
- signaler une panne et proposer un nouveau mot pour la liste sont deux actions différentes, même quand elles arrivent ensemble.

**Dans le MLD**, PROPOSER devient la clé étrangère `#id_proposeur` dans `type_incident`. Elle est facultative (0,1), et son nom la distingue de `#id_utilisateur` dans `incident`, qui désigne celui qui signale. Le script ne donne pas de date par défaut : sinon les types de départ recevraient une date et sembleraient proposés.

**D'autres choix sont possibles**, s'ils sont écrits dans une règle : ne rien ajouter, garder seulement la date ou seulement l'auteur.
