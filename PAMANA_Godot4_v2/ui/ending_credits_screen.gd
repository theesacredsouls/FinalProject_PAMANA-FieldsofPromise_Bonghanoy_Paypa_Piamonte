extends Control
class_name EndingCreditsScreen
## PAMANA Ending Outcomes (Good / Bad) & Credits Screen (Category 16 + CharacterLibrary Portraits)

signal closed
signal continue_farming_requested
signal retry_checkpoint_requested
signal return_to_title_requested

const C16_GOOD := "res://art/ui/c16_endings/PAMANA_C16_Source_Restored_Farm_Panorama.png"
const C16_BAD := "res://art/ui/c16_endings/PAMANA_C16_bad_ending_bg.png"
const C16_DIVIDER := "res://art/ui/c16_endings/PAMANA_C16_credits_book_palay_divider.png"
const C16_BANNER_GOOD := "res://art/ui/c16_endings/PAMANA_C16_banner_good_ending.png"
const C16_BANNER_BAD := "res://art/ui/c16_endings/PAMANA_C16_banner_bad_ending.png"
const C16_BANNER_CREDITS := "res://art/ui/c16_endings/PAMANA_C16_banner_credits.png"
const C16_PLAQUE := "res://art/ui/c16_endings/PAMANA_C16_authors_plaque.png"
const C16_THANK := "res://art/ui/c16_endings/PAMANA_C16_thank_you_ribbon.png"
const C01_LOGO := "res://art/ui/c01_core/PAMANA_C01_logo_complete.png"

var _mode: String = "credits" # "good" | "bad" | "credits"
var _bg_rect: TextureRect
var _scrim: ColorRect
var _outcome_panel: PanelContainer
var _outcome_banner: TextureRect
var _title_lbl: Label
var _body_lbl: Label
var _stats_lbl: Label
var _mc_portrait: TextureRect
var _elias_portrait: TextureRect
var _btn_primary: Button
var _btn_secondary: Button
var _btn_tertiary: Button

var _credits_panel: PanelContainer
var _credits_scroll: ScrollContainer
var _credits_auto_scroll: bool = true


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _exit_tree() -> void:
	if TimeManager:
		TimeManager.remove_pause_reason("ending_screen")


func _build_ui() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.position = Vector2.ZERO
	_bg_rect.size = Vector2(640, 360)
	_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_bg_rect)

	_scrim = ColorRect.new()
	_scrim.position = Vector2.ZERO
	_scrim.size = Vector2(640, 360)
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.05, 0.08, 0.06, 0.52)
	add_child(_scrim)

	# Ending Outcome Card
	_outcome_panel = PanelContainer.new()
	_outcome_panel.position = Vector2(68, 28)
	_outcome_panel.size = Vector2(504, 304)
	_outcome_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	add_child(_outcome_panel)

	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", 6)
	_outcome_panel.add_child(ov)

	_outcome_banner = TextureRect.new()
	_outcome_banner.custom_minimum_size = Vector2(340, 44)
	_outcome_banner.texture = PamanaUITheme.load_tex(C16_BANNER_GOOD)
	_outcome_banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_outcome_banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ov.add_child(_outcome_banner)

	_title_lbl = Label.new()
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.add_theme_font_size_override("font_size", 11)
	_title_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	ov.add_child(_title_lbl)

	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 12)
	ov.add_child(mid)

	var ports := HBoxContainer.new()
	ports.add_theme_constant_override("separation", 6)
	mid.add_child(ports)

	_mc_portrait = _make_framed_portrait()
	ports.add_child(_mc_portrait.get_parent())
	_elias_portrait = _make_framed_portrait()
	ports.add_child(_elias_portrait.get_parent())

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 6)
	mid.add_child(text_col)

	_body_lbl = Label.new()
	_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body_lbl.add_theme_font_size_override("font_size", 9)
	_body_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	text_col.add_child(_body_lbl)

	_stats_lbl = Label.new()
	_stats_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_stats_lbl.add_theme_font_size_override("font_size", 8)
	_stats_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	text_col.add_child(_stats_lbl)

	var div_rect := TextureRect.new()
	div_rect.custom_minimum_size = Vector2(360, 26)
	div_rect.texture = PamanaUITheme.load_tex(C16_DIVIDER)
	div_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ov.add_child(div_rect)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 10)
	ov.add_child(btn_row)

	_btn_primary = Button.new()
	PamanaUITheme.style_button(_btn_primary, "primary", Vector2(174, 24))
	_btn_primary.pressed.connect(_on_primary_pressed)
	btn_row.add_child(_btn_primary)

	_btn_secondary = Button.new()
	PamanaUITheme.style_button(_btn_secondary, "secondary", Vector2(118, 24))
	_btn_secondary.pressed.connect(_on_secondary_pressed)
	btn_row.add_child(_btn_secondary)

	_btn_tertiary = Button.new()
	PamanaUITheme.style_button(_btn_tertiary, "minimal", Vector2(118, 24))
	_btn_tertiary.pressed.connect(_on_tertiary_pressed)
	btn_row.add_child(_btn_tertiary)

	# Credits Book Panel styled authentically with ornate palay frame
	_credits_panel = PanelContainer.new()
	_credits_panel.position = Vector2(78, 20)
	_credits_panel.size = Vector2(484, 320)
	_credits_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	add_child(_credits_panel)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	_credits_panel.add_child(cv)

	var c_head := HBoxContainer.new()
	cv.add_child(c_head)
	var c_banner := TextureRect.new()
	c_banner.custom_minimum_size = Vector2(280, 46)
	c_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_banner.texture = PamanaUITheme.load_tex(C16_BANNER_CREDITS)
	c_banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c_head.add_child(c_banner)

	var c_close := Button.new()
	c_close.text = "Back"
	PamanaUITheme.style_button(c_close, "secondary", Vector2(76, 22), "back")
	c_close.pressed.connect(close_screen)
	c_head.add_child(c_close)

	_credits_scroll = ScrollContainer.new()
	_credits_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_credits_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cv.add_child(_credits_scroll)

	var c_body := VBoxContainer.new()
	c_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_body.add_theme_constant_override("separation", 8)
	_credits_scroll.add_child(c_body)

	var c_logo := TextureRect.new()
	c_logo.custom_minimum_size = Vector2(200, 90)
	c_logo.texture = PamanaUITheme.load_tex(C01_LOGO)
	c_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c_body.add_child(c_logo)

	var c_div := TextureRect.new()
	c_div.custom_minimum_size = Vector2(360, 26)
	c_div.texture = PamanaUITheme.load_tex(C16_DIVIDER)
	c_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_div.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c_body.add_child(c_div)

	var c_plaque := TextureRect.new()
	c_plaque.custom_minimum_size = Vector2(240, 128)
	c_plaque.texture = PamanaUITheme.load_tex(C16_PLAQUE)
	c_plaque.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_plaque.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c_body.add_child(c_plaque)

	var credit_sections := [
		["Game Title & Direction", "PAMANA: Fields of Promise\nFilipino Heritage Farming & Investigative Story RPG"],
		["World & Environment Design", "MAP 01A Family Farm • MAP 01B Expanded Valley\nMAP 02 Barangay Masigla • MAP 03 Riverside Forest • MAP 04 NewDawn Compound"],
		["Cast & Character Systems", "Protagonists Mateo / Marco & Clara / Lia • Guides Maya & Miko\nKuya Elias • Barangay Masigla & NewDawn Ensemble (33 Characters)"],
		["Heritage & Harvest UI System", "18-Category Interface Architecture • Godot 4.7 Pixel-Precision Integration"],
		["Special Appreciation", "To every steward tending living soil, honest memory, and community heritage."],
	]
	for sec: Array in credit_sections:
		var h := Label.new()
		h.text = str(sec[0])
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		h.add_theme_font_size_override("font_size", 10)
		h.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
		c_body.add_child(h)

		var b := Label.new()
		b.text = str(sec[1])
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 8)
		b.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
		c_body.add_child(b)


	var c_thank := TextureRect.new()
	c_thank.custom_minimum_size = Vector2(260, 56)
	c_thank.texture = PamanaUITheme.load_tex(C16_THANK)
	c_thank.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c_thank.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c_body.add_child(c_thank)


func _make_framed_portrait() -> TextureRect:
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(74, 74)
	pc.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("nested"))
	var tr := TextureRect.new()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pc.add_child(tr)
	return tr


func open_ending(kind: String) -> void:
	_mode = kind
	var mc_id := GameStateManager.get_mc_char_id()
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()

	if kind == "good":
		_bg_rect.texture = PamanaUITheme.load_tex(C16_GOOD)
		_outcome_banner.texture = PamanaUITheme.load_tex(C16_BANNER_GOOD)
		_outcome_panel.visible = true
		_credits_panel.visible = false
		_title_lbl.text = "GOOD ENDING — THE PROMISE WE KEEP"
		_mc_portrait.texture = CharacterLibrary.get_portrait(mc_id, "happy")
		_elias_portrait.get_parent().visible = true
		_elias_portrait.texture = CharacterLibrary.get_portrait("PAM-ELIAS", "happy")
		_body_lbl.text = "%s, Kuya Elias, and %s exposed the forged land documents, brought Barangay Masigla together, and defended the ancestral valley. The South Gate now opens to golden harvests!" % [mc_name, guide_name]
		_btn_primary.text = "Continue Farming (MAP 01B)"
		_btn_secondary.text = "View Credits"
		_btn_tertiary.text = "Return to Title"
	elif kind == "bad":
		GameStateManager.finalize_bad_ending()
		_bg_rect.texture = PamanaUITheme.load_tex(C16_BAD)
		_outcome_banner.texture = PamanaUITheme.load_tex(C16_BANNER_BAD)
		_outcome_panel.visible = true
		_credits_panel.visible = false
		_title_lbl.text = "DARK HARVEST — THE VALLEY FALLS SILENT"
		_mc_portrait.texture = CharacterLibrary.get_portrait(mc_id, "worried")
		_elias_portrait.get_parent().visible = false
		_body_lbl.text = "Without the full evidence chain and community backing, NewDawn pushed through its claim before dawn. Yet your Protected MQ6 Checkpoint still holds a chance to change fate."
		_btn_primary.text = "Retry MQ6 Checkpoint" if GameStateManager.has_checkpoint_file() else "Return to Village"
		_btn_secondary.text = "View Credits"
		_btn_tertiary.text = "Return to Title"
	else:
		_bg_rect.texture = PamanaUITheme.load_tex(C16_GOOD)
		_outcome_panel.visible = false
		_credits_panel.visible = true
		_credits_scroll.scroll_vertical = 0

	_stats_lbl.text = "Day %d • Farming Lv.%d • ₱%d • Evidence Logged: %d" % [
		TimeManager.current_day,
		InventoryManager.farming_level,
		InventoryManager.pesos,
		InventoryManager.evidence.size(),
	]
	visible = true
	TimeManager.add_pause_reason("ending_screen")
	PamanaUITheme.animate_modal_open(self)


func close_screen() -> void:
	if not visible:
		return
	visible = false
	TimeManager.remove_pause_reason("ending_screen")
	closed.emit()


func _process(delta: float) -> void:
	if not visible or _mode != "credits" or not _credits_auto_scroll:
		return
	if PamanaUITheme._is_reduced_motion():
		return
	_credits_scroll.scroll_vertical += int(maxf(1.0, round(delta * 18.0)))


func _on_primary_pressed() -> void:
	if _mode == "good":
		GameStateManager.finalize_good_ending()
		close_screen()
		continue_farming_requested.emit()
	elif _mode == "bad":
		close_screen()
		retry_checkpoint_requested.emit()


func _on_secondary_pressed() -> void:
	open_ending("credits")


func _on_tertiary_pressed() -> void:
	close_screen()
	return_to_title_requested.emit()
