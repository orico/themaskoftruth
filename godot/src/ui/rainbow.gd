class_name Rainbow
extends RefCounted
## The cycle of bright colours the "push any key" text runs through.

## The cycle is made of stretches of equal length; in each the colour slides
## from the first colour to the second.
const _STRETCHES: Array[Array] = [
	[Color(0, 1, 1), Color(1, 1, 0)],
	[Color(1, 1, 0), Color(1, 0, 1)],
	[Color(1, 0, 1), Color(0, 1, 1)],
	[Color(0, 1, 1), Color(1, 1, 0)],
	[Color(1, 1, 1), Color(0, 0, 1)],
	[Color(0, 0, 1), Color(0, 1, 1)],
]
## How far `phase` runs for one whole cycle.
const CYCLE := TAU


static func colour_at(phase: float) -> Color:
	var place := fposmod(phase, CYCLE) / CYCLE * _STRETCHES.size()
	var stretch: Array = _STRETCHES[mini(int(place), _STRETCHES.size() - 1)]
	return (stretch[0] as Color).lerp(stretch[1], place - floorf(place))
