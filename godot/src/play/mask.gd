class_name Mask
extends RefCounted
## The mask that shows the floor as it really is. It stays on for a short
## time, then has to recharge before it can be used again.

signal switched_on
## The mask came off, by itself or by hand, and started to recharge.
signal switched_off
signal recharged

## Timers count as run out this close to zero, so that rounding in the
## arithmetic cannot add a frame.
const _TIMER_SLACK := 0.001

var seconds_on: float
var seconds_to_recharge: float
var is_on := false
var is_ready := true
## How much longer the mask stays on.
var seconds_left := 0.0
## How much longer until the mask can be used again.
var recharge_left := 0.0


func _init(mask_seconds: float, recharge_seconds: float) -> void:
	seconds_on = mask_seconds
	seconds_to_recharge = recharge_seconds


## Puts the mask on when it is ready, takes it off when it is on, and does
## nothing while it recharges.
func toggle() -> void:
	if is_on:
		_switch_off()
	elif is_ready:
		_switch_on()


func update(delta: float) -> void:
	if is_on:
		seconds_left -= delta
		if seconds_left <= _TIMER_SLACK:
			_switch_off()
	elif not is_ready:
		recharge_left -= delta
		if recharge_left <= _TIMER_SLACK:
			recharge_left = 0.0
			is_ready = true
			recharged.emit()


func _switch_on() -> void:
	is_on = true
	is_ready = false
	seconds_left = seconds_on
	switched_on.emit()


func _switch_off() -> void:
	is_on = false
	seconds_left = 0.0
	recharge_left = seconds_to_recharge
	switched_off.emit()
