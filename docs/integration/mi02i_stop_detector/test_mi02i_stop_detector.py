"""Host tests for mi02i_stop_detector.py (unittest; no device).

Run:  py -3 -I test_mi02i_stop_detector.py -v

Evidence tests read the captured MI-INT-02I streams if the private evidence
root is given in MI02I_EVIDENCE_ROOT; they are skipped otherwise. The
evidence is only read, never written.
"""
import os
import re
import subprocess
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import mi02i_stop_detector as d  # noqa: E402

PKG = "com.quantumlab.mathtutor.gb"
OLD_PATTERN = re.compile(r"lowmemorykiller.*%s|Kill.*%s" % (re.escape(PKG), re.escape(PKG)))

# Line shapes copied from the captured Pixel 6a (Android 16) streams.
FORCE_STOP_REQ = "12-12 10:10:24.603 I/adbd    (27738): adbd service requested 'shell,v2,TERM=xterm-256color,raw:am force-stop %s'" % PKG
FORCE_STOP = "12-12 10:10:24.657 I/ActivityManager( 1839): Force stopping %s appid=10493 user=0: from pid 27356" % PKG
FORCE_KILL_OLD = "12-12 10:10:24.659 I/ActivityManager( 1839): Killing 27048:%s/u0a493 (adj 0): stop %s due to from pid 27356" % (PKG, PKG)
FORCE_REMOVE = "12-12 10:10:24.662 W/ActivityTaskManager( 1839): Force removing ActivityRecord{88871998 u0 %s/.MainActivity t1635 f}: app died, no saved state" % PKG
START = "12-12 10:10:27.058 I/ActivityManager( 1839): Start proc 27372:%s/u0a493 for next-top-activity {%s/%s.MainActivity}" % (PKG, PKG, PKG)
QUIET = "12-12 10:11:27.000 I/flutter (27372): FLIGHT3D_PERF closed init_ms=55.1"
OTHER_APP_LMK = "12-12 10:11:40.078 I/lowmemorykiller(  635): Kill 'com.example.other' (1211), uid 10213, oom_score_adj 995 to free 48580kB rss, 9224kB anon rss, 0kB swap; reason: device is not responding"
PRE_RUN = [FORCE_STOP_REQ, FORCE_STOP, FORCE_KILL_OLD, FORCE_REMOVE, START, QUIET]


def run(lines, pid="27372"):
    return d.detect([l + "\n" for l in lines], PKG, pid)


class Negative(unittest.TestCase):
    def test_intentional_force_stop_is_not_a_stop(self):
        reason, info = run(PRE_RUN)
        self.assertIsNone(reason)
        self.assertEqual(info["since"], "12-12 10:10:27.058")
        self.assertGreaterEqual(info["stale_ignored"], 1)
        # The former pattern stopped on exactly this sequence (false positive).
        self.assertTrue(any(OLD_PATTERN.search(l) for l in PRE_RUN))

    def test_force_stop_of_other_pid_after_start_is_not_a_stop(self):
        late = FORCE_KILL_OLD.replace("10:10:24.659", "10:11:00.000")
        reason, info = run(PRE_RUN + [late])
        self.assertIsNone(reason)
        self.assertEqual(info["other_pid_ignored"], 1)

    def test_stale_lmk_kill_of_package_before_start_is_ignored(self):
        stale = "12-12 10:09:00.000 I/lowmemorykiller(  635): Kill '%s' (26000), uid 10493, oom_score_adj 900 to free 90000kB rss" % PKG
        stale_died = "12-12 10:09:00.100 I/ActivityManager( 1839): Process %s (pid 27372) has died: cch+5 CEM" % PKG
        reason, _ = run([stale, stale_died] + PRE_RUN)
        self.assertIsNone(reason)

    def test_other_app_lmk_kill_is_counted_not_stopped(self):
        reason, info = run(PRE_RUN + [OTHER_APP_LMK])
        self.assertIsNone(reason)
        self.assertEqual(info["other_app_lmk"], 1)

    def test_pid_digits_inside_other_numbers_do_not_match(self):
        line = "12-12 10:11:41.000 I/lowmemorykiller(  635): Kill 'com.example.other' (1212), uid 10214, oom_score_adj 995 to free 27372kB rss"
        reason, _ = run(PRE_RUN + [line])
        self.assertIsNone(reason)

    def test_package_prefix_of_other_app_does_not_match(self):
        line = "12-12 10:11:42.000 I/lowmemorykiller(  635): Kill '%s.helper' (1300), uid 10300, oom_score_adj 995 to free 1kB rss" % PKG
        reason, _ = run(PRE_RUN + [line])
        self.assertIsNone(reason)


class Positive(unittest.TestCase):
    def assertStop(self, extra, expect, pid="27372"):
        reason, _ = run(PRE_RUN + extra, pid)
        self.assertIsNotNone(reason, extra)
        self.assertIn(expect, reason)

    def test_lmkd_kill_of_package(self):
        self.assertStop(["12-12 10:12:00.000 I/lowmemorykiller(  635): Kill '%s' (27372), uid 10493, oom_score_adj 0 to free 300000kB rss, 0kB swap; reason: low watermark is breached" % PKG],
                        "low-memory kill (lmkd)")

    def test_lmkd_kill_naming_package_with_other_pid(self):
        self.assertStop(["12-12 10:12:00.000 I/lowmemorykiller(  635): Kill '%s' (27999), uid 10493, oom_score_adj 900 to free 1kB rss" % PKG],
                        "low-memory kill (lmkd)")

    def test_lmkd_tag_variant_naming_pid_only(self):
        self.assertStop(["12-12 10:12:00.000 I/lmkd    (  635): kill pid 27372 to free memory"], "low-memory kill (lmkd)")

    def test_kernel_oom_kill_of_measured_pid(self):
        self.assertStop(["12-12 10:12:00.000 E/kernel  (    0): Out of memory: Killed process 27372 (antumlab.mathtutor) total-vm:1kB"],
                        "kernel OOM")

    def test_activity_manager_low_memory_kill_of_measured_pid(self):
        self.assertStop(["12-12 10:12:00.000 I/ActivityManager( 1839): Killing 27372:%s/u0a493 (adj 0): low memory" % PKG],
                        "low-memory kill of measured pid")

    def test_activity_manager_lmk_kill_of_other_package_process(self):
        self.assertStop(["12-12 10:12:00.000 I/ActivityManager( 1839): Killing 27999:%s/u0a493 (adj 900): lmk" % PKG],
                        "low-memory kill of %s pid 27999" % PKG)

    def test_unexpected_kill_of_measured_pid_any_reason(self):
        self.assertStop(["12-12 10:12:00.000 I/ActivityManager( 1839): Killing 27372:%s/u0a493 (adj 0): stop %s due to from pid 1" % (PKG, PKG)],
                        "unexpected process kill of measured pid")

    def test_unexpected_process_death(self):
        self.assertStop(["12-12 10:12:00.000 I/ActivityManager( 1839): Process %s (pid 27372) has died: fg  TOP" % PKG],
                        "unexpected process death")

    def test_missing_start_line_is_fail_safe(self):
        # Without the start line nothing is excluded by time.
        reason, info = run([FORCE_KILL_OLD, "12-12 10:12:00.000 I/lowmemorykiller(  635): Kill '%s' (27372), uid 1, oom_score_adj 0 to free 1kB rss" % PKG])
        self.assertIsNone(info["since"])
        self.assertIn("low-memory kill (lmkd)", reason)


class Cli(unittest.TestCase):
    def cli(self, lines, pid):
        with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False) as f:
            f.write("\n".join(lines) + "\n")
        try:
            p = subprocess.run([sys.executable, "-I", os.path.join(HERE, "mi02i_stop_detector.py"),
                                "--log", f.name, "--pkg", PKG, "--pid", pid], capture_output=True, text=True)
        finally:
            os.unlink(f.name)
        return p.returncode, p.stdout.strip()

    def test_exit_codes(self):
        self.assertEqual(self.cli(PRE_RUN, "27372")[0], 0)
        rc, out = self.cli(PRE_RUN + ["12-12 10:12:00.000 I/ActivityManager( 1839): Process %s (pid 27372) has died: fg" % PKG], "27372")
        self.assertEqual(rc, 2)
        self.assertIn("unexpected process death", out)
        self.assertEqual(self.cli(PRE_RUN, "")[0], 3)

    def test_unreadable_log_is_error(self):
        p = subprocess.run([sys.executable, "-I", os.path.join(HERE, "mi02i_stop_detector.py"),
                            "--log", os.path.join(HERE, "no_such_log.txt"), "--pkg", PKG, "--pid", "1"],
                           capture_output=True, text=True)
        self.assertEqual(p.returncode, 3)


ROOT = os.environ.get("MI02I_EVIDENCE_ROOT")


@unittest.skipUnless(ROOT and os.path.isdir(ROOT), "MI02I_EVIDENCE_ROOT not set")
class CapturedEvidence(unittest.TestCase):
    def lines(self, rel):
        with open(os.path.join(ROOT, rel), encoding="utf-8", errors="replace") as f:
            return f.readlines()

    def test_retest_stream_force_stop_false_positive_resolved(self):
        lines = self.lines("MI_INT_02I_S2_RETEST_2026-12-12/session2/logcat_stream.txt")
        self.assertTrue(any(OLD_PATTERN.search(l) for l in lines))  # what stopped the run
        reason, info = d.detect(lines, PKG, "27372")
        self.assertIsNone(reason)
        self.assertEqual(info["since"], "12-12 10:10:27.058")

    def test_original_session2_stream(self):
        reason, _ = d.detect(self.lines("MI_INT_02I_DEVICE_2026-12-12/session2/logcat_stream.txt"), PKG, "23796")
        self.assertIsNone(reason)

    def test_session1_stream_up_to_session_end(self):
        lines = self.lines("MI_INT_02I_DEVICE_2026-12-12/session1/logcat_stream.txt")
        upto = [l for l in lines if (d._ts(l) or "") <= "12-12 07:57:38.999"]
        reason, info = d.detect(upto, PKG, "19516")
        self.assertIsNone(reason)
        self.assertEqual(info["other_app_lmk"], 2)  # two real lmkd kills of other apps

    def test_session1_stream_tail_kill_of_measured_pid_is_reported(self):
        # The stream ran past session 1's end and caught session 2's force-stop
        # of session 1's process: a kill of the measured pid is never ignored.
        reason, _ = d.detect(self.lines("MI_INT_02I_DEVICE_2026-12-12/session1/logcat_stream.txt"), PKG, "19516")
        self.assertIn("unexpected process kill of measured pid 19516 at 12-12 07:58:03", reason)


if __name__ == "__main__":
    unittest.main()
