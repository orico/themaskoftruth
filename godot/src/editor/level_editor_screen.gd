class_name LevelEditorScreen
extends Control
## The level editor: paint squares onto a level with the mouse or a finger,
## save the result as the player's own copy of the level, or go back to the
## level as it came with the game.

## The player is done. `changed` is true when the level that gets played is
## no longer the one the editor was opened on.
signal closed(changed: bool)

const _BRUSHES := {
	"Real": Tile.Kind.REAL,
	"Fake": Tile.Kind.FAKE,
	"Empty": Tile.Kind.EMPTY,
	"Start": Tile.Kind.START,
	"Exit": Tile.Kind.EXIT,
}
const _TOOLBAR := Layout.SIDE_COLUMN
const _MARGIN := 10
const _BUTTON_HEIGHT := 60.0
const _BUTTON_GAP := 5
## Extra space between the brushes and the buttons that act on the level.
const _GROUP_GAP := 20.0
const _PREVIEW_OPACITY := 0.5

var _levels: LevelStore
var _level_index: int
var _level: Level
var _brush := Tile.Kind.REAL
var _changed := false
var _hovered := Level.NO_CELL
var _board := BoardView.new()
var _preview := Node2D.new()
var _status := UiStyle.small_label("", Rect2())


func _init(levels: LevelStore, level_index: int) -> void:
	_levels = levels
	_level_index = level_index
	size = Layout.STAGE_SIZE
	_board.is_revealed = true
	_preview.draw.connect(_draw_preview)
	mouse_exited.connect(_hover.bind(Level.NO_CELL))
	add_child(_board)
	add_child(_preview)
	add_child(_toolbar())
	_open_level()


## The level being edited, for showing and for tests.
func level() -> Level:
	return _level


func choose_brush(kind: Tile.Kind) -> void:
	_brush = kind
	_preview.queue_redraw()


func paint(cell: Vector2i) -> void:
	if not _level.has(cell) or _level.kind_at(cell) == _brush:
		return
	_level.set_kind(cell, _brush)
	_board.refresh()
	_status.text = "Not saved yet"


func save() -> void:
	if _levels.save_level(_level_index, _level):
		_changed = true
		_status.text = "Saved"
	else:
		_status.text = "Could not save"


## Drops the player's own copy and shows the level as it came with the game.
func restore_original() -> void:
	_changed = _changed or _levels.has_saved_copy(_level_index)
	_levels.forget_saved_copy(_level_index)
	_open_level()
	_status.text = "Original restored"


func close() -> void:
	closed.emit(_changed)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_hover(Board.cell_at(event.position))
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			paint(_hovered)


func _hover(cell: Vector2i) -> void:
	_hovered = cell
	_preview.queue_redraw()


func _open_level() -> void:
	_level = _levels.load_level(_level_index)
	_board.level = _level


func _draw_preview() -> void:
	if _level.has(_hovered):
		_preview.draw_rect(Board.rect_of(_hovered), Color(BoardView.colour_of(_brush), _PREVIEW_OPACITY))


func _toolbar() -> Control:
	var panel := PanelContainer.new()
	panel.position = _TOOLBAR.position
	panel.size = _TOOLBAR.size
	var margin := MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, _MARGIN)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", _BUTTON_GAP)
	var brushes := ButtonGroup.new()
	for text: String in _BRUSHES:
		var kind: Tile.Kind = _BRUSHES[text]
		var button := _button(text, choose_brush.bind(kind))
		button.toggle_mode = true
		button.button_group = brushes
		button.button_pressed = kind == _brush
		column.add_child(button)
	var gap := Control.new()
	gap.custom_minimum_size.y = _GROUP_GAP
	column.add_child(gap)
	column.add_child(_button("Save Level", save))
	column.add_child(_button("Restore Original", restore_original))
	column.add_child(_button("Back to Game", close))
	_status.custom_minimum_size.y = _BUTTON_HEIGHT
	column.add_child(_status)
	margin.add_child(column)
	panel.add_child(margin)
	return panel


func _button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = _BUTTON_HEIGHT
	button.focus_mode = Control.FOCUS_NONE
	UiStyle.use_small_font(button)
	button.pressed.connect(action)
	return button
