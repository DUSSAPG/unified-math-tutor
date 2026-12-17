"""Tests for check_flutter_gpu_apk.py (MI-INT-02E, D-1)."""
import unittest

import check_flutter_gpu_apk as gpu

_HEAD = """N: android=http://schemas.android.com/apk/res/android (line=2)
  E: manifest (line=2)
    A: http://schemas.android.com/apk/res/android:versionCode(0x0101021b)=5
    E: application (line=10)
      A: http://schemas.android.com/apk/res/android:label(0x01010001)="Math" (Raw: "Math")
      E: activity (line=12)
        E: meta-data (line=20)
          A: http://schemas.android.com/apk/res/android:name(0x01010003)="io.flutter.embedding.android.NormalTheme" (Raw: "io.flutter.embedding.android.NormalTheme")
          A: http://schemas.android.com/apk/res/android:resource(0x01010025)=@0x7f0e00a3
      E: meta-data (line=76)
        A: http://schemas.android.com/apk/res/android:name(0x01010003)="flutterEmbedding" (Raw: "flutterEmbedding")
        A: http://schemas.android.com/apk/res/android:value(0x01010024)=2
"""


def _gpu(value: str, indent: str = "      ") -> str:
    return (
        f"{indent}E: meta-data (line=80)\n"
        f'{indent}  A: http://schemas.android.com/apk/res/android:name(0x01010003)='
        f'"{gpu.GPU_KEY}" (Raw: "{gpu.GPU_KEY}")\n'
        f"{indent}  A: http://schemas.android.com/apk/res/android:value(0x01010024)={value}\n"
    )


class ParseTest(unittest.TestCase):
    def test_absent_in_default_manifest(self):
        self.assertFalse(gpu.gpu_enabled(_HEAD))
        self.assertEqual(
            gpu.parse_application_meta_data(_HEAD), {"flutterEmbedding": "2"}
        )

    def test_present_with_each_boolean_rendering(self):
        for value in ("true", "(type 0x12)0xffffffff", '"true" (Raw: "true")'):
            with self.subTest(value=value):
                self.assertTrue(gpu.gpu_enabled(_HEAD + _gpu(value)))

    def test_false_value_is_not_enabled(self):
        for value in ("false", "(type 0x12)0x0"):
            with self.subTest(value=value):
                self.assertFalse(gpu.gpu_enabled(_HEAD + _gpu(value)))

    def test_key_on_an_activity_is_not_application_level(self):
        nested = _HEAD.replace(
            "      E: meta-data (line=76)", _gpu("true", "        ") + "      E: meta-data (line=76)"
        )
        self.assertFalse(gpu.gpu_enabled(nested))

    def test_main_reports_unexpected(self):
        import subprocess
        from unittest import mock

        with mock.patch.object(gpu, "dump_manifest", return_value=_HEAD + _gpu("true")):
            self.assertEqual(gpu.main(["--aapt2", "x", "--expect", "present", "a.apk"]), 0)
            self.assertEqual(gpu.main(["--aapt2", "x", "--expect", "absent", "a.apk"]), 1)
        with mock.patch.object(
            gpu, "dump_manifest", side_effect=subprocess.CalledProcessError(1, "aapt2")
        ):
            self.assertEqual(gpu.main(["--aapt2", "x", "--expect", "absent", "a.apk"]), 2)


if __name__ == "__main__":
    unittest.main()
