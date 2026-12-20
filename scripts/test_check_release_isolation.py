"""Unit tests for check_release_isolation.py (synthetic APKs only)."""
from __future__ import annotations

import json
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parent))

import check_release_isolation as cri  # noqa: E402

GOOD_SNAPSHOT = b"\x00".join(c.encode() for c in cri.PRESENT_CONTROLS)


def _apk(dir_: Path, entries: dict[str, bytes], app_id: str | None = None) -> Path:
    apk = dir_ / "app-release.apk"
    with zipfile.ZipFile(apk, "w") as z:
        for name, data in entries.items():
            z.writestr(name, data)
    if app_id is not None:
        (dir_ / "output-metadata.json").write_text(
            json.dumps({"applicationId": app_id}), encoding="utf-8")
    return apk


class CheckReleaseIsolationTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self._tmp.name)
        # Isolate the pre-existing AOT/marker controls here. The real policy
        # gets byte/ZIP tests in test_production_asset_policy and CI's APK scan.
        self.policy_patch = patch.object(cri.production_asset_policy, "check_apk", return_value=[])
        self.asset_policy = self.policy_patch.start()

    def tearDown(self):
        self.policy_patch.stop()
        self._tmp.cleanup()

    def test_artifact_policy_is_mandatory_for_all_entrypoints(self):
        apk = _apk(self.dir, {cri.LIBAPP: GOOD_SNAPSHOT})
        self.asset_policy.return_value = ["unauthorised curriculum asset"]
        self.assertIn("unauthorised curriculum asset", cri.check(apk))
        self.assertEqual(cri.main([str(apk)]), 1)
        self.asset_policy.assert_called_with(apk, Path(cri.__file__).resolve().parents[1])

    def test_isolated_release_passes(self):
        apk = _apk(self.dir, {cri.LIBAPP: GOOD_SNAPSHOT}, "com.example.prod")
        self.assertEqual(cri.check(apk, "com.example.prod"), [])
        with patch.object(cri.production_asset_policy, "check_apk", return_value=[]) as assets:
            self.assertEqual(cri.main(["--expect-package", "com.example.prod", str(apk)]), 0)
            assets.assert_called_once_with(apk, Path(cri.__file__).resolve().parents[1])

    def test_debug_build_fails(self):
        apk = _apk(self.dir, {cri.DEBUG_KERNEL: b"k"})
        failures = cri.check(apk)
        self.assertTrue(any("not a release AOT build" in f for f in failures))
        self.assertTrue(any("debug kernel present" in f for f in failures))

    def test_every_marker_is_detected_latin1_and_utf16(self):
        for feature, markers in cri.ABSENT_MARKERS.items():
            for marker in markers:
                for enc in ("latin-1", "utf-16-le"):
                    blob = GOOD_SNAPSHOT + b"\x00" + marker.encode(enc)
                    apk = _apk(self.dir, {cri.LIBAPP: blob})
                    failures = cri.check(apk)
                    self.assertTrue(
                        any(feature in f for f in failures), (feature, marker, enc))

    def test_forbidden_entries_fail(self):
        for name in ("assets/flutter_assets/dev_content/mi_curr_03/candidate-package.zip",
                     "assets/research_private/x.txt"):
            apk = _apk(self.dir, {cri.LIBAPP: GOOD_SNAPSHOT, name: b"x"})
            self.assertTrue(any("forbidden entry" in f for f in cri.check(apk)), name)

    def test_parent_and_developer_markers_in_alternate_assets_fail(self):
        for markers in cri.ABSENT_MARKERS.values():
            for marker in markers:
                for encoding in ("latin-1", "utf-16-le"):
                    apk = _apk(self.dir, {cri.LIBAPP: GOOD_SNAPSHOT,
                               "assets/flutter_assets/packages/other/renamed.bin": marker.encode(encoding)})
                    self.assertTrue(any("marker in release asset" in f for f in cri.check(apk)))

    def test_missing_control_invalidates_search(self):
        apk = _apk(self.dir, {cri.LIBAPP: b"nothing useful"})
        self.assertTrue(any("control string missing" in f for f in cri.check(apk)))
        self.assertEqual(cri.main([str(apk)]), 1)

    def test_wrong_application_id_fails(self):
        apk = _apk(self.dir, {cri.LIBAPP: GOOD_SNAPSHOT},
                   "com.quantumlab.mathtutor.gb.product01")
        failures = cri.check(apk, "com.quantumlab.mathtutor.gb")
        self.assertTrue(any("applicationId" in f for f in failures))

    def test_parent_markers_are_required_isolation_checks(self):
        markers = cri.ABSENT_MARKERS["Parent Intelligence pilot"]
        self.assertEqual(len(markers), 6)
        self.assertIn("/dev/parent-intelligence", markers)
        self.assertIn("mi_parent03_synthetic_fixture_state", markers)
        self.assertIn("synthetic-p09b_dee", markers)
        # test_every_marker_is_detected_latin1_and_utf16 injects each marker
        # into otherwise-valid release APKs: controls prevent false passes.

    def test_ci_exercises_enabled_parent_and_refusal_states(self):
        workflow = (Path(__file__).resolve().parents[1] /
                    ".github/workflows/flutter-ci.yml").read_text(encoding="utf-8")
        self.assertIn("Parent Intelligence pilot matrix", workflow)
        self.assertIn("Parent Intelligence isolated lab matrix", workflow)
        self.assertIn("--dart-define=MI_PARENT_ANDROID_LAB=true", workflow)
        self.assertIn("for environment in prod uat; do", workflow)
        self.assertIn("scripts/check_release_isolation.py --expect-package", workflow)

    def test_ci_verifies_exact_head_and_parent_contracts(self):
        # MI-PARENT-12: exact pull-request head in every required job, the
        # shared progress/resume/profile contracts with the pilot compiled in,
        # and the isolated parentlab03 Gradle identity guard.
        workflow = (Path(__file__).resolve().parents[1] /
                    ".github/workflows/flutter-ci.yml").read_text(encoding="utf-8")
        self.assertIn(
            "EXPECTED_HEAD: ${{ github.event.pull_request.head.sha || github.sha }}",
            workflow)
        self.assertEqual(workflow.count("ref: ${{ env.EXPECTED_HEAD }}"), 3)
        self.assertEqual(workflow.count(
            'run: test "$(git rev-parse HEAD)" = "$EXPECTED_HEAD"'), 3)
        for job in ("Analyze and test (Flutter 3.47.7)",
                    "Release and localisation gate scripts",
                    "Release build isolation (throwaway signing)"):
            self.assertIn("name: " + job, workflow)
        self.assertIn(
            "Learner progress, resume and profile isolation with the pilot enabled",
            workflow)
        for test in ("mi_product15_parent_progress_compat_test.dart",
                     "mi_product14_session_resume_test.dart",
                     "mi_product17_system_back_test.dart",
                     "mi_product18_framework_back_test.dart"):
            self.assertIn("test/" + test, workflow)
        self.assertIn("-PmiParent03=false help", workflow)
        self.assertIn("MI_PARENT_* defines require the isolated parent identity",
                      workflow)
        # Existing required steps are kept.
        self.assertIn("run: flutter test --no-pub\n", workflow.replace("\r\n", "\n"))
        self.assertIn("miProduct01 must be omitted or exactly true", workflow)
    def test_missing_apk_is_usage_error(self):
        self.assertEqual(cri.main([str(self.dir / "absent.apk")]), 2)


if __name__ == "__main__":
    unittest.main()
