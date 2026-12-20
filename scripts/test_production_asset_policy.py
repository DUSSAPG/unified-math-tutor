"""Asset-byte/ZIP regressions. All approvals here are temporary test fixtures."""
from __future__ import annotations

import json
import shutil
import tempfile
import unittest
import zipfile
from pathlib import Path

import flutter_asset_manifest as codec
import production_asset_policy as policy
from test_release_build_gate import Fixture

ROOT = Path(__file__).resolve().parents[1]


class ProductionAssetPolicyTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        shutil.copytree(ROOT / "assets/lessons", self.root / "assets/lessons")
        (self.root / "assets/config").mkdir()
        shutil.copyfile(ROOT / policy.CONFIG, self.root / policy.CONFIG)
        self.bundle = self.root / "build/test/flutter_assets"
        self.bundle.mkdir(parents=True)

    def tearDown(self):
        self.tmp.cleanup()

    def source_bundle(self):
        for path in (self.root / "assets").rglob("*"):
            if path.is_file():
                dest = self.bundle / path.relative_to(self.root)
                dest.parent.mkdir(parents=True, exist_ok=True)
                dest.write_bytes(path.read_bytes())
        (self.bundle / "control.txt").write_bytes(b"approved existing learner asset")
        manifest = {p.relative_to(self.bundle).as_posix(): [
            {"asset": p.relative_to(self.bundle).as_posix(), "dpr": 1.0}]
            for p in sorted(self.bundle.rglob("*")) if p.is_file() and p.name != policy.MANIFEST}
        (self.bundle / policy.MANIFEST).write_bytes(codec.encode(manifest))

    def apk(self, extra=None):
        path = self.root / "artifact.apk"
        with zipfile.ZipFile(path, "w") as z:
            for p in self.bundle.rglob("*"):
                if p.is_file():
                    z.writestr(policy.PREFIX + p.relative_to(self.bundle).as_posix(), p.read_bytes())
            for name, data in (extra or {}).items():
                z.writestr(name, data)
        return path

    def approve(self):
        lesson = "lc1_ks3_ratio_foundations"
        config = policy.load((self.root / policy.CONFIG).read_bytes())
        config["environments"]["production"]["enabledLessons"] = [lesson]
        (self.root / policy.CONFIG).write_bytes(policy.json_bytes(config))
        record = Fixture.synthetic_approval(policy.gate.identity(self.root, lesson))
        review = self.root / record["reviewRecord"]
        review.parent.mkdir(parents=True)
        review.write_text("SYNTHETIC TEST FIXTURE ONLY")
        (self.root / policy.APPROVALS).write_bytes(policy.json_bytes(
            {"schema": policy.gate.APPROVALS_SCHEMA, "records": [record]}))

    def test_reproduces_ten_payload_failures_in_actual_zip(self):
        self.source_bundle()
        problems = policy.check_apk(self.apk(), self.root)
        self.assertEqual(sum("unauthorised curriculum asset" in p for p in problems), 10)

    def test_stage_removes_ten_and_preserves_all_source_bytes(self):
        before = {p: p.read_bytes() for p in (self.root / "assets").rglob("*") if p.is_file()}
        self.source_bundle()
        result = policy.stage(self.root, self.bundle)
        self.assertEqual(len(result["removed"]), 10)
        self.assertEqual(policy.check_apk(self.apk(), self.root), [])
        self.assertTrue(all(p.read_bytes() == data for p, data in before.items()))
        self.assertEqual((self.bundle / "control.txt").read_bytes(), b"approved existing learner asset")
        self.assertEqual(policy.load((self.bundle / policy.INDEX).read_bytes())["lessons"], [])

    def test_valid_approved_dependency_closure_retained_byte_identical(self):
        self.approve()
        self.source_bundle()
        result = policy.stage(self.root, self.bundle)
        self.assertEqual(len(result["removed"]), 5)  # LC1 + pack + registry are retained
        retained, _ = policy.plan(self.root)
        for name, data in retained.items():
            self.assertEqual((self.bundle / name).read_bytes(), data)
        self.assertEqual(policy.check_apk(self.apk(), self.root), [])

    def test_enabled_but_unapproved_blocks_without_editing_output(self):
        config = policy.load((self.root / policy.CONFIG).read_bytes())
        config["environments"]["production"]["enabledLessons"] = ["lc1_ks3_ratio_foundations"]
        (self.root / policy.CONFIG).write_bytes(policy.json_bytes(config))
        self.source_bundle()
        before = (self.bundle / policy.MANIFEST).read_bytes()
        with self.assertRaisesRegex(ValueError, "blocked"):
            policy.stage(self.root, self.bundle)
        self.assertEqual((self.bundle / policy.MANIFEST).read_bytes(), before)

    def test_changed_approved_answer_key_fails_closed(self):
        self.approve()
        path = self.root / "assets/lessons/lc1_ks3_ratio_foundations.json"
        obj = policy.load(path.read_bytes())
        obj["contentVersion"] += 1
        path.write_bytes(policy.json_bytes(obj))
        with self.assertRaisesRegex(ValueError, "blocked"):
            policy.plan(self.root)

    def test_bad_policy_and_metadata_fail_closed(self):
        for path in (policy.CONFIG, policy.INDEX, policy.APPROVALS):
            original = (self.root / path).read_bytes()
            (self.root / path).write_bytes(b"{truncated")
            self.assertTrue(policy.check_apk(self.apk(), self.root))
            (self.root / path).write_bytes(original)

    def test_unindexed_curriculum_payload_denied(self):
        (self.root / "assets/lessons/future.json").write_text('{"lessonId":"future"}')
        self.source_bundle()
        result = policy.stage(self.root, self.bundle)
        self.assertEqual(len(result["removed"]), 11)
        self.assertEqual(policy.check_apk(self.apk(), self.root), [])

    def test_renamed_reformatted_or_package_copy_rejected(self):
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        data = (self.root / "assets/lessons/lc1_ks3_ratio_foundations.json").read_bytes()
        for name in ("assets/flutter_assets/renamed.bin", "assets/elsewhere.txt",
                     "assets/flutter_assets/packages/future/lesson.json"):
            for copy in (data, json.dumps(policy.load(data)).encode()):
                self.assertTrue(any("copy/unknown" in p for p in
                                    policy.check_apk(self.apk({name: copy}), self.root)))

    def test_unknown_structured_payload_rejected(self):
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        self.assertTrue(policy.check_apk(self.apk({"assets/other.dat": b'{"lessonId":"unknown"}'}), self.root))

    def test_nested_archives_rejected(self):
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        self.assertTrue(policy.check_apk(self.apk({"assets/renamed.dat": b"PK\x03\x04x"}), self.root))

    def test_missing_approved_asset_and_metadata_tampering_rejected(self):
        self.approve()
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        (self.bundle / "assets/lessons/lc1_ks3_ratio_foundations.json").unlink()
        self.assertTrue(policy.check_apk(self.apk(), self.root))

    def test_dangling_manifest_rejected(self):
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        path = self.bundle / policy.MANIFEST
        manifest = codec.decode(path.read_bytes())
        manifest["missing"] = [{"asset": "missing"}]
        path.write_bytes(codec.encode(manifest))
        self.assertTrue(any("dangling" in p for p in policy.check_apk(self.apk(), self.root)))

    def test_uri_encoded_android_asset_names_keep_logical_manifest_keys(self):
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        manifest_path = self.bundle / policy.MANIFEST
        manifest = codec.decode(manifest_path.read_bytes())
        logical = "assets/Swiss French (Français).json"
        encoded = policy.quote(logical, safe="/():@&=+$,;'-_.!~*")
        (self.bundle / encoded).write_text('{}')
        manifest[logical] = [{"asset": logical}]
        manifest_path.write_bytes(codec.encode(manifest))
        self.assertEqual(policy.check_apk(self.apk(), self.root), [])

    def test_android_copy_excluded_tooling_reference_pruned_only(self):
        self.source_bundle()
        path = self.bundle / policy.MANIFEST
        manifest = codec.decode(path.read_bytes())
        manifest["flutter_scene_generated/.gitignore"] = [{"asset": "flutter_scene_generated/.gitignore"}]
        manifest["flutter_scene_generated/opengl_es_vulkan/.gitignore"] = [
            {"asset": "flutter_scene_generated/opengl_es_vulkan/.gitignore"}]
        path.write_bytes(codec.encode(manifest))
        policy.stage(self.root, self.bundle)
        self.assertNotIn("flutter_scene_generated/.gitignore", codec.decode(path.read_bytes()))
        self.assertEqual(policy.check_apk(self.apk(), self.root), [])

    def test_bad_or_legacy_manifest_rejected(self):
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        (self.bundle / "AssetManifest.json").write_text('{}')
        self.assertTrue(any("extra asset manifest" in p for p in policy.check_apk(self.apk(), self.root)))
        (self.bundle / policy.MANIFEST).write_bytes(b"\x0d\xff")
        self.assertTrue(any("invalid asset manifest" in p for p in policy.check_apk(self.apk(), self.root)))

    def test_fresh_staging_is_deterministic(self):
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        first = {p: p.read_bytes() for p in self.bundle.rglob("*") if p.is_file()}
        self.source_bundle()
        policy.stage(self.root, self.bundle)
        self.assertTrue(all(p.read_bytes() == data for p, data in first.items()))

    def test_refuses_source_directory_as_staging_target(self):
        with self.assertRaises(ValueError):
            policy.stage(self.root, self.root / "assets")

    def test_stale_or_modified_source_copy_blocks(self):
        self.source_bundle()
        (self.bundle / "assets/lessons/lc3_ks3_linear_equations.json").write_text('{}')
        with self.assertRaisesRegex(ValueError, "mismatch"):
            policy.stage(self.root, self.bundle)

    def test_gradle_hooks_release_only_before_packaging_and_ci_checks_artifact(self):
        gradle = (ROOT / "android/app/build.gradle.kts").read_text()
        self.assertIn('name == "copyFlutterAssetsRelease"', gradle)
        self.assertIn('outputs.upToDateWhen { false }', gradle)
        self.assertIn('production_asset_policy.py', gradle)
        self.assertIn('release asset boundary task missing', gradle)
        workflow = (ROOT / ".github/workflows/flutter-ci.yml").read_text()
        self.assertIn('test_production_asset_policy', workflow)
        self.assertIn('scripts/check_release_isolation.py --expect-package', workflow)


class ManifestCodecTest(unittest.TestCase):
    def test_wire_values_and_size_boundaries(self):
        self.assertEqual(codec.encode({"x": [{"asset": "x"}]}),
                         bytes.fromhex("0d010701780c010d0107056173736574070178"))
        for value in (None, True, False, -3, 2**40, 1.5, "é", "a" * 254,
                      "a" * 65536, [], {"a": [{"asset": "a", "dpr": 2.0}]}):
            self.assertEqual(codec.decode(codec.encode(value)), value)

    def test_malformed_encodings_rejected(self):
        for blob in (b"", b"\xff", b"\x07\xfe", b"\x00\x00", b"\x0c\xff\xff\xff\xff\xff",
                     bytes.fromhex("0d020701780007017800")):
            with self.assertRaises(ValueError):
                codec.decode(blob)
        with self.assertRaises(ValueError):
            codec.encode(b"unsupported typed data")


if __name__ == "__main__":
    unittest.main()
