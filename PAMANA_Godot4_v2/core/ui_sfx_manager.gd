extends Node
## PAMANA Procedural UI Sound Effects Autoload (UISfx)
## Synthesizes crisp, zero-dependency 16-bit PCM clips routed to AudioStreamPlayer pool
## respecting SettingsManager.sfx_volume * master_volume and headless mode safety.

const SAMPLE_RATE := 22050

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _last_blip_ms: int = 0
var _last_hover_ms: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_all_clips()
	for i in range(4):
		var p := AudioStreamPlayer.new()
		p.name = "UISfxPlayer_%d" % i
		if AudioServer.get_bus_index("SFX") >= 0:
			p.bus = &"SFX"
		add_child(p)
		_players.append(p)


func play(sfx_name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var now_ms := Time.get_ticks_msec()
	if sfx_name == "blip":
		if now_ms - _last_blip_ms < 45:
			return
		_last_blip_ms = now_ms
	elif sfx_name == "hover":
		if now_ms - _last_hover_ms < 85:
			return
		_last_hover_ms = now_ms

	var st := _streams.get(sfx_name, null) as AudioStreamWAV
	if not st or _players.is_empty():
		return

	var gain := _get_sfx_gain()
	if gain <= 0.005:
		return

	var pl := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	pl.stream = st
	pl.volume_db = linear_to_db(gain)
	pl.play()


func has_clip(sfx_name: String) -> bool:
	return _streams.has(sfx_name) and (_streams[sfx_name] != null)


func get_clip_names() -> Array[String]:
	var out: Array[String] = []
	for k: Variant in _streams.keys():
		out.append(str(k))
	out.sort()
	return out


func _get_sfx_gain() -> float:
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	if sm:
		return clampf(float(sm.get("master_volume")) * float(sm.get("sfx_volume")), 0.0, 1.0)
	return 0.72


func _build_all_clips() -> void:
	_streams["click"] = _synth_tone(520.0, 420.0, 0.045, 0.30, "tri")
	_streams["hover"] = _synth_tone(780.0, 820.0, 0.025, 0.14, "sine")
	_streams["page"] = _synth_noise(0.065, 0.22)
	_streams["coin"] = _synth_chord([987.77, 1318.51], 0.11, 0.34, 0.035)
	_streams["forge"] = _synth_chord([660.0, 1320.0, 1980.0], 0.14, 0.32, 0.0)
	_streams["confirm"] = _synth_chord([523.25, 659.25, 783.99], 0.13, 0.30, 0.032)
	_streams["success"] = _synth_chord([587.33, 739.99, 880.0, 1174.66], 0.18, 0.32, 0.04)
	_streams["error"] = _synth_tone(190.0, 135.0, 0.11, 0.34, "saw")
	_streams["blip"] = _synth_tone(640.0, 680.0, 0.028, 0.16, "sine")


func _synth_tone(f0: float, f1: float, dur: float, amp: float, shape: String) -> AudioStreamWAV:
	var n := maxi(64, int(SAMPLE_RATE * dur))
	var pcm := PackedByteArray()
	pcm.resize(n * 2)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var env := (1.0 - t) * (1.0 - t)
		var freq := lerpf(f0, f1, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var s := sin(phase)
		if shape == "tri":
			s = 2.0 * absf(2.0 * fposmod(phase / TAU, 1.0) - 1.0) - 1.0
		elif shape == "saw":
			s = 2.0 * fposmod(phase / TAU, 1.0) - 1.0
		var sample := clampi(int(round(s * env * amp * 32767.0)), -32767, 32767)
		pcm.encode_s16(i * 2, sample)
	return _make_wav(pcm)


func _synth_chord(freqs: Array, dur: float, amp: float, stagger: float) -> AudioStreamWAV:
	var total := dur + stagger * float(freqs.size())
	var n := maxi(128, int(SAMPLE_RATE * total))
	var pcm := PackedByteArray()
	pcm.resize(n * 2)
	for i in range(n):
		var sec := float(i) / float(SAMPLE_RATE)
		var acc := 0.0
		for k in range(freqs.size()):
			var local_t := sec - stagger * float(k)
			if local_t < 0.0 or local_t > dur:
				continue
			var env := (1.0 - local_t / dur)
			acc += sin(TAU * float(freqs[k]) * local_t) * env * env
		acc /= maxf(1.0, float(freqs.size()) * 0.65)
		var sample := clampi(int(round(acc * amp * 32767.0)), -32767, 32767)
		pcm.encode_s16(i * 2, sample)
	return _make_wav(pcm)


func _synth_noise(dur: float, amp: float) -> AudioStreamWAV:
	var n := maxi(64, int(SAMPLE_RATE * dur))
	var pcm := PackedByteArray()
	pcm.resize(n * 2)
	var prev := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var env := sin(PI * t) * (1.0 - t * 0.4)
		var raw := randf_range(-1.0, 1.0)
		prev = lerpf(prev, raw, 0.35)
		var sample := clampi(int(round(prev * env * amp * 32767.0)), -32767, 32767)
		pcm.encode_s16(i * 2, sample)
	return _make_wav(pcm)


func _make_wav(pcm: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SAMPLE_RATE
	w.stereo = false
	w.data = pcm
	return w
