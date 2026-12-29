#!/bin/bash
# One-time set-up of this Mac for building the phone apps from the terminal:
# the Android tool packages Godot asks for, the Java location in Godot's settings,
# and Godot's phone build files ("export templates").
#
# Set TEMPLATES_ARCHIVE to an already downloaded .tpz file to skip the download.
set -eu
source "$(dirname "$0")/common.sh"

# The Android tool packages Godot refuses to build without.
ANDROID_PACKAGES=("build-tools;36.1.0" "platforms;android-36")
JAVA_VERSION="17"
GODOT_DATA="$HOME/Library/Application Support/Godot"
GODOT_CACHE="$HOME/Library/Caches/Godot"

# "4.8.stable.official.6b1d9928d" -> "4.8.stable"
godot_version="$("$GODOT" --version | sed 's/\.official.*//')"
godot_minor="$(echo "$godot_version" | cut -d. -f1-2)"
release_tag="${godot_version%.stable}-stable"
templates_dir="$GODOT_DATA/export_templates/$godot_version"
settings_file="$GODOT_DATA/editor_settings-$godot_minor.tres"

install_android_packages() {
	local package
	for package in "${ANDROID_PACKAGES[@]}"; do
		# The package "build-tools;36.1.0" lives in the folder build-tools/36.1.0.
		if [ ! -d "$ANDROID_SDK/${package/;//}" ]; then
			yes | "$ANDROID_SDK/cmdline-tools/latest/bin/sdkmanager" "$package" >/dev/null
		fi
	done
}

set_java_path() {
	local java_home setting="export/android/java_sdk_path"
	java_home="$(/usr/libexec/java_home -v "$JAVA_VERSION")"
	if [ ! -f "$settings_file" ]; then
		# Godot writes its settings file the first time it runs.
		"$GODOT" --headless --quit >/dev/null 2>&1
	fi
	if grep -q "^$setting = \"$java_home\"$" "$settings_file"; then
		return
	fi
	cp -n "$settings_file" "$settings_file.before-setup"
	sed -i '' "s|^$setting = .*|$setting = \"$java_home\"|" "$settings_file"
}

install_export_templates() {
	if [ -f "$templates_dir/version.txt" ]; then
		return
	fi
	local archive="${TEMPLATES_ARCHIVE:-$GODOT_CACHE/Godot_v${release_tag}_export_templates.tpz}"
	if [ ! -f "$archive" ]; then
		mkdir -p "$(dirname "$archive")"
		curl -fsSL -o "$archive" \
			"https://github.com/godotengine/godot/releases/download/$release_tag/$(basename "$archive")"
	fi
	mkdir -p "$templates_dir"
	# The archive holds one "templates" folder; -j drops that folder name.
	unzip -j -o -q "$archive" -d "$templates_dir"
}

install_android_packages
set_java_path
install_export_templates
echo "Set-up done for Godot $godot_version"
