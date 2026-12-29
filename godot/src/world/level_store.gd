class_name LevelStore
extends RefCounted
## Knows which levels the game has, in playing order, and where their files
## are. A level changed in the level editor is saved as the player's own copy,
## which is then played instead of the one that came with the game.

const SHIPPED_FOLDER := "res://levels"
const SAVED_FOLDER := "user://levels"

const _LIST_FILE := "levels_config.json"
const _LIST_KEY := "levels"
const _FILE_KEY := "file"
const _TITLE_KEY := "name"
## Played when the list of levels, or a level in it, cannot be read.
const _FALLBACK_FILE := "default_level.json"
const _FALLBACK_TITLE := "The Floor Is a Lie"

var _shipped_folder: String
var _saved_folder: String
## One {file, name} entry per level, in playing order.
var _entries: Array = []


func _init(shipped_folder := SHIPPED_FOLDER, saved_folder := SAVED_FOLDER) -> void:
	_shipped_folder = shipped_folder
	_saved_folder = saved_folder
	var list: Variant = JsonFile.read(_shipped_folder.path_join(_LIST_FILE))
	if list is Dictionary:
		_entries = list.get(_LIST_KEY, [])
	if _entries.is_empty():
		_entries = [{_FILE_KEY: _FALLBACK_FILE, _TITLE_KEY: _FALLBACK_TITLE}]


func count() -> int:
	return _entries.size()


func title_of(index: int) -> String:
	return _entries[index][_TITLE_KEY]


## The level to play: the player's own copy when there is one, otherwise the
## one that came with the game.
func load_level(index: int) -> Level:
	var level := _read_level(_saved_path(index))
	if level == null:
		level = _read_level(_shipped_folder.path_join(_entries[index][_FILE_KEY]))
	if level == null:
		level = _read_level(_shipped_folder.path_join(_FALLBACK_FILE))
	return level


## Saves the level as the player's own copy. False when it could not be written.
func save_level(index: int, level: Level) -> bool:
	return JsonFile.write(_saved_path(index), level.to_dictionary())


func has_saved_copy(index: int) -> bool:
	return FileAccess.file_exists(_saved_path(index))


## Drops the player's own copy, so the level that came with the game is played again.
func forget_saved_copy(index: int) -> void:
	if has_saved_copy(index):
		DirAccess.remove_absolute(_saved_path(index))


func _saved_path(index: int) -> String:
	return _saved_folder.path_join(_entries[index][_FILE_KEY])


func _read_level(path: String) -> Level:
	var data: Variant = JsonFile.read(path)
	if data is Dictionary:
		return Level.from_dictionary(data)
	return null
