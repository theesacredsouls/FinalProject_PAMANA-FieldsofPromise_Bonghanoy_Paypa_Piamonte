extends Control
class_name JournalModal
## PAMANA Heritage, Quest & Evidence Journal + Fast-Travel World Map — V3.0 Heritage UI
## Uses aspect-locked V3.0 leather folio, parchment pages, stitched spine, ribbon bookmark,
## parchment document backing, photo mount, illustrated World Map scroll, and teardrop pins,
## paired with bundled Heritage Serif typography (Regular/Bold/Italic + Peso fallback).

signal closed
signal fast_travel_requested(area_id: String)

const J_DIR := "res://art/journal_ui/"
const J_COVERS := J_DIR + "journal_covers.png"
const J_PAGE := J_DIR + "journal_page.png"
const J_SPINE := J_DIR + "journal_spine.png"
const J_RIBBON := J_DIR + "journal_ribbon.png"
const J_DOC := J_DIR + "journal_doc_backing.png"
const J_MOUNT := J_DIR + "journal_evidence_mount.png"
const J_WORLD_MAP := J_DIR + "journal_world_map.png"
const J_PIN := J_DIR + "journal_map_pin.png"
const C12_THUMBS_DIR := "res://art/ui/c12_journal/"

const FONT_REGULAR_PATH := "res://art/fonts/heritage_serif_regular.ttf"
const FONT_BOLD_PATH := "res://art/fonts/heritage_serif_bold.ttf"
const FONT_ITALIC_PATH := "res://art/fonts/heritage_serif_italic.ttf"
const FONT_PESO_FALLBACK_PATH := "res://art/fonts/heritage_serif_peso_fallback.ttf"

# Exact natural aspect ratios from trimmed V3.0 PNGs:
# journal_covers.png         : 1619x900  (ar=1.7989) -> 572x318 (ar=1.7987, err 0.01%)
# journal_page.png           : 1079x1275 (ar=0.8463) -> 239x282 (ar=0.8475, err 0.14%)
# journal_spine.png          : 108x1261  (ar=0.0856) -> 24x286  (ar=0.0839, err 2.0%)
# journal_ribbon.png         : 249x1565  (ar=0.1591) -> 17x108  (ar=0.1574, err 1.1%)
# journal_doc_backing.png    : 636x635   (ar=1.0016) -> 224x224 (ar=1.0000, err 0.16%)
# journal_evidence_mount.png : 211x184   (ar=1.1467) -> 55x48   (ar=1.1458, err 0.08%)
# journal_world_map.png      : 1830x841  (ar=2.1760) -> 468x215 (ar=2.1767, err 0.03%)
# journal_map_pin.png        : 933x1417  (ar=0.6584) -> 16x24   (ar=0.6667, err 1.2%)
const BOOK_SIZE := Vector2(572, 318)

const COL_WALNUT := Color("#2e190d")
const COL_SEPIA := Color("#3f2715")
const COL_MUTED_SEPIA := Color("#6a4c30")
const COL_EMERALD_INK := Color("#1b5829")
const COL_CRIMSON_INK := Color("#8d241c")
const COL_GOLD := Color("#ffe68a")
const COL_CREAM := Color("#fbf3df")
const COL_OUTLINE := Color("#121e14")
const COL_GOLD_RULE := Color("#b88c3e", 0.60)

# Recalibrated landmark points on journal_world_map.png (468x215 placed at (7, 0) inside _map_container)
const MAP_NODES := [
	{"id": "map01a_farm", "pos": Vector2(96, 95), "label": "Family Farm (MAP 01A)", "desc": "Elias's homestead, starter crop plots, and stone well.", "fast_travel": true},
	{"id": "map01a_interior", "pos": Vector2(101, 71), "label": "Elias's Farmhouse", "desc": "Family photo, disturbed desk ledger, and rest bed.", "fast_travel": false},
	{"id": "map01b_free_farm", "pos": Vector2(91, 159), "label": "Expanded Farm (MAP 01B)", "desc": "Eight-block post-story Free Farming valley, orchard, livestock, and reservoir.", "fast_travel": true},
	{"id": "map02_barangay", "pos": Vector2(227, 125), "label": "Barangay Masigla (MAP 02)", "desc": "Mercado stalls, Pandayan forge, noticeboard, and residences.", "fast_travel": true},
	{"id": "map02_barangay_interior", "pos": Vector2(222, 84), "label": "Barangay Hall Interior", "desc": "Public records desk, Kapitana Teresa, and land archive.", "fast_travel": false},
	{"id": "map03_riverside", "pos": Vector2(353, 157), "label": "Riverside Forest (MAP 03)", "desc": "Bamboo bridge, hidden trail clues, and Benjie's camp.", "fast_travel": true},
	{"id": "map04_newdawn", "pos": Vector2(386, 62), "label": "NewDawn Compound (MAP 04)", "desc": "Noticeboard contradictions, Restricted Annex, and site yard.", "fast_travel": true},
]

var _font_regular: Font
var _font_bold: Font
var _font_italic: Font

var _scrim: ColorRect
var _book: Control
var _l_page: TextureRect
var _r_page: TextureRect
var _page_bridge: ColorRect
var _spine: TextureRect
var _ribbon: TextureRect
var _tab_btns: Array[Button] = []
var _active_tab: int = 0

var _spread_container: Control
var _left_list: VBoxContainer
var _left_heading: Label
var _readiness_lbl: Label
var _right_title: Label
var _right_status: Label
var _right_body: Label
var _right_mount: TextureRect
var _right_doc_bg: TextureRect
var _compare_panel: PanelContainer
var _compare_lbl: Label
var _compare_btn: Button
var _link_btn: Button
var _deduction_lbl: Label
var _selected_quest_id: String = "1.1"
var _selected_ev_id: String = ""
var _compare_ev_id: String = ""

var _map_container: Control
var _map_tex: TextureRect
var _map_pin: TextureRect
var _quest_pin: TextureRect
var _sel_ring: Panel
var _map_info_lbl: Label
var _fast_travel_btn: Button
var _selected_map_id: String = "map01a_farm"
var _tooltip: PanelContainer
var _pulse_t: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_load_fonts()
	_build_ui()


func _load_fonts() -> void:
	var fb := FontFile.new()
	if fb.load_dynamic_font(FONT_PESO_FALLBACK_PATH) != OK:
		fb = null
	_font_regular = _load_font_with_fallback(FONT_REGULAR_PATH, fb)
	_font_bold = _load_font_with_fallback(FONT_BOLD_PATH, fb)
	_font_italic = _load_font_with_fallback(FONT_ITALIC_PATH, fb)


func _load_font_with_fallback(path: String, fallback: Font) -> Font:
	var f := FontFile.new()
	if f.load_dynamic_font(path) == OK:
		if fallback != null:
			f.fallbacks = [fallback]
		return f
	return ThemeDB.fallback_font


func _apply_lbl_style(lbl: Label, font: Font, sz: int, col: Color, outline: int = 0) -> void:
	if font != null:
		lbl.add_theme_font_override("font", font)
	lbl.add_theme_font_size_override("font_size", sz)
	lbl.add_theme_color_override("font_color", col)
	if outline > 0:
		lbl.add_theme_color_override("font_outline_color", COL_OUTLINE)
		lbl.add_theme_constant_override("outline_size", outline)


func _make_pill_style(bg: Color, border: Color, border_w: int = 1, radius: int = 4, pad_h: int = 6, pad_v: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_h
	sb.content_margin_right = pad_h
	sb.content_margin_top = pad_v
	sb.content_margin_bottom = pad_v
	return sb


func _style_heritage_btn(btn: Button, bg: Color, hover_bg: Color, border: Color, txt_col: Color, sz: int = 8, outline: int = 1) -> void:
	btn.add_theme_stylebox_override("normal", _make_pill_style(bg, border, 1, 4))
	btn.add_theme_stylebox_override("hover", _make_pill_style(hover_bg, COL_GOLD, 1, 4))
	btn.add_theme_stylebox_override("pressed", _make_pill_style(bg.darkened(0.16), COL_GOLD, 1, 4))
	btn.add_theme_stylebox_override("disabled", _make_pill_style(bg.darkened(0.25), Color("#6f6554", 0.6), 1, 4))
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if _font_bold != null:
		btn.add_theme_font_override("font", _font_bold)
	btn.add_theme_font_size_override("font_size", sz)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", COL_GOLD)
	btn.add_theme_color_override("font_pressed_color", COL_CREAM)
	btn.add_theme_color_override("font_disabled_color", Color("#9a9282"))
	if outline > 0:
		btn.add_theme_color_override("font_outline_color", COL_OUTLINE)
		btn.add_theme_constant_override("outline_size", outline)
	else:
		btn.add_theme_constant_override("outline_size", 0)


func _style_tab(btn: Button, active: bool) -> void:
	if active:
		_style_heritage_btn(btn, Color("#24522c"), Color("#2e6638"), Color("#d4a446"), COL_GOLD, 8, 1)
	else:
		_style_heritage_btn(btn, Color("#e3d0a8", 0.92), Color("#eddcb8"), Color("#9e7a46"), COL_WALNUT, 8, 0)
		btn.add_theme_color_override("font_hover_color", COL_EMERALD_INK)


func _style_list_row(btn: Button, selected: bool) -> void:
	if selected:
		_style_heritage_btn(btn, Color("#1f4c27"), Color("#296033"), Color("#d4a446"), COL_GOLD, 8, 1)
	else:
		_style_heritage_btn(btn, Color("#e7d6b1", 0.90), Color("#f1e4c6"), Color("#a68550", 0.75), COL_WALNUT, 8, 0)
		btn.add_theme_color_override("font_hover_color", COL_EMERALD_INK)


func _build_ui() -> void:
	_scrim = ColorRect.new()
	_scrim.name = "JournalScrim"
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.color = PamanaUITheme.COLOR_SCRIM
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_scrim)

	_book = Control.new()
	_book.name = "JournalBookBox"
	_book.size = BOOK_SIZE
	_book.position = ((Vector2(640, 360) - BOOK_SIZE) * 0.5).floor()
	_book.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.add_child(_book)

	var covers := TextureRect.new()
	covers.name = "JournalCovers"
	covers.set_anchors_preset(Control.PRESET_FULL_RECT)
	covers.texture = PamanaUITheme.load_tex(J_COVERS)
	covers.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	covers.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	covers.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	covers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(covers)

	# Narrow parchment seam behind center spine so pages join cleanly (kept below rounded top corners)
	_page_bridge = ColorRect.new()
	_page_bridge.position = Vector2(278, 32)
	_page_bridge.size = Vector2(16, 254)
	_page_bridge.color = Color("#e7d3aa")
	_page_bridge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_page_bridge)

	_l_page = TextureRect.new()
	_l_page.name = "LeftParchmentPage"
	_l_page.position = Vector2(45, 18)
	_l_page.size = Vector2(239, 282)
	_l_page.texture = PamanaUITheme.load_tex(J_PAGE)
	_l_page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_l_page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_l_page.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_l_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_l_page)

	_r_page = TextureRect.new()
	_r_page.name = "RightParchmentPage"
	_r_page.position = Vector2(288, 18)
	_r_page.size = Vector2(239, 282)
	_r_page.texture = PamanaUITheme.load_tex(J_PAGE)
	_r_page.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_r_page.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_r_page.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_r_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_r_page)

	_spine = TextureRect.new()
	_spine.name = "CenterBookSpine"
	_spine.position = Vector2(274, 16)
	_spine.size = Vector2(24, 286)
	_spine.texture = PamanaUITheme.load_tex(J_SPINE)
	_spine.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_spine.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_spine.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_spine.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_spine)

	# Decorative Ribbon Bookmark hanging clear of content on lower-right leather margin
	_ribbon = TextureRect.new()
	_ribbon.name = "RibbonBookmark"
	_ribbon.position = Vector2(534, 214)
	_ribbon.size = Vector2(17, 108)
	_ribbon.texture = PamanaUITheme.load_tex(J_RIBBON)
	_ribbon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ribbon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ribbon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ribbon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_book.add_child(_ribbon)

	# Top Bar cleanly split across Left Page (Tabs) and Right Page (Readiness + Close)
	var top_bar := HBoxContainer.new()
	top_bar.position = Vector2(54, 25)
	top_bar.size = Vector2(464, 22)
	top_bar.add_theme_constant_override("separation", 4)
	_book.add_child(top_bar)

	var t_names := ["Quests", "Evidence", "World Map"]
	for i in range(t_names.size()):
		var tb := Button.new()
		tb.text = t_names[i]
		_style_tab(tb, i == 0)
		tb.custom_minimum_size = Vector2(70, 21)
		var tid := i
		tb.pressed.connect(func():
			PamanaUITheme.play_sfx("page")
			_switch_tab(tid)
		)
		top_bar.add_child(tb)
		_tab_btns.append(tb)

	_readiness_lbl = Label.new()
	_readiness_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_readiness_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_readiness_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl_style(_readiness_lbl, _font_bold, 8, COL_EMERALD_INK, 0)
	top_bar.add_child(_readiness_lbl)

	var close_b := Button.new()
	close_b.text = "Close [J]"
	_style_heritage_btn(close_b, Color("#4b2116"), Color("#672e1e"), Color("#c89342"), COL_CREAM, 8, 1)
	close_b.custom_minimum_size = Vector2(62, 21)
	PamanaUITheme.wire_button_motion(close_b, "close")
	close_b.pressed.connect(close_modal)
	top_bar.add_child(close_b)

	# --- SPREAD CONTAINER (Quests & Evidence Tabs) ---
	_spread_container = Control.new()
	_spread_container.position = Vector2(45, 50)
	_spread_container.size = Vector2(482, 244)
	_book.add_child(_spread_container)

	_left_heading = Label.new()
	_left_heading.position = Vector2(10, 4)
	_left_heading.size = Vector2(216, 16)
	_left_heading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_apply_lbl_style(_left_heading, _font_bold, 10, COL_WALNUT, 0)
	_spread_container.add_child(_left_heading)

	var left_rule := ColorRect.new()
	left_rule.position = Vector2(10, 22)
	left_rule.size = Vector2(216, 1)
	left_rule.color = COL_GOLD_RULE
	left_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spread_container.add_child(left_rule)

	var scroll := ScrollContainer.new()
	scroll.position = Vector2(10, 27)
	scroll.size = Vector2(216, 209)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_spread_container.add_child(scroll)

	_left_list = VBoxContainer.new()
	_left_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_list.add_theme_constant_override("separation", 4)
	scroll.add_child(_left_list)

	# Right Page: Aspect-Locked 1:1 Document Viewing Backing (224x224)
	_right_doc_bg = TextureRect.new()
	_right_doc_bg.name = "DocumentViewingBacking"
	_right_doc_bg.position = Vector2(249, 10)
	_right_doc_bg.size = Vector2(224, 224)
	_right_doc_bg.texture = PamanaUITheme.load_tex(J_DOC)
	_right_doc_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_right_doc_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_right_doc_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_right_doc_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spread_container.add_child(_right_doc_bg)

	# Aspect-Locked Evidence Photo Mount (55x48, ar=1.1458 vs 1.1467)
	_right_mount = TextureRect.new()
	_right_mount.name = "EvidenceBackingMount"
	_right_mount.position = Vector2(398, 28)
	_right_mount.size = Vector2(55, 48)
	_right_mount.texture = PamanaUITheme.load_tex(J_MOUNT)
	_right_mount.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_right_mount.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_right_mount.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_spread_container.add_child(_right_mount)

	var mount_icon := TextureRect.new()
	mount_icon.name = "MountIcon"
	mount_icon.position = Vector2(11, 10)
	mount_icon.size = Vector2(33, 28)
	mount_icon.texture = PamanaUITheme.load_tex(C12_THUMBS_DIR + "PAMANA_C12_ev_thumb_01.png")
	mount_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mount_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mount_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mount_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_right_mount.add_child(mount_icon)

	# Dark Heritage Ink Typography on Bright Parchment Document Backing (inset clear of top-left leather corner leaf)
	_right_title = Label.new()
	_right_title.position = Vector2(276, 30)
	_right_title.size = Vector2(174, 24)
	_right_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_right_title.clip_text = true
	_right_title.add_theme_constant_override("line_spacing", -1)
	_apply_lbl_style(_right_title, _font_bold, 9, COL_WALNUT, 0)
	_spread_container.add_child(_right_title)

	_right_status = Label.new()
	_right_status.position = Vector2(276, 56)
	_right_status.size = Vector2(174, 15)
	_right_status.clip_text = true
	_apply_lbl_style(_right_status, _font_bold, 8, COL_EMERALD_INK, 0)
	_spread_container.add_child(_right_status)

	var doc_rule := ColorRect.new()
	doc_rule.position = Vector2(268, 76)
	doc_rule.size = Vector2(186, 1)
	doc_rule.color = COL_GOLD_RULE
	doc_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_spread_container.add_child(doc_rule)

	_right_body = Label.new()
	_right_body.position = Vector2(268, 81)
	_right_body.size = Vector2(186, 46)
	_right_body.clip_text = true
	_right_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_right_body.add_theme_constant_override("line_spacing", 0)
	_apply_lbl_style(_right_body, _font_regular, 8, COL_SEPIA, 0)
	_spread_container.add_child(_right_body)

	var btn_bar := HBoxContainer.new()
	btn_bar.position = Vector2(268, 130)
	btn_bar.size = Vector2(186, 21)
	btn_bar.add_theme_constant_override("separation", 4)
	_spread_container.add_child(btn_bar)

	_compare_btn = Button.new()
	_compare_btn.text = "Cycle Clue"
	_style_heritage_btn(_compare_btn, Color("#3a2415"), Color("#4f321e"), Color("#c89342"), COL_CREAM, 7, 1)
	_compare_btn.custom_minimum_size = Vector2(82, 21)
	PamanaUITheme.wire_button_motion(_compare_btn, "evidence")
	_compare_btn.pressed.connect(_on_cycle_compare)
	btn_bar.add_child(_compare_btn)

	_link_btn = Button.new()
	_link_btn.text = "Link Contradiction"
	_style_heritage_btn(_link_btn, Color("#245a2d"), Color("#30733b"), COL_GOLD, COL_CREAM, 7, 1)
	_link_btn.custom_minimum_size = Vector2(100, 21)
	PamanaUITheme.wire_button_motion(_link_btn, "confirm")
	_link_btn.pressed.connect(_on_link_contradiction)
	btn_bar.add_child(_link_btn)

	_compare_panel = PanelContainer.new()
	_compare_panel.position = Vector2(268, 155)
	_compare_panel.size = Vector2(186, 36)
	_compare_panel.add_theme_stylebox_override("panel", _make_pill_style(Color("#14281a", 0.95), Color("#c99d45"), 1, 3, 6, 3))
	_spread_container.add_child(_compare_panel)

	_compare_lbl = Label.new()
	_compare_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_compare_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_compare_lbl.custom_minimum_size = Vector2(170, 28)
	_compare_lbl.clip_text = true
	_compare_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_compare_lbl.add_theme_constant_override("line_spacing", -1)
	_apply_lbl_style(_compare_lbl, _font_regular, 7, COL_CREAM, 0)
	_compare_panel.add_child(_compare_lbl)

	_deduction_lbl = Label.new()
	_deduction_lbl.position = Vector2(268, 194)
	_deduction_lbl.size = Vector2(186, 20)
	_deduction_lbl.clip_text = true
	_deduction_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_deduction_lbl.add_theme_constant_override("line_spacing", -1)
	_apply_lbl_style(_deduction_lbl, _font_bold, 7, COL_EMERALD_INK, 0)
	_spread_container.add_child(_deduction_lbl)

	# --- WORLD MAP SPREAD VIEW ---
	_map_container = Control.new()
	_map_container.position = Vector2(45, 50)
	_map_container.size = Vector2(482, 244)
	_map_container.visible = false
	_book.add_child(_map_container)

	_map_tex = TextureRect.new()
	_map_tex.name = "WorldMapScroll"
	_map_tex.position = Vector2(7, 0)
	_map_tex.size = Vector2(468, 215)
	_map_tex.texture = PamanaUITheme.load_tex(J_WORLD_MAP)
	_map_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_map_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_map_container.add_child(_map_tex)

	# Subtle selection halo around whichever landmark the player clicked
	_sel_ring = Panel.new()
	_sel_ring.size = Vector2(18, 18)
	_sel_ring.add_theme_stylebox_override("panel", _make_pill_style(Color("#ffe68a", 0.25), COL_GOLD, 2, 9, 0, 0))
	_sel_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_container.add_child(_sel_ring)

	for mn: Dictionary in MAP_NODES:
		var mbtn := Button.new()
		mbtn.position = (mn["pos"] as Vector2) - Vector2(18, 16)
		mbtn.size = Vector2(36, 32)
		mbtn.flat = true
		mbtn.text = ""
		mbtn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var rec := mn
		mbtn.pressed.connect(func():
			PamanaUITheme.play_sfx("click")
			_select_map_node(str(rec["id"]))
		)
		mbtn.mouse_entered.connect(func():
			var disc := WorldRouter.is_area_discovered(str(rec["id"]))
			var hint := "Click pin to Fast Travel" if (disc and bool(rec["fast_travel"])) else ("Visit on foot to unlock" if not disc else "Interior location")
			PamanaUITheme.show_styled_tooltip(_tooltip, str(rec["label"]), "%s\n(%s)" % [str(rec["desc"]), hint], mbtn.global_position + Vector2(0, -56))
		)
		mbtn.mouse_exited.connect(func(): _tooltip.visible = false)
		_map_container.add_child(mbtn)

	_quest_pin = TextureRect.new()
	_quest_pin.name = "QuestObjectivePin"
	_quest_pin.size = Vector2(15, 15)
	_quest_pin.texture = PamanaUITheme.get_icon("quest")
	_quest_pin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_quest_pin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_quest_pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_container.add_child(_quest_pin)

	_map_pin = TextureRect.new()
	_map_pin.name = "WorldMapPin"
	_map_pin.size = Vector2(16, 24)
	_map_pin.texture = PamanaUITheme.load_tex(J_PIN)
	_map_pin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_map_pin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_pin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_map_pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_container.add_child(_map_pin)

	var map_bar := PanelContainer.new()
	map_bar.position = Vector2(7, 218)
	map_bar.size = Vector2(468, 25)
	map_bar.add_theme_stylebox_override("panel", _make_pill_style(Color("#132619", 0.96), Color("#c99d45"), 1, 4, 8, 2))
	_map_container.add_child(map_bar)

	var mh := HBoxContainer.new()
	mh.add_theme_constant_override("separation", 8)
	map_bar.add_child(mh)

	_map_info_lbl = Label.new()
	_map_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_info_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_map_info_lbl.clip_text = true
	_apply_lbl_style(_map_info_lbl, _font_regular, 8, COL_CREAM, 1)
	mh.add_child(_map_info_lbl)

	_fast_travel_btn = Button.new()
	_fast_travel_btn.text = "Fast Travel"
	_style_heritage_btn(_fast_travel_btn, Color("#265d30"), Color("#33783f"), COL_GOLD, COL_CREAM, 8, 1)
	_fast_travel_btn.custom_minimum_size = Vector2(96, 19)
	PamanaUITheme.wire_button_motion(_fast_travel_btn, "continue")
	_fast_travel_btn.pressed.connect(_on_fast_travel_pressed)
	mh.add_child(_fast_travel_btn)

	_tooltip = PamanaUITheme.make_tooltip_popup(self)
	if _tooltip:
		var tl := _tooltip.find_child("TipTitle", true, false) as Label
		var bl := _tooltip.find_child("TipBody", true, false) as Label
		if tl and _font_bold:
			tl.add_theme_font_override("font", _font_bold)
		if bl and _font_regular:
			bl.add_theme_font_override("font", _font_regular)


func open_modal(tab_idx: int = 0) -> void:
	_deduction_lbl.text = ""
	_selected_map_id = WorldRouter.current_area_id
	_switch_tab(tab_idx)
	visible = true
	TimeManager.add_pause_reason("journal_modal")
	PamanaUITheme.animate_modal_open(_scrim, _book)


func close_modal() -> void:
	if not visible:
		return
	if _tooltip:
		_tooltip.visible = false
	visible = false
	TimeManager.remove_pause_reason("journal_modal")
	closed.emit()


func _process(delta: float) -> void:
	if not visible or _active_tab != 2 or not _quest_pin:
		return
	if PamanaUITheme._is_reduced_motion():
		_quest_pin.scale = Vector2.ONE
		return
	_pulse_t += delta * 5.0
	var s := 1.0 + 0.14 * sin(_pulse_t)
	_quest_pin.pivot_offset = _quest_pin.size * 0.5
	_quest_pin.scale = Vector2(s, s)


func _switch_tab(tab_idx: int) -> void:
	_active_tab = tab_idx
	if _tooltip:
		_tooltip.visible = false
	for i in range(_tab_btns.size()):
		_style_tab(_tab_btns[i], i == tab_idx)
	_spread_container.visible = (tab_idx != 2)
	_map_container.visible = (tab_idx == 2)
	if _spine:
		_spine.visible = (tab_idx != 2)
	if _page_bridge:
		_page_bridge.visible = (tab_idx != 2)
	refresh()


func refresh() -> void:
	_readiness_lbl.text = "Rescue Readiness: %d/3" % GameStateManager.get_rescue_readiness_count()
	for c in _left_list.get_children():
		c.queue_free()

	if _active_tab == 0:
		_refresh_quests()
	elif _active_tab == 1:
		_refresh_evidence()
	else:
		_refresh_world_map()


func _add_quest_section_header(title_txt: String, col: Color) -> void:
	var h := Label.new()
	h.text = title_txt
	h.custom_minimum_size = Vector2(204, 15)
	h.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_apply_lbl_style(h, _font_bold, 7, col, 0)
	_left_list.add_child(h)

	var rule := ColorRect.new()
	rule.custom_minimum_size = Vector2(204, 1)
	rule.color = Color(col.r, col.g, col.b, 0.35)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_left_list.add_child(rule)


func _add_quest_row_button(qid: String, prefix: String, title_str: String, is_done: bool, is_cur: bool, is_locked: bool) -> void:
	var btn := Button.new()
	btn.text = "%s%s  %s" % [prefix, qid, title_str]
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.clip_text = true
	var is_sel := (qid == _selected_quest_id)
	_style_list_row(btn, is_sel)
	if not is_sel:
		if is_done:
			btn.add_theme_color_override("font_color", COL_MUTED_SEPIA)
			btn.add_theme_color_override("font_hover_color", COL_SEPIA)
		elif is_cur:
			btn.add_theme_color_override("font_color", COL_EMERALD_INK)
			btn.add_theme_color_override("font_hover_color", Color("#103b1e"))
		elif is_locked:
			btn.add_theme_color_override("font_color", Color(0.45, 0.38, 0.30, 0.72))
	btn.custom_minimum_size = Vector2(204, 21)
	PamanaUITheme.wire_button_motion(btn)
	var target := qid
	btn.pressed.connect(func():
		_selected_quest_id = target
		refresh()
	)
	_left_list.add_child(btn)


func _refresh_quests() -> void:
	_left_heading.text = "Main Quest Chronicles"
	_right_mount.visible = false
	_compare_btn.visible = false
	_link_btn.visible = false
	_compare_panel.visible = false
	_compare_lbl.visible = false
	_deduction_lbl.text = ""

	# Expand right document text regions cleanly when evidence mount & comparison controls are hidden
	_right_title.size = Vector2(174, 26)
	_right_status.size = Vector2(174, 15)
	_right_body.size = Vector2(186, 126)

	var active_ch := QuestManager.get_active_chapter()
	if _selected_quest_id.is_empty():
		_selected_quest_id = QuestManager.current_subquest_id if not QuestManager.current_subquest_id.is_empty() else "1.1"

	# 1. ACTIVE MAIN QUEST
	if not QuestManager.is_chapter_completed(active_ch):
		var ac_counts := QuestManager.get_chapter_completion_counts(active_ch)
		_add_quest_section_header(
			"ACTIVE  •  MQ %d: %s (%d/%d)" % [active_ch, QuestManager.get_chapter_title(active_ch), int(ac_counts["done"]), int(ac_counts["total"])],
			COL_EMERALD_INK
		)
		for qid: String in QuestManager.get_chapter_subquests(active_ch):
			var qd: Dictionary = QuestManager.QUESTS.get(qid, {}) as Dictionary
			var done := QuestManager.completed_subquests.has(qid)
			var is_cur := (qid == QuestManager.current_subquest_id)
			var prefix := "✓ " if done else ("▸ " if is_cur else "○ ")
			_add_quest_row_button(qid, prefix, str(qd.get("title", qid)), done, is_cur, (not done and not is_cur))

	# 2. COMPLETED MAIN QUEST HISTORY
	var completed_chs := QuestManager.get_completed_chapter_numbers()
	if not completed_chs.is_empty():
		_add_quest_section_header("COMPLETED HISTORY (%d)" % completed_chs.size(), Color("#8a5d19"))
		for ch_n: int in completed_chs:
			var ch_hdr := Label.new()
			ch_hdr.text = "★ MQ %d — %s (Completed)" % [ch_n, QuestManager.get_chapter_title(ch_n)]
			ch_hdr.custom_minimum_size = Vector2(204, 14)
			ch_hdr.clip_text = true
			_apply_lbl_style(ch_hdr, _font_bold, 7, Color("#4a6b3e"), 0)
			_left_list.add_child(ch_hdr)
			for qid: String in QuestManager.get_chapter_subquests(ch_n):
				var qd: Dictionary = QuestManager.QUESTS.get(qid, {}) as Dictionary
				_add_quest_row_button(qid, "✓ ", str(qd.get("title", qid)), true, false, false)

	# 3. UPCOMING / LOCKED MAIN QUESTS
	var has_upcoming := false
	for ch_n in range(1, 7):
		if ch_n == active_ch and not QuestManager.is_chapter_completed(ch_n):
			continue
		if QuestManager.is_chapter_completed(ch_n):
			continue
		if not has_upcoming:
			_add_quest_section_header("UPCOMING / LOCKED CHAPTERS", COL_MUTED_SEPIA)
			has_upcoming = true
		var lock_tag := "Ready (Confirm in Hall)" if (ch_n == 6 and QuestManager.mq6_available and not QuestManager.mq6_started) else "Locked"
		var ch_hdr := Label.new()
		ch_hdr.text = "MQ %d — %s (%s)" % [ch_n, QuestManager.get_chapter_title(ch_n), lock_tag]
		ch_hdr.custom_minimum_size = Vector2(204, 14)
		ch_hdr.clip_text = true
		_apply_lbl_style(ch_hdr, _font_italic, 7, COL_MUTED_SEPIA, 0)
		_left_list.add_child(ch_hdr)
		for qid: String in QuestManager.get_chapter_subquests(ch_n):
			var qd: Dictionary = QuestManager.QUESTS.get(qid, {}) as Dictionary
			_add_quest_row_button(qid, "○ ", str(qd.get("title", qid)), false, false, true)

	var sel_q: Dictionary = QuestManager.QUESTS.get(_selected_quest_id, {}) as Dictionary
	var sel_ch := int(sel_q.get("chapter", 1))
	var sel_ch_title := QuestManager.get_chapter_title(sel_ch)
	var done_s := QuestManager.completed_subquests.has(_selected_quest_id)
	var active_s := (_selected_quest_id == QuestManager.current_subquest_id)
	var ch_archived := QuestManager.is_chapter_completed(sel_ch)
	_right_title.text = "MQ %d • SQ %s — %s" % [sel_ch, _selected_quest_id, str(sel_q.get("title", "Quest"))]
	if ch_archived:
		_right_status.text = "Archived • MQ %d Completed (%s)" % [sel_ch, sel_ch_title]
		_right_status.add_theme_color_override("font_color", COL_EMERALD_INK)
	elif done_s:
		_right_status.text = "Status: Subquest Completed"
		_right_status.add_theme_color_override("font_color", COL_EMERALD_INK)
	elif active_s:
		_right_status.text = "Status: Active Focus Objective"
		_right_status.add_theme_color_override("font_color", Color("#8a4b08"))
	else:
		_right_status.text = "Status: Locked / Upcoming"
		_right_status.add_theme_color_override("font_color", COL_MUTED_SEPIA)
	var obj_body := str(sel_q.get("objective", "Explore PAMANA to uncover the next chapter."))
	if active_s:
		var prog := QuestManager.get_active_subquest_progress(_selected_quest_id)
		if not prog.is_empty():
			obj_body += "\n\nCurrent Progress:\n" + prog
	_right_body.text = obj_body


func _refresh_evidence() -> void:
	_left_heading.text = "Collected Evidence (%d)" % InventoryManager.evidence.size()
	_right_mount.visible = true
	_right_title.size = Vector2(118, 24)
	_right_status.size = Vector2(118, 15)
	_right_body.size = Vector2(186, 46)

	var keys := InventoryManager.evidence.keys()
	if keys.is_empty():
		var empty_l := Label.new()
		empty_l.text = "No clues logged yet.\nInspect Elias's desk, noticeboards, and restricted ledgers!"
		empty_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_apply_lbl_style(empty_l, _font_italic, 8, COL_MUTED_SEPIA, 0)
		_left_list.add_child(empty_l)
		_right_title.text = "Evidence Archive Empty"
		_right_status.text = "Investigate with [E]"
		_right_status.add_theme_color_override("font_color", COL_MUTED_SEPIA)
		_right_body.text = "Logged records appear here for contradiction deduction."
		_compare_btn.visible = false
		_link_btn.visible = false
		_compare_panel.visible = false
		return

	if _selected_ev_id.is_empty() or not InventoryManager.evidence.has(_selected_ev_id):
		_selected_ev_id = str(keys[0])

	for ek: Variant in keys:
		var ev_id := str(ek)
		var rec: Dictionary = InventoryManager.evidence[ev_id] as Dictionary
		var btn := Button.new()
		btn.text = str(rec.get("title", ev_id))
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.clip_text = true
		_style_list_row(btn, ev_id == _selected_ev_id)
		btn.custom_minimum_size = Vector2(204, 23)
		PamanaUITheme.wire_button_motion(btn, "evidence")
		btn.pressed.connect(func():
			_selected_ev_id = ev_id
			_deduction_lbl.text = ""
			refresh()
		)
		_left_list.add_child(btn)

	var sel_rec: Dictionary = InventoryManager.evidence[_selected_ev_id] as Dictionary
	var m_ic := _right_mount.get_node_or_null("MountIcon") as TextureRect
	if m_ic:
		var ev_num: int = (absi(_selected_ev_id.hash()) % 6) + 1
		var thumb := PamanaUITheme.load_tex("%sPAMANA_C12_ev_thumb_%02d.png" % [C12_THUMBS_DIR, ev_num])
		m_ic.texture = thumb if thumb else PamanaUITheme.get_icon("evidence")
	_right_title.text = str(sel_rec.get("title", _selected_ev_id))
	_right_status.text = "Logged on Day %d" % int(sel_rec.get("day", 1))
	_right_status.add_theme_color_override("font_color", COL_EMERALD_INK)
	_right_body.text = str(sel_rec.get("summary", ""))

	var has_pair := (keys.size() >= 2)
	_compare_btn.visible = has_pair
	if has_pair and (_compare_ev_id.is_empty() or _compare_ev_id == _selected_ev_id or not InventoryManager.evidence.has(_compare_ev_id)):
		for ek: Variant in keys:
			if str(ek) != _selected_ev_id:
				_compare_ev_id = str(ek)
				break
	_link_btn.visible = has_pair and not _compare_ev_id.is_empty()
	_compare_panel.visible = has_pair and not _compare_ev_id.is_empty()
	_compare_lbl.visible = _compare_panel.visible
	if _compare_panel.visible:
		var cr: Dictionary = InventoryManager.evidence[_compare_ev_id] as Dictionary
		_compare_lbl.text = "Vs %s: %s" % [str(cr.get("title", "")), str(cr.get("summary", ""))]


func _on_cycle_compare() -> void:
	var keys := InventoryManager.evidence.keys()
	var others: Array[String] = []
	for k: Variant in keys:
		var s := str(k)
		if s != _selected_ev_id:
			others.append(s)
	if others.is_empty():
		return
	var cur_i := others.find(_compare_ev_id)
	_compare_ev_id = others[(cur_i + 1) % others.size()]
	_deduction_lbl.text = ""
	refresh()


func _on_link_contradiction() -> void:
	var res := GameStateManager.try_link_evidence(_selected_ev_id, _compare_ev_id)
	if bool(res.get("matched", false)):
		PamanaUITheme.play_sfx("success")
		_deduction_lbl.add_theme_color_override("font_color", COL_EMERALD_INK)
		_deduction_lbl.text = "[PROVEN] %s" % str(res.get("title", ""))
		_readiness_lbl.text = "Rescue Readiness: %d/3" % GameStateManager.get_rescue_readiness_count()
	else:
		PamanaUITheme.play_sfx("error")
		_deduction_lbl.add_theme_color_override("font_color", COL_CRIMSON_INK)
		_deduction_lbl.text = str(res.get("summary", "No contradiction found."))


func _select_map_node(area_id: String) -> void:
	_selected_map_id = area_id
	_refresh_world_map()


func _refresh_world_map() -> void:
	var cur := WorldRouter.current_area_id
	for mn: Dictionary in MAP_NODES:
		if str(mn["id"]) == cur:
			# Anchor bottom point of 16x24 teardrop pin right onto the landmark coordinates
			_map_pin.position = (mn["pos"] as Vector2) - Vector2(8, 24)
			break

	var active_q := QuestManager.get_active_quest()
	var quest_area := str(active_q.get("area", "map01a_farm"))
	for mn: Dictionary in MAP_NODES:
		if str(mn["id"]) == quest_area:
			_quest_pin.position = (mn["pos"] as Vector2) + Vector2(6, -18)
			break

	var sel_node: Dictionary = MAP_NODES[0]
	for mn: Dictionary in MAP_NODES:
		if str(mn["id"]) == _selected_map_id:
			sel_node = mn
			break
	if _sel_ring:
		_sel_ring.position = (sel_node["pos"] as Vector2) - Vector2(9, 9)

	var can_ft := bool(sel_node["fast_travel"])
	var gate := WorldRouter.can_access_area(str(sel_node["id"]))
	var unlocked := bool(gate.get("allowed", false))
	var disc := WorldRouter.is_area_discovered(str(sel_node["id"]))
	var is_here := (str(sel_node["id"]) == cur)
	if is_here:
		_map_info_lbl.text = "Here: %s — %s" % [str(sel_node["label"]), str(sel_node["desc"])]
		_fast_travel_btn.text = "You Are Here"
		_fast_travel_btn.disabled = true
	elif not unlocked:
		_map_info_lbl.text = "%s — Locked: %s" % [str(sel_node["label"]), str(gate.get("reason", "Advance story first."))]
		_fast_travel_btn.text = "Locked"
		_fast_travel_btn.disabled = true
	elif can_ft and disc:
		_map_info_lbl.text = "Unlocked: %s — Ready for Fast Travel" % str(sel_node["label"])
		_fast_travel_btn.text = "Fast Travel"
		_fast_travel_btn.disabled = false
	elif not can_ft:
		_map_info_lbl.text = "%s — Enter via exterior doorway." % str(sel_node["label"])
		_fast_travel_btn.text = "Interior Only"
		_fast_travel_btn.disabled = true
	else:
		_map_info_lbl.text = "%s — Explore on foot first to unlock." % str(sel_node["label"])
		_fast_travel_btn.text = "Locked"
		_fast_travel_btn.disabled = true


func _on_fast_travel_pressed() -> void:
	if _selected_map_id == WorldRouter.current_area_id:
		return
	if not WorldRouter.is_area_unlocked(_selected_map_id) or not WorldRouter.is_area_discovered(_selected_map_id):
		return
	var dest := _selected_map_id
	PamanaUITheme.play_sfx("confirm")
	close_modal()
	fast_travel_requested.emit(dest)
	WorldRouter.travel_to(dest, "default")
