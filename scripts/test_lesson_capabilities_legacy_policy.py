"""GCSE-F1D correction to GCSE-F1A (CG-1), Python mirror: an assessment pack
without an evidencePolicy block is the LC-2 shape, which the app binds as
evidence policy 2. The release gate must agree, and still fail closed."""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

import lesson_release_gate as lessons

REPO = Path(__file__).resolve().parent.parent
LESSON = "lc1_ks3_ratio_foundations"
PACK = "assets/lessons/lc2_ks3_ratio_assessment.json"


class LegacyPolicyFallbackTest(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        shutil.copytree(REPO / "assets" / "lessons", self.root / "assets" / "lessons")
        pack = json.loads((self.root / PACK).read_text(encoding="utf-8-sig"))
        pack.pop("evidencePolicy")
        self.pack = pack
        self.formats = sorted({i["format"] for i in pack["items"]})

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def check(self, policy, pack_policy=None, drop=True):
        pack = dict(self.pack)
        if not drop:
            pack["evidencePolicy"] = pack_policy
        (self.root / PACK).write_text(json.dumps(pack), encoding="utf-8")
        index_path = self.root / lessons.INDEX
        data = json.loads(index_path.read_text(encoding="utf-8-sig"))
        row = next(r for r in data["lessons"] if r["lessonId"] == LESSON)
        row["capabilities"] = {"inputContractVersion": 2, "answerFormats": self.formats,
                               "evidencePolicyVersion": policy}
        index_path.write_text(json.dumps(data), encoding="utf-8")
        return lessons.capability_problem(self.root, LESSON)

    def test_missing_block_declared_policy_2_is_accepted(self) -> None:
        self.assertIsNone(self.check(2))

    def test_other_declared_policies_still_mismatch(self) -> None:
        for policy in (1, 3):
            with self.subTest(policy=policy):
                self.assertIn("does not match the content", self.check(policy) or "")

    def test_malformed_block_still_fails_closed(self) -> None:
        for bad in ("two", 2, {}, {"id": "x", "version": "2"}, []):
            with self.subTest(block=bad):
                self.assertIn("does not match the content",
                              self.check(2, bad, drop=False) or "")

    def test_policy_4_is_still_unsupported(self) -> None:
        self.assertNotIn(4, lessons.SUPPORTED_EVIDENCE_POLICIES)
        self.assertIn("capability unsupported", self.check(4) or "")


if __name__ == "__main__":
    unittest.main()
