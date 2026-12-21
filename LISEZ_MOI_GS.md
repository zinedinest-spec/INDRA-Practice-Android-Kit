# LISEZ-MOI — Kit Google AI Studio (GS) — INDRA Practice v1.5

- **Kit** : `INDRA_GS_KIT_v1.0.zip`
- **Version du questionnaire** : v1.5 (`1.5-audit`, jeu de données `INDRA_QUESTIONNAIRE_11_MODULES_AUDITED`)
- **Date de préparation** : 2026-12-21
- **Destinataire** : Google AI Studio (GS) — analyse et développement de l'application Android
- **Origine** : livraisons AG `01_DATA`, `03_LIVRAISON_AG`, `04_VALIDATION_SQLITE_AG` et audit indépendant OC `05_AUDIT_INDEPENDANT_OC`
- **Statut d'audit** : **B. VALIDÉ AVEC RÉSERVES MINEURES** (aucune anomalie critique ou majeure ; 5 réserves mineures et 5 points d'information)

Ce document et tous les fichiers du kit sont autonomes : GS n'a pas besoin d'accéder aux dossiers du projet sur l'ordinateur de l'utilisateur.

## 1. Contenu du kit

Tous les chemins ci-dessous sont relatifs à la racine de l'archive (`INDRA_GS_KIT_v1.0/`).

| Fichier dans le kit | Rôle | Taille (octets) | SHA-256 |
|---|---|---:|---|
| `LISEZ_MOI_GS.md` | Ce document | — | voir `MANIFESTE_SHA256.txt` |
| `MANIFESTE_SHA256.txt` | Manifeste SHA-256 des fichiers du kit | — | — |
| `donnees/INDRA_Questionnaire_11_modules_consolide_audit_v1.5.json` | JSON canonique v1.5 (source de vérité documentaire) | 210 359 | `4e91922f5a763f781204d0fa6a90c698ab4baf28c2ed9ea778e5200ae322775f` |
| `donnees/indra_practice_v1.5.sqlite` | Base SQLite v1.5 validée (import de production AG, 19 tables) | 405 504 | `83bec8b1c68f033fd44c4d0dbc486146de770ff421e6bbba10ebebfdbe4d0d78` |
| `donnees/schema_sqlite_v1.5_final.sql` | DDL SQLite final v1.5 (19 tables, 43 FK, 5 index) | 14 066 | `e05905c673bd1e2f6ab05b07ffe37f1e44b1c831c54a979fdad28fcd535da594` |
| `donnees/INDRA_Dictionnaire_Donnees_SQLite_v1.5.json` | Dictionnaire de données SQLite v1.5 (19 tables, colonnes, contraintes) | 77 137 | `35d98cf6c1a5711b8c6dca216e05599ad4e66ecea5ccb0abebbab04fd50cba2a` |
| `documentation/08_dictionnaire_donnees_valide_v1.5.md` | Synthèse du dictionnaire validé et précisions AG | 2 557 | `b219062c7a2f0d44e8f14e5a86afad024944e6258dc4adcd285ae3fcd4a8d105` |
| `documentation/07_guide_exploitation_android.md` | Guide d'exploitation pour l'application Android | 3 312 | `ac09a890e8c5cf4c2b2c976adbf491e907133e712ad41de015de4f22df3b41c4` |
| `rapports_oc/02_rapport_fidelite_json_sqlite.md` | Rapport OC d'audit de fidélité JSON canonique ↔ SQLite (5 946 contrôles, 0 écart) | 6 319 | `c7f3e28f4946ae4212c7dd844ed8b9cfef45cbde77a4061e842106b3230998fb` |
| `rapports_oc/07_anomalies_recommandations_actions_AG.md` | Rapport OC des anomalies, recommandations et actions AG | 8 706 | `6c201757962584d235cb7aabf8c8f54aa70e5a331d30aa85ad628fd99c204a2a` |
| `rapports_oc/08_rapport_final_conclusion.md` | Rapport final de l'audit indépendant OC et conclusion | 6 052 | `97210ce6fb4215d13f87d0f506c5f7eb43f7e6742e5a85284cbe4b731530921f` |

> Les tailles et empreintes de `LISEZ_MOI_GS.md` et des autres membres sont consignées dans `MANIFESTE_SHA256.txt` (le manifeste ne peut pas contenir sa propre empreinte). L'empreinte SHA-256 de l'archive `INDRA_GS_KIT_v1.0.zip` est fournie hors archive dans `RAPPORT_VERIFICATION_KIT.md`.

Aucun script, aucune archive AG complète et aucun fichier sans utilité directe pour GS ne sont inclus.

## 2. Versions et état de validation

- **JSON canonique** : v1.5, statut `documentary_corrections_v1_5_json_only_sqlite_not_validated`, `import_readiness.sqlite_ready = false` dans la source (état d'origine du JSON).
- **Base SQLite** : import de production AG du JSON canonique, `dataset_version.version = 1.5-audit`, `import_run` = 1 ligne `success`, 19 tables, 132 entrées, 11 modules.
- **SQLite** : fichier au format SQLite 3, `page_size = 4096`, `journal_mode = delete`, `encoding = UTF-8`, `schema_version = 24`. Outils de validation : SQLite 3.42.0 / Python 3.11.5.
- **Empreinte de la base inchangée** avant/après audit : `83bec8b1c68f033fd44c4d0dbc486146de770ff421e6bbba10ebebfdbe4d0d78`.
- **Audit indépendant OC** : fidélité 5 946 vérifications / 0 écart ; `PRAGMA integrity_check = ok` ; `PRAGMA foreign_key_check = []` ; 50/50 tests SQL PASS ; PROC-01/02/03 PASS ; exécuteur officiel 51/51 PASS.
- **Conclusion** : **B. VALIDÉ AVEC RÉSERVES MINEURES** (non bloquantes pour le développement Android).

## 3. Précautions d'utilisation

1. **Ne pas modifier les fichiers de référence du kit** (JSON, base SQLite, DDL) : ils constituent la référence auditée. Pour l'application, conserver la base pédagogique en **lecture seule** (asset ou copie dans `databases/`) et stocker la progression utilisateur dans une base séparée (ex. `indra_user_progress.sqlite`).
2. **Attention à `sqlite_ready`** : dans la base livrée, `dataset_version.sqlite_ready = 0` et `dataset_version.status = documentary_corrections_v1_5_json_only_sqlite_not_validated`, car la base conserve fidèlement le JSON source et satisfait le test officiel `SQL-02`. La validation globale AG (`sqlite_ready = true`) est une décision de mission consignée dans les rapports. **Ne pas filtrer ou bloquer l'exploitation de la base sur `sqlite_ready = 1` ou sur le statut `…not_validated`.** Cette réserve est détaillée dans `rapports_oc/07_anomalies_recommandations_actions_AG.md` (AN-01, AN-05).
3. **Clé d'entrée composite obligatoire** : toujours référencer une entrée par `(dataset_version_id, module_id, entry_id)` et jamais par `entry_id` seul. Quatre identifiants existent dans plusieurs modules : `config` (M04/M05), `dup` (M05/M08), `elw` (M05/M10), `strips` (M02/M05).
4. **Clés étrangères** : `PRAGMA foreign_keys = ON` est un réglage **par connexion** (0 par défaut à l'ouverture). L'activer sur chaque connexion si des écritures sont effectuées ; en lecture seule, l'ouverture directe suffit. La base définit 43 clés étrangères.
5. **SQLite Android et JSON** : le DDL comporte 11 contraintes `CHECK (json_valid(...))`. Le guide recommande SQLite ≥ 3.38 pour les écritures ; en lecture seule, la base s'ouvre directement. Vérifier la version SQLite des appareils cibles si l'application écrit.
6. **Format autonome** : `journal_mode = delete`, aucun fichier `-wal`/`-shm` requis. Un seul fichier `indra_practice_v1.5.sqlite`.
7. **Ne pas exécuter de ré-import ni de reconstruction sur la base livrée** : le script AG `run_validation_suite.py` supprime et recrée la base ; il n'est pas inclus dans ce kit. Une nouvelle version du questionnaire doit être importée sous un nouveau `(dataset_id, version)` avec un SHA-256 différent refusé pour une version existante (comportement vérifié).
8. **Intégrité** : après extraction de l'archive, vérifier les empreintes avec `MANIFESTE_SHA256.txt` (format `SHA-256  taille  chemin`), puis ouvrir la base en lecture seule (`mode=ro`) et exécuter `PRAGMA integrity_check`.

## 4. Rappel des réserves mineures (détail dans les rapports OC)

- **AN-01** : `sqlite_ready = 0` dans la base vs `sqlite_ready = true` global AG ; aucune trace persistée de la décision de validation.
- **AN-02** : `run_validation_suite.py` supprime/recrée la base de production ; un rejeu change le SHA-256 et invalide le manifeste.
- **AN-03** : idempotence du script d'import limitée au comptage des `entry` ; une altération de table enfant n'est pas détectée.
- **AN-04** : option CLI `--allow-custom-hash` désactivant les contrôles de nom/SHA-256, sans garde-fou d'environnement.
- **AN-05** : guide Android sans mention de `sqlite_ready` ni du statut `…not_validated`.

Aucune correction n'a été appliquée dans cette mission ; le plan d'action est fourni hors archive dans `PLAN_ACTION_ANOMALIES_OC.md`.
