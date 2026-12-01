class_name LeaderboardStore
extends RefCounted

## Local-only leaderboard. Godot maps user:// to IndexedDB on the Web.

const PATH := "user://leaderboard.json"
const VERSION := 1
const MAX_ENTRIES := 50
const TOP_LIMIT := 10


static func load_entries(path: String = PATH) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not FileAccess.file_exists(path):
		return out
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return out
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK or not json.data is Dictionary:
		return out
	var raw = json.data.get("entries", [])
	if not raw is Array:
		return out
	for item in raw:
		if item is Dictionary:
			out.append(_clean_entry(item))
	_sort(out)
	if out.size() > MAX_ENTRIES:
		out.resize(MAX_ENTRIES)
	return out


static func add_entry(entry: Dictionary, path: String = PATH) -> bool:
	var entries := load_entries(path)
	entries.append(_clean_entry(entry))
	_sort(entries)
	if entries.size() > MAX_ENTRIES:
		entries.resize(MAX_ENTRIES)
	return save_entries(entries, path)


static func save_entries(entries: Array[Dictionary], path: String = PATH) -> bool:
	var payload := {"version": VERSION, "entries": entries}
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.flush()
	file.close()
	var from := ProjectSettings.globalize_path(tmp)
	var to := ProjectSettings.globalize_path(path)
	if DirAccess.rename_absolute(from, to) != OK:
		if DirAccess.copy_absolute(from, to) != OK:
			return false
		DirAccess.remove_absolute(from)
	return true


static func top(limit: int = TOP_LIMIT, path: String = PATH) -> Array[Dictionary]:
	var entries := load_entries(path)
	if entries.size() > limit:
		entries.resize(limit)
	return entries


static func sanitize_name(value: String) -> String:
	var text := value.strip_edges()
	text = text.replace("\n", " ").replace("\r", " ").replace("\t", " ")
	while text.length() > 12:
		text = text.left(12)
	text = text.strip_edges()
	if text.is_empty():
		return "Player"
	return text


static func _clean_entry(entry: Dictionary) -> Dictionary:
	return {
		"name": sanitize_name(String(entry.get("name", "Player"))),
		"score": int(entry.get("score", 0)),
		"lines": int(entry.get("lines", 0)),
		"combo": int(entry.get("combo", 0)),
		"grid": int(entry.get("grid", 8)),
		"date": String(entry.get("date", "")),
		"seed": int(entry.get("seed", 0)),
	}


static func _sort(entries: Array[Dictionary]) -> void:
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["score"]) != int(b["score"]):
			return int(a["score"]) > int(b["score"])
		if int(a["lines"]) != int(b["lines"]):
			return int(a["lines"]) > int(b["lines"])
		if int(a["combo"]) != int(b["combo"]):
			return int(a["combo"]) > int(b["combo"])
		return String(a["date"]) > String(b["date"])
	)
