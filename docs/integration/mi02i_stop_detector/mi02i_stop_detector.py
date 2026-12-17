#!/usr/bin/env python3
"""MI-INT-02I low-memory / process-death stop detector (protocol v2).

Replaces the protocol's former broad match
    lowmemorykiller.*<pkg>|Kill.*<pkg>
which also matched Android's log line for the protocol's own preflight
`am force-stop` ("Killing <old pid>:<pkg> ... stop <pkg> due to ...").

The check is PID-aware and time-bounded:
  * PID0 is the process being measured (captured by the protocol after the
    cold start).
  * The window starts at that process's own "Start proc PID0:<pkg>" line.
    Lines before it are stale, from an earlier process or the preflight
    force-stop. If the start line is missing, the whole log is in the window
    (fail-safe: nothing is excluded by time).

Stop (exit 2, one reason line on stdout) on any line in the window that is:
  1. an lmkd / lowmemorykiller kill naming the package or PID0;
  2. a kernel OOM kill of PID0;
  3. an ActivityManager kill of PID0, for any reason (an unexpected kill;
     the label says "low-memory kill" when the reason is low memory);
  4. an ActivityManager kill of another process of the package whose reason
     is low memory;
  5. an ActivityManager "Process <pkg> (pid PID0) has died" line.

Not a stop: ActivityManager kills of a process other than PID0 that are not
low-memory kills (the preflight force-stop of the previous process), and
any line before the window. Kills of other apps are counted for information
only.

The crash/ANR, renderer-fallback, foreground, thermal, battery, PSS-cap and
pidof checks stay in the protocol and are unchanged.

Exit codes: 0 no stop, 2 stop, 3 usage or read error (the protocol treats
3 as a stop too).
"""
import argparse
import re
import sys

TS = r"(\d\d-\d\d \d\d:\d\d:\d\d\.\d{3})"
LOW_MEMORY_REASON = re.compile(r"\blmk\b|low ?memory|lowmem", re.IGNORECASE)


def _ts(line):
    m = re.match(TS, line)
    return m.group(1) if m else None


def window_start(lines, pkg, pid):
    pat = re.compile(r"Start proc %s:%s[/ ]" % (re.escape(pid), re.escape(pkg)))
    for line in lines:
        if pat.search(line):
            return _ts(line)
    return None


def detect(lines, pkg, pid):
    """Return (stop_reason_or_None, info_dict)."""
    since = window_start(lines, pkg, pid)
    lmk_tag = re.compile(r"\b(lowmemorykiller|lmkd)\b")
    lmk_kill = re.compile(r"\bkill", re.IGNORECASE)
    pkg_named = re.compile(r"(?<![\w.])%s(?![\w.])" % re.escape(pkg))
    pid_named = re.compile(r"\(%s\)|\bpid[ =]%s\b" % (re.escape(pid), re.escape(pid)))
    oom = re.compile(r"(Out of memory: )?Killed process (\d+) ")
    am_kill = re.compile(r"ActivityManager.*: Killing (\d+):([\w.]+)/\S+ \(adj -?\d+\): (.*)$")
    died = re.compile(r"Process %s \(pid (\d+)\) has died" % re.escape(pkg))
    info = {"since": since, "stale_ignored": 0, "other_pid_ignored": 0, "other_app_lmk": 0}
    for raw in lines:
        line = raw.rstrip("\r\n")
        ts = _ts(line)
        if since is not None and (ts is None or ts < since):
            if pkg in line and ("Kill" in line or "kill" in line or "has died" in line):
                info["stale_ignored"] += 1
            continue
        if lmk_tag.search(line) and lmk_kill.search(line):
            if pkg_named.search(line) or pid_named.search(line):
                return "low-memory kill (lmkd) at %s: %s" % (ts, line[:200]), info
            info["other_app_lmk"] += 1
            continue
        m = oom.search(line)
        if m and m.group(2) == pid:
            return "low-memory kill (kernel OOM) of pid %s at %s" % (pid, ts), info
        m = am_kill.search(line)
        if m and m.group(2) == pkg:
            kpid, reason = m.group(1), m.group(3)
            low = bool(LOW_MEMORY_REASON.search(reason))
            if kpid == pid:
                kind = "low-memory kill" if low else "unexpected process kill"
                return "%s of measured pid %s at %s: %s" % (kind, pid, ts, reason[:120]), info
            if low:
                return "low-memory kill of %s pid %s at %s: %s" % (pkg, kpid, ts, reason[:120]), info
            info["other_pid_ignored"] += 1
            continue
        m = died.search(line)
        if m and m.group(1) == pid:
            return "unexpected process death of measured pid %s at %s" % (pid, ts), info
    return None, info


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--log", required=True)
    ap.add_argument("--pkg", required=True)
    ap.add_argument("--pid", required=True)
    a = ap.parse_args(argv)
    if not re.fullmatch(r"\d+", a.pid or ""):
        print("detector error: measured pid missing or invalid (%r)" % a.pid)
        return 3
    try:
        with open(a.log, encoding="utf-8", errors="replace") as f:
            lines = f.readlines()
    except OSError as e:
        print("detector error: cannot read log (%s)" % e)
        return 3
    reason, info = detect(lines, a.pkg, a.pid)
    sys.stderr.write("detector: since=%(since)s stale_ignored=%(stale_ignored)d "
                     "other_pid_ignored=%(other_pid_ignored)d other_app_lmk=%(other_app_lmk)d\n" % info)
    if reason:
        print(reason)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
