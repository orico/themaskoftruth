extends TestCase
## Where levels are kept: the ones that came with the game and the player's own copies.

const _SAVED_FOLDER := "user://test_saved_levels"


func test_a_saved_copy_is_played_until_it_is_forgotten() -> void:
	var store := LevelStore.new(LevelStore.SHIPPED_FOLDER, _SAVED_FOLDER)
	store.forget_saved_copy(0)
	var level := store.load_level(0)
	var changed_cell := Vector2i(1, 0)
	check_equal(level.kind_at(changed_cell), Tile.Kind.REAL, "the square as it came")

	level.set_kind(changed_cell, Tile.Kind.FAKE)
	check(store.save_level(0, level), "saving works")
	check(store.has_saved_copy(0), "there is a saved copy")
	check_equal(store.load_level(0).kind_at(changed_cell), Tile.Kind.FAKE, "the saved copy is played")
	check_equal(store.load_level(1).kind_at(changed_cell), Tile.Kind.REAL, "other levels are untouched")

	store.forget_saved_copy(0)
	check(not store.has_saved_copy(0), "the saved copy is gone")
	check_equal(store.load_level(0).kind_at(changed_cell), Tile.Kind.REAL, "the original is played again")


func test_a_missing_list_of_levels_falls_back_to_one_level() -> void:
	var store := LevelStore.new("res://tests/runner_fixtures/empty", _SAVED_FOLDER)
	check_equal(store.count(), 1, "one level")


func test_levels_are_listed_in_playing_order() -> void:
	var store := LevelStore.new(LevelStore.SHIPPED_FOLDER, _SAVED_FOLDER)
	check_equal(store.title_of(0), "The Floor Is a Lie - Level 0", "first title")
	check_equal(store.load_level(0).kind_at(Vector2i(0, 1)), Tile.Kind.FAKE, "the first level is the file level1.json")
