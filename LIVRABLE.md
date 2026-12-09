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
## Partie 2 · Incident Inscriptions (12 h 40)

### Q4 · Hypothèse et reproduction

- **Première hypothèse et vérification prévue :** Le rapport de garde annonce `GO` pour `INS-20261209-001` en `production` alors qu'aucune preuve de restauration n'est trouvée en production. Hypothèse : le contrôle vérifie l'identifiant sans filtrer l'environnement (confondant `recette` et `production`). Vérification : exécuter le contrôle sur `journaux/restaurations-ticket.tsv` avec `production` et inspecter les lignes du journal.
- **Verdict reproduit et ligne justifiant la décision :** L'exécution du contrôle du matin sur `journaux/restaurations-ticket.tsv` renvoie à tort `GO` (code `0`). Le journal contient deux lignes pour `INS-20261209-001` :
  - `03:00 production inscriptions INS-20261209-001 ECHEC`
  - `03:25 recette inscriptions INS-20261209-001 OK`
  La seule restauration `OK` concerne l'environnement `recette` (alors que l'essai de `03:00` en `production` est en `ECHEC`), ce qui justifie le verdict **STOP** en production.

### Q5 · Répartition, convention et réunion sur incident

- **Convention des 4 valeurs transmises au rapport :** `verdict`, `environnement`, `identifiant`, `raison` passés à `afficher_rapport_decision` dans `scripts/rapport-sauvegardes.sh`.
- **Contributions et SHA sur `incident` :**
  - *Yanis BRAUD (`Sinay8`)* — SHA `2bdaaf1, f98ba73, e61be8f` : filtrage strict sur l'environnement demandé (`production`) lors de la recherche de restauration et appel de `afficher_rapport_decision` dans `scripts/verifier-sauvegardes.sh`.
  - *Matheus MAILLOT--DROULEZ (`Suetham-Origin`)* — SHA `c5b7c6e` : création de `scripts/rapport-sauvegardes.sh` (`afficher_rapport_decision`), test unitaire `tests/test-rapport.sh` (exemples `GO` et `STOP`) et tests d'incident `tests/test-incident.sh` (`restaurations-ticket.tsv` et `restaurations-temoin.tsv`).
- **Résultats rejoués sur la version réunie (`3c8281c`) :**
  - `journaux/restaurations-ticket.tsv` : Verdict **`STOP`**, code de sortie `1`, affichage explicite de la preuve manquante pour `INS-20261209-001` en `production`.
  - `journaux/restaurations-temoin.tsv` : Verdict **`GO`**, code de sortie `0`, affichage de la preuve retenue pour `INS-20261209-001` en `production`.

### Q6 · Décision finale à 12 h 40

- **Décision pour la restauration en production :** **STOP — Ne pas lancer la restauration d'Inscriptions en production** tant qu'un essai de restauration de la sauvegarde `INS-20261209-001` n'a pas été exécuté et validé (`OK`) sur l'environnement `production` (la tentative de `03:00` en `production` est en `ECHEC`, et le `OK` de `03:25` ne porte que sur `recette`).