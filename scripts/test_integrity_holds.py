"""MI-CURR-20B: the app hold list resolves exactly against the bundled packs.

Unknown, duplicated or drifted identities must block (never fuzzy-match),
and the generated Dart constant must stay byte-identical to the list.
"""
from __future__ import annotations

import copy
import json
import shutil
import tempfile
import unittest
from pathlib import Path

import integrity_holds as holds

ROOT = Path(__file__).resolve().parents[1]


class IntegrityHoldsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.doc = holds.load_list(ROOT)

    def test_bundled_packs_resolve_every_selector_exactly(self):
        report = holds.check(ROOT)
        self.assertEqual(report, {"resolved_selectors": 340, "assets": 9,
                                  "ambiguous_identities": 0})

    def test_governance_and_counts(self):
        doc = self.doc
        self.assertEqual(doc["logical_hold_count"], 68)
        self.assertEqual(doc["exact_selector_count"], 340)
        self.assertEqual(doc["source"]["manifest_file_sha256"],
                         "bd44d1e09c4e371035dda46a3e00c7da870ffd6a33e4ef62872c87b8233a1f7e")
        self.assertEqual(doc["source"]["package_sha256"],
                         "9467108de998875b9c554d80778948ef8c5ca9d493a5e80639c87c33ce41f06e")
        self.assertEqual(doc["source"]["application_source_commit"],
                         "08aa19deab10af3f70942fe0fdb710e0a2c992d0")
        self.assertFalse(doc["answer_keys_modified"])
        self.assertFalse(doc["learner_history_modified"])
        classes = sorted({h["finding_classification"] for h in doc["holds"]})
        self.assertEqual(len(classes), 3)

    def _blocked(self, doc, code, root=ROOT):
        with self.assertRaises(holds.HoldError) as ctx:
            holds.validate_list(doc)
            holds.verify_against_assets(doc, root)
        self.assertTrue(str(ctx.exception).startswith(code), str(ctx.exception))

    def _resealed(self, mutate):
        doc = copy.deepcopy(self.doc)
        mutate(doc)
        doc["hold_list_sha256"] = holds.digest_without(doc, "hold_list_sha256")
        return doc

    def test_tampered_list_is_rejected(self):
        doc = copy.deepcopy(self.doc)
        doc["holds"][0]["question_id"] = "ks4_other"
        self._blocked(doc, "hold_list_checksum")

    def test_unknown_identity_blocks(self):
        def mutate(d):
            d["holds"][0]["question_id"] = "ks4_not_a_real_question"
        self._blocked(self._resealed(mutate), "missing_exact_question")

    def test_duplicated_selector_blocks(self):
        def mutate(d):
            d["holds"][0]["selectors"].append(d["holds"][0]["selectors"][0])
            d["exact_selector_count"] += 1
        self._blocked(self._resealed(mutate), "duplicate_exact_selector")

    def test_drifted_row_blocks(self):
        def mutate(d):
            d["holds"][0]["selectors"][0]["row_sha256"] = "0" * 64
        self._blocked(self._resealed(mutate), "row_version_mismatch")

    def test_moved_row_blocks(self):
        def mutate(d):
            d["holds"][0]["selectors"][0]["source_line"] += 1
        self._blocked(self._resealed(mutate), "row_line_mismatch")

    def test_changed_pack_blocks(self):
        sel = self.doc["holds"][0]["selectors"][0]
        with tempfile.TemporaryDirectory() as tmp:
            tmp = Path(tmp)
            for h in self.doc["holds"]:
                for s in h["selectors"]:
                    dst = tmp / s["asset_path"]
                    if not dst.exists():
                        dst.parent.mkdir(parents=True, exist_ok=True)
                        shutil.copyfile(ROOT / s["asset_path"], dst)
            with open(tmp / sel["asset_path"], "ab") as f:
                f.write(b"\n")
            self._blocked(self.doc, "pack_version_mismatch", tmp)

    def test_dart_constant_in_sync(self):
        dart = (ROOT / holds.DART_OUT).read_text(encoding="utf-8")
        self.assertEqual(dart, holds.render_dart(self.doc))
        self.assertEqual(dart.count("IntegrityHoldSelector('"), 340)


if __name__ == "__main__":
    unittest.main()
