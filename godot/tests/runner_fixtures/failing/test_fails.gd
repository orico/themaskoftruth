extends TestCase
## Fixture: a test that fails on purpose, to prove the runner reports failures.


func test_fails_on_purpose() -> void:
	check(false, "this failure is intended")
