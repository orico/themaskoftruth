extends Control
## Decides which screen is up (the title, a level being played, game over,
## level clear or the level editor) and moves between them.

enum Showing { TITLE, PLAY, GAME_OVER, LEVEL_CLEAR, EDITOR }

## How long the voice that opens a level speaks before the music comes in.
const _VOICE_SECONDS := 2.175
## Starting the game with this after "--" shows the touch buttons on a
## computer, for trying them out with the mouse.
const _TOUCH_ARGUMENT := "--touch"

var showing := Showing.TITLE
var level_index := 0
## The attempt being played, or the last one played.
var session: PlaySession

var _levels := LevelStore.new()
## The fixed-size area everything is laid out in, kept in the middle of the screen.
var _stage := Control.new()
var _play_screen := PlayScreen.new()
## The title, result or editor screen that is up, if one is.
var _card: Control
var _sounds := SoundPlayer.new()
var _music := MusicPlayer.new()
var _touch_controls: TouchControls


func _ready() -> void:
	InputActions.register()
	# Clicks and taps that no button takes must fall through to this script,
	# which treats them as "any key" on the title and level-clear screens.
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.size = Layout.STAGE_SIZE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_stage.add_child(_play_screen)
	add_child(_sounds)
	add_child(_music)
	if DisplayServer.is_touchscreen_available() or _TOUCH_ARGUMENT in OS.get_cmdline_user_args():
		_touch_controls = TouchControls.new()
		add_child(_touch_controls)
		_play_screen.hud.shows_keys = false
	resized.connect(_centre_stage)
	_centre_stage()
	_show(Showing.TITLE, TitleScreen.new())


func _physics_process(delta: float) -> void:
	advance(delta)


## Moves the game on by one step of time.
func advance(delta: float) -> void:
	if showing == Showing.PLAY:
		_play_screen.advance(delta)


func _unhandled_input(event: InputEvent) -> void:
	match showing:
		Showing.TITLE:
			if _is_any_press(event):
				start_level(0)
		Showing.PLAY:
			_handle_play_input(event)
		Showing.GAME_OVER:
			if event.is_action_pressed(InputActions.RESTART):
				start_level(level_index)
		Showing.LEVEL_CLEAR:
			if _is_any_press(event):
				_continue()
		Showing.EDITOR:
			if event.is_action_pressed(InputActions.BACK):
				(_card as LevelEditorScreen).close()


func start_level(index: int) -> void:
	level_index = index
	session = PlaySession.new(_levels.load_level(index))
	session.player.mask.switched_on.connect(_sounds.play.bind(Sounds.MASK_ON))
	session.player.mask.switched_off.connect(_sounds.play.bind(Sounds.MASK_RECHARGING))
	session.player.mask.recharged.connect(_sounds.play.bind(Sounds.MASK_READY))
	session.fell.connect(_on_fell)
	session.won.connect(_on_won)
	session.lost.connect(_on_lost)
	_play_screen.show_session(session)
	_show(Showing.PLAY, null)
	_sounds.play(Sounds.REACH_THE_EXIT)
	_music.restart_after(_VOICE_SECONDS)
	DisplayServer.window_set_title("%s - Level %d" % [_levels.title_of(index), index + 1])


func open_editor() -> void:
	var editor := LevelEditorScreen.new(_levels, level_index)
	editor.closed.connect(_on_editor_closed)
	_show(Showing.EDITOR, editor)


func _handle_play_input(event: InputEvent) -> void:
	if session.stage != PlaySession.Stage.PLAYING:
		return
	if event.is_action_pressed(InputActions.MASK):
		session.toggle_mask()
	elif event.is_action_pressed(InputActions.RESTART):
		start_level(level_index)
	elif event.is_action_pressed(InputActions.EDITOR):
		open_editor()
	elif event.is_action_pressed(InputActions.PAUSE_MUSIC):
		_music.toggle_pause()
	elif event.is_action_pressed(InputActions.MUTE_MUSIC):
		_music.toggle_mute()
	elif event.is_action_pressed(InputActions.SKIP_LEVEL):
		session.jump_to_exit()


## A key going down, a mouse click or a tap. A tap arrives as a mouse click,
## so one that lands on a button goes to the button and not here.
func _is_any_press(event: InputEvent) -> bool:
	if event is InputEventKey:
		return event.pressed and not event.echo
	return event is InputEventMouseButton and event.pressed


## After the last level the game goes round to the first.
func _continue() -> void:
	start_level((level_index + 1) % _levels.count())


func _on_fell(through_fake_floor: bool) -> void:
	if through_fake_floor:
		_sounds.play(Sounds.FALL)


func _on_won() -> void:
	_sounds.play(Sounds.LEVEL_COMPLETE)
	var card := LevelClearScreen.new(session.score)
	card.try_again_chosen.connect(start_level.bind(level_index))
	card.continue_chosen.connect(_continue)
	card.editor_chosen.connect(open_editor)
	_show(Showing.LEVEL_CLEAR, card)


func _on_lost() -> void:
	var card := GameOverScreen.new()
	card.try_again_chosen.connect(start_level.bind(level_index))
	card.start_over_chosen.connect(start_level.bind(0))
	_show(Showing.GAME_OVER, card)


## An attempt that was under way carries on, unless the level was changed.
func _on_editor_closed(changed: bool) -> void:
	if changed or session.stage != PlaySession.Stage.PLAYING:
		start_level(level_index)
	else:
		_show(Showing.PLAY, null)


## Puts a screen up in place of the one that was up. `card` is the title,
## result or editor screen, or null while a level is played.
func _show(what: Showing, card: Control) -> void:
	showing = what
	if _card != null:
		_card.queue_free()
	_card = card
	if card != null:
		_stage.add_child(card)
	_play_screen.visible = what == Showing.PLAY
	if _touch_controls != null:
		_touch_controls.visible = what == Showing.PLAY


func _centre_stage() -> void:
	_stage.position = ((size - Layout.STAGE_SIZE) / 2.0).floor()
	if _touch_controls != null:
		_touch_controls.lay_out(Rect2(_stage.position, Layout.STAGE_SIZE), size)
