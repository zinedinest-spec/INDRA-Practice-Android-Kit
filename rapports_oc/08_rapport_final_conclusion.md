# 08 — Rapport final et conclusion de l'audit indépendant OC

- **Date** : 2026-12-21
- **Auditeur** : OC (audit indépendant en lecture seule)
- **Objet** : validation de la livraison SQLite v1.5 réalisée par AG (`04_VALIDATION_SQLITE_AG`) à partir du JSON canonique `01_DATA/INDRA_Questionnaire_11_modules_consolide_audit_v1.5.json`
- **Base auditée** : `04_VALIDATION_SQLITE_AG/base/indra_practice_v1.5.sqlite` — SHA-256 `83bec8b1c68f033fd44c4d0dbc486146de770ff421e6bbba10ebebfdbe4d0d78`, 405 504 octets
- **Source de référence** : JSON canonique v1.5 — SHA-256 `4e91922f5a763f781204d0fa6a90c698ab4baf28c2ed9ea778e5200ae322775f`, 210 359 octets

## 1. Démarche

L'audit a été conduit sans se fier aux rapports AG : chaque affirmation a été confrontée aux fichiers, scripts, JSON et à la base SQLite. Toutes les écritures ont été confinées à `05_AUDIT_INDEPENDANT_OC` (bases temporaires isolées supprimées après usage) ; les dossiers `01` à `04` n'ont fait l'objet d'aucune modification. La base originale a été ouverte en lecture seule (`mode=ro&immutable=1`) et son SHA-256 est resté inchangé.

## 2. Résultats vérifiés

| Dimension | Résultat | Preuve |
|---|---|---|
| Empreintes et intégrité des livrables | JSON et DDL conformes ; base conforme ; manifeste AG 20/20 ; 2 ZIP intègres sans divergence ; 76 textes UTF-8 sans U+FFFD | `preuves/inventaire.json`, `preuves/inventaire.csv` |
| Fidélité JSON ↔ SQLite | **5 946 vérifications, 0 écart** ; 19 tables ; 132 entrées ; tous les champs, enfants, patchs, constats, corrections et métadonnées comparés | `preuves/fidelite.json`, `preuves/matrice_fidelite.csv` |
| Schéma et dictionnaire | Base strictement identique au DDL exécuté (19 tables, 43 FK, 5 index) ; dictionnaire 19/19 sans écart | `preuves/fidelite.json`, `preuves/schema_dico.json` |
| Intégrité SQLite | `integrity_check = ok`, `foreign_key_check = []`, 0 orphelin, 0 U+FFFD, `journal_mode = delete`, fichier unique sans WAL/SHM | `preuves/fidelite.json`, `preuves/guide_android.json` |
| Script d'import | stdlib uniquement ; contrôle SHA-256/nom ; `BEGIN IMMEDIATE`/`COMMIT`/`ROLLBACK` ; conflit de hash refusé sans modification ; rollback complet ; idempotence de surface vérifiée | `preuves/import_audit.json` |
| 50 tests SQL officiels | **50/50 PASS** sur la base originale en lecture seule ; observés strictement identiques aux résultats AG | `preuves/tests_procedures.json` |
| PROC-01/02/03 | **3/3 PASS** sur copies isolées ; SHA modifié et message PROC-03 identiques aux rapports AG | `preuves/tests_procedures.json` |
| Exécuteur officiel | `--sqlite` 51/51 PASS sur copie ; `--source` 9/9 PASS | `preuves/tests_procedures.json` |
| `sqlite_ready` | Base fidèle à la source (`0`, statut `…not_validated`, SQL-02 PASS) ; déclaration AG globale `true` non persistée en base | `preuves/sqlite_ready.json` |
| Exploitabilité Android | 5/5 requêtes du guide exécutables et conformes ; 4 tables M01 conformes ; collisions d'`entry_id` encadrées | `preuves/guide_android.json` |

## 3. Réserves et limites

Aucune anomalie **critique** ou **majeure** n'a été trouvée. Cinq réserves **mineures** et cinq points d'**information** sont consignés dans `rapports/07_anomalies_recommandations_actions_AG.md` et `preuves/anomalies.csv` :

1. **AN-01** : double lecture `sqlite_ready` (0 dans la base, `true` dans la documentation AG, aucune trace persistée de la décision). Impact documentaire/gouvernance ; n'affecte ni la fidélité ni l'exploitabilité technique.
2. **AN-02** : `run_validation_suite.py` supprime et recrée la base de production ; un rejeu change le SHA-256 et invalide le manifeste.
3. **AN-03** : idempotence limitée au comptage des `entry` ; une altération d'une table enfant n'est pas détectée (T7).
4. **AN-04** : option `--allow-custom-hash` disponible en CLI sans garde-fou d'environnement.
5. **AN-05** : guide Android sans mention de `sqlite_ready` ni du statut `…not_validated`.

Points d'information : collisions d'`entry_id` inter-modules (AN-06), `module_id` déduit pour 14 constats (AN-07), clés héritées non dupliquées (AN-08), `foreign_key_check` absent de l'exécuteur officiel (AN-09, contrôlé par OC), validation JSON déléguée au DDL (AN-10).

## 4. Conclusion

> ## **B. VALIDÉ AVEC RÉSERVES MINEURES**

**Justification** :

- La base SQLite v1.5 est **fidèle au JSON canonique** (5 946 contrôles, 0 écart), **structurellement conforme** au DDL (19 tables, 43 FK, 5 index), **intègre** (`integrity_check = ok`, 0 orphelin, 0 U+FFFD) et **techniquement fiable** (50/50 tests SQL, PROC-01/02/03, 51/51 exécuteur officiel, import transactionnel et sécurisé par SHA-256).
- Elle est **exploitable en lecture par une application Android** : toutes les requêtes du guide s'exécutent et renvoient les volumétries et contenus attendus ; la clé composite et les précautions d'usage sont documentées.
- Les réserves sont **mineures et non bloquantes** : elles portent sur la documentation/traçabilité de `sqlite_ready`, la reproductibilité en cas de rejeu, la profondeur du contrôle d'idempotence, une option de test et une note à ajouter au guide Android. Elles ne nécessitent **aucune correction de la base v1.5 livrée**, qui doit rester inchangée pour préserver la fidélité et `SQL-02`.

**Hors périmètre** : aucune application Android n'a été développée ; aucune action AG n'a été appliquée ; `C:\INDRA Practice` n'étant pas un dépôt Git, aucune opération Git n'a été effectuée.

## 5. Intégrité finale

- Base originale : SHA-256 inchangé `83bec8b1c68f033fd44c4d0dbc486146de770ff421e6bbba10ebebfdbe4d0d78`.
- JSON canonique : SHA-256 inchangé `4e91922f5a763f781204d0fa6a90c698ab4baf28c2ed9ea778e5200ae322775f`.
- DDL final : SHA-256 inchangé `e05905c673bd1e2f6ab05b07ffe37f1e44b1c831c54a979fdad28fcd535da594`.
- Livrables d'audit : inventaire et empreintes dans `MANIFESTE_SHA256.txt` ; archive `05_AUDIT_INDEPENDANT_OC_v1.0.zip` et son `.sha256`.
