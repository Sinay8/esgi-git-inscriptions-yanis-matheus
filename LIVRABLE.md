# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public : https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus
- Participant 1 · Nom : BRAUD · Prénom : Yanis · Compte GitHub : Sinay8
- Participant 2 · Nom : MAILLOT--DROULEZ · Prénom : Matheus · Compte GitHub : Suetham-Origin

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA

- **Consigne donnée et contrainte à préserver :**
  - **Yanis BRAUD (`Sinay8` — Contrôle) :** demande d'adaptation de `scripts/verifier-sauvegardes.sh` et `config/services-production.txt` pour ajouter `inscriptions` et vérifier sa restauration, ainsi qu'une aide sur les commandes Git. Contraintes imposées : conserver la compatibilité avec les 3 arguments existants (`INVENTAIRE JOURNAL ENVIRONNEMENT`), accepter un 4e argument facultatif (`JOURNAL_RESTAURATIONS`) et exiger la correspondance exacte de l'identifiant de sauvegarde (`INS-20261209-001`).
  - **Matheus MAILLOT--DROULEZ (`Suetham-Origin` — Tests) :** générer `tests/test-inscriptions.sh` vérifiant les trois cas de restauration d'`inscriptions` (`restaurations-ok.tsv` -> `GO`/0, `restaurations-absentes.tsv` -> `STOP`/1, `restaurations-echec.tsv` -> `STOP`/1) via le 4e argument facultatif, tout en préservant la non-régression de `portail` et `connexion`.
- **Proposition retenue ou corrigée, test exécuté et résultat observé :**
  - **Yanis BRAUD (`Sinay8`) :** la première proposition générée utilisait `ARGIND` dans `awk` (spécifique à GNU awk), provoquant l'erreur `Inventaire vide.` (code `2`) sous Debian (`mawk`). J'ai corrigé le script en remplaçant `ARGIND` par un compteur portable (`FNR == 1 { fichier_num++ }`). Tests exécutés après correction : `bash tests/test-controle.sh` (code `0`), `restaurations-ok.tsv` → `GO` (code `0`), `restaurations-absentes.tsv` → `STOP` (code `1`), `restaurations-echec.tsv` → `STOP` (code `1`).
  - **Matheus MAILLOT--DROULEZ (`Suetham-Origin`) :** avant implémentation, exécution de `bash tests/test-inscriptions.sh` sur la base initiale (`31944da`) → échec attendu (`[ECHEC]` sur `restaurations-absentes.tsv` et `restaurations-echec.tsv` qui retournaient `GO`/0). Après implémentation et fusion sur `main` (`18a4779`), rejeu de `bash tests/test-controle.sh` et `bash tests/test-inscriptions.sh` → 3/3 cas `[OK]` (`GO`/0, `STOP`/1, `STOP`/1).

### Q2 · Commits et pull request

- **Participant 1 (`Sinay8` — Yanis BRAUD) :**
  - SHA `36ff1f7` : ajout du service `inscriptions` dans `config/services-production.txt` (+1 ligne).
  - SHA `4040a0f` : ajout du 4e argument facultatif et vérification de l'identifiant exact de restauration d'`inscriptions` dans `scripts/verifier-sauvegardes.sh` (+43/-7 lignes).
  - Raison du découpage : séparation atomique entre l'ajout de la configuration métier (inventaire des services) et l'évolution de la logique du script de contrôle afin de faciliter la relecture du diff.
- **Participant 2 (`Suetham-Origin` — Matheus MAILLOT--DROULEZ) :**
  - SHA `fe559f4` : création de `tests/test-inscriptions.sh` testant les trois scénarios (`ok`, `absentes`, `echec`).
  - Raison du découpage : isolation de la suite de tests automatisés par rapport au code du script principal pour démontrer l'échec initial avant intégration puis valider le comportement final après fusion.
- **Lien de notre pull request :**
  - PR #1 (Contrôle) : https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus/pull/1
  - PR #2 (Tests) : https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus/pull/2
- **Retour reçu ou contrôle réellement rejoué en revue :**
  - Rejeu local sur `main` (`18a4779`) de `bash tests/test-controle.sh` (non-régression validée, code `0`) et `bash tests/test-inscriptions.sh` (3/3 cas `[OK]`, code `0`), avec fusion sans squash conservant l'historique et les commits des deux auteurs.

### Q3 · Décision de livraison

- **SHA du code testé avant la rédaction de cette réponse :** `18a4779`
- **Commandes, journaux, verdicts et codes de sortie :**
  - `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ok.tsv` (`journaux/restaurations-ok.tsv`) → Verdict `GO : 3/3 sauvegardes OK (production)` (`inscriptions : restauration OK pour INS-20261209-001 (03:06)`), code de sortie `0`.
  - `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-absentes.tsv` (`journaux/restaurations-absentes.tsv`) → Verdict `STOP : 2/3 sauvegardes OK (production)` (`inscriptions : restauration ABSENTE pour INS-20261209-001`), code de sortie `1`.
  - `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-echec.tsv` (`journaux/restaurations-echec.tsv`) → Verdict `STOP : 2/3 sauvegardes OK (production)` (`inscriptions : restauration ECHEC pour INS-20261209-001 (03:06)`), code de sortie `1`.
  - `bash tests/test-controle.sh` et `bash tests/test-inscriptions.sh` → `OK` sur l'ensemble des scénarios, code de sortie `0`.
- **Décision GO ou STOP et preuve éventuellement manquante :**
  - **GO** pour la livraison figée sur `livraison-matin` : `portail`, `connexion` et `inscriptions` sont sauvegardés, la restauration est vérifiée sur l'identifiant exact d'`inscriptions` (`INS-20261209-001`), et aucune preuve ne manque. Prochaine vérification prévue : intégration de `tests/test-inscriptions.sh` dans le pipeline CI (`.gitlab-ci.yml`) et traitement des cas de la Partie 2.

## Partie 2 · Reprise de notre fonctionnalité

- Lien et SHA figé de `livraison-matin` : https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus/tree/livraison-matin (`e61be8f`)
- Lien de notre branche `incident`, issue de `livraison-matin` : https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus/tree/incident

### Q4 · Hypothèse et reproduction

- **Hypothèse écrite avant édition :**
  - Le rapport de garde annonce `GO` pour `INS-20261209-001` en `production` alors qu'aucune preuve n'est retrouvée en production. Hypothèse : une restauration `OK` effectuée sur un autre environnement (comme `recette`) est confondue avec une restauration en `production`. Vérification : inspecter `journaux/restaurations-ticket.tsv` et exécuter le contrôle du matin avec `production` en 3e argument et `journaux/restaurations-ticket.tsv` en 4e argument.
- **Commande et résultat réellement observé sur la version du matin :**
  - Inspection de `journaux/restaurations-ticket.tsv` :
    - `03:00	production	inscriptions	INS-20261209-001	ECHEC`
    - `03:25	recette	inscriptions	INS-20261209-001	OK`
    La seule restauration `OK` concerne `recette` (tandis que `production` est en `ECHEC` à `03:00`), ce qui justifie le verdict **STOP** en production.
  - Commande rejouée sur `e61be8f` : `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ticket.tsv`
  - Résultat observé : la sélection de l'environnement (`$2 == environnement`) était déjà correcte dans notre version du matin ; le script a ignoré `recette` et affiché `inscriptions : restauration ECHEC pour INS-20261209-001 (03:00)` puis `STOP : 2/3 sauvegardes OK (production)` (code de sortie `1`). En revanche, la sortie n'affichait pas encore un rapport structuré indiquant explicitement l'environnement, l'identifiant de la preuve retenue ou la preuve manquante.

### Q5 · Changement repris

- **SHA du commit du matin concerné :** `4040a0f` (repris depuis la branche figée `livraison-matin` au commit `e61be8f`)
- **Diff ou explication précise du changement :**
  - Mise en place d'une convention à 4 valeurs (`verdict`, `environnement`, `identifiant`, `raison`) transmises par le script de contrôle (`scripts/verifier-sauvegardes.sh`) à la fonction d'affichage séparée `afficher_rapport_decision` (`scripts/rapport-sauvegardes.sh`).
  - `scripts/verifier-sauvegardes.sh` extrait ces 4 valeurs (avec `AUCUN` comme identifiant lorsque la preuve est absente ou en échec en `production`, ou l'identifiant exact `INS-20261209-001` lorsqu'elle est `OK` en `production`) et appelle `afficher_rapport_decision`.
- **Pour chaque membre : changement réalisé et SHA de ses commits de reprise, si disponibles :**
  - **Yanis BRAUD (`Sinay8`) — SHA `2bdaaf1` :** extraction des 4 valeurs (`verdict`, `environnement`, `identifiant`, `raison`) dans `scripts/verifier-sauvegardes.sh` et appel de `afficher_rapport_decision` depuis `scripts/rapport-sauvegardes.sh`.
  - **Matheus MAILLOT--DROULEZ (`Suetham-Origin`) — SHA `c5b7c6e` :** création de `scripts/rapport-sauvegardes.sh` (`afficher_rapport_decision`), test unitaire `tests/test-rapport.sh` (exemples `GO` et `STOP`) et tests d'incident `tests/test-incident.sh` (`restaurations-ticket.tsv` et `restaurations-temoin.tsv`).

### Q6 · Décision pour l’équipe de garde

- **Résultat du ticket et du témoin sain (rejoués sur la version réunie `3c8281c`) :**
  - **Ticket (`journaux/restaurations-ticket.tsv`) :** `STOP : 2/3 sauvegardes OK (production)` / `Verdict : STOP`, `Environnement : production`, `Identifiant : AUCUN`, `Preuve manquante : AUCUN (production) - Preuve manquante en production pour INS-20261209-001 (statut ECHEC a 03:00)` — code de sortie `1`.
  - **Témoin sain (`journaux/restaurations-temoin.tsv`) :** `GO : 3/3 sauvegardes OK (production)` / `Verdict : GO`, `Environnement : production`, `Identifiant : INS-20261209-001`, `Preuve retenue : INS-20261209-001 (production) - Preuve retenue en production pour INS-20261209-001 (OK a 03:00)` — code de sortie `0`.
- **Décision et preuve manquante, le cas échéant :**
  - **STOP — Ne pas lancer la restauration d'Inscriptions en production.** La preuve de restauration réussie pour `INS-20261209-001` est manquante en `production` (la tentative de `03:00` en `production` est en `ECHEC`, et la restauration `OK` de `03:25` ne porte que sur `recette`).
- **Observations signées des membres :**
  - **Yanis BRAUD (`Sinay8`) :** révision examinée : `3c8281c` (`2bdaaf1` + `c5b7c6e`). La séparation du rapport à 4 valeurs confirme le rejet de la preuve `recette` et le maintien du verdict `STOP` (code `1`) tant qu'aucun essai `OK` n'est enregistré en `production` pour `INS-20261209-001`. Prochaine vérification : lancer un nouvel essai de restauration d'`INS-20261209-001` en `production`, vérifier l'apparition d'une ligne `production ... OK` dans le journal des restaurations, puis rejouer `verifier-sauvegardes.sh`.
  - **Matheus MAILLOT--DROULEZ (`Suetham-Origin`) :** révision examinée : `3c8281c` (`2bdaaf1` + `c5b7c6e`). La fonction `afficher_rapport_decision` et les tests `test-rapport.sh` / `test-incident.sh` garantissent que l'environnement et l'identifiant retenu ou manquant sont explicités sur chaque exécution, justifiant le `STOP` sur le ticket et le `GO` sur le témoin. Prochaine vérification : intégrer `test-rapport.sh` et `test-incident.sh` dans l'exécution automatique des tests avant toute mise en production.

## Vérification finale

- [x] Notre dépôt GitHub et ses branches s’ouvrent sans connexion.
- [x] LIVRABLE.md est sur main avec les deux parties et les six réponses.
- [x] Les SHA, la pull request et les résultats cités sont consultables.
- [x] La branche du matin pointe toujours sur le SHA figé à 11 h 50.
- [x] Le dépôt contient seulement des données fictives et des preuves du TP.
- [ ] J’ai envoyé le lien avant 12 h 50 et conservé la référence du formulaire.