#!/bin/bash
# Runs the unit tests, then proves the test runner itself still catches a
# failing test, a crashing test and an empty folder.
set -u
source "$(dirname "$0")/common.sh"
cd "$PROJECT_ROOT"

RUNNER="tests/run_tests.gd"
UNIT_TESTS="res://tests/unit"
FIXTURES="res://tests/runner_fixtures"
# Godot prints this when a script hits a runtime error and carries on.
RUNTIME_ERROR_MARKER="SCRIPT ERROR"

# Runs one folder of tests. Succeeds only if the runner exits cleanly and no
# script hit a runtime error.
run_suite() {
	local output status
	output="$("$GODOT" --headless --script "$RUNNER" -- "$1" 2>&1)"
	status=$?
	echo "$output"
	if echo "$output" | grep -q "$RUNTIME_ERROR_MARKER"; then
		return 1
	fi
	return "$status"
}

expect_red() {
	if run_suite "$FIXTURES/$1" >/dev/null; then
		echo "RUNNER CHECK FAILED: the '$1' fixture should have failed the run"
		exit 1
	fi
}

# Godot must index the project before scripts can refer to each other by name.
index_project

run_suite "$UNIT_TESTS" || exit 1
expect_red failing
expect_red crashing
expect_red empty
echo "Test runner checks passed"
