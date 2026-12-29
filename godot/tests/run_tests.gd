extends SceneTree
## Runs every test file in one folder and exits non-zero unless all of them pass.
##
## Usage: godot --headless --script tests/run_tests.gd -- res://tests/unit
## A folder with no tests counts as a failure, so a broken setup cannot pass silently.

const TEST_FILE_PREFIX := "test_"
const TEST_FILE_SUFFIX := ".gd"
const TEST_METHOD_PREFIX := "test_"
const EXIT_PASSED := 0
const EXIT_FAILED := 1

var _passed := 0
var _failed := 0


func _initialize() -> void:
	# Wait for the scene to start, so tests can put screens up and send them input.
	await process_frame
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 1:
		_fail_run("expected exactly one argument: the folder holding the tests")
		return
	var suite_folder := arguments[0]
	for test_file in _test_files_in(suite_folder):
		_run_file(suite_folder.path_join(test_file))
	if _passed + _failed == 0:
		_fail_run("no tests found in %s" % suite_folder)
		return
	print("%d passed, %d failed" % [_passed, _failed])
	quit(EXIT_PASSED if _failed == 0 else EXIT_FAILED)


func _test_files_in(folder: String) -> PackedStringArray:
	var files: PackedStringArray = []
	for file_name in DirAccess.get_files_at(folder):
		if file_name.begins_with(TEST_FILE_PREFIX) and file_name.ends_with(TEST_FILE_SUFFIX):
			files.append(file_name)
	files.sort()
	return files


func _run_file(path: String) -> void:
	var script: GDScript = load(path)
	if script == null or not script.can_instantiate():
		_record_failure(path, ["the test file could not be loaded"])
		return
	for method in script.get_script_method_list():
		var method_name: String = method["name"]
		if method_name.begins_with(TEST_METHOD_PREFIX):
			_run_test(script, path, method_name)


func _run_test(script: GDScript, path: String, method_name: String) -> void:
	var test_case: TestCase = script.new()
	test_case.tree = self
	test_case.call(method_name)
	var test_name := "%s :: %s" % [path.get_file(), method_name]
	if test_case.failures.is_empty():
		_passed += 1
	else:
		_record_failure(test_name, test_case.failures)


func _record_failure(test_name: String, reasons: PackedStringArray) -> void:
	_failed += 1
	print("FAILED %s" % test_name)
	for reason in reasons:
		print("    %s" % reason)


func _fail_run(reason: String) -> void:
	print("TEST RUN FAILED: %s" % reason)
	quit(EXIT_FAILED)
