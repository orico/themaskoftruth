extends TestCase
## The kinds of square: how they are spelled in level files and what they do.


func test_every_spelling_is_read() -> void:
	check_equal(Tile.from_text("real"), Tile.Kind.REAL, "real")
	check_equal(Tile.from_text("FAKE"), Tile.Kind.FAKE, "capital letters")
	check_equal(Tile.from_text("#"), Tile.Kind.REAL, "hash sign")
	check_equal(Tile.from_text("▫"), Tile.Kind.FAKE, "hollow square")
	check_equal(Tile.from_text("lava"), Tile.Kind.EMPTY, "an unknown word")


func test_each_kind_is_written_as_its_word() -> void:
	for kind: Tile.Kind in Tile.Kind.values():
		check_equal(Tile.from_text(Tile.to_text(kind)), kind, "kind %d written and read back" % kind)
	check_equal(Tile.to_text(Tile.Kind.REAL), "real", "real is written as a word, not a sign")


func test_fake_floor_can_be_walked_on_but_is_deadly() -> void:
	check(Tile.is_walkable(Tile.Kind.FAKE), "fake floor can be stepped on")
	check(Tile.is_deadly(Tile.Kind.FAKE), "fake floor is deadly")
	check(not Tile.is_walkable(Tile.Kind.EMPTY), "a hole cannot be stepped on")
	check(not Tile.is_deadly(Tile.Kind.START), "the start is safe")
	check(not Tile.is_deadly(Tile.Kind.EXIT), "the exit is safe")


func test_fake_floor_looks_real_until_revealed() -> void:
	check_equal(Tile.seen_as(Tile.Kind.FAKE, false), Tile.Kind.REAL, "hidden")
	check_equal(Tile.seen_as(Tile.Kind.FAKE, true), Tile.Kind.FAKE, "revealed")
	check_equal(Tile.seen_as(Tile.Kind.EXIT, false), Tile.Kind.EXIT, "the exit always shows")
