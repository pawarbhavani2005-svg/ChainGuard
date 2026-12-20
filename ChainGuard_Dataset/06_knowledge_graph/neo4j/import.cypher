// ChainGuard synthetic dataset - Neo4j import. Copy 06_knowledge_graph/neo4j/*.csv into Neo4j's import folder.

CREATE CONSTRAINT supplier_id IF NOT EXISTS FOR (n:Supplier) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Supplier.csv' AS row
MERGE (n:Supplier {node_id: row.node_id}) SET n.country = row.country, n.gmp_status = row.gmp_status, n.qualification_status = row.qualification_status, n.supplier_name = row.supplier_name, n.supplier_tier = row.supplier_tier;

CREATE CONSTRAINT material_id IF NOT EXISTS FOR (n:Material) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Material.csv' AS row
MERGE (n:Material {node_id: row.node_id}) SET n.cas_number = row.cas_number, n.material_name = row.material_name, n.material_type = row.material_type;

CREATE CONSTRAINT batch_id IF NOT EXISTS FOR (n:Batch) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Batch.csv' AS row
MERGE (n:Batch {node_id: row.node_id}) SET n.country_of_origin = row.country_of_origin, n.expiry_date = row.expiry_date, n.manufacturer_supplier_id = row.manufacturer_supplier_id, n.manufacturing_date = row.manufacturing_date, n.material_id = row.material_id, n.quantity = row.quantity, n.unit = row.unit;

CREATE CONSTRAINT shipment_id IF NOT EXISTS FOR (n:Shipment) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Shipment.csv' AS row
MERGE (n:Shipment {node_id: row.node_id}) SET n.batch_id = row.batch_id, n.destination_country = row.destination_country, n.dispatch_date = row.dispatch_date, n.downstream_supplier_id = row.downstream_supplier_id, n.material_id = row.material_id, n.origin_country = row.origin_country, n.purchase_order_id = row.purchase_order_id, n.quantity = row.quantity, n.receipt_date = row.receipt_date, n.upstream_supplier_id = row.upstream_supplier_id;

CREATE CONSTRAINT document_id IF NOT EXISTS FOR (n:Document) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Document.csv' AS row
MERGE (n:Document {node_id: row.node_id}) SET n.batch_id = row.batch_id, n.document_number = row.document_number, n.document_status = row.document_status, n.document_type = row.document_type, n.expiry_date = row.expiry_date, n.issue_date = row.issue_date, n.material_id = row.material_id, n.supplier_id = row.supplier_id;

CREATE CONSTRAINT regulation_id IF NOT EXISTS FOR (n:Regulation) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Regulation.csv' AS row
MERGE (n:Regulation {node_id: row.node_id}) SET n.issuing_authority = row.issuing_authority, n.jurisdiction = row.jurisdiction, n.title = row.title;

CREATE CONSTRAINT finding_id IF NOT EXISTS FOR (n:Finding) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Finding.csv' AS row
MERGE (n:Finding {node_id: row.node_id}) SET n.expected_requirement = row.expected_requirement, n.finding_code = row.finding_code, n.observed_value = row.observed_value, n.review_status = row.review_status, n.rule_id = row.rule_id, n.severity = row.severity;

CREATE CONSTRAINT decision_id IF NOT EXISTS FOR (n:Decision) REQUIRE n.node_id IS UNIQUE;
LOAD CSV WITH HEADERS FROM 'file:///nodes_Decision.csv' AS row
MERGE (n:Decision {node_id: row.node_id}) SET n.decision_reason = row.decision_reason, n.decision_status = row.decision_status, n.decision_timestamp = row.decision_timestamp, n.rule_set_version = row.rule_set_version;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Batch' AND row.predicate='HAS_DOCUMENT' AND row.object_type='Document'
MATCH (a:Batch {node_id: row.subject_id}), (b:Document {node_id: row.object_id})
MERGE (a)-[r:HAS_DOCUMENT {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Batch' AND row.predicate='HAS_FINDING' AND row.object_type='Finding'
MATCH (a:Batch {node_id: row.subject_id}), (b:Finding {node_id: row.object_id})
MERGE (a)-[r:HAS_FINDING {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Document' AND row.predicate='HAS_FINDING' AND row.object_type='Finding'
MATCH (a:Document {node_id: row.subject_id}), (b:Finding {node_id: row.object_id})
MERGE (a)-[r:HAS_FINDING {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Finding' AND row.predicate='RESULTED_IN' AND row.object_type='Decision'
MATCH (a:Finding {node_id: row.subject_id}), (b:Decision {node_id: row.object_id})
MERGE (a)-[r:RESULTED_IN {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Material' AND row.predicate='HAS_BATCH' AND row.object_type='Batch'
MATCH (a:Material {node_id: row.subject_id}), (b:Batch {node_id: row.object_id})
MERGE (a)-[r:HAS_BATCH {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Material' AND row.predicate='HAS_DOCUMENT' AND row.object_type='Document'
MATCH (a:Material {node_id: row.subject_id}), (b:Document {node_id: row.object_id})
MERGE (a)-[r:HAS_DOCUMENT {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Regulation' AND row.predicate='GOVERNS' AND row.object_type='Document'
MATCH (a:Regulation {node_id: row.subject_id}), (b:Document {node_id: row.object_id})
MERGE (a)-[r:GOVERNS {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Shipment' AND row.predicate='CONTAINS' AND row.object_type='Batch'
MATCH (a:Shipment {node_id: row.subject_id}), (b:Batch {node_id: row.object_id})
MERGE (a)-[r:CONTAINS {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Shipment' AND row.predicate='HAS_DOCUMENT' AND row.object_type='Document'
MATCH (a:Shipment {node_id: row.subject_id}), (b:Document {node_id: row.object_id})
MERGE (a)-[r:HAS_DOCUMENT {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Shipment' AND row.predicate='HAS_FINDING' AND row.object_type='Finding'
MATCH (a:Shipment {node_id: row.subject_id}), (b:Finding {node_id: row.object_id})
MERGE (a)-[r:HAS_FINDING {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Shipment' AND row.predicate='RESULTED_IN' AND row.object_type='Decision'
MATCH (a:Shipment {node_id: row.subject_id}), (b:Decision {node_id: row.object_id})
MERGE (a)-[r:RESULTED_IN {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Supplier' AND row.predicate='HAS_DOCUMENT' AND row.object_type='Document'
MATCH (a:Supplier {node_id: row.subject_id}), (b:Document {node_id: row.object_id})
MERGE (a)-[r:HAS_DOCUMENT {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Supplier' AND row.predicate='SUPPLIES' AND row.object_type='Material'
MATCH (a:Supplier {node_id: row.subject_id}), (b:Material {node_id: row.object_id})
MERGE (a)-[r:SUPPLIES {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

LOAD CSV WITH HEADERS FROM 'file:///relationships.csv' AS row
WITH row WHERE row.subject_type='Supplier' AND row.predicate='SUPPLIES' AND row.object_type='Supplier'
MATCH (a:Supplier {node_id: row.subject_id}), (b:Supplier {node_id: row.object_id})
MERGE (a)-[r:SUPPLIES {relationship_id: row.relationship_id}]->(b) SET r.source_document_id=row.source_document_id, r.evidence_field=row.evidence_field, r.verification_status=row.verification_status;

// Case 15 trace example:
// MATCH (s:Shipment {node_id:'SHP-C09-H3'})-[:CONTAINS]->(b:Batch)<-[:HAS_BATCH]-(m:Material) OPTIONAL MATCH (b)<-[:CONTAINS]-(allS:Shipment) OPTIONAL MATCH (allS)-[:HAS_DOCUMENT]->(doc:Document) OPTIONAL MATCH (allS)-[:RESULTED_IN]->(dec:Decision) RETURN s,b,m,allS,doc,dec;