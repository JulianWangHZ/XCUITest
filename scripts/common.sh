#!/usr/bin/env bash
# Shared settings for the build and test scripts. Source it; don't run it.

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECT="$ROOT_DIR/TodoLiteUITests.xcodeproj"
SCHEME="TodoLiteUITests"
APP_BUNDLE_ID="app.todolite.TodoLite"
DEFAULT_APP_PATH="$ROOT_DIR/apps/TodoLite.app"
BUILD_DIR="$ROOT_DIR/build"
DERIVED_DATA="$BUILD_DIR/DerivedData"

die() { echo "error: $*" >&2; exit 1; }

# Prints the UDID of a booted iPhone simulator. SIMULATOR_UDID overrides the choice.
# It never creates or boots a simulator.
pick_simulator() {
  if [[ -n "${SIMULATOR_UDID:-}" ]]; then
    echo "$SIMULATOR_UDID"
    return
  fi
  local udid
  udid="$(xcrun simctl list devices booted | grep -E 'iPhone' | grep -oE '[0-9A-F-]{36}' | head -n 1)"
  [[ -n "$udid" ]] || die "no booted iPhone simulator. Boot one in Simulator, or set SIMULATOR_UDID."
  echo "$udid"
}

# Installs the app under test: APP_PATH when set, otherwise apps/TodoLite.app when it exists.
# With neither, the app must already be installed on the simulator.
install_app() {
  local udid="$1"
  if [[ -z "${APP_PATH:-}" && -d "$DEFAULT_APP_PATH" ]]; then
    APP_PATH="$DEFAULT_APP_PATH"
  fi
  if [[ -n "${APP_PATH:-}" ]]; then
    [[ -d "$APP_PATH" ]] || die "APP_PATH does not exist: $APP_PATH"
    echo "==> Installing $APP_PATH"
    xcrun simctl install "$udid" "$APP_PATH"
  elif ! xcrun simctl get_app_container "$udid" "$APP_BUNDLE_ID" >/dev/null 2>&1; then
    die "$APP_BUNDLE_ID is not installed on $udid. Copy TodoLite.app into apps/, or set APP_PATH=/path/to/TodoLite.app."
  fi
}
