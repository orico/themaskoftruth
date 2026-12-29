extends TestCase
## The level editor: painting, saving and restoring.

const _SAVED_FOLDER := "user://test_editor_levels"
const _CELL := Vector2i(1, 0)


func _new_store() -> LevelStore:
	var store := LevelStore.new(LevelStore.SHIPPED_FOLDER, _SAVED_FOLDER)
	store.forget_saved_copy(0)
	return store


## Opens the editor and returns it with a list that collects what it reports on closing.
func _open(store: LevelStore, reports: Array) -> LevelEditorScreen:
	var editor := LevelEditorScreen.new(store, 0)
	editor.closed.connect(reports.append)
	return editor


func test_painting_without_saving_changes_nothing() -> void:
	var store := _new_store()
	var reports := []
	var editor := _open(store, reports)
	editor.choose_brush(Tile.Kind.FAKE)
	editor.paint(_CELL)
	check_equal(editor.level().kind_at(_CELL), Tile.Kind.FAKE, "painted in the editor")
	editor.close()
	check_equal(reports, [false], "reports no change")
	check_equal(store.load_level(0).kind_at(_CELL), Tile.Kind.REAL, "the played level is as before")
	editor.free()


func test_saving_makes_the_painted_level_the_one_played() -> void:
	var store := _new_store()
	var reports := []
	var editor := _open(store, reports)
	editor.choose_brush(Tile.Kind.FAKE)
	editor.paint(_CELL)
	editor.save()
	editor.close()
	check_equal(reports, [true], "reports a change")
	check_equal(store.load_level(0).kind_at(_CELL), Tile.Kind.FAKE, "the saved level is played")
	editor.free()
	store.forget_saved_copy(0)


func test_restoring_brings_back_the_level_as_it_came() -> void:
	var store := _new_store()
	var first_reports := []
	var first := _open(store, first_reports)
	first.choose_brush(Tile.Kind.FAKE)
	first.paint(_CELL)
	first.save()
	first.free()
	var reports := []
	var editor := _open(store, reports)
	check_equal(editor.level().kind_at(_CELL), Tile.Kind.FAKE, "opens on the saved copy")
	editor.restore_original()
	check_equal(editor.level().kind_at(_CELL), Tile.Kind.REAL, "shows the original")
	editor.close()
	check_equal(reports, [true], "reports a change")
	check(not store.has_saved_copy(0), "the saved copy is gone")
	editor.free()


func test_painting_off_the_board_does_nothing() -> void:
	var editor := _open(_new_store(), [])
	editor.paint(Vector2i(11, 0))
	editor.paint(Vector2i(-1, -1))
	check_equal(editor.level().size, Vector2i(11, 10), "the board keeps its size")
	editor.free()
