class_name RainbowLabel
extends Label
## A line of big text that keeps changing colour.

## How fast the colour moves through its cycle.
const _PHASE_PER_SECOND := 2.0

var _phase := 0.0


func _init(text_shown: String) -> void:
	UiStyle.style_big(self, text_shown)
	_show_colour()


func _process(delta: float) -> void:
	_phase += delta * _PHASE_PER_SECOND
	_show_colour()


func _show_colour() -> void:
	modulate = Rainbow.colour_at(_phase)
