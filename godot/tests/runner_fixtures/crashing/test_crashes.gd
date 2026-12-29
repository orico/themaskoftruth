extends TestCase
## Fixture: a test that hits a runtime error on purpose, to prove a crash cannot pass.


func test_crashes_on_purpose() -> void:
	var nothing: Object = null
	nothing.call("missing")
