extends Node

const PATH := "user://rescue.save"
const TEST_PATH := "user://rescue_test_%d.save"

# A checkpoint handed across a scene reload after the hero is dropped.
var pending := {}


func in_test() -> bool:
	for arg in OS.get_cmdline_args():
		if str(arg).contains("tools/"):
			return true
	return false


func _path() -> String:
	# Tests use their own file so they never touch a real rescue.
	if in_test():
		return TEST_PATH % OS.get_process_id()
	return PATH


func has_save() -> bool:
	return FileAccess.file_exists(_path())


func write_save(data: Dictionary) -> void:
	var file := FileAccess.open(_path(), FileAccess.WRITE)
	if file == null:
		push_error("Could not write the rescue save")
		return
	file.store_string(JSON.stringify(data))


func read_save() -> Dictionary:
	if not has_save():
		return {}
	var file := FileAccess.open(_path(), FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func clear_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_path()))
