# MI-INT-02I — Low-memory stop detector correction (protocol v2)

| Item | Value |
|---|---|
| Date | 2026-12-12 |
| Approval | Owner approval for a narrowly scoped repair, following addendum `fc3538b` |
| Defect | The protocol's low-memory stop matched `Kill.*com.quantumlab.mathtutor.gb`. Android logs `Killing <pid>:<pkg> … stop <pkg> due to …` for the protocol's own preflight `am force-stop`, so the Session 2 retest stopped on a false positive. |
| Scope | One detector line in `health()`, plus a pidof check. No Flutter source change, no APK rebuild, no threshold change. |
| Detector (committed) | `docs/integration/mi02i_stop_detector/mi02i_stop_detector.py` (`5d1f5354…`) |
| Tests (committed) | `docs/integration/mi02i_stop_detector/test_mi02i_stop_detector.py` (`69535518…`) |
| Protocol v2 (private) | `qa_evidence_private/MI_INT_02I_PREP_V2/`: protocol `6ade82f2…`, harness `aa7ee105…`, portrait wrapper v2 `4f84bf3c…`; summariser `f24795a4…` and `present.py` `bef55cce…` unchanged; `SHA256SUMS` verified |
| v1 protocol and evidence | Unchanged: `MI_INT_02I_PREP` seal intact; reports `8e674f3` and `fc3538b` unchanged |

## 1. Detector rules

**Window:**
- PID0 is the measured process, captured by the protocol after the cold start.
- The window starts at PID0's own `Start proc PID0:<pkg>` line. Earlier lines are stale (previous process, preflight force-stop).
- If the start line is missing, nothing is excluded by time (fail-safe).

**Stop (exit 2)** on any line in the window that is:
1. an lmkd/`lowmemorykiller` kill naming the package, or naming PID0 as `(PID0)` or `pid PID0`;
2. a kernel OOM kill of PID0;
3. an ActivityManager kill of PID0, **for any reason**, labelled "low-memory kill" or "unexpected process kill";
4. an ActivityManager kill of another process of the package for a low-memory reason (`lmk`, `low memory`);
5. `Process <pkg> (pid PID0) has died`.

**Not a stop:**
- an ActivityManager kill of a different pid that is not a low-memory kill (the preflight force-stop);
- lines before the window;
- lmkd kills of other apps (counted for information only).

**Error (exit 3):**
- the measured pid is missing or invalid, or the log is unreadable.
- The protocol treats this as a stop.

## 2. Protocol change (v1 → v2, `health()` only)

```diff
-  grep -qE 'lowmemorykiller.*com.quantumlab.mathtutor.gb|Kill.*com.quantumlab.mathtutor.gb' "$PF/logcat_stream.txt" && stop "low-memory kill"
+  local hp; hp=$(pid); [ "$hp" != "$PID0" ] && stop "process changed (${PID0:-none} -> ${hp:-none}) at health check"
+  local lm rc; lm=$(py -3 -I "$HERE/mi02i_stop_detector.py" --log "$PF/logcat_stream.txt" --pkg "$PKG" --pid "$PID0" 2>>"$PF/detector.txt"); rc=$?
+  [ $rc -eq 2 ] && stop "$lm"; [ $rc -ne 0 ] && stop "low-memory detector error (rc $rc): $lm"
```

Also added: `HERE` (the script's own folder, Windows form) and a v2 header comment.

**Unchanged:**
- the foreground, crash/ANR (`E/flutter`, `FATAL EXCEPTION`, `ANR in`), renderer-fallback, thermal ≥ 3 and battery < 30% checks;
- the per-checkpoint pidof check and the 250 MB PSS safety cap in `mem()`;
- navigation, arms, timings and measurements.

**The pidof check in `health()` is new.** It stops on unexpected process disappearance between checkpoints as well as at them.

## 3. Host verification

**Python detector tests** (`py -3 -I test_mi02i_stop_detector.py -v`): **21 / 21 pass** with `MI02I_EVIDENCE_ROOT` set. Without it: 17 pass, 4 evidence tests skipped.

| Group | Cases |
|---|---|
| Negative (6) | Intentional force-stop sequence (also asserts that the v1 pattern matched it); force-stop of another pid after start; stale lmkd kill of the package and stale death line before start; other-app lmkd kill (counted); pid digits inside other numbers; package-name prefix of another app |
| Positive (9) | lmkd kill of the package; lmkd kill naming the package with another pid; `lmkd` tag naming the pid only; kernel OOM of PID0; ActivityManager low-memory kill of PID0; ActivityManager `lmk` kill of another package process; any-reason kill of PID0; process death of PID0; missing start line (fail-safe) |
| CLI (2) | Exit codes 0, 2 and 3; unreadable log gives 3 |
| Captured evidence (4) | Retest stream (`MI_INT_02I_S2_RETEST_2026-12-12`): the v1 pattern matches, v2 gives no stop, window from 10:10:27.058. Original Session 2 stream: no stop. Session 1 stream up to session end: no stop, 2 real other-app lmkd kills counted. Session 1 full stream: reports the kill of measured pid 19516 at 07:58:03, the next session's force-stop caught after session 1 ended, which shows that kills of the measured pid are never suppressed. |

**Protocol harness** (`bash test_health_harness.sh`): **20 / 20 pass.** It takes `health()` and `mem()` verbatim from protocol v2, with stubbed device calls.

| Group | Cases |
|---|---|
| Negative (5) | Clean state; captured retest stream; stale lmkd line; other-app lmkd kill; PSS at exactly +256000 kB |
| Positive, low-memory and process (7) | lmkd kill; kernel OOM; death line; pidof empty; pid replaced (`health()`); pid replaced (`mem()`); detector error (missing log) |
| Positive, other stops unchanged (8) | Not foreground; `E/flutter`; `FATAL EXCEPTION`; ANR; renderer fallback; thermal 3; battery 29%; PSS +256001 kB |

**Other checks:**
- `bash -n` passes on protocol v2 and wrapper v2.
- No forced collection, trim-memory, uninstall or `pm clear` in the v2 scripts.
- No device serial in the v2 scripts or this document.

## 4. Status

- Protocol v2 is ready for the owner-authorised Session 2-only retest (portrait lock before cold start; B, then A).
- Thresholds unchanged: 150 MB active, 120 MB retained, 2 MB growth, 250 MB safety.
- L-1 OPEN.
- Educational acceptance: NO-GO.
- Public release: NO-GO.
