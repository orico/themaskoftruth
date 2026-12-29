#!/bin/bash
# Plays the scripted run shared with the Python version of the game and saves
# a picture at each of its "snap" steps into the folder given, for comparing
# the two versions. A window opens while it runs; no sound is played.
set -eu
source "$(dirname "$0")/common.sh"
OUTPUT_FOLDER="$(mkdir -p "$1" && cd "$1" && pwd)"
GODOT_OPTIONS=(--audio-driver Dummy --resolution 1200x850)
run_tool replay_scenario "$PROJECT_ROOT/../tools/scenarios.json" "$OUTPUT_FOLDER"
