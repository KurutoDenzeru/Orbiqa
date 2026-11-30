extends SceneTree

## Headless check for the statistics panel and its saved values.

var frames := 0
var panel: StatisticsPanel
var closed := false


func _init() -> void:
	process_frame.connect(_on_frame)


func _on_frame() -> void:
	frames += 1
	if frames > 60:
		printerr("FAIL statistics test timed out")
		quit(1)
		return
	if frames == 2:
		panel = StatisticsPanel.new()
		root.add_child(panel)
		panel.closed.connect(func(): closed = true)
		var data := SaveData.defaults()
		data["best_score"] = 912
		data["best_combo"] = 6
		data["best_grid"] = 10
		data["perfect_clears"] = 3
		data["total_lines"] = 44
		data["total_runs"] = 9
		data["powerups_used"] = {"bomb": 4, "beam": 2, "color": 1}
		data["powerups_earned"] = 12
		panel.open(data)
		var ok: bool = panel.visible
		ok = ok and panel.values["best_score"].text == "912"
		ok = ok and panel.values["best_combo"].text == "x6"
		ok = ok and panel.values["best_grid"].text == "10x10"
		ok = ok and panel.values["perfect_clears"].text == "3"
		ok = ok and panel.powerup_label.text.contains("Bomb  4")
		ok = ok and panel.powerup_label.text.contains("Color Blast  1")
		if ok:
			print("PASS statistics values")
		else:
			printerr("FAIL statistics values")
			quit(1)
			return
		panel.close()
	elif frames == 4:
		var ok := not panel.visible and closed
		if ok:
			print("STATISTICS PASSED")
			quit()
		else:
			printerr("FAIL statistics close")
			quit(1)
