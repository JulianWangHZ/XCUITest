#!/usr/bin/env bash
# Runs the BDD UI tests on a booted simulator.
# Usage:
#   scripts/run_tests.sh                 # every scenario
#   scripts/run_tests.sh smoke           # scenarios tagged @smoke
#   scripts/run_tests.sh smoke,login     # scenarios tagged @smoke OR @login
# Env:
#   APP_PATH        the simulator build of TodoLite.app to install first (optional when already installed)
#   SIMULATOR_UDID  the simulator to use; otherwise the first booted iPhone
set -euo pipefail
source "$(dirname "$0")/common.sh"

TAGS="${1:-}"
TAGS="${TAGS//@/}"
UDID="$(pick_simulator)"
RESULT_BUNDLE="$BUILD_DIR/TestResults-$(date +%Y%m%d-%H%M%S).xcresult"
mkdir -p "$BUILD_DIR"

echo "==> Simulator: $UDID"
install_app "$UDID"
echo "==> Tags: ${TAGS:-<all>}"

# xcodebuild passes TEST_RUNNER_* variables to the test process without the prefix.
# The runner treats an empty CUCUMBER_TAGS as a filter too, so set it only when tags are given.
if [[ -n "$TAGS" ]]; then
  export TEST_RUNNER_CUCUMBER_TAGS="$TAGS"
fi

set +e
xcodebuild test \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -destination "id=$UDID" \
  -derivedDataPath "$DERIVED_DATA" \
  -resultBundlePath "$RESULT_BUNDLE" \
  CODE_SIGNING_ALLOWED=NO \
  2>&1 | tee "$BUILD_DIR/test.log" | grep -E "Test Case .*(passed|failed)|error:|\*\* TEST|Executed"
STATUS=${PIPESTATUS[0]}
set -e

echo "==> Result bundle: $RESULT_BUNDLE"
exit "$STATUS"
