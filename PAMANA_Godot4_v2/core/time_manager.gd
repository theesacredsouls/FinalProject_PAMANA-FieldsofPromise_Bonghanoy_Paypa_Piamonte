extends Node
## PAMANA Dynamic Day & Night System — Authoritative Shared Game Clock,
## Continuous 24-Hour Lighting Ramp, 10-Minute HUD Intervals & Modal Pause Ref-Counter.
## Approved GDD default: 16 real-world minutes per playable day (6:00 AM–10:00 PM = 960 in-game mins -> 1.0 in-game min/real sec = 24 real mins per full 24h cycle).

signal ten_minute_changed(day: int, display_hour: int, display_minute: int)
signal minute_changed(day: int, hour: int, minute: int)
signal phase_changed(phase_name: String)
signal day_changed(new_day: int)

const START_MINUTES := 360.0        # 6:00 AM
const PLAYABLE_END_MINUTES := 1320.0 # 10:00 PM (16-minute playable day span)
const MINUTES_PER_DAY := 1440.0     # 24 hours
const DISPLAY_STEP_MINUTES := 10    # HUD displays 6:00, 6:10, 6:20...

# Configurable cycle duration (default: 24 real-world minutes per full 24h cycle -> 1.0 in-game min/sec)
@export var real_minutes_per_game_day: float = 24.0

var current_day: int = 1
var current_minutes: float = START_MINUTES

var _pause_reasons: Array[String] = []
var _last_minute_int: int = -1
var _last_ten_min_bucket: int = -1
var _last_period: String = ""
var _last_day_emitted: int = 1

# Smooth 24-hour outdoor lighting curve keyframes: [minutes_of_day, Color]
# Ensures continuous, readable pixel-art preservation with zero abrupt snaps.
const OUTDOOR_LIGHT_KEYS: Array[Array] = [
	[0.0,    Color(0.48, 0.53, 0.74, 1.0)], # 12:00 AM — Soft Moonlit Nighttime
	[255.0,  Color(0.50, 0.55, 0.76, 1.0)], #  4:15 AM — Pre-dawn stillness
	[330.0,  Color(0.80, 0.71, 0.72, 1.0)], #  5:30 AM — Early Dawn rose lift
	[375.0,  Color(0.98, 0.88, 0.78, 1.0)], #  6:15 AM — Soft Sunrise Dawn
	[435.0,  Color(1.00, 0.98, 0.94, 1.0)], #  7:15 AM — Fresh Morning daylight
	[660.0,  Color(1.00, 1.00, 0.99, 1.0)], # 11:00 AM — Bright Midday
	[840.0,  Color(1.00, 0.98, 0.94, 1.0)], #  2:00 PM — Early Afternoon
	[990.0,  Color(0.99, 0.90, 0.78, 1.0)], #  4:30 PM — Warm late Afternoon
	[1075.0, Color(0.96, 0.74, 0.54, 1.0)], #  5:55 PM — Golden-Orange Sunset
	[1145.0, Color(0.72, 0.66, 0.82, 1.0)], #  7:05 PM — Cool Blue-Purple Evening
	[1235.0, Color(0.54, 0.58, 0.78, 1.0)], #  8:35 PM — Deep Evening
	[1290.0, Color(0.48, 0.53, 0.74, 1.0)], #  9:30 PM — Nighttime Moonlight
	[1440.0, Color(0.48, 0.53, 0.74, 1.0)], # 12:00 AM — Wrap continuity
]


func _ready() -> void:
	_sync_emit_trackers()


func get_minutes_per_real_sec() -> float:
	return MINUTES_PER_DAY / maxf(1.0, real_minutes_per_game_day * 60.0)


func _process(delta: float) -> void:
	if is_paused():
		return
	var step := clampf(delta, 0.0, 0.25) * get_minutes_per_real_sec()
	current_minutes += step
	if current_minutes >= MINUTES_PER_DAY:
		current_minutes = fposmod(current_minutes, MINUTES_PER_DAY)
		current_day += 1
		if current_day != _last_day_emitted:
			_last_day_emitted = current_day
			day_changed.emit(current_day)

	var total_min := int(current_minutes) % 1440
	if total_min != _last_minute_int:
		_last_minute_int = total_min
		minute_changed.emit(current_day, total_min / 60, total_min % 60)

	var ten_bucket := total_min / DISPLAY_STEP_MINUTES
	if ten_bucket != _last_ten_min_bucket:
		_last_ten_min_bucket = ten_bucket
		var disp_min := ten_bucket * DISPLAY_STEP_MINUTES
		ten_minute_changed.emit(current_day, disp_min / 60, disp_min % 60)

	var period := get_period_id()
	if period != _last_period:
		_last_period = period
		phase_changed.emit(period)


func set_time(day: int, minutes: float, emit_signals: bool = true) -> void:
	current_day = maxi(1, day)
	current_minutes = fposmod(minutes, MINUTES_PER_DAY)
	_sync_emit_trackers()
	if emit_signals:
		var total_min := int(current_minutes) % 1440
		var disp_min := (total_min / DISPLAY_STEP_MINUTES) * DISPLAY_STEP_MINUTES
		minute_changed.emit(current_day, total_min / 60, total_min % 60)
		ten_minute_changed.emit(current_day, disp_min / 60, disp_min % 60)
		phase_changed.emit(get_period_id())


func _sync_emit_trackers() -> void:
	var total_min := int(current_minutes) % 1440
	_last_minute_int = total_min
	_last_ten_min_bucket = total_min / DISPLAY_STEP_MINUTES
	_last_period = get_period_id()
	_last_day_emitted = current_day


func add_pause_reason(reason: String) -> void:
	if not reason.is_empty() and not _pause_reasons.has(reason):
		_pause_reasons.append(reason)


func remove_pause_reason(reason: String) -> void:
	_pause_reasons.erase(reason)


func is_paused() -> bool:
	return not _pause_reasons.is_empty()


func has_pause_reason(reason: String) -> bool:
	return _pause_reasons.has(reason)


func get_pause_reasons() -> Array[String]:
	return _pause_reasons.duplicate()


func advance_to_morning() -> void:
	# If sleeping after midnight (0:00-4:59 AM), wake up at 6:00 AM of the already-rolled day.
	if current_minutes >= 300.0:
		current_day += 1
	current_minutes = START_MINUTES
	var emitted_new_day := (current_day != _last_day_emitted)
	_sync_emit_trackers()
	if emitted_new_day:
		day_changed.emit(current_day)
	minute_changed.emit(current_day, 6, 0)
	ten_minute_changed.emit(current_day, 6, 0)
	phase_changed.emit(get_period_id())


func get_period_id() -> String:
	var m := fposmod(current_minutes, MINUTES_PER_DAY)
	if m >= 300.0 and m < 420.0:
		return "dawn"       # 5:00 AM - 7:00 AM
	elif m >= 420.0 and m < 660.0:
		return "morning"    # 7:00 AM - 11:00 AM
	elif m >= 660.0 and m < 840.0:
		return "midday"     # 11:00 AM - 2:00 PM
	elif m >= 840.0 and m < 1020.0:
		return "afternoon"  # 2:00 PM - 5:00 PM
	elif m >= 1020.0 and m < 1140.0:
		return "sunset"     # 5:00 PM - 7:00 PM
	elif m >= 1140.0 and m < 1260.0:
		return "evening"    # 7:00 PM - 9:00 PM
	return "nighttime"      # 9:00 PM - 5:00 AM


func get_period_label() -> String:
	match get_period_id():
		"dawn":      return "Dawn"
		"morning":   return "Morning"
		"midday":    return "Midday"
		"afternoon": return "Afternoon"
		"sunset":    return "Sunset"
		"evening":   return "Evening"
		_:           return "Nighttime"


func get_period_icon_kind() -> String:
	match get_period_id():
		"dawn":
			return "sunrise"
		"morning", "midday", "afternoon":
			return "sun"
		"sunset":
			return "sunset"
		_:
			return "moon"


func get_phase_name() -> String:
	# Canonical 4-bucket legacy alias for callers checking coarse phases
	var m := fposmod(current_minutes, MINUTES_PER_DAY)
	if m >= 300.0 and m < 450.0:
		return "early_morning"
	elif m >= 450.0 and m < 1020.0:
		return "day"
	elif m >= 1020.0 and m < 1260.0:
		return "evening"
	return "night"


func get_ambient_tint(area_id: String = "") -> Color:
	var m := fposmod(current_minutes, MINUTES_PER_DAY)
	var outdoor := Color.WHITE
	for i in range(OUTDOOR_LIGHT_KEYS.size() - 1):
		var t0 := float(OUTDOOR_LIGHT_KEYS[i][0])
		var t1 := float(OUTDOOR_LIGHT_KEYS[i + 1][0])
		if m >= t0 and m <= t1:
			var span := maxf(1.0, t1 - t0)
			var raw_t := clampf((m - t0) / span, 0.0, 1.0)
			var s := raw_t * raw_t * (3.0 - 2.0 * raw_t)
			var c0: Color = OUTDOOR_LIGHT_KEYS[i][1] as Color
			var c1: Color = OUTDOOR_LIGHT_KEYS[i + 1][1] as Color
			outdoor = c0.lerp(c1, s)
			break

	var resolved_area := area_id
	if resolved_area.is_empty():
		var ml := Engine.get_main_loop() as SceneTree
		var wr := ml.root.get_node_or_null("WorldRouter") if ml else null
		if wr:
			resolved_area = str(wr.get("current_area_id"))

	if resolved_area.ends_with("interior"):
		var warm_lamp := Color(0.92, 0.87, 0.80, 1.0)
		return outdoor.lerp(warm_lamp, 0.58)
	return outdoor


func get_lamp_intensity() -> float:
	var m := fposmod(current_minutes, MINUTES_PER_DAY)
	if m >= 1060.0 and m < 1170.0:
		return smoothstep(1060.0, 1170.0, m)
	elif m >= 1170.0 or m < 310.0:
		return 1.0
	elif m >= 310.0 and m < 400.0:
		return 1.0 - smoothstep(310.0, 400.0, m)
	return 0.0


func get_formatted_day() -> String:
	return "DAY %02d" % current_day


func get_formatted_time() -> String:
	var total_min := int(fposmod(current_minutes, MINUTES_PER_DAY))
	var floored_min := (total_min / DISPLAY_STEP_MINUTES) * DISPLAY_STEP_MINUTES
	var h24 := (floored_min / 60) % 24
	var m := floored_min % 60
	var ampm := "AM" if h24 < 12 else "PM"
	var h12 := h24 % 12
	if h12 == 0:
		h12 = 12
	return "%d:%02d %s" % [h12, m, ampm]
