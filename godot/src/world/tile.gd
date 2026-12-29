class_name Tile
extends RefCounted
## The kinds of square on the board and the rules each kind follows.

enum Kind { EMPTY, REAL, FAKE, START, EXIT }

## How each kind is written in a level file. The first spelling of a kind is
## the one used when a level is saved.
const _KIND_BY_TEXT := {
	"empty": Kind.EMPTY,
	"real": Kind.REAL,
	"fake": Kind.FAKE,
	"start": Kind.START,
	"exit": Kind.EXIT,
	".": Kind.EMPTY,
	"#": Kind.REAL,
	"■": Kind.REAL,
	"▫": Kind.FAKE,
}


## Text that is not a known spelling counts as an empty square.
static func from_text(text: String) -> Kind:
	return _KIND_BY_TEXT.get(text.to_lower(), Kind.EMPTY)


static func to_text(kind: Kind) -> String:
	return _KIND_BY_TEXT.find_key(kind)


static func is_walkable(kind: Kind) -> bool:
	return kind != Kind.EMPTY


## Whether standing on the square makes the player fall.
static func is_deadly(kind: Kind) -> bool:
	return kind == Kind.FAKE or kind == Kind.EMPTY


## What a square looks like: a fake square passes for a real one until the
## mask reveals it.
static func seen_as(kind: Kind, revealed: bool) -> Kind:
	if kind == Kind.FAKE and not revealed:
		return Kind.REAL
	return kind
