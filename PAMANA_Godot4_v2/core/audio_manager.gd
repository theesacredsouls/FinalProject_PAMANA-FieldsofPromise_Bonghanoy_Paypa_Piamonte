extends Node
## PAMANA Centralized Music & Environmental Audio Coordinator (V2.0 Appendix G & H)
## Maps all working music cues & ambient loops to AudioStreamPlayers with crossfading,
## dialogue ducking, bus management, and graceful silent fallback when streams are unproduced.

signal music_changed(cue_id: String)
signal ambient_changed(ambient_id: String)

## Working soundtrack registry (Appendix G) — ready for .ogg drop-in without code edits
const MUSIC_CUES: Dictionary = {
	# Part 1 — The Promise
	"before_we_parted": {"title": "Before We Parted", "path": "res://audio/music/before_we_parted.ogg", "loop": true},
	"a_place_called_home": {"title": "A Place Called Home", "path": "res://audio/music/a_place_called_home.ogg", "loop": true},
	"across_the_years": {"title": "Across the Years", "path": "res://audio/music/across_the_years.ogg", "loop": true},
	"unanswered": {"title": "Unanswered", "path": "res://audio/music/unanswered.ogg", "loop": true},
	"the_road_back": {"title": "The Road Back", "path": "res://audio/music/the_road_back.ogg", "loop": true},
	# Part 2 / MQ1
	"the_road_back_reprise": {"title": "The Road Back — Reprise", "path": "res://audio/music/the_road_back_reprise.ogg", "loop": true},
	"a_forgotten_home": {"title": "A Forgotten Home", "path": "res://audio/music/a_forgotten_home.ogg", "loop": true},
	"where_are_you_kuya": {"title": "Where Are You, Kuya?", "path": "res://audio/music/where_are_you_kuya.ogg", "loop": false},
	"the_silent_farm": {"title": "The Silent Farm", "path": "res://audio/music/the_silent_farm.ogg", "loop": true},
	"a_home_worth_saving": {"title": "A Home Worth Saving", "path": "res://audio/music/a_home_worth_saving.ogg", "loop": true},
	"seeds_of_tomorrow": {"title": "Seeds of Tomorrow", "path": "res://audio/music/seeds_of_tomorrow.ogg", "loop": true},
	"unspoken_concerns": {"title": "Unspoken Concerns", "path": "res://audio/music/unspoken_concerns.ogg", "loop": true},
	"the_promise_we_keep": {"title": "The Promise We Keep", "path": "res://audio/music/the_promise_we_keep.ogg", "loop": true},
	# MQ2
	"roots_of_the_barangay": {"title": "Roots of the Barangay", "path": "res://audio/music/roots_of_the_barangay.ogg", "loop": true},
	"divided_voices": {"title": "Divided Voices", "path": "res://audio/music/divided_voices.ogg", "loop": true},
	"beyond_the_barangay": {"title": "Beyond the Barangay", "path": "res://audio/music/beyond_the_barangay.ogg", "loop": true},
	# MQ3
	"growing_hope": {"title": "Growing Hope", "path": "res://audio/music/growing_hope.ogg", "loop": true},
	"a_familiar_path": {"title": "A Familiar Path", "path": "res://audio/music/a_familiar_path.ogg", "loop": true},
	"beneath_the_surface": {"title": "Beneath the Surface", "path": "res://audio/music/beneath_the_surface.ogg", "loop": true},
	"beyond_the_river": {"title": "Beyond the River", "path": "res://audio/music/beyond_the_river.ogg", "loop": true},
	# MQ4
	"fields_under_pressure": {"title": "Fields Under Pressure", "path": "res://audio/music/fields_under_pressure.ogg", "loop": true},
	"the_unspoken_memory": {"title": "The Unspoken Memory", "path": "res://audio/music/the_unspoken_memory.ogg", "loop": true},
	"fragments_of_truth": {"title": "Fragments of Truth", "path": "res://audio/music/fragments_of_truth.ogg", "loop": true},
	"the_truth_behind_the_silence": {"title": "The Truth Behind the Silence", "path": "res://audio/music/the_truth_behind_the_silence.ogg", "loop": true},
	# MQ5
	"the_weight_of_the_truth": {"title": "The Weight of the Truth", "path": "res://audio/music/the_weight_of_the_truth.ogg", "loop": true},
	"a_glimmer_of_hope": {"title": "A Glimmer of Hope", "path": "res://audio/music/a_glimmer_of_hope.ogg", "loop": true},
	"before_the_promise_breaks": {"title": "Before the Promise Breaks", "path": "res://audio/music/before_the_promise_breaks.ogg", "loop": true},
	# MQ6
	"before_everything_changes": {"title": "Before Everything Changes", "path": "res://audio/music/before_everything_changes.ogg", "loop": true},
	"the_weight_of_our_choices": {"title": "The Weight of Our Choices", "path": "res://audio/music/the_weight_of_our_choices.ogg", "loop": true},
}

const AMBIENT_CUES: Dictionary = {
	"farm_countryside": {"title": "Farm Birds & Breeze", "path": "res://audio/ambient/farm_countryside.ogg"},
	"farmhouse_interior": {"title": "Quiet Farmhouse Room", "path": "res://audio/ambient/farmhouse_interior.ogg"},
	"barangay_village": {"title": "Barangay Market & Chatter", "path": "res://audio/ambient/barangay_village.ogg"},
	"barangay_hall": {"title": "Barangay Hall Room", "path": "res://audio/ambient/barangay_hall.ogg"},
	"riverside_forest": {"title": "Flowing River & Leaves", "path": "res://audio/ambient/riverside_forest.ogg"},
	"newdawn_site": {"title": "Distant Construction Site", "path": "res://audio/ambient/newdawn_site.ogg"},
	"night_quiet": {"title": "Quiet Nighttime", "path": "res://audio/ambient/night_quiet.ogg"},
}

var active_music_cue: String = ""
var active_ambient_cue: String = ""
var is_dialogue_ducked: bool = false

var _bgm_player: AudioStreamPlayer
var _amb_player: AudioStreamPlayer
var _bgm_tween: Tween
var _amb_tween: Tween
var _snapshot_stack: Array[Dictionary] = []
var _base_bgm_db: float = -4.0
var _duck_offset_db: float = -8.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_audio_buses()
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = "BGM"
	_bgm_player.volume_db = _base_bgm_db
	add_child(_bgm_player)

	_amb_player = AudioStreamPlayer.new()
	_amb_player.name = "AmbientPlayer"
	_amb_player.bus = "SFX"
	_amb_player.volume_db = -8.0
	add_child(_amb_player)

	var sm := get_node_or_null("/root/SettingsManager")
	if sm and sm.has_method("apply_all"):
		sm.call("apply_all")


func _ensure_audio_buses() -> void:
	for bus_name: String in ["BGM", "SFX"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")


func has_music_file(cue_id: String) -> bool:
	if not MUSIC_CUES.has(cue_id):
		return false
	return ResourceLoader.exists(str((MUSIC_CUES[cue_id] as Dictionary).get("path", "")))


func has_ambient_file(ambient_id: String) -> bool:
	if not AMBIENT_CUES.has(ambient_id):
		return false
	return ResourceLoader.exists(str((AMBIENT_CUES[ambient_id] as Dictionary).get("path", "")))


func play_music(cue_id: String, fade_sec: float = 0.6) -> void:
	if cue_id == active_music_cue and not cue_id.is_empty():
		return
	active_music_cue = cue_id
	music_changed.emit(cue_id)

	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()

	if cue_id.is_empty() or not has_music_file(cue_id):
		# Graceful silent fallback when music file is not yet supplied
		if _bgm_player and _bgm_player.playing:
			_bgm_player.stop()
		return

	var path := str((MUSIC_CUES[cue_id] as Dictionary).get("path", ""))
	var stream := load(path) as AudioStream
	if stream == null:
		return
	_bgm_player.stream = stream
	var target_db := _base_bgm_db + (_duck_offset_db if is_dialogue_ducked else 0.0)
	if fade_sec > 0.05:
		_bgm_player.volume_db = -40.0
		_bgm_player.play()
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, fade_sec)
	else:
		_bgm_player.volume_db = target_db
		_bgm_player.play()


func stop_music(fade_sec: float = 0.5) -> void:
	active_music_cue = ""
	music_changed.emit("")
	if _bgm_tween and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if not _bgm_player or not _bgm_player.playing:
		return
	if fade_sec > 0.05:
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", -45.0, fade_sec)
		_bgm_tween.tween_callback(_bgm_player.stop)
	else:
		_bgm_player.stop()


func play_ambient(ambient_id: String, fade_sec: float = 0.6) -> void:
	if ambient_id == active_ambient_cue and not ambient_id.is_empty():
		return
	active_ambient_cue = ambient_id
	ambient_changed.emit(ambient_id)

	if _amb_tween and _amb_tween.is_valid():
		_amb_tween.kill()

	if ambient_id.is_empty() or not has_ambient_file(ambient_id):
		if _amb_player and _amb_player.playing:
			_amb_player.stop()
		return

	var path := str((AMBIENT_CUES[ambient_id] as Dictionary).get("path", ""))
	var stream := load(path) as AudioStream
	if stream == null:
		return
	_amb_player.stream = stream
	if fade_sec > 0.05:
		_amb_player.volume_db = -40.0
		_amb_player.play()
		_amb_tween = create_tween()
		_amb_tween.tween_property(_amb_player, "volume_db", -8.0, fade_sec)
	else:
		_amb_player.volume_db = -8.0
		_amb_player.play()


func stop_ambient(fade_sec: float = 0.4) -> void:
	active_ambient_cue = ""
	ambient_changed.emit("")
	if _amb_tween and _amb_tween.is_valid():
		_amb_tween.kill()
	if _amb_player and _amb_player.playing:
		if fade_sec > 0.05:
			_amb_tween = create_tween()
			_amb_tween.tween_property(_amb_player, "volume_db", -45.0, fade_sec)
			_amb_tween.tween_callback(_amb_player.stop)
		else:
			_amb_player.stop()


func set_dialogue_ducked(ducked: bool) -> void:
	if is_dialogue_ducked == ducked:
		return
	is_dialogue_ducked = ducked
	if _bgm_player and _bgm_player.playing:
		if _bgm_tween and _bgm_tween.is_valid():
			_bgm_tween.kill()
		var target_db := _base_bgm_db + (_duck_offset_db if ducked else 0.0)
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", target_db, 0.25)


func push_cinematic_snapshot() -> void:
	_snapshot_stack.append({
		"music": active_music_cue,
		"ambient": active_ambient_cue,
		"ducked": is_dialogue_ducked,
	})


func pop_cinematic_snapshot() -> void:
	if _snapshot_stack.is_empty():
		set_dialogue_ducked(false)
		return
	var snap: Dictionary = _snapshot_stack.pop_back() as Dictionary
	set_dialogue_ducked(bool(snap.get("ducked", false)))
	var prev_music := str(snap.get("music", ""))
	var prev_amb := str(snap.get("ambient", ""))
	if prev_music.is_empty():
		stop_music(0.35)
	else:
		play_music(prev_music, 0.45)
	if prev_amb.is_empty():
		stop_ambient(0.35)
	else:
		play_ambient(prev_amb, 0.45)


func reset_for_new_game() -> void:
	_snapshot_stack.clear()
	is_dialogue_ducked = false
	stop_music(0.0)
	stop_ambient(0.0)
