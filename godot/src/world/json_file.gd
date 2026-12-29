class_name JsonFile
extends RefCounted
## Reads and writes a file of JSON, the text format the level files use.

const _INDENT := "  "


## The file's contents, or null when the file is missing or is not valid JSON.
static func read(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


## Writes the data, making the folder first if needed. False when it could not be written.
static func write(path: String, data: Variant) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data, _INDENT))
	return true
