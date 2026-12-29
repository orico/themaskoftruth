class_name TestCase
extends RefCounted
## Base class of every test file: checks that record a failure instead of stopping.

var failures: PackedStringArray = []
## The running scene, for tests that put a screen up and send it taps or keys.
var tree: SceneTree


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_equal(actual: Variant, expected: Variant, label: String) -> void:
	check(actual == expected, "%s: expected %s, got %s" % [label, expected, actual])


func check_near(actual: float, expected: float, tolerance: float, label: String) -> void:
	check(
		absf(actual - expected) <= tolerance,
		"%s: expected %s within %s, got %s" % [label, expected, tolerance, actual]
	)
