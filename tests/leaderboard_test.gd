extends SceneTree

## Headless test for the local leaderboard store.

const PATH := "user://leaderboard_test.json"

var failures: Array[String] = []


func _init() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	var entries: Array[Dictionary] = [
		{"name": "A", "score": 10, "lines": 2, "combo": 1, "grid": 8, "date": "2026-01-01"},
		{"name": "B", "score": 30, "lines": 8, "combo": 3, "grid": 10, "date": "2026-01-02"},
		{"name": "C", "score": 20, "lines": 5, "combo": 2, "grid": 9, "date": "2026-01-03"},
	]
	_expect(LeaderboardStore.save_entries(entries, PATH), "leaderboard saves")
	var loaded := LeaderboardStore.load_entries(PATH)
	_expect(loaded.size() == 3, "leaderboard loads all entries")
	_expect(String(loaded[0]["name"]) == "B", "leaderboard sorts by score")
	_expect(String(loaded[1]["name"]) == "C", "leaderboard keeps second place")
	_expect(LeaderboardStore.add_entry({"name": "D", "score": 40}, PATH), "leaderboard adds an entry")
	var top := LeaderboardStore.top(2, PATH)
	_expect(top.size() == 2, "leaderboard limits the top list")
	_expect(String(top[0]["name"]) == "D", "leaderboard puts the new best first")
	_expect(LeaderboardStore.sanitize_name("  A very long name  ") == "A very long", "leaderboard trims names")
	_expect(LeaderboardStore.sanitize_name("") == "Player", "leaderboard defaults empty names")
	var bad := FileAccess.open(PATH, FileAccess.WRITE)
	if bad != null:
		bad.store_string("{not json")
		bad.close()
	_expect(LeaderboardStore.load_entries(PATH).is_empty(), "corrupt leaderboard falls back to empty")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	if failures.is_empty():
		print("LEADERBOARD PASSED")
		quit()
	else:
		quit(1)


func _expect(condition: bool, label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		printerr("FAIL: " + label)
		failures.append(label)
