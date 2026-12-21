-- Schéma SQLite proposé à AG pour INDRA Practice — questionnaire consolidé v1.5
-- Statut : proposition_finale_a_valider_et_implementer_par_AG
-- Ne pas considérer la base comme prête avant validation et tests d'import par AG.
-- Python stdlib / SQLite >= 3.38 (json_valid requis).

-- dataset_version : En-tête d'une version importée du questionnaire consolidé. Une version n'écrase jamais une version antérieure.
CREATE TABLE IF NOT EXISTS "dataset_version" (
  "dataset_version_id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  "project" TEXT NOT NULL,
  "dataset_id" TEXT NOT NULL,
  "version" TEXT NOT NULL,
  "language" TEXT NOT NULL,
  "status" TEXT NOT NULL,
  "audit_date" TEXT NOT NULL,
  "supersedes" TEXT,
  "questionnaire_order_locked" INTEGER NOT NULL CHECK (questionnaire_order_locked IN (0, 1)),
  "sqlite_ready" INTEGER NOT NULL DEFAULT 0 CHECK (sqlite_ready IN (0, 1)),
  "policy_json" TEXT NOT NULL CHECK (json_valid(policy_json)),
  "import_readiness_reason" TEXT,
  "source_file" TEXT NOT NULL,
  "source_sha256" TEXT NOT NULL CHECK (length(source_sha256) = 64),
  "source_taille_octets" INTEGER NOT NULL CHECK (source_taille_octets > 0),
  "imported_at" TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now')),
  UNIQUE ("dataset_id", "version")
);

-- source_document : Documents sources déclarés dans source_documents[], dans leur ordre.
CREATE TABLE IF NOT EXISTS "source_document" (
  "dataset_version_id" INTEGER NOT NULL,
  "document_order" INTEGER NOT NULL CHECK (document_order >= 1),
  "name" TEXT NOT NULL,
  "priority" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "document_order"),
  UNIQUE ("dataset_version_id", "name"),
  FOREIGN KEY ("dataset_version_id") REFERENCES "dataset_version" ("dataset_version_id") ON DELETE CASCADE
);

-- module : Les 11 modules du questionnaire, avec ordre et statut de version.
CREATE TABLE IF NOT EXISTS "module" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "module_number" INTEGER NOT NULL CHECK (module_number BETWEEN 1 AND 11),
  "module_title" TEXT NOT NULL,
  "status" TEXT NOT NULL,
  "module_order" INTEGER NOT NULL CHECK (module_order >= 1),
  PRIMARY KEY ("dataset_version_id", "module_id"),
  UNIQUE ("dataset_version_id", "module_number"),
  UNIQUE ("dataset_version_id", "module_order"),
  FOREIGN KEY ("dataset_version_id") REFERENCES "dataset_version" ("dataset_version_id") ON DELETE CASCADE
);

-- module_metadata : Métadonnées de contenu variables selon les modules (M01, M06, M08). Une ligne par module ; les colonnes absentes restent NULL.
CREATE TABLE IF NOT EXISTS "module_metadata" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "content_version" TEXT,
  "content_language" TEXT,
  "content_module_json" TEXT CHECK (content_module_json IS NULL OR json_valid(content_module_json)),
  "project" TEXT,
  "dataset_id" TEXT,
  "source_priority" TEXT,
  "questionnaire_source" TEXT,
  "source_references_json" TEXT CHECK (source_references_json IS NULL OR json_valid(source_references_json)),
  "content_policy_json" TEXT CHECK (content_policy_json IS NULL OR json_valid(content_policy_json)),
  "overall_gaps_json" TEXT CHECK (overall_gaps_json IS NULL OR json_valid(overall_gaps_json)),
  "validation_note" TEXT,
  PRIMARY KEY ("dataset_version_id", "module_id"),
  FOREIGN KEY ("dataset_version_id", "module_id") REFERENCES "module" ("dataset_version_id", "module_id") ON DELETE CASCADE
);

-- entry : Table unifiée des 132 entrées : 13 thèmes M01 et 119 items M02-M11. Les champs non applicables à un module restent NULL.
CREATE TABLE IF NOT EXISTS "entry" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "entry_order" INTEGER NOT NULL CHECK (entry_order >= 1),
  "entry_kind" TEXT NOT NULL CHECK (entry_kind IN ('topic', 'item')),
  "title" TEXT NOT NULL,
  "definition" TEXT,
  "documented_use" TEXT,
  "explanation" TEXT,
  "limitations" TEXT,
  "tip" TEXT,
  "astuce" TEXT,
  "help" TEXT,
  "practical_task" TEXT,
  "task" TEXT,
  "source" TEXT,
  "source_status" TEXT,
  "documentation_status" TEXT,
  "procedure_status" TEXT,
  "documentary_status_v1_1" TEXT,
  "documentary_note_v1_1" TEXT,
  "documentation_status_v1_2" TEXT,
  "notes" TEXT,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id"),
  UNIQUE ("dataset_version_id", "module_id", "entry_order"),
  FOREIGN KEY ("dataset_version_id", "module_id") REFERENCES "module" ("dataset_version_id", "module_id") ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS "idx_entry_module_order" ON "entry" ("dataset_version_id", "module_id", "entry_order");

-- entry_manual_page : Pages manuelles déclarées dans topic.manual_pages[] (M01).
CREATE TABLE IF NOT EXISTS "entry_manual_page" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "page_order" INTEGER NOT NULL CHECK (page_order >= 1),
  "page_number" INTEGER NOT NULL CHECK (page_number >= 0),
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id", "page_order"),
  UNIQUE ("dataset_version_id", "module_id", "entry_id", "page_number"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id") REFERENCES "entry" ("dataset_version_id", "module_id", "entry_id") ON DELETE CASCADE
);

-- entry_documented_fact : Faits documentés listés dans topic.documented_facts[] (M01).
CREATE TABLE IF NOT EXISTS "entry_documented_fact" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "fact_order" INTEGER NOT NULL CHECK (fact_order >= 1),
  "fact_text" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id", "fact_order"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id") REFERENCES "entry" ("dataset_version_id", "module_id", "entry_id") ON DELETE CASCADE
);

-- entry_missing_information : Informations manquantes listées dans topic.missing_information[] (M01).
CREATE TABLE IF NOT EXISTS "entry_missing_information" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "info_order" INTEGER NOT NULL CHECK (info_order >= 1),
  "info_text" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id", "info_order"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id") REFERENCES "entry" ("dataset_version_id", "module_id", "entry_id") ON DELETE CASCADE
);

-- entry_visual_asset : Ressources visuelles déclarées dans topic.visual_assets[] (M01).
CREATE TABLE IF NOT EXISTS "entry_visual_asset" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "asset_order" INTEGER NOT NULL CHECK (asset_order >= 1),
  "asset_text" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id", "asset_order"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id") REFERENCES "entry" ("dataset_version_id", "module_id", "entry_id") ON DELETE CASCADE
);

-- entry_procedure_step : Étapes de item.procedure[] (M03) dans leur ordre.
CREATE TABLE IF NOT EXISTS "entry_procedure_step" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "step_order" INTEGER NOT NULL CHECK (step_order >= 1),
  "step_text" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id", "step_order"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id") REFERENCES "entry" ("dataset_version_id", "module_id", "entry_id") ON DELETE CASCADE
);

-- item_question : Question structurée item.question{} pour M02-M11 : exactement une question par item.
CREATE TABLE IF NOT EXISTS "item_question" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "question_type" TEXT NOT NULL,
  "prompt" TEXT NOT NULL,
  "expected_answer" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id") REFERENCES "entry" ("dataset_version_id", "module_id", "entry_id") ON DELETE CASCADE
);

-- auto_assessment_question : Questions d'auto-évaluation QCM de M01 (auto_assessment_questions[]), distinctes de item.question.
CREATE TABLE IF NOT EXISTS "auto_assessment_question" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "question_order" INTEGER NOT NULL CHECK (question_order >= 1),
  "question_type" TEXT NOT NULL,
  "question_text" TEXT NOT NULL,
  "correct_answer" TEXT NOT NULL,
  "explanation" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id", "question_order"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id") REFERENCES "entry" ("dataset_version_id", "module_id", "entry_id") ON DELETE CASCADE
);

-- auto_assessment_choice : Choix des QCM M01 dans l'ordre de choices[].
CREATE TABLE IF NOT EXISTS "auto_assessment_choice" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "entry_id" TEXT NOT NULL,
  "question_order" INTEGER NOT NULL,
  "choice_order" INTEGER NOT NULL CHECK (choice_order >= 1),
  "choice_text" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "entry_id", "question_order", "choice_order"),
  FOREIGN KEY ("dataset_version_id", "module_id", "entry_id", "question_order") REFERENCES "auto_assessment_question" ("dataset_version_id", "module_id", "entry_id", "question_order") ON DELETE CASCADE
);

-- documentary_patch : Enregistrements de patch documentaire par module (documentary_patch_v1_1, v1_2, v1_5). Le JSON brut est conservé pour provenance.
CREATE TABLE IF NOT EXISTS "documentary_patch" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "patch_key" TEXT NOT NULL,
  "patch_order" INTEGER NOT NULL CHECK (patch_order >= 1),
  "record_id" TEXT,
  "status" TEXT,
  "summary" TEXT,
  "patch_source" TEXT,
  "note" TEXT,
  "raw_record_json" TEXT NOT NULL CHECK (json_valid(raw_record_json)),
  PRIMARY KEY ("dataset_version_id", "module_id", "patch_key", "patch_order"),
  FOREIGN KEY ("dataset_version_id", "module_id") REFERENCES "module" ("dataset_version_id", "module_id") ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS "idx_documentary_patch_module" ON "documentary_patch" ("dataset_version_id", "module_id", "patch_key");

-- documentary_patch_change : Éléments de changes[] des patchs documentaires (M06 v1_2 et v1_5 observés).
CREATE TABLE IF NOT EXISTS "documentary_patch_change" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "patch_key" TEXT NOT NULL,
  "patch_order" INTEGER NOT NULL,
  "change_order" INTEGER NOT NULL CHECK (change_order >= 1),
  "change_text" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id", "patch_key", "patch_order", "change_order"),
  FOREIGN KEY ("dataset_version_id", "module_id", "patch_key", "patch_order") REFERENCES "documentary_patch" ("dataset_version_id", "module_id", "patch_key", "patch_order") ON DELETE CASCADE
);

-- version_control_audit : Note de contrôle de version par module (version_control_audit{}).
CREATE TABLE IF NOT EXISTS "version_control_audit" (
  "dataset_version_id" INTEGER NOT NULL,
  "module_id" TEXT NOT NULL,
  "status" TEXT NOT NULL,
  "note" TEXT NOT NULL,
  PRIMARY KEY ("dataset_version_id", "module_id"),
  FOREIGN KEY ("dataset_version_id", "module_id") REFERENCES "module" ("dataset_version_id", "module_id") ON DELETE CASCADE
);

-- dataset_finding : Constats d'audit de audit_findings[], y compris constats historiques v1.4 et corrections v1.5 ; le JSON source est conservé.
CREATE TABLE IF NOT EXISTS "dataset_finding" (
  "dataset_version_id" INTEGER NOT NULL,
  "finding_order" INTEGER NOT NULL CHECK (finding_order >= 1),
  "source_identifier" TEXT,
  "identifier_field" TEXT CHECK (identifier_field IS NULL OR identifier_field IN ('id', 'finding_id')),
  "module_id" TEXT,
  "severity" TEXT,
  "status" TEXT,
  "finding_text" TEXT NOT NULL,
  "treatment_text" TEXT,
  "references_text" TEXT,
  "finding_source" TEXT,
  "raw_finding_json" TEXT NOT NULL CHECK (json_valid(raw_finding_json)),
  PRIMARY KEY ("dataset_version_id", "finding_order"),
  FOREIGN KEY ("dataset_version_id") REFERENCES "dataset_version" ("dataset_version_id") ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS "idx_dataset_finding_module" ON "dataset_finding" ("dataset_version_id", "module_id");

-- correction_log : Journal structuré des corrections appliquées en v1.5 (correction_log_v1_5[]).
CREATE TABLE IF NOT EXISTS "correction_log" (
  "dataset_version_id" INTEGER NOT NULL,
  "correction_order" INTEGER NOT NULL CHECK (correction_order >= 1),
  "module_id" TEXT NOT NULL,
  "item_id" TEXT,
  "fields_json" TEXT NOT NULL CHECK (json_valid(fields_json)),
  "before_json" TEXT NOT NULL CHECK (json_valid(before_json)),
  "after_json" TEXT NOT NULL CHECK (json_valid(after_json)),
  "reason" TEXT NOT NULL,
  "log_source" TEXT NOT NULL,
  "status" TEXT NOT NULL,
  "raw_entry_json" TEXT NOT NULL CHECK (json_valid(raw_entry_json)),
  PRIMARY KEY ("dataset_version_id", "correction_order"),
  FOREIGN KEY ("dataset_version_id", "module_id") REFERENCES "module" ("dataset_version_id", "module_id") ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS "idx_correction_log_module" ON "correction_log" ("dataset_version_id", "module_id");

-- import_run : Journal technique des exécutions d'import (succès, échec ou non-op idempotent), à alimenter par AG.
CREATE TABLE IF NOT EXISTS "import_run" (
  "import_run_id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
  "dataset_version_id" INTEGER NOT NULL,
  "source_sha256" TEXT NOT NULL CHECK (length(source_sha256) = 64),
  "started_at" TEXT NOT NULL,
  "finished_at" TEXT,
  "status" TEXT NOT NULL CHECK (status IN ('started', 'success', 'failed', 'noop_already_imported')),
  "source_entries" INTEGER,
  "note" TEXT,
  FOREIGN KEY ("dataset_version_id") REFERENCES "dataset_version" ("dataset_version_id") ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS "idx_import_run_dataset" ON "import_run" ("dataset_version_id", "status");
