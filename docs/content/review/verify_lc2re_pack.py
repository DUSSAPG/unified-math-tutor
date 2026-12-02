"""Verify the LC-2R.E educator review package against the app's content.

Run from the repository root:  py -3 docs/content/review/verify_lc2re_pack.py
Prints PASS, or each failed check. Read-only: it never writes a file.

What it checks:
  * the manifest's content hash, asset hashes, per-question and per-worked-
    example hashes match the app's lesson, pack and registry files;
  * the LC-2R.D identity fingerprint (ids, checks, answers, keys) is unchanged;
  * the register has exactly the 62 assessment questions, in pack order, with
    the app's IDs, versions, structures, wording, answers and explanations,
    plus the 10 legacy practice questions marked as unresolved (C-6);
  * every worked example and every lesson paragraph appears verbatim in the
    review pack, and every question's wording appears there too;
  * the three review files match the manifest hashes;
  * nothing is marked approved, the form is blank, and no source-book or
    licensing-claim text appears in the package.
"""
import csv
import hashlib
import io
import json
import re
import sys
from pathlib import Path

ROOT = Path.cwd()
REVIEW = ROOT / "docs/content/review"
FINGERPRINT = "dda681f0b7463babad1726e1ad281257747891b79300a7a0867b270bf99754fa"
failures = []
checks = 0


def check(cond, what):
    global checks
    checks += 1
    if not cond:
        failures.append(what)


def canon(obj):
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


def sha(obj):
    return hashlib.sha256(canon(obj).encode("utf-8")).hexdigest()


def text(path):
    return Path(path).read_bytes().decode("utf-8-sig").replace("\r\n", "\n")


def load(rel):
    return json.loads(text(ROOT / rel))


manifest = json.loads(text(REVIEW / "LC2RE_MANIFEST.json"))
paths = {a["role"]: a["path"] for a in manifest["assets"]}
L, LT, P, PT, R = (load(paths[k]) for k in ["lesson", "lessonText", "pack", "packText", "registry"])

# 1. Hashes and versions -------------------------------------------------
for a in manifest["assets"]:
    check(sha(load(a["path"])) == a["sha256"], "asset hash: " + a["path"])
check(sha({"lesson": {"structure": L, "text": LT}, "pack": {"structure": P, "text": PT}, "registry": R})
      == manifest["contentHash"], "contentHash")
v = manifest["versions"]
check(v["lessonContentVersion"] == L["contentVersion"], "lesson contentVersion")
check(v["packContentVersion"] == P["contentVersion"], "pack contentVersion")
check(v["registryVersion"] == R["registryVersion"], "registry version")
check(v["evidencePolicy"] == P["evidencePolicy"], "evidence policy")
check(manifest["lesson"]["sha256"] == sha({"structure": L, "text": LT}), "lesson hash")
check([w["id"] for w in manifest["lesson"]["workedExamples"]] == [e["id"] for e in L["workedExamples"]],
      "worked example ids")
for w, e in zip(manifest["lesson"]["workedExamples"], L["workedExamples"]):
    check(w["sha256"] == sha({"structure": e, "text": LT["workedExamples"][e["id"]]}), "worked example hash: " + e["id"])

items = P["items"]
check(len(items) == 62, "62 assessment items in the pack")
check([m["id"] for m in manifest["items"]] == [i["id"] for i in items], "manifest item ids and order")


def answer_value(i):
    a = i["answer"]
    if i["format"] == "mcq":
        return a["options"][a["correctIndex"]]["value"]
    if i["format"] == "integer":
        return str(a["value"])
    return ":".join(str(p) for p in a["parts"])


for m, i in zip(manifest["items"], items):
    check(m["sha256"] == sha({"structure": i, "text": PT["items"][i["id"]]}), "item hash: " + i["id"])
    check(m["contentVersion"] == i["contentVersion"], "item version: " + i["id"])
    check(m["answerValue"] == answer_value(i), "item answer: " + i["id"])
    check(m["exposureKey"] == i["exposureKey"], "item exposure key: " + i["id"])

lines = []
for i in items:
    a = i["answer"]
    ans = [o["value"] for o in a["options"]] if "options" in a else a
    ci = a.get("correctIndex")
    lines.append("|".join([i["id"], i["exposureKey"], json.dumps(i["check"], separators=(",", ":"), ensure_ascii=False),
                           json.dumps(ans, separators=(",", ":"), ensure_ascii=False), "" if ci is None else str(ci)]))
fp = hashlib.sha256("\n".join(lines).encode("utf-8")).hexdigest()
check(fp == FINGERPRINT == manifest["identityFingerprintLC2RD"], "LC-2R.D identity fingerprint")

# 2. Register ---------------------------------------------------------------
rows = list(csv.DictReader(io.StringIO(text(REVIEW / "LC2RE_QUESTION_REGISTER.csv"))))
assessed = [r for r in rows if r["row_type"] == "assessment_item"]
legacy = [r for r in rows if r["row_type"] == "legacy_practice"]
check(len(assessed) == 62, "register: 62 assessment rows")
check(len(legacy) == 10, "register: 10 legacy rows")
check(len(rows) == 72, "register: no other rows")
check([r["id"] for r in assessed] == [i["id"] for i in items], "register: ids in pack order")
structures = {s["structureId"] for s in R["structures"]}
check(len(structures) == 15, "registry: 15 structures")
for r, i in zip(assessed, items):
    t = PT["items"][i["id"]]
    tag = "register " + i["id"] + ": "
    check(r["content_class"] == "original", tag + "content class")
    check(r["objective_id"] == i["objectiveId"], tag + "objective")
    check(r["structure_id"] == i["structureId"] and i["structureId"] in structures, tag + "structure")
    check(r["difficulty"] == str(i["difficulty"]), tag + "difficulty")
    check(r["format"] == i["format"], tag + "format")
    check(r["content_version"] == str(i["contentVersion"]), tag + "content version")
    check(r["review_status"] == i["reviewStatus"] == "pending_educational_review", tag + "review status")
    check(r["authorship"] == "original" and r["sources"] == "none" and i["provenance"]["sources"] == [],
          tag + "provenance")
    check(r["prompt"] == t["prompt"], tag + "prompt")
    check(r["explanation"] == "\n".join(t["steps"]), tag + "explanation")
    check(r["correct_answer_value"] == answer_value(i), tag + "answer value")
    check(r["correct_answer_text"] == t["answerText"], tag + "answer text")
    check(r["exposure_key"] == i["exposureKey"], tag + "exposure key")
    check(r["item_sha256"] == sha({"structure": i, "text": t}), tag + "item hash")
    check(r["reviewer_outcome"] == r["reviewer_comment"] == r["required_correction"] == "", tag + "reviewer columns blank")
    if i["format"] == "mcq":
        opts = i["answer"]["options"]
        authored = r["options_authored"].split("\n")
        check([x.split(" [")[0] for x in authored] == [o["value"] for o in opts], tag + "authored options")
        for x, o in zip(authored, opts):
            label = o.get("misconception") or "correct"
            check(x.split(" [", 1)[1].startswith(label), tag + "option label " + o["value"])
        shown = [x[3:] for x in r["options_as_shown"].split("\n")]
        cur = i["check"].get("currency") or ""
        check(sorted(shown) == sorted(cur + o["value"] for o in opts), tag + "shown options are the authored ones")
        k = "ABCD".index(r["correct_option_shown"])
        check(shown[k] == cur + answer_value(i), tag + "shown correct option")
        if not cur:
            check(not any("£" in s for s in shown), tag + "no currency on non-money options")
    else:
        check(r["target_misconceptions"] == ";".join(i["targetMisconceptions"]), tag + "typed targets")
bank_ids = {x["sourceQuestionId"]: x["contentRef"] for x in L["practice"]["items"]}
bank = {}
for line in text(ROOT / manifest["legacyPractice"]["path"]).splitlines():
    if line.strip():
        b = json.loads(line)
        if b["id"] in bank_ids:
            bank[b["id"]] = b
for r, x in zip(legacy, L["practice"]["items"]):
    b = bank[x["sourceQuestionId"]]
    check(r["id"] == x["contentRef"] and r["content_class"] == "legacy_bank_unresolved_c6"
          and r["evidence_role"] == "practice_only", "legacy row: " + x["contentRef"])
    check(r["prompt"] == b["stem"] and r["correct_answer_value"] == b["answer_value"], "legacy text: " + x["contentRef"])
    check(r["item_sha256"] == sha(b), "legacy hash: " + x["contentRef"])
for m, x in zip(manifest["legacyPractice"]["items"], L["practice"]["items"]):
    check(m["sha256"] == sha(bank[x["sourceQuestionId"]]), "manifest legacy hash: " + x["contentRef"])

# 3. Review pack text -------------------------------------------------------
pack_md = text(REVIEW / "LC2RE_EDUCATOR_REVIEW_PACK.md")
for e in L["workedExamples"]:
    t = LT["workedExamples"][e["id"]]
    for s in [t["title"], t["problem"], t["answer"]] + [x for st in t["steps"] for x in st.values()]:
        check(s in pack_md, "pack: worked example text verbatim (" + e["id"] + "): " + s[:40])
for s in LT["sections"].values():
    for para in s["paragraphs"] + [s["heading"], s["keyPoint"]]:
        check(para in pack_md, "pack: lesson text verbatim: " + para[:40])
for o in LT["objectives"].values():
    check(o in pack_md, "pack: objective text")
for i in items:
    check(PT["items"][i["id"]]["prompt"] in pack_md, "pack: question wording " + i["id"])
check(manifest["contentHash"] in pack_md, "pack: quotes the content hash")
form = text(REVIEW / "LC2RE_REVIEW_FORM.md")
check(manifest["contentHash"] in form, "form: quotes the content hash")
for field in ["Full name", "Professional role", "Review date", "Date signed"]:
    check(re.search(r"^\| " + re.escape(field) + r" \| \|$", form, re.M) is not None, "form: blank field " + field)
check(form.count("- [x]") == 0 and form.count("- [X]") == 0, "form: no outcome ticked")

# 4. Deliverable hashes -----------------------------------------------------
for d in manifest["deliverables"]:
    check(hashlib.sha256(text(ROOT / d["path"]).encode("utf-8")).hexdigest() == d["sha256"],
          "deliverable hash: " + d["path"])

# 5. No approval, no source-book or licensing-claim text --------------------
check(manifest["status"]["approvalRecorded"] is False, "manifest: no approval recorded")
for obj, name in [(L, "lesson"), (P, "pack"), (R, "registry")]:
    check(obj["reviewStatus"] == "pending_educational_review", name + ": pending review")
check('"approved"' not in canon(P) + canon(L) + canon(R), "assets: nothing marked approved")
FORBIDDEN = [r"licen[cs]ed under", r"under (a|the) licen[cs]e", r"\bCC[- ]BY\b", r"creative commons",
             r"public domain", r"royalty[- ]free", r"©", r"copyright \d", r"all rights reserved",
             r"used with permission", r"permission (has been |was )?granted", r"\bISBN\b",
             r"\bPearson\b", r"\bCGP\b", r"Collins", r"Oxford University Press", r"Cambridge University Press",
             r"Hodder", r"\bWhite Rose\b", r"\bp\. ?\d+\b", r"\bpage \d+\b"]
package = pack_md + form + text(REVIEW / "LC2RE_QUESTION_REGISTER.csv") + text(REVIEW / "LC2RE_MANIFEST.json")
for pat in FORBIDDEN:
    check(re.search(pat, package, re.I) is None, "package: no '" + pat + "'")

if failures:
    print("FAIL (" + str(len(failures)) + " of " + str(checks) + " checks)")
    for f in failures:
        print("  - " + f)
    sys.exit(1)
print("PASS (" + str(checks) + " checks)")
