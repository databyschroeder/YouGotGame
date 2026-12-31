extends Node

# Ten save slots. The rescue being played autosaves into `slot` and leaves the others alone.
# Slot 1 keeps the file name used before slots existed, so an older save shows up there.

const SLOTS := 10
const PATH := "user://rescue.save"
const SLOT_PATH := "user://rescue_%d.save"
const TEST_PATH := "user://rescue_test_%d.save"
const TEST_SLOT_PATH := "user://rescue_test_%d_%d.save"

# A checkpoint handed across a scene reload after the hero is dropped.
var pending := {}
# The slot being played, counted from 1.
var slot := 1
# True when the next scene should start over in `slot`, replacing what is there.
var fresh := false
# Lets a test turn on the same autosaving the real game uses, still in throwaway files.
var autosave_in_test := false
var _last_stamp := 0.0


func _ready() -> void:
	_bring_old_saves()
	slot = maxi(latest_slot(), 1)


# The game used to be called You Got Game. Copy those saves once, and leave the old files where they are.
func _bring_old_saves() -> void:
	if in_test():
		return
	var now := OS.get_user_data_dir()
	var old := now.get_base_dir().path_join("You Got Game")
	if old == now or not DirAccess.dir_exists_absolute(old):
		return
	for n in range(1, SLOTS + 1):
		var name := "rescue.save" if n == 1 else "rescue_%d.save" % n
		var dest := now.path_join(name)
		var src := old.path_join(name)
		if FileAccess.file_exists(dest) or not FileAccess.file_exists(src):
			continue
		DirAccess.copy_absolute(src, dest)


func in_test() -> bool:
	for arg in OS.get_cmdline_args():
		if str(arg).replace("\\", "/").contains("tools/"):
			return true
	return false


func autosaves() -> bool:
	return autosave_in_test or not in_test()


func _path(n: int = 0) -> String:
	if n == 0:
		n = slot
	# Tests use their own files so they never touch a real rescue.
	if in_test():
		return TEST_PATH % OS.get_process_id() if n == 1 else TEST_SLOT_PATH % [OS.get_process_id(), n]
	return PATH if n == 1 else SLOT_PATH % n


func has_save(n: int = 0) -> bool:
	return FileAccess.file_exists(_path(n))


func write_save(data: Dictionary, n: int = 0) -> bool:
	var path := _path(n)
	var out := data.duplicate()
	_last_stamp = maxf(Time.get_unix_time_from_system(), _last_stamp + 0.001)
	out["saved_at"] = _last_stamp
	# Write beside the slot and swap, so a crash mid-write cannot ruin the old save.
	var temp := path + ".tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		push_error("Could not write the rescue save")
		return false
	var stored := file.store_string(JSON.stringify(out))
	file.close()
	if not stored or DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path(path)) != OK:
		push_error("Could not write the rescue save")
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp))
		return false
	return true


func read_save(n: int = 0) -> Dictionary:
	if not has_save(n):
		return {}
	var file := FileAccess.open(_path(n), FileAccess.READ)
	if file == null:
		return {}
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {}
	return json.data


func clear_save(n: int = 0) -> void:
	if has_save(n):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(_path(n)))


# Only tests may wipe every slot at once.
func clear_all() -> void:
	if not in_test():
		return
	for n in range(1, SLOTS + 1):
		clear_save(n)
	slot = 1
	fresh = false
	pending = {}


func saved_at(n: int, data: Dictionary = {}) -> float:
	if data.is_empty():
		data = read_save(n)
	if data.has("saved_at"):
		return float(data["saved_at"])
	return float(FileAccess.get_modified_time(_path(n)))


# The most recently saved slot, or 0 when every slot is empty.
func latest_slot() -> int:
	var best := 0
	var best_time := -1.0
	for n in range(1, SLOTS + 1):
		if not has_save(n):
			continue
		var data := read_save(n)
		if data.is_empty():
			continue
		var t := saved_at(n, data)
		if t > best_time:
			best = n
			best_time = t
	return best


# The first empty slot, or 0 when all ten are used.
func first_empty() -> int:
	for n in range(1, SLOTS + 1):
		if not has_save(n):
			return n
	return 0


func used_count() -> int:
	var count := 0
	for n in range(1, SLOTS + 1):
		if has_save(n):
			count += 1
	return count


func start_new(n: int) -> void:
	slot = n
	fresh = true
	pending = {}


func resume(n: int) -> void:
	slot = n
	fresh = false
	pending = {}
