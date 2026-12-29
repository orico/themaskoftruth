extends TestCase
## Levels: reading, changing and saving them, and the ones that come with the game.

const _SMALL := {
	"name": "Small",
	"grid": [["start", "real", "fake"], ["empty", "real", "exit"]],
	"config": {"mask_duration": 3.0, "mask_threshold": 2},
}


func test_a_level_is_read_from_its_file_contents() -> void:
	var level := Level.from_dictionary(_SMALL)
	check_equal(level.name, "Small", "name")
	check_equal(level.size, Vector2i(3, 2), "size")
	check_equal(level.start, Vector2i(0, 0), "start")
	check_equal(level.exit, Vector2i(2, 1), "exit")
	check_equal(level.kind_at(Vector2i(2, 0)), Tile.Kind.FAKE, "a fake square")
	check_equal(level.settings.mask_seconds, 3.0, "the level's own mask time")
	check_equal(level.settings.mask_uses_allowed, 2, "the level's own mask allowance")
	check_equal(level.settings.recharge_seconds, LevelSettings.DEFAULT_RECHARGE_SECONDS, "a setting left out")


func test_contents_without_a_grid_are_not_a_level() -> void:
	check(Level.from_dictionary({"name": "Broken"}) == null, "no grid, no level")


func test_off_the_board_counts_as_a_hole() -> void:
	var level := Level.from_dictionary(_SMALL)
	check(not level.has(Vector2i(3, 0)), "right of the board")
	check(not level.is_walkable(Vector2i(-1, 0)), "left of the board")
	check(not level.is_walkable(Vector2i(0, 1)), "a hole")
	check(level.is_walkable(Vector2i(2, 0)), "fake floor")


func test_a_level_survives_saving_and_reading_back() -> void:
	var level := Level.from_dictionary(_SMALL)
	var copy := Level.from_dictionary(level.to_dictionary())
	check_equal(copy.to_dictionary(), level.to_dictionary(), "saved and read back")
	check_equal(copy.settings.mask_seconds, 3.0, "settings are saved too")


func test_placing_a_new_start_or_exit_replaces_the_old_one() -> void:
	var level := Level.from_dictionary(_SMALL)
	level.set_kind(Vector2i(1, 0), Tile.Kind.START)
	check_equal(level.start, Vector2i(1, 0), "new start")
	check_equal(level.kind_at(Vector2i(0, 0)), Tile.Kind.REAL, "old start is floor")
	level.set_kind(Vector2i(1, 1), Tile.Kind.EXIT)
	check_equal(level.exit, Vector2i(1, 1), "new exit")
	check_equal(level.kind_at(Vector2i(2, 1)), Tile.Kind.REAL, "old exit is floor")


func test_painting_over_the_exit_leaves_the_level_without_one() -> void:
	var level := Level.from_dictionary(_SMALL)
	level.set_kind(Vector2i(2, 1), Tile.Kind.FAKE)
	check_equal(level.exit, Level.NO_CELL, "no exit")


func test_every_level_of_the_game_can_be_won() -> void:
	var store := LevelStore.new(LevelStore.SHIPPED_FOLDER, "user://no_saved_levels")
	check_equal(store.count(), 5, "number of levels")
	for index in store.count():
		var level := store.load_level(index)
		check_equal(level.kind_at(level.start), Tile.Kind.START, "level %d has a start" % index)
		check(level.has(level.exit), "level %d has an exit" % index)
		check(_has_safe_path(level), "level %d has a safe way from start to exit" % index)


## Whether the exit can be reached from the start over safe squares only.
func _has_safe_path(level: Level) -> bool:
	var reached := {level.start: true}
	var to_visit: Array[Vector2i] = [level.start]
	while not to_visit.is_empty():
		var cell: Vector2i = to_visit.pop_back()
		if cell == level.exit:
			return true
		for step: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + step
			if level.has(next) and not level.is_deadly(next) and not reached.has(next):
				reached[next] = true
				to_visit.append(next)
	return false
