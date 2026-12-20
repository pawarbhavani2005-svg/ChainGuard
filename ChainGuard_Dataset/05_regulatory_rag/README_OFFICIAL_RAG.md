# Official-source RAG corpus and project policy separation

## What goes into FAISS

`faiss_ingestion_records.jsonl` now contains only concise paraphrases grounded in identified official documents. Each record includes a stable chunk ID, source title, authority, official source URL, section, printed page, jurisdiction and verification status. Build embeddings and the FAISS index from this file at runtime. The embedding model name is intentionally not hard-coded; record the actual model/version used by your implementation.

## What must not be described as regulation

`project_demo_rules/project_policy_rules.jsonl` contains the original synthetic demonstration policies (CoA field schema, project expiry gate, CoO cross-check, tier matching, etc.). Keep these separate from the official regulatory corpus. If your application retrieves them, label them as **ChainGuard project validation policies**, not legal/regulatory text.

`rule_catalog.csv` now has `rule_basis` and `implementation_notes` columns to distinguish source-supported checks from project-specific checks.

## Important limits

- Q7 CoA provisions do not make every demo JSON key universally mandatory. The project schema can be stricter, but label it as an application rule.
- Q7 says expiry/retest dates should be supported by stability data; it does not define a universal expiry period for all materials.
- Q7 supports traceability of distributed APIs/intermediates; identical batch IDs at every tier are not a universal requirement. Preserve documented links when relabelling/repackaging changes identifiers.
- OSHA Appendix D is US-specific. It requires SDS sections 1–11 and 16; sections 12–15 are optional under that Appendix. Do not claim this is Indian law.
- The selected sources do not establish the demo CoO country-consistency schema as a universal regulatory requirement. Keep it labelled as project policy.
- Material specification limits and supplier/batch/shipment/document records remain synthetic demonstration data. Do not represent them as real commercial or pharmacopoeial data.

## Runtime FAISS steps

1. Load each JSONL record.
2. Generate embeddings from `text` using the embedding model selected in the application.
3. Store vectors in a FAISS index and persist the chunk metadata separately.
4. Embed the user's compliance question and retrieve top-k chunks.
5. Show the source title, section, page, jurisdiction and URL beside retrieved text.
6. Pass relevant source context to the rule-verification module.
7. Run application-specific rules separately and label their basis.
8. If no applicable material specification or source is found, return `REVIEW_REQUIRED`; do not invent numerical limits.

## Official source links

- FDA/ICH Q7: https://www.fda.gov/regulatory-information/search-fda-guidance-documents/q7-good-manufacturing-practice-guidance-active-pharmaceutical-ingredients-guidance-industry
- ICH Q9(R1): https://ich.org/guidelines/q9/
- ICH Q10: https://ich.org/guidelines/q10/
- OSHA SDS Appendix D (US only): https://www.osha.gov/laws-regs/regulations/standardnumber/1910/1910.1200AppD
