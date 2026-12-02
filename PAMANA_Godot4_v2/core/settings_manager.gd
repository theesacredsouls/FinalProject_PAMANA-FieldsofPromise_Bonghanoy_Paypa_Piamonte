extends Node
## PAMANA Global Settings & Accessibility Manager (Autoload: SettingsManager)
## Persists audio, display, text speed, reduced motion, and tutorial preferences.

signal settings_changed(key: String, value: Variant)
signal reduced_motion_changed(enabled: bool)

const SETTINGS_PATH := "user://pamana_settings.json"

var master_volume: float = 0.85
var bgm_volume: float = 0.75
var sfx_volume: float = 0.85
var fullscreen: bool = false
var vsync: bool = true
var text_speed: String = "normal" # slow, normal, fast, instant
var reduced_motion: bool = false
var show_tutorials: bool = true
var seen_tutorials: Array[String] = []


func _ready() -> void:
	load_settings()
	apply_all()


func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return
	var txt := FileAccess.get_file_as_string(SETTINGS_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return
	var d := parsed as Dictionary
	master_volume = clampf(float(d.get("master_volume", 0.85)), 0.0, 1.0)
	bgm_volume = clampf(float(d.get("bgm_volume", 0.75)), 0.0, 1.0)
	sfx_volume = clampf(float(d.get("sfx_volume", 0.85)), 0.0, 1.0)
	fullscreen = bool(d.get("fullscreen", false))
	vsync = bool(d.get("vsync", true))
	var spd := str(d.get("text_speed", "normal"))
	if spd in ["slow", "normal", "fast", "instant"]:
		text_speed = spd
	reduced_motion = bool(d.get("reduced_motion", false))
	show_tutorials = bool(d.get("show_tutorials", true))
	seen_tutorials.clear()
	for t: Variant in d.get("seen_tutorials", []) as Array:
		var s := str(t)
		if not s.is_empty() and not seen_tutorials.has(s):
			seen_tutorials.append(s)


func save_settings() -> bool:
	var payload := {
		"master_volume": master_volume,
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume,
		"fullscreen": fullscreen,
		"vsync": vsync,
		"text_speed": text_speed,
		"reduced_motion": reduced_motion,
		"show_tutorials": show_tutorials,
		"seen_tutorials": seen_tutorials,
	}
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if not f:
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	return true


func apply_all() -> void:
	_apply_audio()
	_apply_display()


func set_setting(key: String, value: Variant, persist: bool = true) -> void:
	match key:
		"master_volume":
			master_volume = clampf(float(value), 0.0, 1.0)
			_apply_audio()
		"bgm_volume":
			bgm_volume = clampf(float(value), 0.0, 1.0)
			_apply_audio()
		"sfx_volume":
			sfx_volume = clampf(float(value), 0.0, 1.0)
			_apply_audio()
		"fullscreen":
			fullscreen = bool(value)
			_apply_display()
		"vsync":
			vsync = bool(value)
			_apply_display()
		"text_speed":
			var s := str(value)
			if s in ["slow", "normal", "fast", "instant"]:
				text_speed = s
		"reduced_motion":
			var prev := reduced_motion
			reduced_motion = bool(value)
			if prev != reduced_motion:
				reduced_motion_changed.emit(reduced_motion)
		"show_tutorials":
			show_tutorials = bool(value)
	if persist:
		save_settings()
	settings_changed.emit(key, value)


func mark_tutorial_seen(tutorial_id: String) -> void:
	if tutorial_id.is_empty() or seen_tutorials.has(tutorial_id):
		return
	seen_tutorials.append(tutorial_id)
	save_settings()


func has_seen_tutorial(tutorial_id: String) -> bool:
	return seen_tutorials.has(tutorial_id)


func reset_tutorials() -> void:
	seen_tutorials.clear()
	save_settings()


func get_text_cps() -> float:
	# Aligned with Animation_Registry.json (30-45 cps default range)
	match text_speed:
		"slow": return 24.0
		"normal": return 38.0
		"fast": return 62.0
		"instant": return 9999.0
		_: return 38.0


func _apply_audio() -> void:
	if AudioServer.get_bus_count() > 0:
		var db := linear_to_db(maxf(0.0001, master_volume)) if master_volume > 0.001 else -80.0
		AudioServer.set_bus_volume_db(0, db)
	var bgm_idx := AudioServer.get_bus_index("BGM")
	if bgm_idx >= 0:
		AudioServer.set_bus_volume_db(bgm_idx, linear_to_db(maxf(0.0001, bgm_volume)) if bgm_volume > 0.001 else -80.0)
	var sfx_idx := AudioServer.get_bus_index("SFX")
	if sfx_idx >= 0:
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(maxf(0.0001, sfx_volume)) if sfx_volume > 0.001 else -80.0)


func _apply_display() -> void:
	# Guard against headless / null-display drivers cleanly
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	var vm := DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(vm)
