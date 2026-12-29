extends Node

const PATH := "user://rescue.save"


func in_test() -> bool:
	for arg in OS.get_cmdline_args():
		if str(arg).contains("_test.gd") or str(arg).contains("woods_capture.gd") or str(arg).contains("map_capture.gd") or str(arg).contains("blend_capture.gd") or str(arg).contains("graybox_capture.gd") or str(arg).contains("graybox_probe.gd") or str(arg).contains("tunnel_capture.gd") or str(arg).contains("goal_capture.gd") or str(arg).contains("guide_capture.gd") or str(arg).contains("touch_capture.gd"):
			return true
	return false


func has_save() -> bool:
	return FileAccess.file_exists(PATH)


func write_save(data: Dictionary) -> void:
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write the rescue save")
		return
	file.store_string(JSON.stringify(data))


func read_save() -> Dictionary:
	if not has_save():
		return {}
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed


func clear_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
