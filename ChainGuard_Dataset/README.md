# ChainGuard PS2 - Synthetic Test Dataset

**Everything here is SYNTHETIC.** Supplier names, batches, certificates, shipments and results are invented to exercise
your 15 test cases. Material specification limits are illustrative (`SYNTHETIC-DEMO-SPEC`), not real pharmacopoeial monographs.
Records carry `verification_status = VERIFIED` and a `synthetic://` source_url so your rule engine treats them as verified
fixtures; do not present them as real-world supplier data.

Schemas follow your `03_canonical_templates` and `04_json_templates` exactly (extra optional JSON fields are noted below).

## Folders
| Folder | Contents |
|---|---|
| `03_canonical_data/` | The 11 canonical CSVs, now populated, plus `finding_affected_records.csv` (extra) |
| `04_json_documents/` | CoA / CoO / SDS JSON per document (`document_registry.file_path` points here) |
| `05_regulatory_rag/` | `faiss_ingestion_records.jsonl` (19 chunks), `rule_catalog.csv`, `rag_test_queries.json` |
| `06_knowledge_graph/` | Node/edge JSON + `neo4j/` CSVs and `import.cypher` |
| `07_expected_results/` | `test_case_manifest.csv` (case -> shipment -> expected status/findings), C15 trace example |
| `validate_dataset.py` | Integrity check + independent mini rule engine (stdlib only): `python validate_dataset.py` |

## Join keys
`supplier_id` (SUP-T3-nnn / SUP-T2-nnn / SUP-T1-nnn / SUP-MFG-001), `material_id` (MAT-001..008), `batch_id` (BATCH-nnn),
`shipment_id` (SHP-Cnn or SHP-Cnn-H1/H2/H3 = Tier3->2, Tier2->1, Tier1->Manufacturer), `document_id` (DOC-...),
`regulation_id`, `finding_id` (FND-Cnn-nnn), `decision_id` (DEC-Cnn). Verification date used everywhere: **2026-12-20**.

## Case map
| Case | Shipment (decision) | Expected | Trigger in the data |
|---|---|---|---|
| C01 | SHP-C01 | COMPLIANT | Paracetamol, all docs valid |
| C02 | SHP-C02 | NON_COMPLIANT | CoA expiry 2026-09-30 < 2026-12-20 |
| C03 | SHP-C03 | NON_COMPLIANT | `batch_id` empty in DOC-C03-COA |
| C04 | SHP-C04 | NON_COMPLIANT | Magnesium content 3.6 % vs 4.0-5.0 % (CoA still says "Complies") |
| C05 | SHP-C05 | COMPLIANT | Valid CoO with origin evidence |
| C06 | SHP-C06 | NON_COMPLIANT | CoO = India; CoA site and batch_master = USA |
| C07 | SHP-C07 | COMPLIANT | Valid SDS (16 sections) |
| C08 | SHP-C08 | NON_COMPLIANT | SDS missing Section 9 |
| C09 | SHP-C09-H3 | COMPLIANT | T3->T2->T1->Mfg, BATCH-401 throughout |
| C10 | SHP-C10-H3 | NON_COMPLIANT | BATCH-101 / 101 / 205 / 205, no transformation record |
| C11 | SHP-C11-H3 | REVIEW_REQUIRED | No T3->T2 relationship or shipment; nothing inferred |
| C12 | SHP-C12-H3 | NON_COMPLIANT | Lactose Monohydrate (A), A, then Lactose Anhydrous (B) |
| C13 | (RAG query) | RETRIEVAL_SUCCESS | See `rag_test_queries.json` |
| C14 | SHP-C14 | REVIEW_REQUIRED | MAT-008 has no specification rows |
| C15 | trace BATCH-401 | TRACEABILITY_VERIFIED | `07_expected_results/trace_example_BATCH-401.json` |

## Regulatory/RAG source status (updated)
- `05_regulatory_rag/faiss_ingestion_records.jsonl` now contains source-derived paraphrases from official FDA/ICH Q7, ICH Q9(R1), ICH Q10 and U.S. OSHA SDS Appendix D sources. These are the records to embed into FAISS at runtime.
- The original synthetic RAG rules have been preserved separately in `05_regulatory_rag/project_demo_rules/project_policy_rules.jsonl`. They are project demonstration policies, not regulations.
- `05_regulatory_rag/official_source_extracts/` contains source maps/extract notes and official links; it does not contain full PDF copies. Download the linked official PDFs separately if full-document ingestion is desired.
- `rule_catalog.csv` distinguishes source-supported checks from application-specific policies. In particular, the exact CoA JSON schema, expiry pass/fail gate, CoO cross-check, identical-tier batch matching, five-year SDS revision threshold and no-source REVIEW_REQUIRED behavior are project policies, not universal regulatory mandates.
- OSHA Appendix D is U.S.-specific: Sections 1–11 and 16 are required under that Appendix; Sections 12–15 are optional. Do not present it as Indian law.
- Synthetic supplier, shipment, batch, document and material-specification records remain unchanged. Numerical specification limits are illustrative and must not be presented as official pharmacopoeial limits.
- Cases C01–C15 and the existing synthetic JSON documents are retained as implementation test fixtures.

See `05_regulatory_rag/README_OFFICIAL_RAG.md` for the FAISS ingestion instructions and limitations.
