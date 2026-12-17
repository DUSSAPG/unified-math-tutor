# MI-CURR-04 — Verified Curriculum Candidate Package: Flutter Integration Spike

Date: 2026-12-15. Worktree `unified_math_tutor_product01`, branch
`integration/mi-product-01`, baseline `1961bd4` (MI-PRODUCT-03, complete and
clean before this work). Host only: no Pixel, no APK, no push, merge or
deployment.

**Result:** Flutter parses and displays all 60 MI-CURR-03 candidates in a
developer-only viewer. Mathematical verification and the pending educator
review are both preserved and shown separately. Host acceptance: **PASS**.
Device: **NOT TESTED**. Learner-facing educational acceptance: **NO-GO**.
Public release: **NO-GO**.

## 1. Baseline and preservation

| Item | State |
|---|---|
| Product worktree | `integration/mi-product-01` at `1961bd4`, clean before the work |
| MI-PRODUCT-03 | Complete (`1961bd4`); not repeated |
| Existing MI-CURR-04 or equivalent | None found in `lib`, `test`, `docs` or `tool` |
| WSL repository | `~/math-intelligence-lab` at `49198a139c059c12915ce9646c9bab1b1fb11215`; only the pre-existing untracked `docs/reports/mi_p3b3a/Owner_Sign Off/`; nothing written |
| Protected checkout | `feature/math-intelligence-v2` `5f49c50`, 24 entries, fingerprint `6ffe17451c970287`, unchanged |
| Other worktrees | int02 `1d07776`, mi_ai15 `b2c6ddc`, Codex mi-ai-14 `4300876`, Codex mi-ai-25 `10a537a`: all clean and unchanged |

The WSL pipeline was only read. No source book was processed.

## 2. Package origin and checksum

Source: `~/math-intelligence-lab/var/flutter_lesson_candidates/MI-CURR-03-v1-20261215/candidate-package.zip`
(WSL export commit `49198a1`; documented in the lab's
`docs/MI_CURR_03_FLUTTER_EXPORT_VALIDATION.md`).

| File | Bytes | SHA-256 |
|---|---:|---|
| `candidate-package.zip` | 1,514,337 | `e9788bdfd5f70802be34a6555e0b5f17b947ea8541624ea214623402400e17fe` |
| `DEVELOPMENT_ONLY.txt` | 1,000 | `c58bbf831d7cd98021f5ec0e791ee0090b1795246f26118ce1dfa1194269da53` |
| `contract.schema.json` | 54,077 | `92ff7b43cfb9929033acfb815b9b8e3a6e5dc46cb59338aee8150d9ecf9b00cb` |
| `lesson_bank.json` | 1,452,909 | `60e8b5a76dfb14506d5efcc0b9a99136acdea1f4accadc86f63de42269e2e915` |
| `package_manifest.json` | 987 | `7c75a5e0ddf5ee2f2134b750d9962dd80c2691f7ab4b1b818868010e99394d44` |
| `validation.json` | 4,778 | `3c2f4051f9e979cad3885016d709fc274035836d4bbad6e31bcd26e8357791f6` |

All six hashes were recomputed on the host and match the WSL record. The
archive was copied byte for byte to `dev_content/mi_curr_03/candidate-package.zip`.
`private_evidence/` was not copied.

**Bundle exclusion.** The archive is not a pubspec asset. This product has no
build flavours, so any asset would ship in every APK, including release. The
viewer reads the archive from a path given at build time. Tests check that:

- `pubspec.yaml` names no `dev_content`, archive or bank;
- no file under `assets/` is or contains the bank, the archive or private
  research markers;
- `dev_content/` holds only the one archive.

The package contains no source chunks or private provenance. Its
`provenance_id` values are opaque SHA-256 hashes of item IDs, and the viewer
never displays them.

## 3. Parsed content

| Measure | Result |
|---|---|
| Practice questions | **40** |
| Worked examples | **20** (lessons: 9 linear equations, 11 subsets) |
| Unique item IDs | 60 (stable order and values on every load) |
| Topics | `algebra.linear_equation` 29, `combinatorics.subsets` 31 |
| Mathematical verification | `verified` for all 60; 714 intermediate claims (matches `validation.json`) |
| Educator review | `pending` for all 60 questions and both lessons |
| Answer shapes | all 15 declared shapes occur; each is displayed field by field, none reduced to a scalar |
| Disclosed parameter variants | 28 records in 16 groups (diagnostic, as exported) |
| Host parse time | about 0.23 s for the whole package (run off the UI isolate in the app) |

## 4. Curriculum-binding coverage (exact)

| Group | Items | Objective | Level recorded | Relation |
|---|---:|---|---|---|
| Practice, linear equations | 20 | `MI.ENG.KS3.ALG.07` | KS3 candidate | proposed partial context |
| Practice, subsets | 4 | `MI.ENG.KS3.PRB.03` | KS3 candidate | proposed partial context |
| Practice, subsets | 16 | `MI.ENG.ALEVEL.D1` | Beyond-GCSE enrichment; outside pilot formal coverage | proposed partial context |
| Worked examples | 20 | **none** | **none** | **not present in v1** |

So 40 of 60 items (67%) carry a *proposed* objective. 20 of 60 (33%) carry
none. All 40 bound items record `formal_curriculum_coverage: false` and
`next_objective_id: null`, and 16 of them are enrichment rather than GCSE
content.

No mapping was inferred or added. Worked examples keep their free-text
`learning_objective`. The viewer shows it as "Stated aim (item text, not a
curriculum binding)". No completeness or formal-coverage claim is made.

## 5. Parser and rejection behaviour

Code: `lib/dev/curriculum_candidates/`. It is a Dart port of the lab's
`mi_curriculum/contract_validation.py` rules. It runs these layers in order,
and nothing is repaired, coerced or defaulted:

1. **Archive pin.** The SHA-256 of the whole archive must equal the reviewed
   value (`archive_pin`). The internal checksums are integrity checks, not
   signatures.
2. **Stored-ZIP reader.** Refuses compression, encryption or flags, data
   descriptors, ZIP64, comments, extra fields, unsafe, nested or traversal
   names, duplicates, gaps or overlaps between entries, and CRC or size
   mismatches (`archive`).
3. **Inventory.** Exactly the five files, in order (`inventory`).
4. **Manifest.** Exact key set (`schema`). Package schema must be
   `mi_lesson_bank.dev_package.v1` and lesson schema
   `mi_lesson_bank.candidate.v1` (`schema_version`). Statuses are fixed:
   approval false, NO-GO, explanation review pending (`package_status`).
   Every file must match its recorded length and hash (`payload_integrity`).
5. **Pins.** Schema hash (`schema_pin`) and bank hash (`content_identity`).
6. **Strict JSON.** Refuses empty or oversized input, BOM, invalid UTF-8,
   unpaired surrogate escapes, control characters, duplicate keys, fractions,
   exponents, NaN or Infinity, leading zeros, integers above 2^53, more than
   64 levels or 200,000 nodes, truncation and trailing data (`parse`,
   `resource_limit`).
7. **Closed schema.** Evaluates the shipped `contract.schema.json` with only
   the keywords it uses. Any other construct, open object or remote `$ref` is
   refused (`schema_definition`). The exact schema version and enums are
   required; required fields must be present; unknown fields are refused at
   every layer. Types are strict: a bool is never an int, and a numeric
   answer must be an exact rational string. Closed `oneOf` alternatives are
   dispatched as the reference validator does (`schema`).
8. **Identity and metadata.**
   - Frozen counts (40, 20, 2 lessons) (`metadata`).
   - Duplicate item or lesson IDs (`duplicate_id`).
   - Each ID must match its generation record and template (`stable_id`).
   - Contiguous step numbers and hint-stage order (`metadata`).
   - Display fields must equal the verified item (`metadata`).
   - Verification evidence must be identical (`mathematics`).
   - Provenance ID must equal `sha256(id)` (`disclosure`).
   - No host paths or private-source markers anywhere (`disclosure`).
   - No exact repeated problem text (`duplicate_content`).
9. **Objective binding.** Only the three allowlisted objectives, each with its
   one reviewed topic and level. Unknown objectives, and known objectives on
   the wrong topic or level, are refused (`objective_binding`). An objective
   added to a worked example is refused by the closed schema.
10. **Validation report.** Must agree with the parsed bank on counts, topics,
    the 714 claims and the variant groups, and must keep the worked-example
    binding note (`package_status`).

**Review status.** The model has `MathVerificationStatus.verified` and
`EducatorReviewStatus.pending` only. There is no approved value, so approval
cannot be parsed. An `approved` review in the bank is refused. Per item,
`educatorApproved` and `approvedForLearners` are always false.

**Not ported, by design.**
- The independent re-verification of the mathematics (Python
  `verify_item`). Dart preserves the recorded status, and the bank hash pin
  guarantees it is the WSL-verified content.
- NFC normalisation in the duplicate check (no Dart NFC without a new
  dependency). The pin covers it.
- The registry-hash check. The registry is not in the package; the reviewed
  allowlist replaces it.

## 6. Developer-only viewer

- **Gate:** `BuildFlags.curriculumCandidateViewer` =
  `MI_CURR_CANDIDATE_VIEWER=true` **and** not a release build. It is false in
  every default build, so the route and entry are tree-shaken.
- **Package path:** `--dart-define=MI_CURR_CANDIDATE_PACKAGE=<path>`. On the
  host this is the repository copy. A device would need the archive placed in
  the app's own storage (not done).
- **Route:** `/dev/curriculum-candidates`, registered only behind the gate.
- **Entry:** a self-gating card at the foot of Profile. Learner navigation is
  otherwise unchanged.
- **Main page:**
  - A status banner keeps three things apart: verified 60 of 60 (714 claims),
    educator review pending for all 60 ("not educator approval"), and not
    approved, NO-GO, NO-GO. It also shows the pinned archive hash.
  - Three choices, so the page stays short:
    1. **Coverage and topics:** the binding table above, plus topics with
       their levels and counts.
    2. **Objective-linked practice (40):** grouped by objective and level.
    3. **Worked examples awaiting curriculum mapping (20):** grouped by
       topic, each marked "No curriculum binding".
- **Item page:**
  - The problem, the curriculum reference (or "Awaiting curriculum
    mapping"), the review status and the hints.
  - The answer, explanation and misconception stay hidden until "Show answer
    and explanation" is pressed, and are hidden again on Next or Previous.
  - Back (AppBar), Close (leaves the viewer), and Previous and Next in a
    fixed bottom bar.
- **Errors:** a refused or missing package shows the check code, path and
  detail, and nothing from the package.
- **Look:** app theme colours and type, cards, light and dark, English only
  (like the other developer previews). There is no text input, so no keyboard
  handling is needed.

### Layout evidence

The automated matrix runs 16 layouts: Pixel 6a 412×915 portrait and 915×412
landscape; Lenovo 2000×1200 at DPR 1.5 as 1333×800 and 800×1333; text 1× and
2×; light and dark. In each, the test:

- scrolls all three sections end to end;
- opens the longest item (`binomial_explain.attempt0`, a 441-character
  step), reveals it and scrolls the explanation;
- checks that Back, Close, Previous and Next are fully on screen and
  hit-testable;
- presses Next and Close.

There were no overflow or layout exceptions.

Screenshots were rendered with the app's real fonts (20 PNGs, private
evidence `MI_CURR_04/screenshots/`): Pixel portrait 1× and 2×, Pixel
landscape 2×, Lenovo landscape 1×, Lenovo portrait 2× dark. Each viewport has
status, linked list, revealed detail and worked list. They were inspected:

- text wraps at 2×;
- chips wrap;
- the bottom controls remain visible in 412-high landscape at 2×.

(The test fallback font is replaced with Roboto only for AppBar titles and
button labels, which name no font family in the theme. That matches Android's
system fallback.)

## 7. Integration boundaries

- The viewer code imports only Flutter, `crypto`, `go_router`, the app theme,
  the build flag, `RouteLinkCard` and its own files. A test enforces this.
- It references no `shared_preferences`, services, learner profiles or
  accounts, verified-tutor code (`verified_practice`, `mi_verified_tutor`),
  `flight_path_3d`, `flutter_scene` or secure storage. A test enforces this.
- Only the router and the Profile screen import it.
- It has no learner state at all: no completion or progress is stored, so
  nothing can imply mastery.
- **Adapter contract** (`candidate_engine_contract.dart`, contract only):
  - an engine declares the answer shapes it can check exactly;
  - `candidateEngineRefusals` lists the reasons an item may not be handed
    over: educator review pending, binding missing, not approved for
    learners, or shape unsupported;
  - all 60 items are refused today;
  - nothing implements or calls it, and the verified engine is neither
    imported nor activated.
- No change to the verified tutor, Flutter Scene, dependencies, memory
  budgets, Android identity or Gradle.

## 8. Host test results

Flutter 3.47.7 (`D:/AI/Tools/flutter_windows_3.47.7-stable`).

| Run | Result |
|---|---|
| Parser, positive and negative (`candidate_parser_test.dart`) | **49 / 49** |
| Viewer, all 60 items, separation, disclosure, controls, 16-layout matrix (`candidate_viewer_test.dart`) | **30 / 30** |
| Gating, independence, bundle exclusion (`candidate_gating_test.dart`), gate closed | **10 pass, 1 skipped** (the open-gate test) |
| Same file plus `mi_product01_gating_test.dart` with `MI_CURR_CANDIDATE_VIEWER=true` | **23 / 23** |
| Existing gating (`mi_product01_gating_test.dart`) | pass (in both runs above) |
| Screenshot capture (opt-in) | 5 / 5, 20 PNGs |
| `flutter analyze` (whole project) | **No issues found** |
| Full suite (`flutter test`) | **5,286 pass, 8 skipped, 0 fail**. Skips: 2 pre-existing, the open-gate test, the 5 opt-in screenshot tests. A first run had 1 failure: the screenshot file loaded fonts in `setUpAll` even when skipped. Fixed with an opt-in guard, then the full rerun was clean. |

New files have LF line endings, and `dart format` was not run on existing
files. Raw logs and screenshots are in
`D:/AI/Quantumlab/apps/edex/qa_evidence_private/MI_CURR_04/` with
`SHA256SUMS`.

## 9. Remaining educator and mapping work

1. **Educator review** of all 60 items: wording, explanations, hints,
   misconceptions and difficulty. Mathematical verification does not replace
   it. Until approved, the adapter contract refuses every item.
2. **Worked-example bindings.** 20 items need a reviewed objective, stage and
   level. That needs a new reviewed package version, because the v1 schema
   refuses the field.
3. **Practice bindings** are proposed partial contexts only. Decide whether
   `MI.ENG.ALEVEL.D1` enrichment (16 items) belongs in a GCSE product at
   all.
4. **Parameter variants** (28 in 16 groups): decide whether they count as
   distinct practice.
5. **Answer checking** is out of scope. A later scope must port the exact
   rational evaluator with parity tests, and support or refuse each of the 15
   shapes. No floating-point grading.
6. Accessibility of mathematical speech, localisation (English only), and
   prerequisite and readiness teaching. The bank has these, but the viewer
   shows only their counts.

## 10. Recommendation for controlled integration

The spike meets its acceptance on the host: all 60 candidates parse
reliably, display in a developer-only interface, and keep their verification
and review status apart. Recommended next steps, each needing separate owner
approval:

1. **Device check (developer build).** Run Pixel 6a and Lenovo with the
   archive copied into the app's own storage.
   - The product01 Gradle guard allows exactly `ENV=prod` and
     `FLIGHT_PATH_3D_PROTOTYPE=true`, so adding
     `MI_CURR_CANDIDATE_VIEWER=true` needs an approved Gradle change.
     Alternatively, use a plain debug run.
   - Include TalkBack and 200% text.
2. **Educator review workflow** recorded outside the package, then a new
   reviewed package version (v2) with worked-example bindings. Pin the new
   archive hash in `candidate_package.dart`, never reuse the old pin.
3. **Only after approval:** connect approved items through
   `CandidateEngineAdapter` to the verified engine, still developer-gated,
   with answer checking ported and parity-tested.
4. Keep the package out of release builds until distribution is approved.
   If it must ship later, decide how: flavour-scoped assets or a signed
   download.

| Gate | Status |
|---|---|
| MI-CURR-04 developer spike (host) | **PASS** |
| Device and runtime | NOT TESTED |
| Learner-facing educational acceptance | **NO-GO** |
| Public release | **NO-GO** |
