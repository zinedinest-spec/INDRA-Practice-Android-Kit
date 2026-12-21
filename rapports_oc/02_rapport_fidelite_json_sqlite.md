# 02 — Audit de fidélité JSON canonique v1.5 ↔ base SQLite

- **Date** : 2026-12-21
- **Source** : `01_DATA/INDRA_Questionnaire_11_modules_consolide_audit_v1.5.json` (SHA-256 `4e91922f…2775f`, 210 359 octets)
- **Base** : `04_VALIDATION_SQLITE_AG/base/indra_practice_v1.5.sqlite` (SHA-256 `83bec8b1…0d78`, 405 504 octets), ouverte en `mode=ro&immutable=1`
- **Référence DDL** : `04_VALIDATION_SQLITE_AG/ddl/schema_sqlite_v1.5_final.sql` (SHA-256 `e05905c6…da594`)
- **Preuves** : `preuves/fidelite.json`, `preuves/matrice_fidelite.csv`, `preuves/schema_dico.json`
- **Statut** : **FAIT MESURÉ / TESTÉ — 5 946 vérifications, 0 écart**

## 1. Schéma et intégrité structurelle

**FAIT MESURÉ** (`scripts/audit_fidelite.py`) :

- La base contient exactement **19 tables** (aucune vue, aucun trigger), strictement identiques au DDL exécuté dans une base `:memory:` : noms, colonnes, types, `NOT NULL`, valeurs par défaut, clés primaires, clés étrangères (43 définitions), index (5 index utilisateur) et SQL de création.
- `PRAGMA integrity_check` = `[['ok']]` ; `PRAGMA foreign_key_check` = `[]`.
- `encoding = UTF-8`, `journal_mode = delete`, `page_size = 4096`, `page_count = 99`, `schema_version = 24`, `freelist_count = 0`.
- Dossier `base/` contenant uniquement `indra_practice_v1.5.sqlite` (aucun `-wal`, `-shm`, `-journal`).
- **Dictionnaire de données v1.5** : 19/19 tables alignées (colonnes, types, nullabilité, PK, uniques, FK, populations attendues), **0 écart** (`preuves/schema_dico.json`).

## 2. Comptes par table

| Table | Attendu JSON | Observé SQLite | Statut |
|---|---:|---:|---|
| `dataset_version` | 1 | 1 | MATCH |
| `source_document` | 3 | 3 | MATCH |
| `module` | 11 | 11 | MATCH |
| `module_metadata` | 11 | 11 | MATCH |
| `entry` | 132 | 132 | MATCH |
| `entry_manual_page` | 12 | 12 | MATCH |
| `entry_documented_fact` | 28 | 28 | MATCH |
| `entry_missing_information` | 21 | 21 | MATCH |
| `entry_visual_asset` | 13 | 13 | MATCH |
| `entry_procedure_step` | 19 | 19 | MATCH |
| `item_question` | 119 | 119 | MATCH |
| `auto_assessment_question` | 15 | 15 | MATCH |
| `auto_assessment_choice` | 60 | 60 | MATCH |
| `documentary_patch` | 26 | 26 | MATCH |
| `documentary_patch_change` | 6 | 6 | MATCH |
| `version_control_audit` | 8 | 8 | MATCH |
| `dataset_finding` | 21 | 21 | MATCH |
| `correction_log` | 16 | 16 | MATCH |
| `import_run` | 1 | 1 | MATCH |

## 3. Fidélité champ par champ

La reconstruction logique complète depuis SQLite a été comparée au JSON canonique :

- **`dataset_version`** : project, dataset_id, version (`1.5-audit`), language, status, audit_date, supersedes, questionnaire_order_locked, `sqlite_ready = 0` (issu de `import_readiness.sqlite_ready = false`), `policy_json` (équivalence sémantique), motif `import_readiness.reason`, source_file, source_sha256, taille source, format `imported_at`.
- **`source_document`** : 3 documents dans l'ordre, noms et priorités conformes.
- **`module`** : 11 modules M01..M11, numéros, titres, statuts et ordre 1..11 conformes.
- **`module_metadata`** : 11 lignes ; version, langue, `content.module` (JSON), project, dataset_id, source_priority, questionnaire_source, `source_references`, `content_policy`, `overall_gaps` (équivalences sémantiques JSON), `validation_note` ; contrôle de cohérence des anciennes clés héritées `content.module_id/module_number/module_title` avec la ligne `module` canonique (18 contrôles MATCH).
- **`entry`** : 132 entrées (13 `topic` M01, 119 `item` M02..M11), ordres, titres, et 18 champs documentaires comparés champ par champ (valeurs absentes = `NULL`, aucune valeur inventée).
- **Tables enfants** : pages manuelles (12), faits documentés (28), informations manquantes (21), ressources visuelles (13), étapes de procédure (19), questions d'items (119), questions QCM (15) et choix (60) — ordres et textes strictement conformes.
- **`documentary_patch` / `documentary_patch_change`** : 26 patchs (clés `documentary_patch_v1_1` 24, `v1_2` 1, `v1_5` 1) et 6 changements ; `raw_record_json` équivalent au JSON source.
- **`version_control_audit`** : 8 lignes (M04..M11), statuts et notes conformes.
- **`dataset_finding`** : 21 constats, identifiants (`id` ou `finding_id`), sévérité, statut, texte, traitement, références, source et `raw_finding_json` conformes.
- **`correction_log`** : 16 corrections, champs, `before`/`after`, raison, source, statut et JSON brut conformes.
- **`import_run`** : 1 ligne `success`, `source_sha256` canonique, `source_entries = 132`, note de production, formats d'horodatage valides.

**Résultat global** : 5 946 vérifications (y compris comptes, orphelins, contiguïté, Unicode), **0 mismatch** (matrice complète dans `preuves/matrice_fidelite.csv`).

## 4. Cohérence référentielle et Unicode

- 16 requêtes explicites d'orphelins exécutées : **0 orphelin** pour toutes les relations (entrées/modules, enfants/entrées, choix/questions, changements/patchs, constats/corrections/import_run/version).
- Contiguïté des ordres : modules 1..11, entrées 1..n par module, documents, constats, corrections — **0 anomalie**.
- **Unicode** : 0 occurrence de U+FFFD dans toutes les colonnes texte des 19 tables ; les textes accentués sont conservés.

## 5. Transformations et clés non mappées (traçabilité)

- **Clés JSON non mappées** : 0 clé inconnue non traitée pour `entry`, `content` de module, `documentary_patch`, `item_question`, `auto_assessment_question`, `dataset_finding`, `correction_log`.
- **Champs dérivés** :
  - `dataset_finding.module_id` est repris de la source lorsqu'il existe ; pour **14 constats** sans `module_id` source, il est déduit du préfixe de l'identifiant (`Mxx-…`) par `infer_finding_module`. Aucun constat ne reste sans module.
  - Les clés héritées `content.module_id` (`module_02`..`module_11`), `content.module_number`, `content.module_title` (**28 champs**) ne sont pas dupliquées dans `module_metadata` ; la clé canonique est portée par `module`. Aucune perte d'information canonique.
- `SQL-02` et le contrôle de statut confirment `sqlite_ready = 0` et `status = documentary_corrections_v1_5_json_only_sqlite_not_validated` : la base est **fidèle à la source v1.5**, qui déclarait elle-même `sqlite_ready: false`.
