#!/usr/bin/env bash
# Quiet gate: one command decides whether a change is done.
# Copy to scripts/vm-gate.sh and replace the example commands with the repo's
# real ones (from STATUS.md or $SWARM/CONTEXT.md). It prints one PASS or FAIL
# line per step and only the tail of failing output, so agents spend few tokens.
# Usage: scripts/vm-gate.sh [area|all] [--full]
set -uo pipefail

AREA="${1:-all}"
LOGDIR="${VM_GATE_LOGS:-/tmp/vm-gate}"
TAIL="${VM_GATE_TAIL:-30}"
mkdir -p "$LOGDIR"
FAILED=0

step() {  # step <name> <command...>
  local name="$1"; shift
  if "$@" > "$LOGDIR/$name.log" 2>&1; then
    echo "PASS $name"
  else
    echo "FAIL $name (full log: $LOGDIR/$name.log)"
    tail -n "$TAIL" "$LOGDIR/$name.log"
    FAILED=1
  fi
}

# ---- Replace the examples below. Keep each area fast; slow suites go under --full.
gate_server() {
  step server-build npm --prefix server run build
  step server-lint  npm --prefix server run lint
  step server-test  npm --prefix server test
}

gate_android() {
  step android-build ./gradlew :app:assembleDebug -q
  step android-lint  ./gradlew :app:lintDebug -q
  step android-test  ./gradlew :app:testDebugUnitTest -q
}

gate_full() {
  step e2e echo "replace with the end-to-end or multi-device suite"
}
# ---- End of examples.

case "$AREA" in
  server)  gate_server ;;
  android) gate_android ;;
  all)     gate_server; gate_android ;;
  *) echo "unknown area: $AREA (edit the case list in this script)"; exit 2 ;;
esac

if [ "${2:-}" = "--full" ]; then gate_full; fi

if [ "$FAILED" -eq 0 ]; then echo "GATE PASS ($AREA)"; else echo "GATE FAIL ($AREA)"; fi
exit "$FAILED"
