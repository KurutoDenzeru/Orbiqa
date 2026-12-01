class_name SaveData
extends RefCounted

## Versioned save file with an atomic write.

const PATH := "user://save.json"
const VERSION := 1


static func defaults() -> Dictionary:
	return {
		"version": VERSION,
		"best_score": 0,
		"best_combo": 0,
		"best_grid": 8,
		"perfect_clears": 0,
		"total_lines": 0,
		"total_runs": 0,
		"powerups_used": {"bomb": 0, "beam": 0, "color": 0, "cross": 0, "hammer": 0},
		"powerups_earned": 0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"fullscreen": false,
		"haptics": true,
		"large_touch_targets": true,
		"show_rotate_button": true,
		"left_handed": false,
		"tutorial_seen": false,
		"reduced_motion": false,
		"colorblind": false,
		"anti_aliasing": 1,
		"sharpening": 1,
		"texture_filter": 0,
		"last_device": "pointer",
		"last_name": "Player",
		"last_seed": 0,
		"bindings": {},
	}


static func load_game(path: String = PATH) -> Dictionary:
	var base := defaults()
	if not FileAccess.file_exists(path):
		return base
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return base
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err == OK and json.data is Dictionary:
		_merge(base, json.data)
	return base


static func _merge(base: Dictionary, data: Dictionary) -> void:
	for key in base.keys():
		if not data.has(key):
			continue
		var value = data[key]
		if value == null:
			continue
		match typeof(base[key]):
			TYPE_INT:
				base[key] = int(value)
			TYPE_FLOAT:
				base[key] = float(value)
			TYPE_BOOL:
				base[key] = bool(value)
			TYPE_STRING:
				base[key] = String(value)
			TYPE_DICTIONARY:
				if value is Dictionary:
					var merged: Dictionary = base[key].duplicate(true) if base[key] is Dictionary else {}
					for nested in value.keys():
						merged[nested] = value[nested]
					base[key] = merged
			_:
				base[key] = value


static func save_game(data: Dictionary, path: String = PATH) -> bool:
	var merged := load_game(path)
	for key in data.keys():
		merged[key] = data[key]
	merged["version"] = VERSION
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_error("SaveData: cannot open %s" % tmp)
		return false
	file.store_string(JSON.stringify(merged, "\t"))
	file.flush()
	file.close()
	var from := ProjectSettings.globalize_path(tmp)
	var to := ProjectSettings.globalize_path(path)
	if DirAccess.rename_absolute(from, to) != OK:
		var copy_err := DirAccess.copy_absolute(from, to)
		if copy_err != OK:
			push_error("SaveData: rename failed (%s)" % copy_err)
			return false
		DirAccess.remove_absolute(from)
	return true
