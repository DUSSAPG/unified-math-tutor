"""GCSE-F1C: the Python release gate accepts every committed lesson's
capability declaration, supports signed_integer, and still fails closed."""
import json
import shutil
import tempfile
import unittest
from pathlib import Path

import lesson_release_gate as lessons

REPO = Path(__file__).resolve().parent.parent


class LessonCapabilitiesIntegrationTest(unittest.TestCase):
    def test_signed_integer_is_supported(self) -> None:
        self.assertIn("signed_integer", lessons.SUPPORTED_ANSWER_FORMATS)

    def test_every_committed_lesson_declaration_is_accepted(self) -> None:
        index = json.loads((REPO / lessons.INDEX).read_text(encoding="utf-8-sig"))
        ids = [e["lessonId"] for e in index["lessons"]]
        self.assertEqual(ids, ["lc1_ks3_ratio_foundations", "lc3_ks3_linear_equations",
                               "lc4_ks3_coordinates_translation"])
        for lesson_id in ids:
            with self.subTest(lesson=lesson_id):
                self.assertIsNone(lessons.capability_problem(REPO, lesson_id))

    def test_new_rows_still_fail_closed(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            shutil.copytree(REPO / "assets" / "lessons", root / "assets" / "lessons")
            index_path = root / lessons.INDEX
            original = json.loads(index_path.read_text(encoding="utf-8-sig"))
            for lesson_id in ("lc3_ks3_linear_equations", "lc4_ks3_coordinates_translation"):
                cases = {
                    "missing": (None, "capability declaration missing"),
                    "signed list wrong type": ({"inputContractVersion": 2, "answerFormats": "signed_integer",
                                                "evidencePolicyVersion": 1}, "capability declaration invalid"),
                    "fraction": ({"inputContractVersion": 2, "answerFormats": ["fraction"],
                                  "evidencePolicyVersion": 1}, "capability unsupported"),
                    "policy 3 without a pack": ({"inputContractVersion": 2, "answerFormats": [],
                                                 "evidencePolicyVersion": 3}, "does not match the content"),
                }
                for name, (decl, needle) in cases.items():
                    with self.subTest(lesson=lesson_id, case=name):
                        data = json.loads(json.dumps(original))
                        row = next(r for r in data["lessons"] if r["lessonId"] == lesson_id)
                        if decl is None:
                            row.pop("capabilities")
                        else:
                            row["capabilities"] = decl
                        index_path.write_text(json.dumps(data), encoding="utf-8")
                        self.assertIn(needle, lessons.capability_problem(root, lesson_id) or "")


if __name__ == "__main__":
    unittest.main()
