# Values shared by every script in tools/. Source it; do not run it.

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT="${GODOT:-godot}"
ANDROID_SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
ADB="$ANDROID_SDK/platform-tools/adb"

# Everything the tools produce (pictures, built apps) goes here. Git ignores
# the folder, and the .gdignore file makes Godot ignore it too.
BUILD_DIR="$PROJECT_ROOT/build"

# The app's identifier, read from the one place it is defined.
APP_ID="$(sed -n 's/^package\/unique_name="\(.*\)"$/\1/p' "$PROJECT_ROOT/export_presets.cfg")"

prepare_build_dir() {
	mkdir -p "$BUILD_DIR/$1"
	touch "$BUILD_DIR/.gdignore"
}

# Godot must index the project before scripts can refer to each other by
# name. A fresh copy of the repository has no index yet.
index_project() {
	"$GODOT" --headless --path "$PROJECT_ROOT" --import >/dev/null 2>&1
}

# Runs a Godot script from tools/ after indexing the project. Its arguments
# are the script's name and then whatever the script itself takes. Options for
# Godot (for example --headless) are read from the GODOT_OPTIONS list.
GODOT_OPTIONS=()
run_tool() {
	local tool="$1"
	shift
	index_project
	"$GODOT" --path "$PROJECT_ROOT" ${GODOT_OPTIONS[@]+"${GODOT_OPTIONS[@]}"} --script "tools/$tool.gd" -- "$@"
}
