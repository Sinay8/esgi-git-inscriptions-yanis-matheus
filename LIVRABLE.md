# Git A3 · Contrôle des sauvegardes d’Inscriptions

- URL de notre dépôt GitHub public : https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus
- Participant 1 · Nom : BRAUD · Prénom : Yanis · Compte GitHub : Sinay8
- Participant 2 · Nom : MAILLOT--DROULEZ · Prénom : Matheus · Compte GitHub : Suetham-Origin

## Partie 1 · Version figée à 11 h 50

### Q1 · Travail avec l’IA

- **Consigne donnée et contrainte à préserver :**
  - *Matheus (Tests) :* Générer `tests/test-inscriptions.sh` vérifiant les trois cas de restauration d'Inscriptions (`restaurations-ok.tsv` -> `GO`/0, `restaurations-absentes.tsv` -> `STOP`/1, `restaurations-echec.tsv` -> `STOP`/1) via le 4e argument facultatif, tout en conservant le fonctionnement à 3 arguments et la non-régression de Portail et Connexion.
  - *Yanis (Contrôle) :* Ajouter `inscriptions` dans `config/services-production.txt` et contrôler dans `scripts/verifier-sauvegardes.sh` la présence et la réussite de la restauration pour l'identifiant exact de la sauvegarde d'Inscriptions.
- **Proposition retenue ou corrigée, test exécuté et résultat observé :**
  - *Avant implémentation :* Exécution de `bash tests/test-inscriptions.sh` sur la base initiale (`31944da`) -> échec attendu (`[ECHEC]` sur `restaurations-absentes.tsv` et `restaurations-echec.tsv` qui retournaient `GO`/0).
  - *Après implémentation :* Rejeu de `bash tests/test-controle.sh` (non-régression validée) et `bash tests/test-inscriptions.sh` sur `main` (`18a4779`) -> 3/3 cas `[OK]` (`GO`/0, `STOP`/1, `STOP`/1).

### Q2 · Commits et pull request

- **Participant 1 — Yanis (`Sinay8`) :** SHA `36ff1f7` et `4040a0f` — Ajout du service `inscriptions` dans `config/services-production.txt` (`36ff1f7`), puis implémentation de la vérification du journal de restauration pour l'identifiant exact d'Inscriptions dans `scripts/verifier-sauvegardes.sh` (`4040a0f`). Découpage séparant la configuration du script métier.
- **Participant 2 — Matheus (`Suetham-Origin`) :** SHA `fe559f4` — Création de `tests/test-inscriptions.sh` testant les trois scénarios (`ok`, `absentes`, `echec`). Découpage isolant les tests automatisés du code de production pour démontrer l'échec initial puis la validation après fusion.
- **Lien de notre pull request :** https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus/pull/1 et https://github.com/Sinay8/esgi-git-inscriptions-yanis-matheus/pull/2
- **Retour reçu ou contrôle réellement rejoué en revue :** Rejeu local sur `main` (`18a4779`) de `bash tests/test-controle.sh` et `bash tests/test-inscriptions.sh` (3/3 `[OK]`, code `0`), avec fusion sans squash conservant l'historique complet des deux auteurs.

### Q3 · Décision de livraison

- **SHA du code testé avant la rédaction de cette réponse :** `18a4779`
- **Commandes, journaux, verdicts et codes de sortie :**
  - `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-ok.tsv` -> Verdict `GO`, code de sortie `0`.
  - `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-absentes.tsv` -> Verdict `STOP`, code de sortie `1`.
  - `bash scripts/verifier-sauvegardes.sh config/services-production.txt journaux/nuit.tsv production journaux/restaurations-echec.tsv` -> Verdict `STOP`, code de sortie `1`.
- **Décision GO ou STOP et preuve éventuellement manquante :** **GO** pour la livraison figée sur `livraison-matin` : Portail, Connexion et Inscriptions sont sauvegardés, la restauration est vérifiée sur l'identifiant exact d'Inscriptions, et aucune preuve ne manque. Prochaine vérification prévue : intégration de `tests/test-inscriptions.sh` dans le pipeline CI (`.gitlab-ci.yml`) et traitement des cas de la Partie 2.