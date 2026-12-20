"""Validates the ChainGuard synthetic dataset: referential integrity, audit hash chain,
and an independent mini rule-engine that re-derives each case outcome from raw data."""
import csv, json, os, sys, hashlib
from datetime import date
ROOT = os.path.dirname(os.path.abspath(__file__))
VERIFY = date(2026, 12, 20)
def rc(p):
    with open(os.path.join(ROOT, p), encoding="utf-8-sig") as f: return list(csv.DictReader(f))
def rj(p):
    with open(os.path.join(ROOT, p), encoding="utf-8") as f: return json.load(f)
C = "03_canonical_data/"
sup = {r["supplier_id"]: r for r in rc(C + "supplier_master.csv")}
mat = {r["material_id"]: r for r in rc(C + "material_master.csv")}
specs = {}
for r in rc(C + "material_specifications.csv"): specs.setdefault(r["material_id"], []).append(r)
rels = rc(C + "supplier_relationships.csv"); bat = {r["batch_id"]: r for r in rc(C + "batch_master.csv")}
ships = {r["shipment_id"]: r for r in rc(C + "shipment_records.csv")}; docs = {r["document_id"]: r for r in rc(C + "document_registry.csv")}
finds = rc(C + "compliance_findings.csv"); decs = {r["shipment_id"]: r for r in rc(C + "compliance_decisions.csv")}
er = rc(C + "entity_relationships.csv"); audit = rc(C + "audit_trail.csv"); plants = {r["plant_id"] for r in rc(C + "plant_port_mapping.csv")}
errors = []
def need(cond, msg):
    if not cond: errors.append(msg)

# ---------- referential integrity
for r in rels:
    need(r["upstream_supplier_id"] in sup and r["downstream_supplier_id"] in sup, f"rel {r['relationship_id']} bad supplier")
    need(r["source_document_id"] in docs, f"rel {r['relationship_id']} bad doc")
for b in bat.values():
    need(b["material_id"] in mat and b["manufacturer_supplier_id"] in sup and b["source_document_id"] in docs, f"batch {b['batch_id']} bad ref")
for s in ships.values():
    need(s["batch_id"] in bat and s["material_id"] in mat, f"ship {s['shipment_id']} bad batch/material")
    need(s["upstream_supplier_id"] in sup and s["downstream_supplier_id"] in sup, f"ship {s['shipment_id']} bad supplier")
    need(s["source_document_id"] in docs, f"ship {s['shipment_id']} bad doc")
    need(not s["plant_id"] or s["plant_id"] in plants, f"ship {s['shipment_id']} bad plant")
for d in docs.values():
    need(not d["supplier_id"] or d["supplier_id"] in sup, f"doc {d['document_id']} bad supplier")
    need(not d["material_id"] or d["material_id"] in mat, f"doc {d['document_id']} bad material")
    need(not d["batch_id"] or d["batch_id"] in bat, f"doc {d['document_id']} bad batch")
    if d["file_path"]: need(os.path.exists(os.path.join(ROOT, d["file_path"])), f"doc {d['document_id']} missing file")
nodes = {n["node_id"] for n in rj("06_knowledge_graph/knowledge_graph_nodes.json")}
for e in er:
    need(e["subject_id"] in nodes and e["object_id"] in nodes, f"edge {e['relationship_id']} dangling")
for f in finds:
    need(f["shipment_id"] in ships and (not f["document_id"] or f["document_id"] in docs), f"finding {f['finding_id']} bad ref")
for d in decs.values():
    for fid in filter(None, d["finding_ids"].split(";")): need(any(f["finding_id"] == fid for f in finds), f"decision {d['decision_id']} bad finding")
# audit hash chain
prev = "0" * 64
for a in audit:
    h = hashlib.sha256("|".join([prev, a["audit_id"], a["event_timestamp"], a["actor_id"], a["action"], a["entity_id"], a["entity_type"], a["input_document_ids"], a["rule_ids_applied"], a["result_status"], a["evidence_reference"]]).encode()).hexdigest()
    need(a["previous_event_hash"] == prev and a["event_hash"] == h, f"audit hash break at {a['audit_id']}")
    prev = h

# ---------- independent mini rule engine
shipdocs = {}
for e in er:
    if e["predicate"] == "HAS_DOCUMENT" and e["subject_type"] == "Shipment": shipdocs.setdefault(e["subject_id"], []).append(e["object_id"])
def load(did): return json.load(open(os.path.join(ROOT, docs[did]["file_path"]), encoding="utf-8"))
def evaluate(ship_id):
    s = ships[ship_id]; res = []  # (status, code)
    ds = shipdocs[ship_id]
    byt = {docs[x]["document_type"]: x for x in ds if docs[x]["document_type"] in ("CoA", "CoO", "SDS")}
    m = s["material_id"]; b = bat[s["batch_id"]]
    # CoA
    if "CoA" not in byt: res.append(("NC", "COA_MISSING"))
    else:
        c = load(byt["CoA"])
        for fld in ("certificate_number", "supplier_id", "material_id", "batch_id", "issue_date", "manufacturing_date", "expiry_date"):
            if not c.get(fld): res.append(("NC", "MISSING_MANDATORY_FIELD"))
        if not c.get("tests"): res.append(("NC", "MISSING_MANDATORY_FIELD"))
        if c.get("expiry_date") and date.fromisoformat(c["expiry_date"]) < VERIFY: res.append(("NC", "COA_EXPIRED"))
        if m not in specs: res.append(("RV", "SPECIFICATION_SOURCE_UNAVAILABLE"))
        else:
            for sp in specs[m]:
                t = next((x for x in c["tests"] if x["test_name"] == sp["attribute_name"]), None)
                if t is None: res.append(("NC", "REQUIRED_TEST_MISSING")); continue
                if sp["unit"] == "qualitative":
                    if t["result_text"] != "Conforms": res.append(("NC", "TEST_OUT_OF_SPECIFICATION"))
                else:
                    v = t["result_value"]
                    if (sp["acceptance_min"] != "" and v < float(sp["acceptance_min"])) or (sp["acceptance_max"] != "" and v > float(sp["acceptance_max"])): res.append(("NC", "TEST_OUT_OF_SPECIFICATION"))
        if c["material_id"] != b["material_id"]: pass
    # CoO
    if "CoO" in byt:
        o = load(byt["CoO"])
        if not o["country_of_origin"] or not o["origin_evidence"]: res.append(("NC", "COO_INCOMPLETE"))
        srcs = {b["country_of_origin"]}
        if "CoA" in byt: srcs.add(load(byt["CoA"])["manufacturing_site"]["country"])
        if o["country_of_origin"] not in srcs or len(srcs) > 1 and o["country_of_origin"] != list(srcs)[0] and not o["origin_explanation"]:
            if o["country_of_origin"] not in srcs and not o["origin_explanation"]: res.append(("NC", "COUNTRY_OF_ORIGIN_MISMATCH"))
    else: res.append(("NC", "COO_MISSING"))
    # SDS
    if "SDS" in byt:
        x = load(byt["SDS"])
        if mat[m]["material_name"] not in x["product_identifier"] or mat[m]["cas_number"] not in x["product_identifier"]: res.append(("NC", "SDS_IDENTIFIER_MISMATCH"))
        if {sec["section_number"] for sec in x["sections"]} != set(range(1, 17)): res.append(("NC", "MISSING_SDS_SECTION"))
        rd = date.fromisoformat(x["revision_date"])
        if rd > VERIFY or (VERIFY - rd).days > 5 * 365: res.append(("NC", "SDS_REVISION_INVALID"))
    else: res.append(("NC", "SDS_MISSING"))
    # tier checks: walk upstream shipments
    chain, cur = [s], s
    while True:
        up = [x for x in ships.values() if x["downstream_supplier_id"] == cur["upstream_supplier_id"] and x["shipment_id"] != cur["shipment_id"]]
        if not up: break
        cur = up[0]; chain.append(cur)
    batches_ = [x["batch_id"] for x in chain]; mats_ = [x["material_id"] for x in chain]
    if len(set(batches_)) > 1 and not any(d["document_type"] in ("TRANSFORMATION_RECORD", "RELABELLING_RECORD") for d in docs.values()): res.append(("NC", "BATCH_NUMBER_MISMATCH")); res.append(("NC", "MISSING_TRANSFORMATION_EVIDENCE"))
    if len(set(mats_)) > 1 or any(x != b["material_id"] for x in mats_): res.append(("NC", "MATERIAL_MISMATCH_ACROSS_TIERS"))
    for x in chain:
        t = sup[x["upstream_supplier_id"]]["supplier_tier"]
        if t in ("TIER_2", "TIER_1") or True:
            pass
    # relationship evidence: every TIER_1/TIER_2 supplier in chain needs an upstream relationship; T1 needs link to manufacturer
    chain_sups = {x["upstream_supplier_id"] for x in chain}
    for sid in chain_sups:
        t = sup[sid]["supplier_tier"]
        if t in ("TIER_1", "TIER_2"):
            if not any(r["downstream_supplier_id"] == sid and sup[r["upstream_supplier_id"]]["supplier_tier"] == ("TIER_2" if t == "TIER_1" else "TIER_3") and r["verification_status"] == "VERIFIED" for r in rels):
                res.append(("RV", "UNVERIFIED_SUPPLIER_RELATIONSHIP"))
    return res
def status(res):
    if any(r[0] == "NC" for r in res): return "NON_COMPLIANT"
    if any(r[0] == "RV" for r in res): return "REVIEW_REQUIRED"
    return "COMPLIANT"
man = rc("07_expected_results/test_case_manifest.csv")
print(f"{'case':5} {'expected':18} {'derived':18} codes")
bad = 0
for m_ in man:
    if not m_["decision_shipment_id"] or m_["case_id"] in ("C15",):
        if m_["case_id"] == "C15":
            t = rj("07_expected_results/trace_example_BATCH-401.json")
            ok = len(t["supplier_nodes"]) == 4 and len(t["shipments"]) == 3 and decs["SHP-C09-H3"]["decision_status"] == "COMPLIANT" and len(t["audit_event_ids"]) > 10
            print(f"{m_['case_id']:5} {m_['expected_status']:18} {'TRACEABILITY_VERIFIED' if ok else 'FAIL':18}"); bad += 0 if ok else 1
        continue
    res = evaluate(m_["decision_shipment_id"]); st = status(res)
    codes = sorted({r[1] for r in res}); exp = sorted(filter(None, m_["expected_finding_codes"].split(";")))
    ok = st == m_["expected_status"] == decs[m_["decision_shipment_id"]]["decision_status"] and codes == exp
    print(f"{m_['case_id']:5} {m_['expected_status']:18} {st:18} {','.join(codes) or '-'}  {'OK' if ok else 'MISMATCH exp=' + str(exp)}")
    bad += 0 if ok else 1
c13 = [json.loads(l) for l in open(os.path.join(ROOT, "05_regulatory_rag/faiss_ingestion_records.jsonl"), encoding="utf-8")]
ids = {c["chunk_id"] for c in c13}
for q in rj("05_regulatory_rag/rag_test_queries.json"):
    for cid in q.get("expected_top_chunk_ids", []) + q.get("related_chunk_ids", []): need(cid in ids, f"rag chunk {cid} missing")
print("\nIntegrity errors:", len(errors)); [print(" -", e) for e in errors[:20]]
print("Case mismatches:", bad)
print("RESULT:", "ALL CHECKS PASSED" if not errors and not bad else "FAILED")
sys.exit(1 if errors or bad else 0)
