# 07 — Anomalies classées, recommandations et actions AG séparées

- **Date** : 2026-12-21
- **Périmètre** : anomalies constatées lors de l'audit indépendant OC ; **aucune correction n'a été appliquée** (audit en lecture seule sur `01`..`04`).
- **Preuve tabulaire** : `preuves/anomalies.csv`

## 1. Synthèse des sévérités

| Sévérité | Nombre | Impact sur la validation de la base |
|---|---:|---|
| BLOQUANT / CRITIQUE | 0 | — |
| MAJEUR | 0 | — |
| MINEUR | 5 | Réserves documentaires, de reproductibilité ou de robustesse ; aucune non-conformité de fidélité, d'intégrité ou d'exploitabilité |
| INFORMATION | 5 | Points de traçabilité ou d'amélioration sans impact sur la base v1.5 |

## 2. Anomalies et réserves mineures

### AN-01 — Double lecture de `sqlite_ready` (MINEUR, non bloquant)

- **Constat** : la base livrée contient `dataset_version.sqlite_ready = 0` et `status = documentary_corrections_v1_5_json_only_sqlite_not_validated` avec le motif source « … restent à faire par AG » ; le README AG (ligne 11) et le rapport 09 (lignes 5–7) déclarent globalement `sqlite_ready = true`. Aucune table/colonne/vue ne persiste la décision de validation.
- **Nature** : fidélité correcte (la source dit `false`, SQL-02 exige `0`) ; le problème est une **double vérité document/base** et l'absence de trace persistée.
- **Risque** : un consommateur Android qui filtrerait sur `sqlite_ready = 1` écarterait à tort une base pourtant valide et exploitable.
- **Recommandation** : ne pas modifier la base v1.5 ; clarifier la documentation et le guide Android ; prévoir une évolution de schéma (table de décision ou version v1.6) si une persistance est souhaitée.
- **Preuve** : `preuves/sqlite_ready.json`, `rapports/05_analyse_sqlite_ready.md`.

### AN-02 — Rejeu destructif et non reproductible de la base de production (MINEUR, non bloquant)

- **Constat** : `04_VALIDATION_SQLITE_AG/scripts/run_validation_suite.py` supprime (`PROD_DB.unlink()`, ligne 88) puis recrée la base de production. Les horodatages `imported_at`, `started_at`, `finished_at` changent, donc le SHA-256 d'un ré-import diffère de la base livrée (T1 : `0699ccdb…` contre `83bec8b1…`), alors que le contenu hors horodatages est identique (T1b, 19/19 tables).
- **Risque** : relancer la suite sur la base livrée détruit l'original et invalide le manifeste AG sans régénération.
- **Recommandation** : ne jamais relancer cette suite sur la base archivée ; isoler le rejeu dans un dossier temporaire ; si une nouvelle base de référence est produite, régénérer son manifeste dans une mission dédiée.
- **Preuve** : `preuves/import_audit.json` (T1, T1b), `rapports/03_audit_script_import.md`.

### AN-03 — Idempotence limitée au comptage des entrées (MINEUR, non bloquant)

- **Constat** : sur second import identique, `import_dataset` vérifie seulement `COUNT(*) FROM entry` (lignes 125–135) avant d'écrire `noop_already_imported`. Test T7 : suppression d'une ligne `entry_manual_page` (12 → 11), réimport → `noop_already_imported`, ligne non restaurée. Test T8 : `entry` à 131 → `RuntimeError` et base inchangée.
- **Risque** : une corruption partielle d'une table enfant ou d'un contenu non compté passe inaperçue lors d'un ré-import.
- **Recommandation** : dans une version ultérieure du script, étendre le contrôle d'idempotence aux comptes de toutes les tables et à une empreinte de contenu (hors horodatages).
- **Preuve** : `preuves/import_audit.json` (T7, T8).

### AN-04 — Option CLI `--allow-custom-hash` (MINEUR, non bloquant)

- **Constat** : l'option désactive le contrôle du nom canonique et du SHA-256 attendu (lignes 28, 404–412, 428–434). Elle est prévue pour PROC-02 mais reste disponible sans garde-fou d'environnement.
- **Risque** : un opérateur pourrait importer un fichier non canonique sous la même version en contournant le contrôle d'intégrité.
- **Recommandation** : réserver ce mode aux tests (le retirer de la CLI de production ou exiger une confirmation/option de test explicite).
- **Preuve** : `preuves/import_audit.json` (analyse statique, T9).

### AN-05 — Guide Android muet sur `sqlite_ready` et le statut (MINEUR, non bloquant)

- **Constat** : `07_guide_exploitation_android.md` ne contient aucune occurrence de `sqlite_ready`, `not_validated` ; il ne signale pas que `dataset_version.status` vaut `…not_validated` et `sqlite_ready = 0` dans la base livrée.
- **Risque** : mauvaise interprétation par le développeur Android (filtrage ou blocage à tort).
- **Recommandation** : ajouter une note explicite au guide : ne pas conditionner l'exploitation à `sqlite_ready = 1` ; utiliser la clé composite et la lecture seule.
- **Preuve** : `preuves/guide_android.json` (`guide.mentions`).

## 3. Points d'information (sans impact sur la base v1.5)

### AN-06 — Collisions d'`entry_id` inter-modules (INFORMATION)

4 identifiants partagés : `config` (M04/M05), `dup` (M05/M08), `elw` (M05/M10), `strips` (M02/M05). La clé composite `(dataset_version_id, module_id, entry_id)` lève l'ambiguïté ; le guide le documente déjà. **Action** : maintenir l'usage de la clé composite dans l'application.

### AN-07 — `module_id` déduit du préfixe pour 14 constats (INFORMATION)

14 `dataset_finding` sans `module_id` source (identifiants `Mxx-…`) reçoivent le module par expression régulière `^(M\d\d)[-_]` ; 7 constats portent un `module_id` source. Aucun constat sans module. **Action** : documenter la règle de dérivation (lineage).

### AN-08 — Clés héritées non dupliquées dans `module_metadata` (INFORMATION)

28 champs hérités présents dans le JSON (`content.module_id` au format `module_02`..`module_11`, `content.module_number`, `content.module_title`) ne sont pas stockés dans `module_metadata` ; les valeurs canoniques (`M02`..`M11`, numéros, titres) sont dans `module`. **Action** : documenter que `module` fait foi ; aucune correction de la base.

### AN-09 — `PRAGMA foreign_key_check` absent de l'exécuteur officiel (INFORMATION)

`tests_acceptation_AG.py --sqlite` (lignes 96–108) exécute `PRAGMA integrity_check` puis les 50 tests (51 PASS) mais pas `PRAGMA foreign_key_check`. OC l'a contrôlé séparément : `[]` (0 violation) + 16 requêtes d'orphelins à 0. **Action** : ajouter ce PRAGMA à l'exécuteur dans une version ultérieure.

### AN-10 — Pas de validation `json_valid` côté script d'import (INFORMATION)

Le script ne valide pas les chaînes JSON avant insertion ; les 11 contraintes `CHECK (json_valid(...))` du DDL s'appliquent à l'insertion (comportement suffisant pour la source canonique valide). **Action** : aucune à court terme.

## 4. Actions AG proposées (à exécuter par AG, hors audit OC)

> **PROPOSITION** — aucune de ces actions n'a été appliquée par OC ; elles ne modifient pas la base v1.5 livrée.

| # | Priorité | Action proposée | Anomalie liée |
|---|---|---|---|
| A-01 | Haute | Ajouter au guide Android une note explicite : la base v1.5 est validée (`sqlite_ready` global AG = `true`) même si `dataset_version.sqlite_ready = 0` ; ne pas utiliser ce champ comme filtre d'exploitabilité. | AN-01, AN-05 |
| A-02 | Haute | Consigner dans le README/rapport 09 que le `0` de `dataset_version.sqlite_ready` est volontaire (fidélité source + SQL-02) et qu'aucune colonne ne persiste la décision AG ; renvoyer vers la synthèse de mission comme source de vérité. | AN-01 |
| A-03 | Moyenne | Protéger la base livrée contre le rejeu de `run_validation_suite.py` : documenter l'interdiction sur l'archive et/ou modifier le script pour écrire dans un dossier temporaire et ne jamais supprimer la base de référence. Toute nouvelle référence doit régénérer `MANIFESTE_SHA256.txt`. | AN-02 |
| A-04 | Moyenne | Renforcer le contrôle d'idempotence : vérifier comptes de toutes les tables + empreinte de contenu (hors horodatages) avant de retourner `noop_already_imported`. | AN-03 |
| A-05 | Moyenne | Restreindre `--allow-custom-hash` au mode test (suppression de la CLI de production ou option dédiée avec avertissement). | AN-04 |
| A-06 | Basse | Ajouter `PRAGMA foreign_key_check` à l'exécuteur officiel `tests_acceptation_AG.py --sqlite`. | AN-09 |
| A-07 | Basse | Documenter le lineage : dérivation de `dataset_finding.module_id` (14 constats) et conservation des valeurs canoniques dans `module` pour les clés héritées. | AN-07, AN-08 |
| A-08 | Basse | Si une persistance de la décision de validation est souhaitée, prévoir une évolution de schéma (table/colonne dédiée) dans une version ultérieure, sans modifier la base v1.5. | AN-01 |
