# ChainGuard PS2 Complete Dataset Starter Package

This package combines your previously inspected source files with blank canonical templates for the complete proposed ChainGuard system. It does NOT invent real pharmaceutical suppliers, tier links, shipments, batches, CoO/SDS documents, or regulatory text.

## Folders
- `01_existing_source_data_context_only`: generic supplier/material/procurement files. These are not verified pharmaceutical records and do not prove supplier tiers.
- `02_public_example_documents_research_peptide_only`: two CoA examples from the peptide toolkit. Their peptide-specific rules must not be generalized to APIs/excipients.
- `03_canonical_templates`: blank CSV templates for suppliers, tier relationships, materials, batches, shipments, documents, specifications, Neo4j relationships, findings, decisions and audit events.
- `04_json_templates`: blank CoA, CoO, SDS, FAISS ingestion and graph node/edge templates.
- `05_regulatory_sources`: official source URLs for regulatory and product references.

## Stable identifiers / joins
Use the same `supplier_id`, `material_id`, `batch_id`, `shipment_id`, `document_id`, `regulation_id`, `finding_id` and `decision_id` in all files. Only assign TIER_3, TIER_2, TIER_1 or MANUFACTURER when a source supports the relationship.

## Project mapping
1. Collection: supplier, relationships, materials, batches, shipments and document registry.
2. JSON + spaCy: CoA/CoO/SDS JSON; parse JSON, then apply spaCy to free-text fields for entity extraction.
3. RAG + FAISS: download authoritative regulatory PDFs, chunk with source/page/section metadata, embed and index.
4. Rule engine: use material specifications, document registry, supplier relationships and regulatory rules.
5. Neo4j + audit: use entity relationships, findings, decisions and audit trail.

## Critical cautions
- FDA NDC listing does not mean FDA approval and does not cover all APIs or unfinished drugs. It is not a supplier qualification database.
- Generic supplier certification is not proof of pharmaceutical GMP qualification.
- Plant-port mapping does not prove an actual shipment route. HS codes do not independently prove country of origin.
- Leave unavailable real-world records blank/UNKNOWN; do not infer missing links.
- The toolkit CoA samples are research-peptide examples, not universal pharmaceutical CoAs.
- Templates are not populated records. Obtain traceable public or authorized records before claiming a complete real-world dataset.
