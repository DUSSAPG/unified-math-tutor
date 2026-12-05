#!/usr/bin/env python3
"""Educational-approval gate for structured lessons in a production release.

Usage: py scripts/lesson_release_gate.py --env prod

Reads `assets/config/lesson_availability.json` (the same file the app reads)
and blocks a production release when:

 * the configuration is missing or malformed, or lets production show
   content that is pending educational review;
 * a lesson enabled for production is not in `assets/lessons/index.json`, or
   its content cannot be read;
 * an enabled lesson has no valid, active approval record in
   `assets/lessons/approvals.json` for exactly its current content: the lesson
   and pack content versions, the structure-registry version, the content
   fingerprint, the authored text locale and every learner-facing scope must
   match, the record must name a reviewer and role, a review date that is
   not in the future, an acknowledgement, and a review record that exists in
   the repository;
 * a record for that exact content has been withdrawn, or a record is malformed;
 * an enabled lesson's index row does not declare its capabilities, declares
   them malformed, needs an answer format, input contract or evidence policy
   the app does not support, or declares them inaccurately (GCSE-F1A, CG-1).

The content's own `reviewStatus` field is never accepted as an approval.
With no lesson enabled for production the gate passes and every other release
check still runs. Mirrors `lib/services/lesson_availability_service.dart`;
the content fingerprint is the LC-2R.E review-manifest `contentHash`.

Exit codes: 0 pass, 1 blocked.
"""

from __future__ import annotations

import argparse
import datetime as _dt
import hashlib
import json
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

CONFIG = Path("assets/config/lesson_availability.json")
INDEX = Path("assets/lessons/index.json")
APPROVALS = Path("assets/lessons/approvals.json")
CONFIG_SCHEMA = "lesson-availability/v1"
APPROVALS_SCHEMA = "lesson-educational-approvals/v1"
AUTHORED_LOCALE = "en-GB"
ENV_KEYS = {"prod": "production"}
SCOPE_LEARN, SCOPE_WORKED, SCOPE_ASSESSMENT, SCOPE_LEGACY = (
    "lesson", "worked_examples", "assessment", "legacy_practice")
HASH = re.compile(r"^[0-9a-f]{64}$")
# GCSE-F1A (CG-1): what the app build supports. Mirrors
# LessonBuildCapabilities.current in lib/models/lesson/lesson_capabilities.dart;
# test/lesson_capabilities_test.dart fails if the two drift apart.
SUPPORTED_INPUT_CONTRACT = 2
SUPPORTED_ANSWER_FORMATS = {"mcq", "integer", "ratio", "signed_integer"}
SUPPORTED_EVIDENCE_POLICIES = {1, 2, 3}
CAPABILITY_KEYS = {"inputContractVersion", "answerFormats", "evidencePolicyVersion"}
DATE = re.compile(r"^\d{4}-\d{2}-\d{2}$")


@dataclass
class Result:
    enabled: list[str] = field(default_factory=list)
    approved: list[str] = field(default_factory=list)
    problems: list[str] = field(default_factory=list)

    @property
    def blocking(self) -> bool:
        return bool(self.problems)


def canonical(obj: object) -> str:
    return json.dumps(obj, sort_keys=True, separators=(",", ":"), ensure_ascii=False)


def content_hash(lesson: dict, lesson_text: dict, pack: dict | None = None,
                 pack_text: dict | None = None, registry: dict | None = None) -> str:
    content: dict = {"lesson": {"structure": lesson, "text": lesson_text}}
    if pack is not None:
        content["pack"] = {"structure": pack, "text": pack_text}
    if registry is not None:
        content["registry"] = registry
    return hashlib.sha256(canonical(content).encode("utf-8")).hexdigest()


def _load(root: Path, rel: str | Path) -> dict:
    data = json.loads((root / rel).read_text(encoding="utf-8-sig"))
    if not isinstance(data, dict):
        raise ValueError(f"{rel} is not a JSON object")
    return data


def _text(value: object) -> bool:
    return isinstance(value, str) and bool(value.strip())


def parse_config(root: Path, env: str) -> tuple[list[str], list[str]]:
    """(enabled lessons, problems) for `env`. Any problem blocks."""
    path = root / CONFIG
    if not path.is_file():
        return [], [f"{CONFIG.as_posix()} is missing"]
    try:
        data = json.loads(path.read_text(encoding="utf-8-sig"))
    except ValueError:
        return [], [f"{CONFIG.as_posix()} is not valid JSON"]
    if not isinstance(data, dict) or data.get("schema") != CONFIG_SCHEMA:
        return [], [f"{CONFIG.as_posix()}: schema must be {CONFIG_SCHEMA}"]
    envs = data.get("environments")
    entry = envs.get(ENV_KEYS[env]) if isinstance(envs, dict) else None
    if not isinstance(entry, dict):
        return [], [f"{CONFIG.as_posix()}: no '{ENV_KEYS[env]}' entry"]
    if set(entry) - {"enabledLessons", "allowPendingReview"}:
        return [], [f"{CONFIG.as_posix()}: unknown field in '{ENV_KEYS[env]}'"]
    lessons, pending = entry.get("enabledLessons"), entry.get("allowPendingReview")
    if (not isinstance(lessons, list) or not all(_text(l) for l in lessons)
            or len(set(lessons)) != len(lessons)):
        return [], [f"{CONFIG.as_posix()}: '{ENV_KEYS[env]}.enabledLessons' is malformed"]
    if not isinstance(pending, bool):
        return [], [f"{CONFIG.as_posix()}: '{ENV_KEYS[env]}.allowPendingReview' must be true or false"]
    if pending:
        return [], [f"{CONFIG.as_posix()}: production may not allow content pending educational review"]
    return list(lessons), []


def identity(root: Path, lesson_id: str) -> dict:
    """The content identity of `lesson_id`, mirroring LessonContentIdentity."""
    index = _load(root, INDEX)
    entries = [e for e in index.get("lessons", []) if e.get("lessonId") == lesson_id]
    if len(entries) != 1:
        raise LookupError(f"lesson '{lesson_id}' is not in {INDEX.as_posix()}")
    e = entries[0]
    lesson = _load(root, e["structureAsset"])
    lesson_text = _load(root, e["textAssets"][AUTHORED_LOCALE])
    locales = set(e["textAssets"])
    pack = pack_text = registry = None
    a = e.get("assessment")
    if a is not None:
        pack = _load(root, a["structureAsset"])
        pack_text = _load(root, a["textAssets"][AUTHORED_LOCALE])
        locales |= set(a["textAssets"])
        if pack.get("structureRegistry"):
            registry = _load(root, pack["structureRegistry"])
    practice = lesson.get("practice")
    scopes = {SCOPE_LEARN}
    if lesson.get("workedExamples"):
        scopes.add(SCOPE_WORKED)
    if pack is not None:
        scopes.add(SCOPE_ASSESSMENT)
    if isinstance(practice, dict) and practice.get("items"):
        scopes.add(SCOPE_LEGACY)
    return {
        "lessonId": lesson_id,
        "lessonContentVersion": lesson["contentVersion"],
        "assessmentPackId": pack.get("packId") if pack else None,
        "packContentVersion": pack.get("contentVersion") if pack else None,
        "registryVersion": registry.get("registryVersion") if registry else None,
        "contentHash": content_hash(lesson, lesson_text, pack, pack_text, registry),
        "textLocales": locales,
        "scopes": scopes,
    }


def capability_problem(root: Path, lesson_id: str) -> str | None:
    """Why `lesson_id`'s capability declaration is not accepted, or None.
    Mirrors checkLessonCapabilities (lesson_capabilities.dart)."""
    index = _load(root, INDEX)
    entries = [e for e in index.get("lessons", []) if e.get("lessonId") == lesson_id]
    if len(entries) != 1:
        return "capability declaration invalid (lesson not in the index)"
    e = entries[0]
    decl = e.get("capabilities")
    if decl is None:
        return "capability declaration missing"
    a = e.get("assessment")
    pack = _load(root, a["structureAsset"]) if a is not None else None
    if not isinstance(decl, dict) or set(decl) - CAPABILITY_KEYS:
        return "capability declaration invalid"
    contract, formats, policy = (decl.get("inputContractVersion"), decl.get("answerFormats"),
                                 decl.get("evidencePolicyVersion"))
    if (type(contract) is not int or contract < 1 or not isinstance(formats, list)
            or not all(isinstance(f, str) and f for f in formats) or len(set(formats)) != len(formats)
            or (policy is not None and type(policy) is not int) or (pack is not None and policy is None)):
        return "capability declaration invalid"
    if (contract > SUPPORTED_INPUT_CONTRACT or not set(formats) <= SUPPORTED_ANSWER_FORMATS
            or (policy is not None and policy not in SUPPORTED_EVIDENCE_POLICIES)):
        return "capability unsupported by this app build"
    if pack is None:
        return None if policy in (None, 1) else "capability declaration does not match the content"
    items, pack_policy = pack.get("items"), pack.get("evidencePolicy")
    # A pack without an evidencePolicy block binds as policy 2 (the LC-2 shape,
    # LessonAssessmentPack.bind); a present but malformed block still fails.
    pack_version = 2 if pack_policy is None else (
        pack_policy.get("version") if isinstance(pack_policy, dict) else None)
    if (not isinstance(items, list) or pack_version != policy
            or any(not isinstance(i, dict) or i.get("format") not in formats for i in items)):
        return "capability declaration does not match the content"
    return None


def record_problem(root: Path, r: object, today: _dt.date) -> str | None:
    """Why `r` is not a well-formed approval record, or None."""
    if not isinstance(r, dict):
        return "not an object"
    reviewer = r.get("reviewer")
    checks = [
        (_text(r.get("recordId")), "recordId"),
        (_text(r.get("lessonId")), "lessonId"),
        (r.get("assessmentPackId") is None or _text(r.get("assessmentPackId")), "assessmentPackId"),
        (type(r.get("lessonContentVersion")) is int, "lessonContentVersion"),
        (r.get("packContentVersion") is None or type(r.get("packContentVersion")) is int,
         "packContentVersion"),
        (r.get("registryVersion") is None or type(r.get("registryVersion")) is int, "registryVersion"),
        (isinstance(r.get("contentHash"), str) and bool(HASH.match(r["contentHash"])), "contentHash"),
        (_text(r.get("textLocale")), "textLocale"),
        (r.get("outcome") == "approved", "outcome must be 'approved'"),
        (r.get("status") in ("active", "withdrawn"), "status must be 'active' or 'withdrawn'"),
        (isinstance(r.get("scope"), list) and bool(r["scope"]) and all(_text(s) for s in r["scope"]),
         "scope"),
        (isinstance(reviewer, dict) and _text(reviewer.get("name")) and _text(reviewer.get("role")),
         "reviewer name and role"),
        (_text(r.get("acknowledgement")), "acknowledgement"),
        (_text(r.get("reviewRecord")), "reviewRecord"),
    ]
    for ok, what in checks:
        if not ok:
            return f"missing or malformed {what}"
    date = r.get("reviewDate")
    if not isinstance(date, str) or not DATE.match(date):
        return "missing or malformed reviewDate"
    try:
        if _dt.date.fromisoformat(date) > today:
            return "reviewDate is in the future"
    except ValueError:
        return "missing or malformed reviewDate"
    review_record = (root / r["reviewRecord"]).resolve()
    try:
        review_record.relative_to(root.resolve())
    except ValueError:
        return "reviewRecord is outside the repository"
    if not review_record.is_file():
        return f"reviewRecord {r['reviewRecord']} does not exist"
    return None


def check_lesson(root: Path, ident: dict, records: list, today: _dt.date) -> str | None:
    """None when a valid, active record approves exactly this content."""
    lesson_id = ident["lessonId"]
    concerning = [r for r in records if not isinstance(r, dict) or r.get("lessonId") in (lesson_id, None)]
    if not concerning:
        return "no educational approval record"
    for r in concerning:
        problem = record_problem(root, r, today)
        if problem:
            return f"approval record {r.get('recordId', '?') if isinstance(r, dict) else '?'}: {problem}"
    if any(r["status"] == "withdrawn" and r["contentHash"] == ident["contentHash"] for r in concerning):
        return "the approval of this content has been withdrawn"
    first = None
    for r in (r for r in concerning if r["status"] == "active"):
        if (r["lessonContentVersion"], r.get("assessmentPackId"), r.get("packContentVersion"),
                r.get("registryVersion")) != (ident["lessonContentVersion"], ident["assessmentPackId"],
                                              ident["packContentVersion"], ident["registryVersion"]):
            problem = "content versions do not match the approval"
        elif r["contentHash"] != ident["contentHash"]:
            problem = "content fingerprint does not match the approval"
        elif ident["textLocales"] != {r["textLocale"]}:
            problem = f"text locales {sorted(ident['textLocales'])} are not exactly the approved {r['textLocale']}"
        elif not ident["scopes"] <= set(r["scope"]):
            problem = f"approval scope lacks {sorted(ident['scopes'] - set(r['scope']))}"
        else:
            return None
        first = first or f"approval record {r['recordId']}: {problem}"
    return first or "the approval of this content has been withdrawn"


def evaluate(root: Path, env: str = "prod", today: _dt.date | None = None) -> Result:
    today = today or _dt.date.today()
    result = Result()
    enabled, problems = parse_config(root, env)
    result.enabled = enabled
    result.problems += problems
    if problems or not enabled:
        return result
    records: list = []
    path = root / APPROVALS
    if path.is_file():
        try:
            data = json.loads(path.read_text(encoding="utf-8-sig"))
        except ValueError:
            data = None
        if (not isinstance(data, dict) or data.get("schema") != APPROVALS_SCHEMA
                or not isinstance(data.get("records"), list)):
            result.problems.append(f"{APPROVALS.as_posix()} is malformed")
            return result
        records = data["records"]
    for lesson_id in enabled:
        try:
            ident = identity(root, lesson_id)
        except (OSError, ValueError, KeyError, LookupError, TypeError) as exc:
            result.problems.append(f"{lesson_id}: content unreadable ({type(exc).__name__}: {exc})")
            continue
        try:
            capability = capability_problem(root, lesson_id)
        except (OSError, ValueError, KeyError, LookupError, TypeError) as exc:
            capability = f"capability declaration invalid ({type(exc).__name__})"
        if capability:
            result.problems.append(f"{lesson_id}: {capability}")
            continue
        problem = check_lesson(root, ident, records, today)
        if problem:
            result.problems.append(f"{lesson_id}: {problem}")
        else:
            result.approved.append(lesson_id)
    return result


def report(result: Result) -> None:
    print(f"lessons enabled for production: {len(result.enabled)}"
          + (f" ({', '.join(result.enabled)})" if result.enabled else ""))
    print(f"lessons with valid educational approval: {len(result.approved)}")
    for p in result.problems:
        print(f"  BLOCKED: {p}")
    print("RESULT: " + ("BLOCKED" if result.blocking else "PASS"))


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--env", choices=sorted(ENV_KEYS), required=True)
    args = parser.parse_args(argv)
    result = evaluate(Path("."), args.env)
    report(result)
    return 1 if result.blocking else 0


if __name__ == "__main__":
    sys.exit(main())
