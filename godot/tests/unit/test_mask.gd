extends TestCase
## The mask: on for a while, then recharging, then ready again.

const _STEP := 0.1


func _new_mask() -> Mask:
	return Mask.new(2.0, 5.0)


func _run(mask: Mask, seconds: float) -> void:
	for step in roundi(seconds / _STEP):
		mask.update(_STEP)


func test_the_mask_starts_ready_and_off() -> void:
	var mask := _new_mask()
	check(mask.is_ready and not mask.is_on, "ready and off")


func test_the_mask_goes_off_by_itself_and_recharges() -> void:
	var mask := _new_mask()
	mask.toggle()
	check(mask.is_on and not mask.is_ready, "on")
	_run(mask, 1.9)
	check(mask.is_on, "still on just before its time is up")
	_run(mask, 0.1)
	check(not mask.is_on and not mask.is_ready, "off and recharging")
	check_near(mask.recharge_left, 5.0, 0.001, "recharge time")
	_run(mask, 4.9)
	check(not mask.is_ready, "still recharging")
	_run(mask, 0.1)
	check(mask.is_ready, "ready again")


func test_taking_the_mask_off_early_starts_the_recharge() -> void:
	var mask := _new_mask()
	mask.toggle()
	_run(mask, 0.5)
	mask.toggle()
	check(not mask.is_on and not mask.is_ready, "off and recharging")


func test_the_mask_cannot_be_used_while_recharging() -> void:
	var mask := _new_mask()
	mask.toggle()
	mask.toggle()
	mask.toggle()
	check(not mask.is_on, "stays off")


func test_the_mask_says_what_happens_to_it() -> void:
	var mask := _new_mask()
	var heard: Array[String] = []
	mask.switched_on.connect(heard.append.bind("on"))
	mask.switched_off.connect(heard.append.bind("off"))
	mask.recharged.connect(heard.append.bind("ready"))
	mask.toggle()
	_run(mask, 7.0)
	check_equal(heard, ["on", "off", "ready"] as Array[String], "signals in order")
