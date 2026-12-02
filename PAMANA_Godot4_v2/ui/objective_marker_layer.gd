extends Node2D
class_name ObjectiveMarkerLayer
## PAMANA Authoritative World-Space Guidance & Off-Screen Arrow Layer (V2.0 Appendix E)
## Visual markers are strictly derived from authoritative QuestManager/WorldRouter state.
## Automatically hides all markers while any cinematic lock is active.

const COLOR_GOLD := Color("#FFE27A")
const COLOR_FOREST := Color("#244E3D")
const COLOR_LOCK := Color("#E8A468")
const COLOR_HIGHLIGHT := Color("#FFF3B0")

var _pulse_t: float = 0.0
var _dest_ring_active: bool = false
var _dest_ring_pos: Vector2 = Vector2.ZERO
var _dest_ring_label: String = ""

var _highlights: Array[Dictionary] = []   # [{pos: Vector2, radius: float, label: String}]
var _locked_exits: Array[Dictionary] = [] # [{pos: Vector2, label: String}]

var _offscreen_enabled: bool = false
var _offscreen_world_pos: Vector2 = Vector2.ZERO
var _offscreen_label: String = ""

var _arrow_layer: CanvasLayer
var _arrow_root: Control
var _arrow_lbl: Label


func _ready() -> void:
	z_index = 22
	_build_offscreen_overlay()


func _build_offscreen_overlay() -> void:
	_arrow_layer = CanvasLayer.new()
	_arrow_layer.name = "OffscreenArrowLayer"
	_arrow_layer.layer = 14
	add_child(_arrow_layer)

	_arrow_root = Control.new()
	_arrow_root.size = Vector2(96, 20)
	_arrow_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow_root.visible = false
	_arrow_layer.add_child(_arrow_root)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.11, 0.21, 0.16, 0.88)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow_root.add_child(bg)

	_arrow_lbl = Label.new()
	_arrow_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_arrow_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_arrow_lbl.add_theme_font_size_override("font_size", 7)
	_arrow_lbl.add_theme_color_override("font_color", COLOR_GOLD)
	_arrow_lbl.add_theme_color_override("font_outline_color", Color("#121f17"))
	_arrow_lbl.add_theme_constant_override("outline_size", 2)
	_arrow_root.add_child(_arrow_lbl)


func set_destination_ring(active: bool, world_pos: Vector2 = Vector2.ZERO, label_text: String = "") -> void:
	_dest_ring_active = active
	_dest_ring_pos = world_pos
	_dest_ring_label = label_text
	queue_redraw()


func set_object_highlights(items: Array[Dictionary]) -> void:
	_highlights = items.duplicate(true)
	queue_redraw()


func set_locked_exit_indicators(items: Array[Dictionary]) -> void:
	_locked_exits = items.duplicate(true)
	queue_redraw()


func set_offscreen_target(enabled: bool, world_pos: Vector2 = Vector2.ZERO, label_text: String = "Objective") -> void:
	_offscreen_enabled = enabled
	_offscreen_world_pos = world_pos
	_offscreen_label = label_text


func clear_all() -> void:
	_dest_ring_active = false
	_highlights.clear()
	_locked_exits.clear()
	_offscreen_enabled = false
	if _arrow_root:
		_arrow_root.visible = false
	queue_redraw()


func _is_suppressed_by_cinematic() -> bool:
	var ml := Engine.get_main_loop() as SceneTree
	var cc := ml.root.get_node_or_null("CinematicCoordinator") if ml else null
	return cc != null and cc.has_method("is_active") and bool(cc.call("is_active"))


func _process(delta: float) -> void:
	var suppressed := _is_suppressed_by_cinematic()
	visible = not suppressed
	if suppressed:
		if _arrow_root:
			_arrow_root.visible = false
		return

	_pulse_t += delta * 3.4
	if _dest_ring_active or not _highlights.is_empty() or not _locked_exits.is_empty():
		queue_redraw()
	_update_offscreen_arrow()


func _update_offscreen_arrow() -> void:
	if not _arrow_root or not _offscreen_enabled:
		if _arrow_root:
			_arrow_root.visible = false
		return

	var vp := get_viewport()
	if vp == null:
		_arrow_root.visible = false
		return
	var screen_pos := vp.get_canvas_transform() * _offscreen_world_pos
	var vrect := vp.get_visible_rect()
	var margin := 20.0
	if vrect.grow(-margin).has_point(screen_pos):
		_arrow_root.visible = false
		return

	var center := vrect.size * 0.5
	var dir := (screen_pos - center).normalized()
	var clamped_x := clampf(screen_pos.x, 12.0, vrect.size.x - _arrow_root.size.x - 12.0)
	var clamped_y := clampf(screen_pos.y, 68.0, vrect.size.y - _arrow_root.size.y - 54.0)
	_arrow_root.position = Vector2(clamped_x, clamped_y)

	var dir_arrow := ">"
	if absf(dir.x) > absf(dir.y):
		dir_arrow = ">" if dir.x > 0.0 else "<"
	else:
		dir_arrow = "v" if dir.y > 0.0 else "^"
	_arrow_lbl.text = "%s %s" % [dir_arrow, _offscreen_label]
	_arrow_root.visible = true


func _draw() -> void:
	var pulse := 0.5 + 0.5 * sin(_pulse_t)

	# 1. Ground Destination Ring (pulsing double ellipse, no collision)
	if _dest_ring_active:
		var r_outer := 16.0 + pulse * 4.0
		var r_inner := 10.0 + pulse * 2.0
		_draw_ellipse_ring(_dest_ring_pos, r_outer, r_outer * 0.56, Color(COLOR_GOLD.r, COLOR_GOLD.g, COLOR_GOLD.b, 0.35 + pulse * 0.35), 2.0)
		_draw_ellipse_ring(_dest_ring_pos, r_inner, r_inner * 0.56, Color(COLOR_HIGHLIGHT.r, COLOR_HIGHLIGHT.g, COLOR_HIGHLIGHT.b, 0.55 + pulse * 0.3), 1.5)

	# 2. Eligible Object Highlights (low-opacity glow ring)
	for item: Dictionary in _highlights:
		var pos := item.get("pos", Vector2.ZERO) as Vector2
		var rad := float(item.get("radius", 14.0))
		draw_circle(pos, rad + pulse * 2.0, Color(COLOR_HIGHLIGHT.r, COLOR_HIGHLIGHT.g, COLOR_HIGHLIGHT.b, 0.14 + pulse * 0.12))
		_draw_ellipse_ring(pos, rad + pulse * 2.0, (rad + pulse * 2.0) * 0.72, Color(COLOR_GOLD.r, COLOR_GOLD.g, COLOR_GOLD.b, 0.55 + pulse * 0.30), 1.5)

	# 3. Locked Exit Indicators (distinct lock diamond on accessible side of blocked transition)
	for lk: Dictionary in _locked_exits:
		var lpos := lk.get("pos", Vector2.ZERO) as Vector2
		var pts := PackedVector2Array([
			lpos + Vector2(0, -8),
			lpos + Vector2(8, 0),
			lpos + Vector2(0, 8),
			lpos + Vector2(-8, 0),
		])
		draw_colored_polygon(pts, Color(COLOR_FOREST.r, COLOR_FOREST.g, COLOR_FOREST.b, 0.85))
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), COLOR_LOCK, 1.5, true)


func _draw_ellipse_ring(center: Vector2, rx: float, ry: float, col: Color, width: float) -> void:
	var segs := 28
	var pts := PackedVector2Array()
	for i in range(segs + 1):
		var ang := (float(i) / float(segs)) * TAU
		pts.append(center + Vector2(cos(ang) * rx, sin(ang) * ry))
	draw_polyline(pts, col, width, true)
