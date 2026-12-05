# KS3 Algebra: educator decision review request

**This is a review request, not evidence of approval.** All Math Intelligence Algebra content is still pending educational review. Only the reviewer fills in the response fields below. Engineering leaves every response, decision and sign-off field blank.

## Purpose

Decide whether the proposed Algebra teaching and assessment methods are educationally appropriate for UK KS3 learners. This must happen before any LC-3.2B assessment questions are written.

## Materials and exact versions

All materials are at commit `9b7bce3` on branch `feat/lc31-ks3-algebra-foundation`. Each fingerprint is the SHA-256 of the file as stored in that commit (line endings normalised to LF).

| Material | Path | SHA-256 |
|---|---|---|
| LC-3.0 blueprint | `docs/content/LC30_KS3_ALGEBRA_BLUEPRINT.md` | `8801cc082375ff2d92d280a946ddbcb9aa8d2bd146e9495d5cc5c6bbe90b45f0` |
| LC-3.1 foundation report | `docs/content/LC31_KS3_ALGEBRA_FOUNDATION.md` | `f9d95886a1700b0239ff855791192292c85b79b7afe3c50ee15babf964bd0de9` |
| LC-3.2A assessment contract | `docs/content/LC32A_KS3_ALGEBRA_ASSESSMENT_CONTRACT.md` | `8e513db04e002fd658b3f29c944ee8be032805a48738da8fc26b7da9491dd744` |
| Decision register | `docs/content/LC32A_ENGINEERING_DECISIONS.md` | `0941651f402b06409c8281e92e2b39c7de972c405d229c4d1d84aed6d1ff7f97` |
| Educator decision sheet | `docs/content/review/LC32_ALGEBRA_EDUCATOR_DECISIONS.md` | `27abc0f26224d95f17c3ba75aee5b6088c22e29f1a730feda15c2cbd51eb3eb2` |
| LC-3.2 preparation report (context) | `docs/content/LC32_PREPARATION_REPORT.md` | `edebdce7725bb167f226450492f956ff244de1da9bdfda93863d7d518cc3950d` |
| Lesson structure | `assets/lessons/lc3_ks3_linear_equations.json` | `2f974583841a8a89d08f327f83adf6daf773aa1aa3b077b75e78953273a3a79e` |
| Lesson text (en-GB) | `assets/lessons/lc3_ks3_linear_equations.en-GB.json` | `0375a218b9abd32f0eeac104041baaea482294666e24a308d42a3d1de2d5b580` |
| Provisional structure registry | `assets/lessons/ks3_algebra_structures.json` | `648af7a857f7210cc579d334624cda5e1f8f2b3f214029b73e67ca4ea985fd96` |

The lesson's own content hash (canonical JSON, pinned by the app's tests) is `c0fe3373ec6bab2b14b6cdc8c79f645540e9f6ccbdc563b1014fd154a1e49f6b`.

If you review different versions, record them in the sign-off.

## Required review

For each item, record **Approve**, **Revise** or **Reject**, with mathematical and pedagogical justification. Name any question types or methods that need more teaching before they are assessed.

### Which document to complete

- **Complete this form:** `LC32_ALGEBRA_EDUCATOR_REVIEW_REQUEST.md`. It is the document of record for your review.
- `LC32_ALGEBRA_EDUCATOR_DECISIONS.md` and `LC32A_ENGINEERING_DECISIONS.md` are **supporting engineering reference material**. They explain the proposals and how engineering is handling them for now. **You do not need to complete them.**
- The D-numbers on each item below link it to those reference documents.
- If anything in the supporting engineering material conflicts with your signed review, engineering must reconcile it with you before building anything on that point.

### 1. Multiplication and division equation forms (D-12a)

Do `ax = b` and `x ÷ a = b` count as separate methods, each giving independent assessment evidence?

Note: if they are merged, the one-step objective has only 2 methods and cannot meet the 3-structure threshold unless the lesson is extended.

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Mathematical justification | |
| Pedagogical justification | |
| Additional teaching required before assessment | |

### 2. Bracket equations `a(x ± b) = c` (D-12b, D-12d)

Do bracket equations belong in the introductory two-step pathway? Is a worked example required first?

Note: the lesson currently teaches this form in its section text only. Engineering proposes no bracket questions until a worked example (WE6) has been added and reviewed.

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Worked example required first? (Yes / No) | |
| Mathematical justification | |
| Pedagogical justification | |
| Additional teaching required before assessment | |

### 3. Negative coefficients (D-12c)

Should `a − x = b`, `b − ax = c` and other negative coefficients stay outside this lesson?

| Field | Response |
|---|---|
| Decision (Approve exclusion / Revise / Reject) | |
| Mathematical justification | |
| Pedagogical justification | |
| Additional teaching required before assessment | |

### 4. Equality assessment diversity (D-4)

The three proposed structures are:
- true statement (multiple choice);
- relational missing number, where both sides are expressions (multiple choice or typed);
- preserving change (multiple choice).

Do these give enough assessment diversity?

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Mathematical justification | |
| Pedagogical justification | |
| Additional teaching required before assessment | |

### 5. Testing candidates and identifying incorrect steps (D-15, D-16)

Should these count as reasoning structures distinct from solving? Is it acceptable that a learner may solve instead of substituting? Should `b − ax` appear as an expression to evaluate?

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Mathematical justification | |
| Pedagogical justification | |
| Additional teaching required before assessment | |

### 6. Inverse operations as a supporting concept (D-3, D-13)

Should inverse operations stay supporting, with no mastery threshold of its own? Note that the KS3 programme of study lists it separately under Number.

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Own app-internal curriculum ID? (Yes / No / Later) | |
| Justification | |

### 7. Notation, variables, visual representations and spoken explanations (D-8, D-14, D-19, D-20)

The proposals are:
- U+2212 minus, read as "negative" for values and "minus" for subtraction;
- × and ÷ only, with no a/b notation yet;
- the letters x, n, y and t;
- balance pictures for equality only, and function machines for two-step only;
- "box" spoken for □.

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Justification | |
| Required changes | |

### 8. Numerical ranges, negative and zero coverage, pool size (D-18, D-21)

The proposals are:
- coefficients 2–12 and divisors 2–10;
- constants −50 to 100;
- whole-number solutions −20 to 30;
- substitution values −10 to 12;
- at least one negative answer per solving method and one zero answer per objective, with about 60% positive answers;
- a pool of about 53 questions.

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Justification | |
| Required changes | |

### 9. Evidence policy suitability

The policy (version 3) is the same one used for the Ratio lesson. It requires:
- 3 independent structures per objective;
- at least 1 structure demonstrated with a typed answer;
- answers across at least 2 sessions;
- 3 of the last 4 counted answers correct;
- recovery only with fresh questions in a later session.

It is engineering-approved and pending educational review. Is it appropriate for these Algebra objectives?

| Field | Response |
|---|---|
| Decision (Approve / Revise / Reject) | |
| Justification | |
| Objectives where it is unsuitable, and why | |

### 10. Question types or methods needing additional teaching

| Question type or method | Teaching needed | Blocks assessment? (Yes / No) |
|---|---|---|
| | | |
| | | |

## Sign-off

| Field | Response |
|---|---|
| Educator name | |
| Professional role and qualification | |
| Organisation | |
| Review date | |
| Content and contract versions reviewed (commit and fingerprints) | |
| Summary of recorded decisions | |
| Acknowledgement | |
| Signature | |

**Suggested acknowledgement wording, for the reviewer to adopt or amend:** "I reviewed the materials at the versions recorded above. The decisions here are my own professional judgement. I understand they settle what may be assessed, and that they do not approve any assessment question, which will need separate review."

*Engineering note: this document records no decision. Completing it does not by itself enable any lesson or question in production.*
