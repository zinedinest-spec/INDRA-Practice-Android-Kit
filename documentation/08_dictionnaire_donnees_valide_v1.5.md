# 08 — Dictionnaire de données validé (v1.5)

Le dictionnaire détaillé de référence reste `03_LIVRAISON_AG/donnees/INDRA_Dictionnaire_Donnees_SQLite_v1.5.json` (19 tables alignées exactement avec `ddl/schema_sqlite_v1.5_final.sql`).

Ce document consigne la **synthèse validée** ainsi que les **2 précisions AG** constatées lors de l'audit :

## Précisions AG par rapport aux documents v1.5

1. **`auto_assessment_questions[]` dans `INDRA_Mapping_JSON_vers_SQLite_v1.5.json`** : lire `topics[].auto_assessment_questions[]` et `topics[].auto_assessment_questions[].choices[]` (spécifique à `M01`), et non `items[]`.
2. **Clés héritées dans `content` (M02–M11)** : `content.module_id` (`module_02`..`module_11`), `content.module_number` et `content.module_title` ne sont pas stockées dans `module_metadata` ; la clé canonique est portée par `module` (`M02`..`M11`).

## Synthèse des 19 tables et volumétrie v1.5

| # | Table | Lignes v1.5 | Clé primaire |
|---:|---|---:|---|
| 1 | `dataset_version` | 1 | `dataset_version_id` |
| 2 | `source_document` | 3 | `(dataset_version_id, document_order)` |
| 3 | `module` | 11 | `(dataset_version_id, module_id)` |
| 4 | `module_metadata` | 11 | `(dataset_version_id, module_id)` |
| 5 | `entry` | 132 | `(dataset_version_id, module_id, entry_id)` |
| 6 | `entry_manual_page` | 12 | `(dataset_version_id, module_id, entry_id, page_order)` |
| 7 | `entry_documented_fact` | 28 | `(dataset_version_id, module_id, entry_id, fact_order)` |
| 8 | `entry_missing_information` | 21 | `(dataset_version_id, module_id, entry_id, info_order)` |
| 9 | `entry_visual_asset` | 13 | `(dataset_version_id, module_id, entry_id, asset_order)` |
| 10 | `entry_procedure_step` | 19 | `(dataset_version_id, module_id, entry_id, step_order)` |
| 11 | `item_question` | 119 | `(dataset_version_id, module_id, entry_id)` |
| 12 | `auto_assessment_question` | 15 | `(dataset_version_id, module_id, entry_id, question_order)` |
| 13 | `auto_assessment_choice` | 60 | `(dataset_version_id, module_id, entry_id, question_order, choice_order)` |
| 14 | `documentary_patch` | 26 | `(dataset_version_id, module_id, patch_key, patch_order)` |
| 15 | `documentary_patch_change` | 6 | `(dataset_version_id, module_id, patch_key, patch_order, change_order)` |
| 16 | `version_control_audit` | 8 | `(dataset_version_id, module_id)` |
| 17 | `dataset_finding` | 21 | `(dataset_version_id, finding_order)` |
| 18 | `correction_log` | 16 | `(dataset_version_id, correction_order)` |
| 19 | `import_run` | 1 | `import_run_id` |
