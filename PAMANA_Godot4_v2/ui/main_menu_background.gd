extends Control
class_name MainMenuBackground
## PAMANA: Fields of Promise — Layered Animated Main Menu Environment ("A Promise at Dawn")
## Calm, harmonious Stage 02-09 reconstruction with stationary left overhanging tree and
## farmhouse, smooth 60 FPS crossfade interpolation on slow environmental cycles, and
## responsive cover scaling across aspect ratios.

const BG_BASE_SIZE := Vector2(640.0, 360.0)
const BASE_DIR := "res://art/menu_bg/"

const CROSSFADE_SHADER_CODE := """
shader_type canvas_item;
uniform sampler2D next_tex : filter_nearest;
uniform float blend : hint_range(0.0, 1.0) = 0.0;
varying vec4 v_modulate;
void vertex() {
	v_modulate = COLOR;
}
void fragment() {
	vec4 a = texture(TEXTURE, UV);
	vec4 b = texture(next_tex, UV);
	COLOR = mix(a, b, blend) * v_modulate;
}
"""

const CROSSFADE_ADD_SHADER_CODE := """
shader_type canvas_item;
render_mode blend_add;
uniform sampler2D next_tex : filter_nearest;
uniform float blend : hint_range(0.0, 1.0) = 0.0;
varying vec4 v_modulate;
void vertex() {
	v_modulate = COLOR;
}
void fragment() {
	vec4 a = texture(TEXTURE, UV);
	vec4 b = texture(next_tex, UV);
	COLOR = mix(a, b, blend) * v_modulate;
}
"""

var _stage: Control
var _sun_glow: TextureRect
var _sun_glow_t: float = 0.0

var _crossfade_shader: Shader
var _crossfade_add_shader: Shader

var _anim_sprites: Array[Dictionary] = []
var _clouds: Array[Dictionary] = []
var _birds: Array[Dictionary] = []
var _butterflies: Array[Dictionary] = []
var _leaves: Array[Dictionary] = []
var _loaded_paths: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	resized.connect(_update_stage_transform)
	_build_environment()
	_update_stage_transform()
	call_deferred("_update_stage_transform")


func _update_stage_transform() -> void:
	if not _stage:
		return
	var sz := size
	if sz.x <= 1.0 or sz.y <= 1.0:
		sz = BG_BASE_SIZE
	var s := maxf(sz.x / BG_BASE_SIZE.x, sz.y / BG_BASE_SIZE.y)
	_stage.size = BG_BASE_SIZE
	_stage.scale = Vector2(s, s)
	_stage.position = (sz - BG_BASE_SIZE * s) * 0.5


func set_time_tint(tint: Color) -> void:
	if _stage:
		_stage.modulate = tint


func get_environment_stats() -> Dictionary:
	return {
		"loaded_textures": _loaded_paths.size(),
		"clouds": _clouds.size(),
		"birds": _birds.size(),
		"anim_sprites": _anim_sprites.size(),
		"butterflies": _butterflies.size(),
		"leaves": _leaves.size(),
	}


func _load_tex(rel_path: String) -> Texture2D:
	var full := BASE_DIR + rel_path
	var tex := PamanaUITheme.load_tex(full)
	if tex:
		_loaded_paths[full] = true
	return tex


func _load_seq(prefix_rel: String, count: int) -> Array[Texture2D]:
	var out: Array[Texture2D] = []
	for i in range(1, count + 1):
		var t := _load_tex("%s_%02d.png" % [prefix_rel, i])
		if t:
			out.append(t)
	return out


func _make_rect(parent: Node, tex: Texture2D, pos: Vector2, sz: Vector2, flip_h: bool = false, alpha: float = 1.0) -> TextureRect:
	var tr := TextureRect.new()
	tr.position = pos
	tr.size = sz
	tr.texture = tex
	tr.flip_h = flip_h
	tr.modulate.a = alpha
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	return tr


func _add_anim_sprite(
	parent: Node,
	frames: Array[Texture2D],
	pos: Vector2,
	sz: Vector2,
	fps: float,
	phase: float = 0.0,
	reduced_idx: int = 0,
	flip_h: bool = false,
	alpha: float = 1.0,
	stretch_mode: TextureRect.StretchMode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED,
	smooth_crossfade: bool = true,
	additive: bool = false
) -> TextureRect:
	if frames.is_empty():
		return null
	var n := frames.size()
	var start_idx := clampi(int(floor(phase * float(n))) % n, 0, n - 1)
	var next_idx := (start_idx + 1) % n
	var tr := TextureRect.new()
	tr.position = pos
	tr.size = sz
	tr.texture = frames[start_idx]
	tr.flip_h = flip_h
	tr.modulate.a = alpha
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = stretch_mode
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var mat: ShaderMaterial = null
	if smooth_crossfade and n > 1:
		mat = ShaderMaterial.new()
		mat.shader = _crossfade_add_shader if additive else _crossfade_shader
		mat.set_shader_parameter("next_tex", frames[next_idx])
		mat.set_shader_parameter("blend", 0.0)
		tr.material = mat
	elif additive:
		var cmat := CanvasItemMaterial.new()
		cmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		tr.material = cmat

	parent.add_child(tr)
	_anim_sprites.append({
		"node": tr,
		"frames": frames,
		"fps": fps,
		"elapsed": phase * (float(n) / maxf(fps, 0.05)),
		"idx": start_idx,
		"reduced": clampi(reduced_idx, 0, n - 1),
		"mat": mat,
		"smooth": smooth_crossfade and n > 1,
	})
	return tr


func _build_environment() -> void:
	_crossfade_shader = Shader.new()
	_crossfade_shader.code = CROSSFADE_SHADER_CODE
	_crossfade_add_shader = Shader.new()
	_crossfade_add_shader.code = CROSSFADE_ADD_SHADER_CODE

	# Sky safety fill behind stage
	var sky_back := ColorRect.new()
	sky_back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sky_back.color = Color("#4d9de0")
	sky_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sky_back)

	_stage = Control.new()
	_stage.size = BG_BASE_SIZE
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)

	# 0. Clean static landscape foundation (1672x941 lossless Stage 02 with intact farmhouse)
	var bg_tex := _load_tex("foundation/clean_landscape_foundation.png")
	var bg := _make_rect(_stage, bg_tex, Vector2.ZERO, BG_BASE_SIZE)
	bg.stretch_mode = TextureRect.STRETCH_SCALE

	# Gradual dawn illumination pulse over sunrise horizon (15s breathing period)
	_build_sun_glow()

	# 1. Stage 03 slowly drifting clouds across sky dome
	_build_clouds()

	# 2. Mountain ridge occlusion mask so clouds glide cleanly behind distant peaks
	var mtn := _make_rect(_stage, _load_tex("foundation/mountain_ridge_mask.png"), Vector2.ZERO, BG_BASE_SIZE)
	mtn.stretch_mode = TextureRect.STRETCH_SCALE

	# 3. Stage 04 calm flying birds with off-screen rest intervals
	_build_birds()

	# 4. Stage 06A behind-roof coconut palms (gentle 9.7s - 10.9s sway behind farmhouse roof)
	_build_back_palms()

	# 5. Completely stationary nipa farmhouse occlusion mask (curtain intact, zero distraction)
	var house := _make_rect(_stage, _load_tex("foundation/farmhouse_occlusion.png"), Vector2.ZERO, BG_BASE_SIZE)
	house.stretch_mode = TextureRect.STRETCH_SCALE

	# 6. Farmhouse-side banana plant & flowering hibiscus (ghosted round tree overlay removed)
	_build_midground_foliage()

	# 7. Stage 09 calm water ripples & golden sunrise reflection shimmer
	_build_water_effects()

	# 8. Stage 05 subtle swaying green & golden rice terraces (6.6s - 7.6s gentle waves)
	_build_rice_fields()

	# 9. Stage 06A foreground right tall coconut palm (11.5s gentle sway)
	_build_front_palm()

	# 10. Stage 08A calm foreground vegetation (banana, hibiscus, daisies, tall grass, cordyline)
	_build_foreground_vegetation()

	# 11. Original stationary top-left overhanging tree from Stage 02 (no animated canopy overlay)
	_build_static_left_tree()

	# 12. Calm monarch butterfly & sparse left-canopy drifting leaves (well clear of centered UI)
	_build_butterflies_and_leaves()


func _build_sun_glow() -> void:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(1.0, 0.88, 0.56, 0.24),
		Color(1.0, 0.72, 0.36, 0.08),
		Color(1.0, 0.65, 0.30, 0.0),
	])
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.width = 128
	gtex.height = 128
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)

	_sun_glow = TextureRect.new()
	_sun_glow.position = Vector2(56, 54)
	_sun_glow.size = Vector2(164, 164)
	_sun_glow.texture = gtex
	_sun_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_sun_glow.material = mat
	_sun_glow.modulate.a = 0.30
	_stage.add_child(_sun_glow)


func _build_clouds() -> void:
	var c_small := _load_tex("clouds/cloud_small_left.png")
	var c_tall := _load_tex("clouds/cloud_tall_right.png")
	var c_wide := _load_tex("clouds/cloud_wide_center.png")
	var c_wisp := _load_tex("clouds/cloud_horizon_wisps.png")

	# Serene dawn cloud drift (roughly 45-90s crossing sky layers behind mountains)
	var specs := [
		{"tex": c_wisp,  "pos": Vector2(290, 92), "size": Vector2(160, 16), "speed": 3.8, "alpha": 0.74},
		{"tex": c_small, "pos": Vector2(262, 54), "size": Vector2(104, 34), "speed": 5.2, "alpha": 0.88},
		{"tex": c_tall,  "pos": Vector2(408, 12), "size": Vector2(142, 52), "speed": 6.0, "alpha": 0.92},
		{"tex": c_wide,  "pos": Vector2(144, 6),  "size": Vector2(118, 28), "speed": 6.8, "alpha": 0.60},
		{"tex": c_small, "pos": Vector2(548, 26), "size": Vector2(96, 30),  "speed": 4.6, "alpha": 0.78},
	]
	for s: Dictionary in specs:
		var node := _make_rect(_stage, s["tex"] as Texture2D, s["pos"] as Vector2, s["size"] as Vector2, false, float(s["alpha"]))
		_clouds.append({"node": node, "speed": float(s["speed"]), "base_y": (s["pos"] as Vector2).y})


func _build_birds() -> void:
	var sw_small := _load_seq("birds/swallow_small", 6)
	var sp_seq := _load_seq("birds/sparrow", 6)
	var sw_a := _load_seq("birds/swallow_a", 6)

	# Calm distant dawn flock + single valley glider, with natural rest intervals off-screen
	var specs := [
		{"seq": sw_small, "x": 388.0, "y": 48.0, "size": Vector2(17, 15), "vx": 7.8,  "fps": 4.8, "phase": 0.00, "amp": 1.4, "freq": 0.90, "rest": Vector2(6.0, 12.0)},
		{"seq": sw_small, "x": 406.0, "y": 42.0, "size": Vector2(19, 17), "vx": 8.4,  "fps": 5.0, "phase": 0.32, "amp": 1.6, "freq": 0.85, "rest": Vector2(7.0, 13.0)},
		{"seq": sp_seq,   "x": 424.0, "y": 51.0, "size": Vector2(16, 14), "vx": 8.0,  "fps": 5.4, "phase": 0.58, "amp": 1.4, "freq": 1.05, "rest": Vector2(6.5, 13.5)},
		{"seq": sw_small, "x": 440.0, "y": 45.0, "size": Vector2(17, 15), "vx": 8.2,  "fps": 4.9, "phase": 0.81, "amp": 1.5, "freq": 0.95, "rest": Vector2(7.5, 14.0)},
		{"seq": sw_a,     "x": 146.0, "y": 84.0, "size": Vector2(22, 19), "vx": 11.2, "fps": 5.6, "phase": 0.17, "amp": 2.0, "freq": 1.00, "rest": Vector2(9.0, 16.0)},
	]
	for sp: Dictionary in specs:
		var frames := sp["seq"] as Array[Texture2D]
		var tr := _add_anim_sprite(
			_stage,
			frames,
			Vector2(float(sp["x"]), float(sp["y"])),
			sp["size"] as Vector2,
			float(sp["fps"]),
			float(sp["phase"]),
			2,
			false,
			1.0,
			TextureRect.STRETCH_KEEP_ASPECT_CENTERED,
			false
		)
		if tr:
			_birds.append({
				"node": tr,
				"x": float(sp["x"]),
				"base_y": float(sp["y"]),
				"vx": float(sp["vx"]),
				"amp": float(sp["amp"]),
				"freq": float(sp["freq"]),
				"t": float(sp["phase"]) * 4.0,
				"cooldown": 0.0,
				"rest_range": sp["rest"] as Vector2,
			})


func _build_back_palms() -> void:
	var slender := _load_tex("palms/palm_trunk_slender.png")
	var tall := _load_tex("palms/palm_trunk_tall.png")
	var crown_sm := _load_seq("palms/palm_crown_small", 6)
	var crown_lg := _load_seq("palms/palm_crown_large", 6)
	var coco_sm := _load_tex("palms/palm_coconuts_small.png")
	var coco_lg := _load_tex("palms/palm_coconuts_large.png")

	# BackPalmLeft: ~9.7s gentle cycle (0.62 fps + smooth crossfade)
	_make_rect(_stage, slender, Vector2(432, 130), Vector2(22, 94))
	_add_anim_sprite(_stage, crown_sm, Vector2(396, 86), Vector2(98, 86), 0.62, 0.12, 0)
	_make_rect(_stage, coco_sm, Vector2(432, 128), Vector2(22, 18))

	# BackPalmRight: ~10.9s gentle cycle (0.55 fps + smooth crossfade)
	_make_rect(_stage, tall, Vector2(478, 96), Vector2(38, 122))
	_add_anim_sprite(_stage, crown_lg, Vector2(458, 56), Vector2(96, 86), 0.55, 0.54, 0)
	_make_rect(_stage, coco_lg, Vector2(494, 94), Vector2(24, 20))


func _build_midground_foliage() -> void:
	# Farmhouse-side Banana Plant (~8.3s gentle cycle) & Hibiscus (~7.7s gentle cycle)
	# (Semi-transparent midground round-tree overlay intentionally removed to prevent ghosting)
	var banana_seq := _load_seq("vegetation/banana", 6)
	_add_anim_sprite(_stage, banana_seq, Vector2(368, 148), Vector2(84, 86), 0.72, 0.25, 0)

	var hib_seq := _load_seq("vegetation/hibiscus", 6)
	_add_anim_sprite(_stage, hib_seq, Vector2(405, 212), Vector2(42, 40), 0.78, 0.62, 0)


func _build_water_effects() -> void:
	var sun_refl := _load_seq("effects/sun_reflection", 8)
	var ripple := _load_seq("effects/water_ripple", 8)

	# Gentle morning sunlight shimmer column over flooded left rice paddy (~7.3s cycle)
	_add_anim_sprite(_stage, sun_refl, Vector2(96, 266), Vector2(54, 48), 1.10, 0.0, 3, false, 0.34, TextureRect.STRETCH_KEEP_ASPECT_CENTERED, true, true)

	# Calm slow ripples across flooded paddy beds (~7.1s - 8.4s cycles)
	var rip_specs := [
		{"pos": Vector2(56, 274),  "size": Vector2(68, 20), "fps": 0.95, "phase": 0.10, "alpha": 0.36},
		{"pos": Vector2(142, 286), "size": Vector2(74, 22), "fps": 1.05, "phase": 0.48, "alpha": 0.34},
		{"pos": Vector2(216, 304), "size": Vector2(64, 18), "fps": 1.12, "phase": 0.79, "alpha": 0.32},
	]
	for rs: Dictionary in rip_specs:
		_add_anim_sprite(_stage, ripple, rs["pos"] as Vector2, rs["size"] as Vector2, float(rs["fps"]), float(rs["phase"]), 2, false, float(rs["alpha"]))


func _build_rice_fields() -> void:
	var r_green := _load_seq("rice/rice_green", 8)
	var r_gold := _load_seq("rice/rice_golden", 8)
	var r_cluster := _load_seq("rice/rice_golden_cluster", 8)

	# Subtle slow traveling breeze across green & golden paddy terraces (6.6s - 7.6s cycles)
	var green_specs := [
		{"pos": Vector2(78, 226),  "size": Vector2(46, 34), "fps": 1.05, "phase": 0.00, "alpha": 0.85},
		{"pos": Vector2(126, 228), "size": Vector2(48, 36), "fps": 1.12, "phase": 0.22, "alpha": 0.88},
		{"pos": Vector2(174, 226), "size": Vector2(46, 34), "fps": 1.08, "phase": 0.44, "alpha": 0.85},
	]
	for gs: Dictionary in green_specs:
		_add_anim_sprite(_stage, r_green, gs["pos"] as Vector2, gs["size"] as Vector2, float(gs["fps"]), float(gs["phase"]), 3, false, float(gs["alpha"]))

	var gold_specs := [
		{"seq": r_cluster, "pos": Vector2(184, 250), "size": Vector2(66, 46), "fps": 1.12, "phase": 0.08},
		{"seq": r_cluster, "pos": Vector2(248, 252), "size": Vector2(68, 48), "fps": 1.18, "phase": 0.24},
		{"seq": r_cluster, "pos": Vector2(314, 254), "size": Vector2(70, 50), "fps": 1.15, "phase": 0.42},
		{"seq": r_cluster, "pos": Vector2(380, 252), "size": Vector2(68, 48), "fps": 1.20, "phase": 0.60},
		{"seq": r_cluster, "pos": Vector2(438, 248), "size": Vector2(64, 46), "fps": 1.10, "phase": 0.78},
		{"seq": r_gold,    "pos": Vector2(218, 286), "size": Vector2(44, 34), "fps": 1.14, "phase": 0.30},
		{"seq": r_gold,    "pos": Vector2(288, 290), "size": Vector2(46, 36), "fps": 1.22, "phase": 0.55},
	]
	for gs: Dictionary in gold_specs:
		_add_anim_sprite(_stage, gs["seq"] as Array[Texture2D], gs["pos"] as Vector2, gs["size"] as Vector2, float(gs["fps"]), float(gs["phase"]), 3, false, 0.90)


func _build_front_palm() -> void:
	var tall := _load_tex("palms/palm_trunk_tall.png")
	var crown_lg := _load_seq("palms/palm_crown_large", 6)
	var coco_lg := _load_tex("palms/palm_coconuts_large.png")

	# ~11.5s gentle crown breeze (0.52 fps + smooth crossfade)
	_make_rect(_stage, tall, Vector2(586, 48), Vector2(96, 314), true)
	_add_anim_sprite(_stage, crown_lg, Vector2(512, -26), Vector2(182, 164), 0.52, 0.72, 0)
	_make_rect(_stage, coco_lg, Vector2(592, 42), Vector2(42, 34))


func _build_foreground_vegetation() -> void:
	var banana_seq := _load_seq("vegetation/banana", 6)
	var hib_seq := _load_seq("vegetation/hibiscus", 6)
	var grass_seq := _load_seq("vegetation/tall_grass", 6)
	var cord_seq := _load_seq("vegetation/red_cordyline", 6)

	# Gentle foreground plant movement (~6.7s - 9.1s cycles with smooth crossfades)
	_add_anim_sprite(_stage, banana_seq, Vector2(-18, 174), Vector2(128, 126), 0.68, 0.45, 0)
	_make_rect(_stage, _load_tex("foundation/foreground_daisies_left.png"), Vector2(80, 304), Vector2(60, 56))
	_add_anim_sprite(_stage, hib_seq, Vector2(-10, 260), Vector2(118, 108), 0.74, 0.14, 0)

	var gr_specs := [
		{"pos": Vector2(218, 308), "size": Vector2(58, 52), "fps": 0.82, "phase": 0.12},
		{"pos": Vector2(278, 312), "size": Vector2(60, 48), "fps": 0.90, "phase": 0.44},
		{"pos": Vector2(338, 312), "size": Vector2(56, 46), "fps": 0.85, "phase": 0.76},
	]
	for gs: Dictionary in gr_specs:
		_add_anim_sprite(_stage, grass_seq, gs["pos"] as Vector2, gs["size"] as Vector2, float(gs["fps"]), float(gs["phase"]), 2)

	_add_anim_sprite(_stage, cord_seq, Vector2(538, 262), Vector2(106, 98), 0.66, 0.36, 0)
	_make_rect(_stage, _load_tex("foundation/foreground_daisies_right.png"), Vector2(506, 304), Vector2(134, 56))


func _build_static_left_tree() -> void:
	# Original stationary Stage 02 top-left tree with zero animated canopy overlay
	var tree := _make_rect(_stage, _load_tex("foundation/static_left_tree.png"), Vector2.ZERO, BG_BASE_SIZE)
	tree.stretch_mode = TextureRect.STRETCH_SCALE


func _build_butterflies_and_leaves() -> void:
	var b_seq := _load_seq("effects/butterfly", 6)

	# Single calm Monarch butterfly near bottom-left hibiscus (well clear of centered menu)
	var b1 := _add_anim_sprite(_stage, b_seq, Vector2(84, 278), Vector2(20, 20), 6.0, 0.0, 1, false, 1.0, TextureRect.STRETCH_KEEP_ASPECT_CENTERED, false)
	if b1:
		_butterflies.append({
			"node": b1,
			"origin": Vector2(84.0, 278.0),
			"rx": 11.0,
			"ry": 5.5,
			"speed": 0.55,
			"t": 0.4,
		})

	# Two gentle occasional leaves drifting strictly under the left canopy (x < 205), with calm rest pauses
	var l_green := _load_tex("effects/leaf_green.png")
	var l_gold := _load_tex("effects/leaf_gold.png")
	var leaf_specs := [
		{"tex": l_green, "pos": Vector2(54, 118), "size": Vector2(13, 9), "vx": 3.8, "vy": 3.2, "phase": 0.2, "rest": Vector2(5.0, 9.0)},
		{"tex": l_gold,  "pos": Vector2(118, 92), "size": Vector2(12, 8), "vx": 4.4, "vy": 3.6, "phase": 2.4, "rest": Vector2(6.0, 10.0)},
	]
	for ls: Dictionary in leaf_specs:
		var lr := _make_rect(_stage, ls["tex"] as Texture2D, ls["pos"] as Vector2, ls["size"] as Vector2, false, 0.85)
		lr.pivot_offset = (ls["size"] as Vector2) * 0.5
		_leaves.append({
			"node": lr,
			"pos": ls["pos"] as Vector2,
			"vx": float(ls["vx"]),
			"vy": float(ls["vy"]),
			"t": float(ls["phase"]),
			"cooldown": 0.0,
			"rest_range": ls["rest"] as Vector2,
		})


func _process(delta: float) -> void:
	var reduced := PamanaUITheme._is_reduced_motion()
	if reduced:
		for item: Dictionary in _anim_sprites:
			var tr := item["node"] as TextureRect
			var frames := item["frames"] as Array
			var ridx := int(item["reduced"])
			tr.texture = frames[ridx] as Texture2D
			var mat := item.get("mat") as ShaderMaterial
			if mat:
				mat.set_shader_parameter("next_tex", frames[ridx] as Texture2D)
				mat.set_shader_parameter("blend", 0.0)
		return

	# Gradual 15-second morning sun glow variation
	_sun_glow_t += delta
	if _sun_glow:
		_sun_glow.modulate.a = 0.30 + 0.08 * sin(_sun_glow_t * (TAU / 15.0))

	# Slow serene cloud drift
	for c: Dictionary in _clouds:
		var node := c["node"] as TextureRect
		node.position.x -= float(c["speed"]) * delta
		if node.position.x + node.size.x < -12.0:
			node.position.x = BG_BASE_SIZE.x + 12.0

	# Calm left-to-right bird flight paths with natural off-screen rest intervals
	for b: Dictionary in _birds:
		var node := b["node"] as TextureRect
		var cd := float(b["cooldown"])
		if cd > 0.0:
			b["cooldown"] = cd - delta
			node.visible = false
			continue
		node.visible = true
		b["t"] = float(b["t"]) + delta
		var bx := float(b["x"]) + float(b["vx"]) * delta
		if bx > BG_BASE_SIZE.x + 28.0:
			var rr := b["rest_range"] as Vector2
			b["cooldown"] = randf_range(rr.x, rr.y)
			bx = -node.size.x - 24.0
			node.visible = false
		b["x"] = bx
		node.position.x = bx
		node.position.y = float(b["base_y"]) + sin(float(b["t"]) * float(b["freq"])) * float(b["amp"])

	# Gentle slow figure-8 butterfly hovering
	for bf: Dictionary in _butterflies:
		var node := bf["node"] as TextureRect
		bf["t"] = float(bf["t"]) + delta * float(bf["speed"])
		var t := float(bf["t"])
		var orig := bf["origin"] as Vector2
		var nx := orig.x + sin(t) * float(bf["rx"])
		var ny := orig.y + sin(t * 2.0) * float(bf["ry"]) * 0.65
		node.position = Vector2(nx, ny)
		node.flip_h = cos(t) < 0.0

	# Sparse slow left-canopy leaves with off-screen rest pauses (kept left of centered panel x=239)
	for lf: Dictionary in _leaves:
		var node := lf["node"] as TextureRect
		var cd := float(lf["cooldown"])
		if cd > 0.0:
			lf["cooldown"] = cd - delta
			node.visible = false
			continue
		node.visible = true
		lf["t"] = float(lf["t"]) + delta
		var t := float(lf["t"])
		var p := (lf["pos"] as Vector2) + Vector2((float(lf["vx"]) + sin(t * 0.9) * 2.2) * delta, float(lf["vy"]) * delta)
		if p.y > 292.0 or p.x > 205.0:
			var rr := lf["rest_range"] as Vector2
			lf["cooldown"] = randf_range(rr.x, rr.y)
			p = Vector2(randf_range(28.0, 130.0), randf_range(52.0, 108.0))
			node.visible = false
		lf["pos"] = p
		node.position = p
		node.rotation = sin(t * 0.85) * 0.28
		var edge_fade := minf((p.y - 44.0) / 36.0, minf((292.0 - p.y) / 48.0, (205.0 - p.x) / 32.0))
		node.modulate.a = clampf(edge_fade, 0.0, 0.85)

	# Frame advancement & 60 FPS crossfade blending for environmental animated sprites
	for item: Dictionary in _anim_sprites:
		var fps := float(item["fps"])
		var frames := item["frames"] as Array
		var n := frames.size()
		if n <= 1 or fps <= 0.0:
			continue
		var elapsed := float(item["elapsed"]) + delta
		item["elapsed"] = elapsed
		var cycle_pos: float = fmod(elapsed * fps, float(n))
		var floored: float = floor(cycle_pos)
		var idx_a := int(floored) % n
		var idx_b := (idx_a + 1) % n
		var frac: float = cycle_pos - floored
		var mat := item.get("mat") as ShaderMaterial
		if idx_a != int(item["idx"]):
			item["idx"] = idx_a
			(item["node"] as TextureRect).texture = frames[idx_a] as Texture2D
			if mat:
				mat.set_shader_parameter("next_tex", frames[idx_b] as Texture2D)
		if mat:
			var b_val := smoothstep(0.12, 0.88, frac)
			mat.set_shader_parameter("blend", b_val)
