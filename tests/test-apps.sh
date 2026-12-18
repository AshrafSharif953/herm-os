#!/bin/bash
# The HERM applications must at least compile and run their own checks on the
# build host. A full GUI test needs a running desktop and is not done here.
set -uo pipefail
cd "$(dirname "$0")/.."

fail=0
for app in system-manager/herm-welcome/herm-welcome.py \
           cybersecurity/herm-security-check/herm-security-check; do
    if python3 -m py_compile "$app" 2>/tmp/pyerr; then
        echo "ok:   compiles: $app"
    else
        echo "FAIL: does not compile: $app"
        cat /tmp/pyerr
        fail=1
    fi
done

# herm-security-check is read-only and safe to run anywhere; run it and make
# sure it prints a report and exits 0 or 1 (never a traceback).
if out=$(LANG=ar_EG.UTF-8 python3 cybersecurity/herm-security-check/herm-security-check 2>&1); then
    rc=0
else
    rc=$?
fi
if [ "$rc" -le 1 ] && printf '%s' "$out" | grep -q -- "----"; then
    echo "ok:   security check produced a report (exit $rc)"
else
    echo "FAIL: security check did not produce a report (exit $rc)"
    printf '%s\n' "$out" | head -20
    fail=1
fi

rm -rf system-manager/herm-welcome/__pycache__ cybersecurity/herm-security-check/__pycache__
[ "$fail" -eq 0 ] && echo "test-apps: OK"
exit "$fail"
