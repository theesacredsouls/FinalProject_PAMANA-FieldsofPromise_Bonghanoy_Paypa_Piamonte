extends Node
class_name IntroVoiceAudio
## PAMANA Shared Narrative Music & Ambient SFX Controller for Intro Part 1 & Part 2
## Synthesizes gentle procedural "Promise" musical cues and soft countryside footsteps/breeze
## respecting SettingsManager audio volumes and headless mode safety (text-only narrative, no TTS voiceover).

const SAMPLE_RATE := 22050

var _music_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer

var _music_cache: Dictionary = {}
var _current_cue: String = ""
var _base_music_gain: float = 0.24
var _music_fade_tween: Tween = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "IntroMusicPlayer"
	if AudioServer.get_bus_index("BGM") >= 0:
		_music_player.bus = &"BGM"
	add_child(_music_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "IntroAmbientSfxPlayer"
	if AudioServer.get_bus_index("SFX") >= 0:
		_sfx_player.bus = &"SFX"
	add_child(_sfx_player)


func _exit_tree() -> void:
	stop_all()


func play_cue_music(cue_id: String, target_gain: float = 0.22) -> void:
	if cue_id == _current_cue and _music_player and _music_player.playing:
		return
	_current_cue = cue_id
	_base_music_gain = target_gain
	if DisplayServer.get_name() == "headless":
		return
	if cue_id.is_empty():
		fade_music_out(0.5)
		return
	var st := _get_or_build_music_cue(cue_id)
	if not st:
		return
	if _music_fade_tween and _music_fade_tween.is_valid():
		_music_fade_tween.kill()
	_music_player.stream = st
	_music_player.volume_db = -36.0
	_music_player.play()
	var end_db := _compute_music_db()
	_music_fade_tween = create_tween()
	_music_fade_tween.tween_property(_music_player, "volume_db", end_db, 0.65).set_trans(Tween.TRANS_SINE)


func fade_music_out(duration: float = 0.55) -> void:
	_current_cue = ""
	if not _music_player or not _music_player.playing:
		return
	if _music_fade_tween and _music_fade_tween.is_valid():
		_music_fade_tween.kill()
	_music_fade_tween = create_tween()
	_music_fade_tween.tween_property(_music_player, "volume_db", -42.0, maxf(0.08, duration))
	_music_fade_tween.tween_callback(func():
		if _music_player and is_instance_valid(_music_player):
			_music_player.stop()
	)


func play_soft_footstep() -> void:
	if DisplayServer.get_name() == "headless" or not _sfx_player:
		return
	var st := _get_or_build_sfx("footstep")
	if not st:
		return
	var gain := _get_sfx_gain() * 0.34
	if gain <= 0.005:
		return
	_sfx_player.stream = st
	_sfx_player.pitch_scale = randf_range(0.92, 1.08)
	_sfx_player.volume_db = linear_to_db(gain)
	_sfx_player.play()


func stop_all() -> void:
	_current_cue = ""
	if _music_fade_tween and _music_fade_tween.is_valid():
		_music_fade_tween.kill()
	if _music_player and is_instance_valid(_music_player):
		_music_player.stop()
	if _sfx_player and is_instance_valid(_sfx_player):
		_sfx_player.stop()


func _compute_music_db() -> float:
	var bgm := _get_bgm_gain()
	var lin := clampf(bgm * _base_music_gain, 0.0001, 1.0)
	return linear_to_db(lin)


func _get_bgm_gain() -> float:
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	if sm:
		return clampf(float(sm.get("master_volume")) * float(sm.get("bgm_volume")), 0.0, 1.0)
	return 0.65


func _get_sfx_gain() -> float:
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	if sm:
		return clampf(float(sm.get("master_volume")) * float(sm.get("sfx_volume")), 0.0, 1.0)
	return 0.72


func _get_or_build_music_cue(cue_id: String) -> AudioStreamWAV:
	if _music_cache.has(cue_id):
		return _music_cache[cue_id] as AudioStreamWAV
	var st: AudioStreamWAV = null
	match cue_id:
		"before_we_parted":
			# Warm golden D-major acoustic/piano motif (D-F#-A-B-A-F#)
			st = _synth_motif_loop([
				[293.66, 440.00, 587.33],
				[246.94, 369.99, 493.88],
				[196.00, 392.00, 493.88],
				[220.00, 369.99, 440.00],
			], 2.0, 0.16, true)
		"place_called_home":
			# Intimate bittersweet promise progression
			st = _synth_motif_loop([
				[293.66, 369.99, 554.37],
				[246.94, 369.99, 440.00],
				[196.00, 293.66, 440.00],
				[220.00, 329.63, 440.00],
			], 2.2, 0.15, true)
		"across_the_years":
			# Lighter nostalgic piano & guitar motif
			st = _synth_motif_loop([
				[329.63, 440.00, 659.25],
				[293.66, 440.00, 587.33],
				[246.94, 392.00, 493.88],
				[220.00, 329.63, 554.37],
			], 1.8, 0.14, true)
		"unanswered":
			# Sparse unresolved B-minor / suspended tension
			st = _synth_motif_loop([
				[246.94, 369.99, 440.00],
				[220.00, 329.63, 392.00],
				[196.00, 293.66, 369.99],
				[185.00, 277.18, 369.99],
			], 2.5, 0.12, false)
		"road_back":
			# Determined countryside traveling motif
			st = _synth_motif_loop([
				[293.66, 440.00, 587.33],
				[261.63, 392.00, 523.25],
				[246.94, 369.99, 493.88],
				[220.00, 329.63, 440.00],
			], 1.75, 0.15, true)
		"forgotten_home":
			# Quiet neglected farm arrival + wind-like air
			st = _synth_motif_loop([
				[246.94, 329.63, 369.99],
				[220.00, 293.66, 329.63],
				[196.00, 293.66, 369.99],
				[220.00, 329.63, 392.00],
			], 2.6, 0.11, false)
		"silence_breeze":
			st = _synth_breeze_loop(6.0, 0.08)
		_:
			st = _synth_breeze_loop(5.0, 0.07)
	if st:
		_music_cache[cue_id] = st
	return st


func _get_or_build_sfx(sfx_id: String) -> AudioStreamWAV:
	var key := "sfx_" + sfx_id
	if _music_cache.has(key):
		return _music_cache[key] as AudioStreamWAV
	if sfx_id == "footstep":
		var n := int(SAMPLE_RATE * 0.09)
		var pcm := PackedByteArray()
		pcm.resize(n * 2)
		var prev := 0.0
		for i in range(n):
			var t := float(i) / float(n)
			var env := sin(PI * t) * (1.0 - t * 0.55)
			var raw := randf_range(-1.0, 1.0)
			prev = lerpf(prev, raw, 0.22)
			var thud := sin(TAU * lerpf(135.0, 72.0, t) * (float(i) / float(SAMPLE_RATE))) * 0.45
			var sample := clampi(int(round((prev * 0.55 + thud) * env * 0.38 * 32767.0)), -32767, 32767)
			pcm.encode_s16(i * 2, sample)
		var w := AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = SAMPLE_RATE
		w.stereo = false
		w.data = pcm
		_music_cache[key] = w
		return w
	return null


func _synth_motif_loop(chords: Array, bar_sec: float, amp: float, arpeggiate: bool) -> AudioStreamWAV:
	var total_sec := bar_sec * float(chords.size())
	var total_samples := int(SAMPLE_RATE * total_sec)
	var bar_samples := int(SAMPLE_RATE * bar_sec)
	var pcm := PackedByteArray()
	pcm.resize(total_samples * 2)
	for i in range(total_samples):
		var bar_idx := mini(int(i / bar_samples), chords.size() - 1)
		var local_i := i - bar_idx * bar_samples
		var local_t := float(local_i) / float(bar_samples)
		var sec := float(i) / float(SAMPLE_RATE)
		var chord: Array = chords[bar_idx]
		var env := sin(PI * clampf(local_t, 0.0, 1.0))
		var env_smooth := pow(env, 0.65)
		var acc := 0.0
		for k in range(chord.size()):
			var freq := float(chord[k])
			var note_env := env_smooth
			if arpeggiate:
				var delay := float(k) * 0.16
				if local_t < delay:
					note_env = 0.0
				else:
					var nt := (local_t - delay) / maxf(0.05, 1.0 - delay)
					note_env = clampf(sin(minf(1.0, nt * 4.5) * PI * 0.5) * exp(-nt * 1.65), 0.0, 1.0)
			# Warm acoustic-like fundamental + gentle 2nd harmonic
			var wave := sin(TAU * freq * sec) * 0.78 + sin(TAU * freq * 2.0 * sec) * 0.18
			acc += wave * note_env
		acc /= maxf(1.0, float(chord.size()))
		# Seamless loop fade at edges
		var edge := 1.0
		if i < 440:
			edge = float(i) / 440.0
		elif i > total_samples - 440:
			edge = float(total_samples - i) / 440.0
		var sample := clampi(int(round(acc * amp * edge * 32767.0)), -32767, 32767)
		pcm.encode_s16(i * 2, sample)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SAMPLE_RATE
	w.stereo = false
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = total_samples
	w.data = pcm
	return w


func _synth_breeze_loop(dur_sec: float, amp: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur_sec)
	var pcm := PackedByteArray()
	pcm.resize(n * 2)
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var gust := 0.55 + 0.45 * sin(TAU * t * 2.0)
		var raw := randf_range(-1.0, 1.0)
		lp = lerpf(lp, raw, 0.045)
		var edge := 1.0
		if i < 600:
			edge = float(i) / 600.0
		elif i > n - 600:
			edge = float(n - i) / 600.0
		var sample := clampi(int(round(lp * gust * amp * edge * 32767.0)), -32767, 32767)
		pcm.encode_s16(i * 2, sample)
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SAMPLE_RATE
	w.stereo = false
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	w.data = pcm
	return w
