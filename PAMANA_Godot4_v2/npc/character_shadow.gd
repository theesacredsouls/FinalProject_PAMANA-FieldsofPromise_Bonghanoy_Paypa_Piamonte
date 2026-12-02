extends Node2D
class_name CharacterShadow
## Independent Two-Layer Soft Ground-Contact Shadow for PAMANA Characters
## Sibling to AnimatedSprite2D (never a child) so scale_comp/flip/bounce never distorts it,
## positioned beneath the character's feet and smoothly synced with the 24-hour sun/moon curve.

var base_rx: float = 7.2
var base_ry: float = 3.0

var _outer_poly: Polygon2D
var _inner_poly: Polygon2D
var _wr_ref: Node = null
var _tm_ref: Node = null
var _last_mins: float = -999.0
var _last_indoors: bool = false
var _force_dirty: bool = true


func _ready() -> void:
	z_index = -1
	var ml := Engine.get_main_loop() as SceneTree
	if ml:
		_wr_ref = ml.root.get_node_or_null("WorldRouter")
		_tm_ref = ml.root.get_node_or_null("TimeManager")
	_build_polys()
	_update_shadow_lighting(true)


func configure_size(rx: float, ry: float = -1.0) -> void:
	base_rx = maxf(4.5, rx)
	base_ry = maxf(2.0, ry if ry > 0.0 else rx * 0.42)
	_build_polys()
	_force_dirty = true
	_update_shadow_lighting(true)


func _build_polys() -> void:
	if _outer_poly == null:
		_outer_poly = Polygon2D.new()
		_outer_poly.name = "OuterPenumbra"
		add_child(_outer_poly)
	if _inner_poly == null:
		_inner_poly = Polygon2D.new()
		_inner_poly.name = "InnerContact"
		add_child(_inner_poly)

	_outer_poly.polygon = _ellipse(base_rx * 1.18, base_ry * 1.16)
	_inner_poly.polygon = _ellipse(base_rx * 0.82, base_ry * 0.78)


func _ellipse(rx: float, ry: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := float(i) * TAU / 14.0
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _process(_delta: float) -> void:
	_update_shadow_lighting(false)


func _update_shadow_lighting(force: bool) -> void:
	if not _outer_poly or not _inner_poly:
		return

	if _wr_ref == null or _tm_ref == null:
		var ml := Engine.get_main_loop() as SceneTree
		if ml:
			if _wr_ref == null:
				_wr_ref = ml.root.get_node_or_null("WorldRouter")
			if _tm_ref == null:
				_tm_ref = ml.root.get_node_or_null("TimeManager")

	var area_id := str(_wr_ref.get("current_area_id")) if is_instance_valid(_wr_ref) else "map01a_farm"
	var indoors := area_id.ends_with("interior")
	var mins := fposmod(float(_tm_ref.get("current_minutes")), 1440.0) if is_instance_valid(_tm_ref) else 600.0

	if not force and not _force_dirty and indoors == _last_indoors and absf(mins - _last_mins) < 0.12:
		return
	_force_dirty = false
	_last_mins = mins
	_last_indoors = indoors

	var off := Vector2(0.0, 0.4)
	var len_scale := Vector2(1.0, 1.0)
	var outer_alpha := 0.14
	var inner_alpha := 0.22
	var tint := Color(0.05, 0.07, 0.03)

	if indoors:
		off = Vector2(0.0, 0.45)
		len_scale = Vector2(1.0, 0.90)
		outer_alpha = 0.12
		inner_alpha = 0.20
		tint = Color(0.10, 0.06, 0.03)
	else:
		if mins >= 300.0 and mins < 480.0:
			# Dawn / Early Morning (5:00 AM - 8:00 AM): soft rising sun casts gentle shadow west
			var t := clampf((mins - 300.0) / 180.0, 0.0, 1.0)
			off = Vector2(lerpf(-2.4, -1.0, t), 0.85)
			len_scale = Vector2(lerpf(1.22, 1.06, t), 0.94)
			outer_alpha = lerpf(0.10, 0.15, t)
			inner_alpha = lerpf(0.18, 0.25, t)
			tint = Color(0.05, 0.07, 0.05)
		elif mins >= 480.0 and mins < 1020.0:
			# Morning -> Midday -> Afternoon (8:00 AM - 5:00 PM): natural arc overhead
			var t_day := clampf((mins - 480.0) / 540.0, 0.0, 1.0)
			off = Vector2(lerpf(-1.0, 1.5, t_day), 0.60)
			var noon_tight := 0.98 + 0.14 * absf(t_day - 0.45)
			len_scale = Vector2(noon_tight, 0.92)
			outer_alpha = 0.15
			inner_alpha = 0.26
			tint = Color(0.05, 0.08, 0.03)
		elif mins >= 1020.0 and mins < 1170.0:
			# Sunset / Early Evening (5:00 PM - 7:30 PM): warm lengthened shadow cast east, softening
			var t_ev := clampf((mins - 1020.0) / 150.0, 0.0, 1.0)
			off = Vector2(lerpf(1.5, 2.5, t_ev), 0.95)
			len_scale = Vector2(lerpf(1.12, 1.24, t_ev), 0.96)
			outer_alpha = lerpf(0.15, 0.11, t_ev)
			inner_alpha = lerpf(0.24, 0.19, t_ev)
			tint = Color(0.08, 0.06, 0.04)
		elif mins >= 1170.0 and mins < 1260.0:
			# Evening -> Nighttime blend (7:30 PM - 9:00 PM): smoothly centers under feet
			var t_twi := clampf((mins - 1170.0) / 90.0, 0.0, 1.0)
			off = Vector2(lerpf(2.5, 0.0, t_twi), lerpf(0.95, 0.40, t_twi))
			len_scale = Vector2(lerpf(1.24, 0.94, t_twi), lerpf(0.96, 0.88, t_twi))
			outer_alpha = lerpf(0.11, 0.09, t_twi)
			inner_alpha = lerpf(0.19, 0.17, t_twi)
			tint = Color(0.04, 0.05, 0.08)
		else:
			# Nighttime (9:00 PM - 5:00 AM): subtle diffused moonlight contact shadow
			off = Vector2(0.0, 0.40)
			len_scale = Vector2(0.94, 0.88)
			outer_alpha = 0.09
			inner_alpha = 0.17
			tint = Color(0.03, 0.04, 0.08)

	_outer_poly.position = off
	_outer_poly.scale = len_scale
	_outer_poly.color = Color(tint.r, tint.g, tint.b, outer_alpha)

	_inner_poly.position = Vector2(off.x * 0.45, 0.35)
	_inner_poly.scale = Vector2(1.0 + (len_scale.x - 1.0) * 0.35, 0.94)
	_inner_poly.color = Color(tint.r, tint.g, tint.b, inner_alpha)
