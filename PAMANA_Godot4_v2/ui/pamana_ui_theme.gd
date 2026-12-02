extends RefCounted
class_name PamanaUITheme
## PAMANA: Fields of Promise — Heritage & Harvest Global UI Theme & Widget Factory
## Maps C01 Core Kit, C02 UI Motion, and C03 Modular Native Components into crisp Godot 4 controls.

const C01_DIR := "res://art/ui/c01_core/"
const C02_DIR := "res://art/ui/c02_motion/"
const C03_DIR := "res://art/ui/c03_modular/"

const COLOR_CREAM := Color("#f8f0da")
const COLOR_PARCHMENT := Color("#f3e6c8")
const COLOR_INK := Color("#2a1a10")
const COLOR_MUTED_INK := Color("#5b4129")
const COLOR_GOLD := Color("#ffe27a")
const COLOR_AMBER := Color("#d89a3c")
const COLOR_FOREST := Color("#162920")
const COLOR_SAGE := Color("#4f7a48")
const COLOR_CRIMSON := Color("#9b2f2f")
const COLOR_SCRIM := Color(0.05, 0.09, 0.07, 0.72)

static var _tex_cache: Dictionary = {}
static var _scaled_cache: Dictionary = {}
static var _global_theme: Theme = null


static func load_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var t := load(path) as Texture2D
	_tex_cache[path] = t
	return t


static func load_scaled_tex(path: String, scale_factor: float) -> Texture2D:
	var key := "%s@%.3f" % [path, scale_factor]
	if _scaled_cache.has(key):
		return _scaled_cache[key] as Texture2D
	var base := load_tex(path)
	if not base:
		return null
	if absf(scale_factor - 1.0) < 0.02:
		_scaled_cache[key] = base
		return base
	var img := base.get_image()
	if not img or img.is_empty():
		_scaled_cache[key] = base
		return base
	var nw := maxi(4, int(round(float(img.get_width()) * scale_factor)))
	var nh := maxi(4, int(round(float(img.get_height()) * scale_factor)))
	var copy := img.duplicate() as Image
	copy.resize(nw, nh, Image.INTERPOLATE_LANCZOS)
	var out := ImageTexture.create_from_image(copy)
	_scaled_cache[key] = out
	return out


static func get_icon(icon_name: String) -> Texture2D:
	return load_tex("%sPAMANA_C01_icon_%s.png" % [C01_DIR, icon_name])


static func make_9slice(tex: Texture2D, ml: int, mr: int, mt: int, mb: int, pl: int = 8, pr: int = 8, pt: int = 4, pb: int = 4) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = ml
	sb.texture_margin_right = mr
	sb.texture_margin_top = mt
	sb.texture_margin_bottom = mb
	sb.content_margin_left = pl
	sb.content_margin_right = pr
	sb.content_margin_top = pt
	sb.content_margin_bottom = pb
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	return sb


static func make_panel_style(family: String = "timber") -> StyleBox:
	match family:
		"ornate":
			var tex := load_scaled_tex(C01_DIR + "PAMANA_C01_panel_family_1.png", 0.30)
			if tex:
				return make_9slice(tex, 18, 18, 22, 18, 18, 18, 24, 16)
		"timber":
			var tex := load_scaled_tex(C01_DIR + "PAMANA_C01_panel_family_2.png", 0.30)
			if tex:
				return make_9slice(tex, 14, 14, 14, 14, 10, 10, 8, 8)
		"forest":
			var tex := load_scaled_tex(C01_DIR + "PAMANA_C01_panel_family_3.png", 0.30)
			if tex:
				return make_9slice(tex, 14, 14, 14, 14, 10, 10, 8, 8)
		"nested":
			var tex := load_scaled_tex(C03_DIR + "PAMANA_C03_nested_content_panel.png", 0.34)
			if tex:
				return make_9slice(tex, 10, 10, 10, 10, 8, 8, 6, 6)
		"info":
			var tex := load_scaled_tex(C03_DIR + "PAMANA_C03_compact_information_panel.png", 0.34)
			if tex:
				return make_9slice(tex, 12, 12, 14, 10, 8, 8, 6, 6)
		"tooltip":
			var tex := load_scaled_tex(C03_DIR + "PAMANA_C03_tooltip_frame.png", 0.34)
			if tex:
				return make_9slice(tex, 12, 12, 14, 10, 8, 8, 6, 6)
		"prompt":
			var tex := load_scaled_tex(C03_DIR + "PAMANA_C03_prompt_frame.png", 0.34)
			if tex:
				return make_9slice(tex, 10, 10, 6, 8, 8, 8, 4, 5)
		"parchment":
			var sb := StyleBoxFlat.new()
			sb.bg_color = COLOR_PARCHMENT
			sb.border_color = COLOR_INK
			sb.set_border_width_all(2)
			sb.set_corner_radius_all(3)
			sb.content_margin_left = 10
			sb.content_margin_right = 10
			sb.content_margin_top = 8
			sb.content_margin_bottom = 8
			return sb
	return RusticUITheme.make_parchment_panel()


static func _button_region_pair(variant: String) -> Dictionary:
	# Grid confirmed via PAMANA_C01_02_Buttons_Panels.png
	match variant:
		"secondary":
			return {"normal": "02", "hover": "05", "pressed": "08", "focus": "11", "disabled": "14", "selected": "17", "font": COLOR_CREAM}
		"minimal":
			return {"normal": "03", "hover": "06", "pressed": "09", "focus": "12", "disabled": "15", "selected": "18", "font": COLOR_CREAM}
		_:
			return {"normal": "01", "hover": "04", "pressed": "07", "focus": "10", "disabled": "13", "selected": "16", "font": COLOR_CREAM}


static func style_button(btn: Button, variant: String = "primary", min_size: Vector2 = Vector2(96, 26), icon_name: String = "") -> void:
	if not btn:
		return
	var map := _button_region_pair(variant)
	var scale_f := 0.30
	var s_norm := load_scaled_tex("%sPAMANA_C01_button_family_region_%s.png" % [C01_DIR, map["normal"]], scale_f)
	var s_hov := load_scaled_tex("%sPAMANA_C01_button_family_region_%s.png" % [C01_DIR, map["hover"]], scale_f)
	var s_prs := load_scaled_tex("%sPAMANA_C01_button_family_region_%s.png" % [C01_DIR, map["pressed"]], scale_f)
	var s_foc := load_scaled_tex("%sPAMANA_C01_button_family_region_%s.png" % [C01_DIR, map["focus"]], scale_f)
	var s_dis := load_scaled_tex("%sPAMANA_C01_button_family_region_%s.png" % [C01_DIR, map["disabled"]], scale_f)
	if s_norm:
		btn.add_theme_stylebox_override("normal", make_9slice(s_norm, 12, 12, 6, 6, 8, 8, 3, 4))
	if s_hov:
		btn.add_theme_stylebox_override("hover", make_9slice(s_hov, 12, 12, 6, 6, 8, 8, 3, 4))
	if s_prs:
		btn.add_theme_stylebox_override("pressed", make_9slice(s_prs, 12, 12, 6, 6, 8, 8, 4, 3))
	if s_foc:
		btn.add_theme_stylebox_override("focus", make_9slice(s_foc, 12, 12, 6, 6, 8, 8, 3, 4))
	if s_dis:
		btn.add_theme_stylebox_override("disabled", make_9slice(s_dis, 12, 12, 6, 6, 8, 8, 3, 4))
	btn.add_theme_color_override("font_color", map["font"] as Color)
	btn.add_theme_color_override("font_hover_color", COLOR_GOLD)
	btn.add_theme_color_override("font_focus_color", COLOR_GOLD)
	btn.add_theme_color_override("font_pressed_color", COLOR_GOLD)
	btn.add_theme_color_override("font_disabled_color", Color("#9a9588"))
	btn.add_theme_color_override("font_outline_color", Color("#172318"))
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_font_size_override("font_size", 9)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if min_size != Vector2.ZERO:
		btn.custom_minimum_size = min_size
	if not icon_name.is_empty():
		var ic := get_icon(icon_name)
		if ic:
			btn.icon = ic
			btn.expand_icon = true
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT


static func style_tab_button(btn: Button, selected: bool = false) -> void:
	if not btn:
		return
	var norm := load_scaled_tex(C03_DIR + ("PAMANA_C03_tab_selected.png" if selected else "PAMANA_C03_tab_secondary.png"), 0.34)
	var hov := load_scaled_tex(C03_DIR + ("PAMANA_C03_tab_selected.png" if selected else "PAMANA_C03_tab_hover.png"), 0.34)
	var prs := load_scaled_tex(C03_DIR + "PAMANA_C03_tab_selected.png", 0.34)
	var dis := load_scaled_tex(C03_DIR + "PAMANA_C03_tab_disabled.png", 0.34)
	if norm:
		btn.add_theme_stylebox_override("normal", make_9slice(norm, 12, 12, 8, 4, 8, 8, 3, 3))
	if hov:
		btn.add_theme_stylebox_override("hover", make_9slice(hov, 12, 12, 8, 4, 8, 8, 3, 3))
	if prs:
		btn.add_theme_stylebox_override("pressed", make_9slice(prs, 12, 12, 8, 4, 8, 8, 3, 3))
	if dis:
		btn.add_theme_stylebox_override("disabled", make_9slice(dis, 12, 12, 8, 4, 8, 8, 3, 3))
	btn.add_theme_color_override("font_color", COLOR_GOLD if selected else COLOR_CREAM)
	btn.add_theme_color_override("font_hover_color", COLOR_GOLD)
	btn.add_theme_color_override("font_outline_color", Color("#1b130c"))
	btn.add_theme_constant_override("outline_size", 2)
	btn.add_theme_font_size_override("font_size", 8)
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	btn.custom_minimum_size = Vector2(72, 24)


static func style_line_edit(le: LineEdit, invalid: bool = false) -> void:
	if not le:
		return
	var norm := load_scaled_tex(C03_DIR + ("PAMANA_C03_input_error.png" if invalid else "PAMANA_C03_input_normal.png"), 0.36)
	var foc := load_scaled_tex(C03_DIR + ("PAMANA_C03_input_error.png" if invalid else "PAMANA_C03_input_focus.png"), 0.36)
	var ro := load_scaled_tex(C03_DIR + "PAMANA_C03_input_disabled.png", 0.36)
	if norm:
		le.add_theme_stylebox_override("normal", make_9slice(norm, 8, 8, 6, 6, 8, 8, 3, 3))
	if foc:
		le.add_theme_stylebox_override("focus", make_9slice(foc, 8, 8, 6, 6, 8, 8, 3, 3))
	if ro:
		le.add_theme_stylebox_override("read_only", make_9slice(ro, 8, 8, 6, 6, 8, 8, 3, 3))
	le.add_theme_color_override("font_color", Color("#2a190d"))
	le.add_theme_color_override("font_placeholder_color", Color("#7b6248"))
	le.add_theme_color_override("caret_color", Color("#2a190d"))
	le.add_theme_font_size_override("font_size", 9)
	le.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func style_progress_bar(bar: ProgressBar, kind: String = "xp") -> void:
	if not bar:
		return
	var track := load_scaled_tex(C03_DIR + "PAMANA_C03_meter_track.png", 0.32)
	var fill := load_scaled_tex(C03_DIR + ("PAMANA_C03_meter_fill_objective.png" if kind == "objective" else "PAMANA_C03_meter_fill_xp.png"), 0.32)
	if track:
		bar.add_theme_stylebox_override("background", make_9slice(track, 6, 6, 4, 4, 2, 2, 2, 2))
	if fill:
		bar.add_theme_stylebox_override("fill", make_9slice(fill, 4, 4, 3, 3, 0, 0, 0, 0))
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(96, 12)
	bar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func style_slider(sl: HSlider) -> void:
	if not sl:
		return
	var rail := load_scaled_tex(C03_DIR + "PAMANA_C03_meter_track.png", 0.28)
	var fill := load_scaled_tex(C03_DIR + "PAMANA_C03_slider_fill_green.png", 0.22)
	var g_norm := load_scaled_tex(C03_DIR + "PAMANA_C03_slider_knob.png", 0.18)
	var g_hov := load_scaled_tex(C03_DIR + "PAMANA_C03_slider_handle_hover.png", 0.19)
	var g_dis := load_scaled_tex(C03_DIR + "PAMANA_C03_slider_handle_disabled.png", 0.19)
	if rail:
		sl.add_theme_stylebox_override("slider", make_9slice(rail, 6, 6, 4, 4, 0, 0, 0, 0))
	if fill:
		sl.add_theme_stylebox_override("grabber_area", make_9slice(fill, 5, 5, 3, 3, 0, 0, 0, 0))
		sl.add_theme_stylebox_override("grabber_area_highlight", make_9slice(fill, 5, 5, 3, 3, 0, 0, 0, 0))
	if g_norm:
		sl.add_theme_icon_override("grabber", g_norm)
	if g_hov:
		sl.add_theme_icon_override("grabber_highlight", g_hov)
	if g_dis:
		sl.add_theme_icon_override("grabber_disabled", g_dis)
	sl.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func style_checkbox(cb: CheckBox) -> void:
	if not cb:
		return
	var u := load_scaled_tex(C03_DIR + "PAMANA_C03_checkbox_unchecked.png", 0.22)
	var c := load_scaled_tex(C03_DIR + "PAMANA_C03_checkbox_checked.png", 0.22)
	var d := load_scaled_tex(C03_DIR + "PAMANA_C03_checkbox_disabled.png", 0.22)
	if u: cb.add_theme_icon_override("unchecked", u)
	if c: cb.add_theme_icon_override("checked", c)
	if d:
		cb.add_theme_icon_override("unchecked_disabled", d)
		cb.add_theme_icon_override("checked_disabled", d)
	cb.add_theme_color_override("font_color", COLOR_INK)
	cb.add_theme_color_override("font_hover_color", Color("#162920"))
	cb.add_theme_font_size_override("font_size", 9)
	cb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func style_toggle_button(cb: CheckButton) -> void:
	if not cb:
		return
	var on_t := load_scaled_tex(C03_DIR + "PAMANA_C03_toggle_on.png", 0.24)
	var off_t := load_scaled_tex(C03_DIR + "PAMANA_C03_toggle_off.png", 0.24)
	if on_t: cb.add_theme_icon_override("checked", on_t)
	if off_t:
		cb.add_theme_icon_override("unchecked", off_t)
		cb.add_theme_icon_override("checked_disabled", off_t)
		cb.add_theme_icon_override("unchecked_disabled", off_t)
	cb.add_theme_color_override("font_color", COLOR_INK)
	cb.add_theme_font_size_override("font_size", 9)
	cb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


static func get_slot_texture(state: String) -> Texture2D:
	var mapped := "empty" if state == "normal" else state
	return load_scaled_tex("%sPAMANA_C03_slot_%s.png" % [C03_DIR, mapped], 0.34)


static func get_global_theme() -> Theme:
	if _global_theme:
		return _global_theme
	var t := Theme.new()
	t.default_font_size = 9
	var sb_p := make_panel_style("timber")
	t.set_stylebox("panel", "PanelContainer", sb_p)
	t.set_color("font_color", "Label", COLOR_CREAM)
	var m_track := load_scaled_tex(C03_DIR + "PAMANA_C03_meter_track.png", 0.32)
	var m_fill := load_scaled_tex(C03_DIR + "PAMANA_C03_meter_fill_xp.png", 0.32)
	if m_track:
		t.set_stylebox("background", "ProgressBar", make_9slice(m_track, 6, 6, 4, 4, 2, 2, 2, 2))
	if m_fill:
		t.set_stylebox("fill", "ProgressBar", make_9slice(m_fill, 4, 4, 3, 3, 0, 0, 0, 0))
	_global_theme = t
	return t


static func wire_button_motion(btn: Button, click_sfx: String = "click") -> void:
	if not btn or btn.has_meta("motion_wired"):
		return
	btn.set_meta("motion_wired", true)
	btn.mouse_entered.connect(func():
		if not _is_reduced_motion():
			btn.modulate = Color(1.06, 1.05, 1.02, 1.0)
		play_sfx("hover")
	)
	btn.mouse_exited.connect(func():
		btn.modulate = Color.WHITE
	)
	if not click_sfx.is_empty():
		btn.pressed.connect(func():
			play_sfx(click_sfx)
		)


static func play_sfx(sfx_name: String) -> void:
	var ml := Engine.get_main_loop() as SceneTree
	var sfx := ml.root.get_node_or_null("UISfx") if ml else null
	if sfx and sfx.has_method("play"):
		sfx.call("play", sfx_name)


static func attach_focus_corners(ctrl: Control, compact: bool = true) -> Control:
	if not ctrl:
		return null
	var existing := ctrl.get_node_or_null("FocusCornersOverlay") as Control
	if existing:
		return existing
	var overlay := Control.new()
	overlay.name = "FocusCornersOverlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.visible = false
	ctrl.add_child(overlay)

	var tex := load_scaled_tex(C02_DIR + ("PAMANA_C02_bracket_corner.png" if compact else "PAMANA_C02_focus_corner.png"), 0.16)
	if tex:
		var csize := Vector2(10, 10) if compact else Vector2(14, 14)
		var anchors_specs := [
			[Control.PRESET_TOP_LEFT, Vector2(-3, -3), false, false],
			[Control.PRESET_TOP_RIGHT, Vector2(-csize.x + 3, -3), true, false],
			[Control.PRESET_BOTTOM_LEFT, Vector2(-3, -csize.y + 3), false, true],
			[Control.PRESET_BOTTOM_RIGHT, Vector2(-csize.x + 3, -csize.y + 3), true, true],
		]
		for sp: Array in anchors_specs:
			var r := TextureRect.new()
			r.set_anchors_preset(int(sp[0]) as Control.LayoutPreset)
			r.offset_left = (sp[1] as Vector2).x
			r.offset_top = (sp[1] as Vector2).y
			r.offset_right = r.offset_left + csize.x
			r.offset_bottom = r.offset_top + csize.y
			r.texture = tex
			r.flip_h = bool(sp[2])
			r.flip_v = bool(sp[3])
			r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			overlay.add_child(r)

	ctrl.focus_entered.connect(func(): overlay.visible = true)
	ctrl.focus_exited.connect(func(): overlay.visible = false)
	ctrl.mouse_entered.connect(func(): overlay.visible = true)
	ctrl.mouse_exited.connect(func():
		if not ctrl.has_focus():
			overlay.visible = false
	)
	return overlay


static var _tooltip_font_regular: Font = null


static func _get_tooltip_font_regular() -> Font:
	if _tooltip_font_regular != null:
		return _tooltip_font_regular
	var fb := FontFile.new()
	if fb.load_dynamic_font("res://art/fonts/heritage_serif_peso_fallback.ttf") != OK:
		fb = null
	var f := FontFile.new()
	if f.load_dynamic_font("res://art/fonts/heritage_serif_regular.ttf") == OK:
		if fb != null:
			f.fallbacks = [fb]
		_tooltip_font_regular = f
		return _tooltip_font_regular
	return ThemeDB.fallback_font


static func _make_heritage_tooltip_style() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.065, 0.145, 0.095, 0.96)
	sb.border_color = Color(0.83, 0.65, 0.28, 0.96)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.corner_radius_top_left = 4
	sb.corner_radius_top_right = 4
	sb.corner_radius_bottom_left = 4
	sb.corner_radius_bottom_right = 4
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	sb.shadow_color = Color(0.02, 0.01, 0.005, 0.62)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	return sb


static func make_tooltip_popup(parent: Control) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.name = "StyledTooltip"
	pc.visible = false
	pc.z_index = 95
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.custom_minimum_size = Vector2(180, 44)
	pc.size = Vector2(180, 44)
	pc.add_theme_stylebox_override("panel", _make_heritage_tooltip_style())
	parent.add_child(pc)

	# Plain Control child prevents PanelContainer from inflating vertically on pre-layout autowrap Labels
	var content := Control.new()
	content.name = "TipContent"
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(content)

	var font_bold := _get_prompt_font_bold()
	var font_reg := _get_tooltip_font_regular()

	var t_lbl := Label.new()
	t_lbl.name = "TipTitle"
	t_lbl.position = Vector2(0, 0)
	t_lbl.size = Vector2(162, 13)
	if font_bold != null:
		t_lbl.add_theme_font_override("font", font_bold)
	t_lbl.add_theme_font_size_override("font_size", 9)
	t_lbl.add_theme_color_override("font_color", Color("#ffe896"))
	t_lbl.add_theme_color_override("font_outline_color", Color("#121f16"))
	t_lbl.add_theme_constant_override("outline_size", 1)
	t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(t_lbl)

	var rule := ColorRect.new()
	rule.name = "TipRule"
	rule.position = Vector2(0, 14)
	rule.size = Vector2(162, 1)
	rule.color = Color(0.83, 0.65, 0.28, 0.48)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(rule)

	var b_lbl := Label.new()
	b_lbl.name = "TipBody"
	b_lbl.position = Vector2(0, 17)
	b_lbl.size = Vector2(162, 22)
	b_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if font_reg != null:
		b_lbl.add_theme_font_override("font", font_reg)
	b_lbl.add_theme_font_size_override("font_size", 8)
	b_lbl.add_theme_constant_override("line_spacing", 1)
	b_lbl.add_theme_color_override("font_color", Color("#faf2dc"))
	b_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(b_lbl)

	return pc


static func show_styled_tooltip(tip: PanelContainer, title_txt: String, body_txt: String, anchor_pos: Vector2) -> void:
	if not tip:
		return
	var tl := tip.find_child("TipTitle", true, false) as Label
	var rl := tip.find_child("TipRule", true, false) as Control
	var bl := tip.find_child("TipBody", true, false) as Label
	var has_body := not body_txt.strip_edges().is_empty()

	var target_w := 184.0
	if title_txt.length() > 26 or body_txt.length() > 56:
		target_w = 208.0
	var inner_w := target_w - 18.0

	# Measure exact wrapped lines using the active font metrics
	var est_lines := 0
	if has_body:
		var body_font: Font = bl.get_theme_font("font") if bl else _get_tooltip_font_regular()
		var body_sz: int = bl.get_theme_font_size("font_size") if bl else 8
		for para: String in body_txt.split("\n"):
			var p := para.strip_edges()
			if p.is_empty():
				est_lines += 1
				continue
			var line_w := 0.0
			var lines_in_para := 1
			for word: String in p.split(" "):
				var ww := body_font.get_string_size(word + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, body_sz).x if body_font else float(word.length() + 1) * 4.5
				if line_w > 0.0 and line_w + ww > inner_w:
					lines_in_para += 1
					line_w = ww
				else:
					line_w += ww
			est_lines += lines_in_para

	var body_h := float(est_lines) * 11.5 + 2.0
	var content_h := (18.0 + body_h) if has_body else 14.0
	var fit_h := content_h + 12.0

	if tl:
		tl.text = title_txt
		tl.position = Vector2(0, 0)
		tl.size = Vector2(inner_w, 13)
	if rl:
		rl.visible = has_body
		rl.position = Vector2(0, 14)
		rl.size = Vector2(inner_w, 1)
	if bl:
		bl.text = body_txt
		bl.visible = has_body
		bl.position = Vector2(0, 17)
		bl.size = Vector2(inner_w, body_h)

	tip.custom_minimum_size = Vector2(target_w, fit_h)
	tip.size = Vector2(target_w, fit_h)

	# Anchor bottom edge consistently above the target slot regardless of 1-line vs 3-line height
	var adj_y := anchor_pos.y + (48.0 - fit_h)
	var x := clampf(anchor_pos.x, 8.0, 632.0 - tip.size.x)
	var y := clampf(adj_y, 8.0, 352.0 - tip.size.y)
	tip.position = Vector2(x, y)
	tip.visible = true


static var _prompt_font_bold: Font = null


static func _get_prompt_font_bold() -> Font:
	if _prompt_font_bold != null:
		return _prompt_font_bold
	var fb := FontFile.new()
	if fb.load_dynamic_font("res://art/fonts/heritage_serif_peso_fallback.ttf") != OK:
		fb = null
	var f := FontFile.new()
	if f.load_dynamic_font("res://art/fonts/heritage_serif_bold.ttf") == OK:
		if fb != null:
			f.fallbacks = [fb]
		_prompt_font_bold = f
		return _prompt_font_bold
	return ThemeDB.fallback_font


static func attach_prompt_decor_to_label(prompt_lbl: Label) -> void:
	## Layers a sleek, compact PAMANA Heritage Nameplate Pill + integrated antique-gold [E] keycap badge
	## behind an InteractPrompt Label, eliminating redundant double-[E] and oversized pixelated frames.
	if not prompt_lbl or prompt_lbl.has_node("PromptBackdrop"):
		return
	var hf := _get_prompt_font_bold()
	prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if hf != null:
		prompt_lbl.add_theme_font_override("font", hf)
	prompt_lbl.add_theme_font_size_override("font_size", 8)
	prompt_lbl.add_theme_color_override("font_color", Color("#fff6dc"))
	prompt_lbl.add_theme_color_override("font_outline_color", Color("#0f1e14"))
	prompt_lbl.add_theme_constant_override("outline_size", 1)
	prompt_lbl.size.y = 16.0

	var bd := Panel.new()
	bd.name = "PromptBackdrop"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.055, 0.140, 0.092, 0.94)
	sb.border_color = Color("#cfa148")
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 2
	sb.set_corner_radius_all(4)
	sb.shadow_color = Color(0.02, 0.03, 0.02, 0.52)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 1)
	bd.add_theme_stylebox_override("panel", sb)
	bd.show_behind_parent = true
	bd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_lbl.add_child(bd)
	bd.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Extra left room cleanly houses the integrated [E] keycap badge inside the pill
	bd.offset_left = -18
	bd.offset_right = 7
	bd.offset_top = -1
	bd.offset_bottom = 2

	# Subtle thin top antique-gold glint inside the velvet pill
	var glint := ColorRect.new()
	glint.name = "PromptTopGlint"
	glint.color = Color(0.98, 0.88, 0.56, 0.22)
	glint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bd.add_child(glint)
	glint.set_anchors_preset(Control.PRESET_TOP_WIDE)
	glint.offset_left = 4
	glint.offset_right = -4
	glint.offset_top = 1
	glint.offset_bottom = 2

	# Compact integrated antique-gold parchment [E] keycap badge tucked neatly inside left side of pill
	var kc := Panel.new()
	kc.name = "KeycapIcon"
	var ksb := StyleBoxFlat.new()
	ksb.bg_color = Color("#f3da92")
	ksb.border_color = Color("#70471c")
	ksb.border_width_left = 1
	ksb.border_width_right = 1
	ksb.border_width_top = 1
	ksb.border_width_bottom = 2
	ksb.set_corner_radius_all(3)
	kc.add_theme_stylebox_override("panel", ksb)
	kc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bd.add_child(kc)
	kc.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	kc.offset_left = 3
	kc.offset_top = -6
	kc.offset_right = 16
	kc.offset_bottom = 6

	var kl := Label.new()
	kl.text = "E"
	kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if hf != null:
		kl.add_theme_font_override("font", hf)
	kl.add_theme_font_size_override("font_size", 7)
	kl.add_theme_color_override("font_color", Color("#241409"))
	kl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kc.add_child(kl)
	kl.set_anchors_preset(Control.PRESET_FULL_RECT)
	kl.offset_left = 0
	kl.offset_top = -1
	kl.offset_right = 0
	kl.offset_bottom = 0

	if not prompt_lbl.text.is_empty():
		fit_prompt_label(prompt_lbl, prompt_lbl.text, false)


static func fit_prompt_label(prompt_lbl: Label, raw_text: String, recenter_x: bool = true) -> void:
	## Strips redundant leading "[E] " (since the pill already shows the gold [E] badge)
	## and auto-fits the nameplate width snugly to the text while keeping the whole pill centered.
	if not prompt_lbl:
		return
	var clean := raw_text.strip_edges()
	if clean.begins_with("[E] "):
		clean = clean.substr(4).strip_edges()
	elif clean.begins_with("[E]"):
		clean = clean.substr(3).strip_edges()
	prompt_lbl.text = clean
	var hf := _get_prompt_font_bold()
	var fsz := prompt_lbl.get_theme_font_size("font_size")
	if fsz <= 0:
		fsz = 8
	var tw := hf.get_string_size(clean, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x if hf else float(clean.length()) * 4.8
	var text_w := clampf(ceilf(tw) + 8.0, 36.0, 128.0)
	prompt_lbl.size = Vector2(text_w, 16.0)
	if recenter_x:
		# Pill extends -18 left and +7 right around label -> center entire pill cleanly over x=0
		var pill_center_shift := (-18.0 + 7.0) * 0.5
		prompt_lbl.position.x = -(text_w * 0.5) - pill_center_shift


static func build_framed_modal(parent: Control, frame_tex_path: String, modal_size: Vector2, content_insets: Rect2, backing_color: Color = Color("#f2e4c4", 0.98), frame_in_front: bool = true) -> Dictionary:
	## Creates a full-screen dimmed scrim + backing + decorative frame (either overlay or behind content),
	## returning {"root": scrim, "box": box, "backing": backing, "content": inner_root, "frame": frame_rect}.
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = COLOR_SCRIM
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.visible = false
	parent.add_child(scrim)

	var box := Control.new()
	box.size = modal_size
	box.position = ((Vector2(640, 360) - modal_size) * 0.5).floor()
	box.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.add_child(box)

	var backing := Panel.new()
	backing.position = content_insets.position
	backing.size = content_insets.size
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = backing_color
	b_sb.set_corner_radius_all(4)
	backing.add_theme_stylebox_override("panel", b_sb)
	backing.visible = frame_in_front
	box.add_child(backing)

	var frame := TextureRect.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.texture = load_tex(frame_tex_path)
	frame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var content := Control.new()
	content.position = content_insets.position
	content.size = content_insets.size
	content.mouse_filter = Control.MOUSE_FILTER_PASS

	if frame_in_front:
		box.add_child(content)
		box.add_child(frame)
	else:
		box.add_child(frame)
		box.add_child(content)

	return {"root": scrim, "box": box, "backing": backing, "content": content, "frame": frame}


static func animate_modal_open(scrim: CanvasItem, box: Control = null) -> void:
	if not scrim:
		return
	scrim.visible = true
	if _is_reduced_motion():
		scrim.modulate = Color.WHITE
		if box:
			box.scale = Vector2.ONE
		return
	scrim.modulate = Color(1, 1, 1, 0)
	var tw := scrim.create_tween().set_parallel(true)
	tw.tween_property(scrim, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if box:
		box.pivot_offset = box.size * 0.5
		box.scale = Vector2(0.95, 0.95)
		tw.tween_property(box, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func animate_modal_close(scrim: CanvasItem, box: Control = null, on_done: Callable = Callable()) -> void:
	if not scrim:
		return
	if _is_reduced_motion():
		scrim.visible = false
		if on_done.is_valid():
			on_done.call()
		return
	var tw := scrim.create_tween().set_parallel(true)
	tw.tween_property(scrim, "modulate:a", 0.0, 0.13)
	if box:
		box.pivot_offset = box.size * 0.5
		tw.tween_property(box, "scale", Vector2(0.96, 0.96), 0.13)
	await tw.finished
	if is_instance_valid(scrim):
		scrim.visible = false
		scrim.modulate = Color.WHITE
	if box and is_instance_valid(box):
		box.scale = Vector2.ONE
	if on_done.is_valid():
		on_done.call()


static func resolve_item_icon(item_id: String) -> Texture2D:
	var direct_map := {
		"tool_hoe": "res://art/map01a/11_tools_items/tool_hoe.png",
		"tool_watering_can": "res://art/map01a/11_tools_items/tool_watering_can.png",
		"tool_harvest": "res://art/map01a/11_tools_items/tool_sickle.png",
		"tool_hammer": "res://art/map01a/11_tools_items/tool_hammer.png",
		"seed_pechay": "res://art/map01a/05_crops/icons/seed_pechay.png",
		"seed_tomato": "res://art/map01a/05_crops/icons/seed_tomato.png",
		"seed_eggplant": "res://art/map01a/05_crops/icons/seed_eggplant.png",
		"seed_corn": "res://art/map01a/05_crops/icons/seed_corn.png",
		"seed_rice": "res://art/map01a/05_crops/icons/seed_rice.png",
		"seed_sitaw": "res://art/map01b/07_crops/seed_sitaw.png",
		"seed_kalabasa": "res://art/map01b/07_crops/seed_kalabasa.png",
		"produce_pechay": "res://art/map01a/05_crops/icons/produce_pechay.png",
		"produce_tomato": "res://art/map01a/05_crops/icons/produce_tomato.png",
		"produce_eggplant": "res://art/map01a/05_crops/icons/produce_eggplant.png",
		"produce_corn": "res://art/map01a/05_crops/icons/produce_corn.png",
		"produce_rice": "res://art/map01a/05_crops/icons/produce_rice.png",
		"produce_sitaw": "res://art/map01b/07_crops/produce_sitaw.png",
		"produce_kalabasa": "res://art/map01b/07_crops/produce_kalabasa.png",
		"sapling_banana": "res://art/map01b/13_items/icon_sapling_banana.png",
		"sapling_papaya": "res://art/map01b/13_items/icon_sapling_papaya.png",
		"sapling_mango": "res://art/map01b/13_items/icon_sapling_mango.png",
		"produce_banana": "res://art/map01b/06_orchard/icon_banana.png",
		"produce_papaya": "res://art/map01b/06_orchard/icon_papaya.png",
		"produce_mango": "res://art/map01b/06_orchard/icon_mango.png",
		"produce_egg": "res://art/map01b/12_animals/icon_egg.png",
		"produce_duck_egg": "res://art/map01b/12_animals/icon_duck_egg.png",
		"produce_goat_milk": "res://art/map01b/12_animals/icon_goat_milk.png",
		"wood": "res://art/map01a/11_tools_items/bamboo.png",
		"bamboo": "res://art/map01a/11_tools_items/bamboo.png",
		"nails": "res://art/map01a/11_tools_items/nails.png",
		"rope": "res://art/map01a/11_tools_items/rope.png",
		"corrugated_tin": "res://art/map01a/11_tools_items/corrugated_tin.png",
	}
	var p := str(direct_map.get(item_id, ""))
	if not p.is_empty():
		var t := load_tex(p)
		if t:
			return t
	return get_icon("backpack")


static func _is_reduced_motion() -> bool:
	var ml := Engine.get_main_loop() as SceneTree
	var sm := ml.root.get_node_or_null("SettingsManager") if ml else null
	return bool(sm.get("reduced_motion")) if sm else false
