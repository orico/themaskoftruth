#!/bin/bash
# Builds the Android test app. With --install it is also put on a phone and
# started.
#
# With no ANDROID_DEVICE set, the phone is the one plugged in by cable. For
# phones on the same Wi-Fi, set ANDROID_DEVICE to their addresses, separated by
# spaces (for example "192.168.0.10:5555 192.168.0.11:37123"); the app is
# installed on each. Installing again updates the app in place.
set -eu
source "$(dirname "$0")/common.sh"

PRESET="Android"
APK="$BUILD_DIR/android/the-floor-is-a-lie.apk"

# Android's standard test-signing key, made by the Android tools.
export GODOT_ANDROID_KEYSTORE_DEBUG_PATH="${GODOT_ANDROID_KEYSTORE_DEBUG_PATH:-$HOME/.android/debug.keystore}"
export GODOT_ANDROID_KEYSTORE_DEBUG_USER="${GODOT_ANDROID_KEYSTORE_DEBUG_USER:-androiddebugkey}"
export GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD="${GODOT_ANDROID_KEYSTORE_DEBUG_PASSWORD:-android}"

prepare_build_dir android
cd "$PROJECT_ROOT"
"$GODOT" --headless --export-debug "$PRESET" "$APK"
test -f "$APK"
echo "Built $APK"

CONNECT_ATTEMPTS=10
SECONDS_BETWEEN_ATTEMPTS=2

# Godot shuts the phone connection service down as it finishes, sometimes a
# moment after it has been started again, so keep trying until it answers.
start_connection_service() {
	local attempt
	for attempt in $(seq "$CONNECT_ATTEMPTS"); do
		if "$ADB" start-server >/dev/null 2>&1 && "$ADB" devices >/dev/null 2>&1; then
			return 0
		fi
		sleep "$SECONDS_BETWEEN_ATTEMPTS"
	done
	echo "The phone connection service did not start"
	return 1
}

# Runs a phone command on the phone picked by `target`, which is empty for
# the phone on the cable. The one place that copes with the empty list, which
# the Mac's old bash would otherwise call an unset variable.
on_the_phone() {
	"$ADB" ${target[@]+"${target[@]}"} "$@"
}

# Installs the app on one phone and starts it. With an address the phone is
# reached over Wi-Fi; with none it is the one on the cable.
install_on() {
	local target=() attempt
	if [ -n "$1" ]; then
		target=(-s "$1")
		for attempt in $(seq "$CONNECT_ATTEMPTS"); do
			start_connection_service
			"$ADB" connect "$1" >/dev/null 2>&1 || true
			if on_the_phone get-state >/dev/null 2>&1; then
				break
			fi
			sleep "$SECONDS_BETWEEN_ATTEMPTS"
		done
	fi
	on_the_phone install -r "$APK"
	on_the_phone shell monkey -p "$APP_ID" -c android.intent.category.LAUNCHER 1 >/dev/null
	echo "Started $APP_ID on ${1:-the phone on the cable}"
}

if [ "${1:-}" = "--install" ]; then
	start_connection_service
	if [ -z "${ANDROID_DEVICE:-}" ]; then
		install_on ""
	else
		for device in $ANDROID_DEVICE; do
			install_on "$device"
		done
	fi
fi
