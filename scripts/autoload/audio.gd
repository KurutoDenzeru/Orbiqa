extends Node

## SFX pool and a small procedural music loop. No external audio files.

const MIX_RATE := 44100
const BUS_MUSIC := "Music"
const BUS_SFX := "SFX"

var _players: Array[AudioStreamPlayer] = []
var _streams := {}
var _music: AudioStreamPlayer
var _combo_player: AudioStreamPlayer
var _combo_level := 0
var _combo_tween: Tween
var _music_volume := 0.8
var _sfx_volume := 1.0


func _ready() -> void:
	_ensure_buses()
	var data := SaveData.load_game()
	_music_volume = clampf(float(data.get("music_volume", 0.8)), 0.0, 1.0)
	_sfx_volume = clampf(float(data.get("sfx_volume", 1.0)), 0.0, 1.0)
	for i in 12:
		var player := AudioStreamPlayer.new()
		player.bus = BUS_SFX
		add_child(player)
		_players.append(player)
	_build_streams()
	_music = AudioStreamPlayer.new()
	_music.stream = _streams["music"]
	_music.bus = BUS_MUSIC
	_music.volume_db = _db(_music_volume * 0.25)
	add_child(_music)
	_music.play()

	_combo_player = AudioStreamPlayer.new()
	_combo_player.stream = _streams["combo_loop"]
	_combo_player.bus = BUS_MUSIC
	_combo_player.volume_db = -80.0
	add_child(_combo_player)
	_combo_player.play()


func _ensure_buses() -> void:
	_ensure_bus(BUS_MUSIC)
	_ensure_bus(BUS_SFX)
	var master := AudioServer.get_bus_index("Master")
	if master >= 0 and not _bus_has_effect(master, "AudioEffectLimiter"):
		var limiter := AudioEffectLimiter.new()
		limiter.threshold_db = -1.0
		limiter.ceiling_db = -0.4
		AudioServer.add_bus_effect(master, limiter)
	var sfx := AudioServer.get_bus_index(BUS_SFX)
	if sfx >= 0 and not _bus_has_effect(sfx, "AudioEffectReverb"):
		var reverb := AudioEffectReverb.new()
		reverb.room_size = 0.35
		reverb.damping = 0.55
		reverb.wet = 0.14
		reverb.dry = 0.92
		reverb.spread = 0.15
		reverb.predelay_msec = 12.0
		AudioServer.add_bus_effect(sfx, reverb)


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	var index := AudioServer.bus_count
	AudioServer.add_bus(index)
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func _bus_has_effect(index: int, effect_name: String) -> bool:
	for i in AudioServer.get_bus_effect_count(index):
		var effect := AudioServer.get_bus_effect(index, i)
		if effect != null and effect.get_class() == effect_name:
			return true
	return false


func play(sound_name: String, pitch: float = 1.0) -> void:
	var stream: AudioStreamWAV = _streams.get(sound_name)
	if stream == null:
		return
	var varied := pitch * randf_range(0.985, 1.015)
	for player in _players:
		if not player.playing:
			player.stream = stream
			player.pitch_scale = varied
			player.volume_db = _db(_sfx_volume)
			player.play()
			return
	var fallback := _players[0]
	fallback.stream = stream
	fallback.pitch_scale = varied
	fallback.volume_db = _db(_sfx_volume)
	fallback.play()


func set_sfx_volume(value: float) -> void:
	_sfx_volume = clampf(value, 0.0, 1.0)
	if _combo_level > 0:
		_apply_combo_volume()


func combo_set(level: int) -> void:
	_combo_level = maxi(level, 0)
	if _combo_player == null:
		return
	if not _combo_player.playing:
		_combo_player.play()
	_combo_player.pitch_scale = 1.0 + 0.05 * float(maxi(level - 1, 0))
	var target := _db(_sfx_volume) - 30.0 + 1.5 * float(level)
	_kill_combo_tween()
	_combo_tween = create_tween()
	_combo_tween.tween_property(_combo_player, "volume_db", target, 0.18)


func combo_stop() -> void:
	_combo_level = 0
	if _combo_player == null:
		return
	_kill_combo_tween()
	_combo_tween = create_tween()
	_combo_tween.tween_property(_combo_player, "volume_db", -80.0, 0.25)


func _kill_combo_tween() -> void:
	if _combo_tween != null and _combo_tween.is_valid():
		_combo_tween.kill()


func _apply_combo_volume() -> void:
	if _combo_player == null:
		return
	_combo_player.volume_db = _db(_sfx_volume) - 30.0 + 1.5 * float(_combo_level)


func set_music_volume(value: float) -> void:
	_music_volume = clampf(value, 0.0, 1.0)
	_music.volume_db = _db(_music_volume * 0.25)


func _db(value: float) -> float:
	return linear_to_db(maxf(value, 0.0001))


func _build_streams() -> void:
	_streams["select"] = _blip(660.0, 0.08, 0.5)
	_streams["place"] = _impact()
	_streams["invalid"] = _blip(110.0, 0.14, 0.55, 2.0)
	_streams["button"] = _blip(880.0, 0.05, 0.42)
	_streams["clear"] = _arpeggio([523.25, 659.25, 783.99], 0.12, 0.55)
	_streams["perfect"] = _chord([261.63, 329.63, 392.0, 523.25], 0.7, 0.5)
	_streams["game_over"] = _arpeggio([392.0, 329.63, 261.63, 196.0], 0.22, 0.55)
	_streams["whoosh"] = _whoosh()
	_streams["sparkle"] = _arpeggio([1046.5, 1318.5, 1568.0, 2093.0], 0.055, 0.32)
	_streams["combo_up"] = _rising()
	_streams["powerup"] = _chord([392.0, 523.25, 659.25, 783.99], 0.5, 0.48)
	_streams["expand"] = _arpeggio([261.63, 329.63, 392.0, 523.25, 659.25], 0.09, 0.55)
	_streams["music"] = _music_loop()
	_streams["combo_loop"] = _combo_loop()


func _combo_loop() -> AudioStreamWAV:
	var duration := 2.0
	var samples := PackedFloat32Array()
	samples.resize(int(duration * float(MIX_RATE)))
	for i in samples.size():
		var t := float(i) / float(MIX_RATE)
		var pulse := 0.6 + 0.4 * sin(TAU * 2.0 * t)
		var value := sin(TAU * 110.0 * t) * 0.16 + sin(TAU * 220.0 * t) * 0.08
		value += sin(TAU * 880.0 * t) * 0.018 * (0.5 + 0.5 * sin(TAU * 4.0 * t))
		samples[i] = value * pulse
	return _wav(samples, true)


func _blip(freq: float, duration: float, volume: float, wave := 1.0) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(int(duration * float(MIX_RATE)))
	for i in samples.size():
		var t := float(i) / float(MIX_RATE)
		var tone := sin(TAU * freq * t) + 0.28 * sin(TAU * freq * 2.0 * t) + 0.10 * sin(TAU * freq * 3.0 * t)
		if wave > 1.0:
			tone = signf(tone)
		var click := randf_range(-1.0, 1.0) * exp(-t * 90.0) * 0.10
		var envelope := exp(-t * 22.0) * clampf(t * 220.0, 0.0, 1.0)
		samples[i] = clampf((tone + click) * envelope * volume, -1.0, 1.0)
	return _wav(samples, false)


func _impact() -> AudioStreamWAV:
	var duration := 0.18
	var samples := PackedFloat32Array()
	samples.resize(int(duration * float(MIX_RATE)))
	for i in samples.size():
		var t := float(i) / float(MIX_RATE)
		var drop := 150.0 - 75.0 * (t / duration)
		var thud := sin(TAU * drop * t) * exp(-t * 18.0)
		var snap := sin(TAU * 330.0 * t) * exp(-t * 34.0) * 0.18
		var click := randf_range(-1.0, 1.0) * exp(-t * 110.0) * 0.14
		samples[i] = clampf((thud * 0.62 + snap + click) * 0.95, -1.0, 1.0)
	return _wav(samples, false)


func _whoosh() -> AudioStreamWAV:
	var duration := 0.28
	var samples := PackedFloat32Array()
	samples.resize(int(duration * float(MIX_RATE)))
	var low := 0.0
	for i in samples.size():
		var t := float(i) / float(MIX_RATE)
		var progress := clampf(t / duration, 0.0, 1.0)
		var noise := randf_range(-1.0, 1.0)
		low = low * 0.82 + noise * 0.18
		var shape := sin(PI * progress)
		var tone := sin(TAU * (180.0 + 900.0 * progress) * t) * 0.16
		samples[i] = clampf((low * 0.65 + tone) * shape * 0.40, -1.0, 1.0)
	return _wav(samples, false)


func _rising() -> AudioStreamWAV:
	var duration := 0.22
	var samples := PackedFloat32Array()
	samples.resize(int(duration * float(MIX_RATE)))
	for i in samples.size():
		var t := float(i) / float(MIX_RATE)
		var progress := clampf(t / duration, 0.0, 1.0)
		var freq := 330.0 + 550.0 * progress
		var shape := sin(PI * progress)
		var tone := sin(TAU * freq * t) * 0.30 + sin(TAU * freq * 2.0 * t) * 0.08
		samples[i] = clampf(tone * shape, -1.0, 1.0)
	return _wav(samples, false)


func _arpeggio(freqs: Array, note_duration: float, volume: float) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(int(note_duration * float(freqs.size()) * float(MIX_RATE)))
	for i in samples.size():
		var t := float(i) / float(MIX_RATE)
		var value := 0.0
		for j in freqs.size():
			var note_start := note_duration * float(j)
			var local_t := t - note_start
			if local_t >= 0.0 and local_t < note_duration:
				var freq: float = freqs[j]
				value += sin(TAU * freq * local_t) * exp(-local_t * 14.0)
		samples[i] = clampf(value * volume, -1.0, 1.0)
	return _wav(samples, false)


func _chord(freqs: Array, duration: float, volume: float) -> AudioStreamWAV:
	var samples := PackedFloat32Array()
	samples.resize(int(duration * float(MIX_RATE)))
	for i in samples.size():
		var t := float(i) / float(MIX_RATE)
		var value := 0.0
		for freq in freqs:
			value += sin(TAU * float(freq) * t)
		var envelope := exp(-t * 3.0)
		samples[i] = clampf(value * envelope * volume * 0.25, -1.0, 1.0)
	return _wav(samples, false)


func _music_loop() -> AudioStreamWAV:
	var bar_duration := 1.0
	var bars := [
		["C4", "E4", "G4", "A4", "G4", "E4", "C4", "D4"],
		["A3", "C4", "E4", "F4", "E4", "C4", "A3", "B3"],
		["F3", "A3", "C4", "D4", "C4", "A3", "F3", "G3"],
		["G3", "B3", "D4", "E4", "D4", "B3", "G3", "A3"],
	]
	var chords := [
		["C3", "E3", "G3"],
		["A2", "C3", "E3"],
		["F2", "A2", "C3"],
		["G2", "B2", "D3"],
	]
	var bass := ["C3", "A2", "F2", "G2"]
	var samples := PackedFloat32Array()
	samples.resize(int(bar_duration * float(bars.size()) * float(MIX_RATE)))
	for bar_index in bars.size():
		var notes: Array = bars[bar_index]
		var note_duration := bar_duration / float(notes.size())
		var bar_start := bar_duration * float(bar_index)
		for note in chords[bar_index]:
			_add_note(samples, _freq(String(note)), bar_start, bar_duration, 0.045)
		for i in notes.size():
			var note_start := bar_start + note_duration * float(i)
			var freq := _freq(String(notes[i]))
			_add_note(samples, freq, note_start, note_duration, 0.22)
		_add_note(samples, _freq(String(bass[bar_index])), bar_start, bar_duration, 0.18)
		for beat in 4:
			_add_kick(samples, bar_start + float(beat) * 0.25, 0.13)
		for eighth in 8:
			_add_hat(samples, bar_start + float(eighth) * 0.125, 0.016)
	return _wav(samples, true)


func _add_kick(samples: PackedFloat32Array, start: float, volume: float) -> void:
	var count := int(0.12 * float(MIX_RATE))
	var first := int(start * float(MIX_RATE))
	for i in count:
		var index := first + i
		if index >= samples.size():
			return
		var t := float(i) / float(MIX_RATE)
		var freq := 110.0 - 70.0 * (t / 0.12)
		var value := sin(TAU * freq * t) * exp(-t * 22.0) * volume
		samples[index] = clampf(samples[index] + value, -1.0, 1.0)


func _add_hat(samples: PackedFloat32Array, start: float, volume: float) -> void:
	var count := int(0.035 * float(MIX_RATE))
	var first := int(start * float(MIX_RATE))
	for i in count:
		var index := first + i
		if index >= samples.size():
			return
		var t := float(i) / float(MIX_RATE)
		var value := randf_range(-1.0, 1.0) * exp(-t * 90.0) * volume
		samples[index] = clampf(samples[index] + value, -1.0, 1.0)


func _add_note(samples: PackedFloat32Array, freq: float, start: float, duration: float, volume: float) -> void:
	var first := int(start * float(MIX_RATE))
	var last := mini(int((start + duration) * float(MIX_RATE)), samples.size() - 1)
	for i in range(first, last):
		var t := float(i - first) / float(MIX_RATE)
		var attack := clampf(t * 40.0, 0.0, 1.0)
		var release := clampf((duration - t) * 12.0, 0.0, 1.0)
		var value := sin(TAU * freq * t) * attack * release * volume
		samples[i] = clampf(samples[i] + value, -1.0, 1.0)


func _freq(note: String) -> float:
	match note:
		"C2": return 65.41
		"F2": return 87.31
		"G2": return 98.0
		"A2": return 110.0
		"B2": return 123.47
		"C3": return 130.81
		"D3": return 146.83
		"E3": return 164.81
		"F3": return 174.61
		"G3": return 196.0
		"A3": return 220.0
		"B3": return 246.94
		"C4": return 261.63
		"D4": return 293.66
		"E4": return 329.63
		"F4": return 349.23
		"G4": return 392.0
		"A4": return 440.0
		"B4": return 493.88
	return 261.63


func _wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var value := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		data[i * 2] = value & 0xFF
		data[i * 2 + 1] = (value >> 8) & 0xFF
	stream.data = data
	if loop:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = samples.size()
	return stream
