extends CanvasLayer
## PAMANA Seamless Heritage Loading Screen & Map Transitions (Autoload: LoadingTransition)
## - Featured 6-second transition (Continue Journey, New Game post-prologue, Load Game -> Resume Journey):
##   Reuses live animated MainMenuBackground (softly blurred & dimmed), live 48-frame PAMANA logo,
##   Category 09 ornate progress bar + clipped emerald-to-gold fill, 32-frame root-aligned Palay rice growth
##   (1..16 growth synced with progress, 17..32 golden harvest sway), and rotating 3-second Heritage Serif tips.
## - Preserves fast lightweight overlay transitions for regular in-game door/area portals.

signal featured_transition_started(title_txt: String)
signal featured_transition_tip_changed(tip_index: int, tip_text: String)
signal featured_transition_finished(scene_path: String)

const BG_PATH := "res://art/ui/c10_loading/PAMANA_C10_01_Loading_Background.png"
const C17_DIR := "res://art/ui/c17_anim/"
const LOADING_UI_DIR := "res://art/loading_ui/"
const RICE_GROWTH_DIR := "res://art/loading_ui/rice_growth/"
const MENU_LOGO_DIR := "res://art/menu_ui/logo/"
const FONT_REGULAR_PATH := "res://art/fonts/heritage_serif_regular.ttf"
const FONT_BOLD_PATH := "res://art/fonts/heritage_serif_bold.ttf"
const FONT_ITALIC_PATH := "res://art/fonts/heritage_serif_italic.ttf"
const FONT_PESO_FALLBACK_PATH := "res://art/fonts/heritage_serif_peso_fallback.ttf"

const LOGO_FRAME_COUNT := 48
const LOGO_FPS := 8.0
const RICE_GROWTH_COUNT := 16
const RICE_SWAY_COUNT := 16
const RICE_TOTAL_COUNT := 32
const RICE_SWAY_FPS := 8.0

const DEFAULT_FEATURED_DURATION := 6.0
const TIP_ROTATION_INTERVAL := 3.0
const TIP_FADE_DUR := 0.32
const FADE_IN_DUR := 0.42
const FADE_OUT_DUR := 0.48

# Exact natural proportions from Category 09 trimmed PNGs:
# loading_bar_frame.png : 1280x61 (ar=20.9836) -> 378x18 (ar=21.0000, 0.08% err)
# Inner emerald cavity  : x=0.0578..0.9406 (22..356 -> 334px), y=0.2295..0.7705 (4..14 -> 10px)
const BAR_FRAME_POS := Vector2(131.0, 238.0)
const BAR_FRAME_SIZE := Vector2(378.0, 18.0)
const BAR_CAVITY_POS := Vector2(22.0, 4.0)
const BAR_CAVITY_SIZE := Vector2(334.0, 10.0)

const BLUR_DIM_SHADER_CODE := """
shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float blur_radius : hint_range(0.0, 4.0) = 1.75;
uniform vec4 dim_color : source_color = vec4(0.04, 0.11, 0.07, 1.0);
uniform float dim_amount : hint_range(0.0, 1.0) = 0.40;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.38;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_radius;
	vec4 col = texture(screen_tex, SCREEN_UV) * 0.24;
	col += texture(screen_tex, SCREEN_UV + vec2( px.x,  0.0)) * 0.12;
	col += texture(screen_tex, SCREEN_UV + vec2(-px.x,  0.0)) * 0.12;
	col += texture(screen_tex, SCREEN_UV + vec2( 0.0,  px.y)) * 0.12;
	col += texture(screen_tex, SCREEN_UV + vec2( 0.0, -px.y)) * 0.12;
	col += texture(screen_tex, SCREEN_UV + vec2( px.x,  px.y)) * 0.07;
	col += texture(screen_tex, SCREEN_UV + vec2(-px.x,  px.y)) * 0.07;
	col += texture(screen_tex, SCREEN_UV + vec2( px.x, -px.y)) * 0.07;
	col += texture(screen_tex, SCREEN_UV + vec2(-px.x, -px.y)) * 0.07;

	vec2 d = (SCREEN_UV - vec2(0.5, 0.48)) * vec2(1.15, 1.05);
	float vig = clamp(dot(d, d) * vignette_strength * 2.0, 0.0, 0.55);
	vec3 dimmed = mix(col.rgb, dim_color.rgb, clamp(dim_amount + vig, 0.0, 0.85));
	COLOR = vec4(dimmed, 1.0);
}
"""

const RADIAL_GLOW_SHADER_CODE := """
shader_type canvas_item;
uniform vec4 glow_color : source_color = vec4(0.98, 0.82, 0.38, 0.22);
void fragment() {
	vec2 d = (UV - vec2(0.5)) * vec2(2.0, 2.0);
	float falloff = clamp(1.0 - dot(d, d), 0.0, 1.0);
	falloff = falloff * falloff;
	COLOR = vec4(glow_color.rgb, glow_color.a * falloff);
}
"""

const BAR_SHIMMER_SHADER_CODE := """
shader_type canvas_item;
uniform vec4 shimmer_color : source_color = vec4(1.0, 0.97, 0.78, 0.45);
void fragment() {
	float edge = sin(UV.x * 3.14159265);
	COLOR = vec4(shimmer_color.rgb, shimmer_color.a * edge * edge);
}
"""

const TIPS: Array[String] = [
	"Water planted crops daily — watered crops grow overnight when you rest.",
	"Visit Nestor's & Nelson's stalls in Barangay Mercado to trade seeds and harvest.",
	"Open your Satchel [I] to inspect items, seeds, and repair supplies.",
	"Check your Heritage Journal [J] to compare evidence and track quests.",
	"Speak with villagers across morning, afternoon, and evening to uncover clues.",
]

const FEATURED_TIPS: Array[Dictionary] = [
	{"tag": "FARMING TIP", "text": "Water planted plots before resting — nourished crops grow overnight and yield stronger harvests."},
	{"tag": "HERITAGE NOTE", "text": "Palay has anchored generations of Barrio San Isidro families, turning patient daily labor into shared abundance."},
	{"tag": "FIELD ADVICE", "text": "Press [I] to organize your Farmer's Satchel and drag favorite seeds onto Quick Slots [3] and [4]."},
	{"tag": "HERITAGE NOTE", "text": "Kuya Elias kept meticulous notes on soil, weather, and land titles — every clue in his farmhouse matters."},
	{"tag": "FARMING TIP", "text": "Clear tangled weeds, broken branches, and stones early to restore neglected plots to fertile soil."},
	{"tag": "FIELD ADVICE", "text": "Open your Heritage Journal [J] to link clues on the Evidence Board and review active barangay requests."},
	{"tag": "FARMING TIP", "text": "Visit Mang Nestor and Nelson at the Barangay Mercado to stock seasonal seeds and sell fresh produce."},
	{"tag": "HERITAGE NOTE", "text": "In Filipino rural towns, bayanihan begins when neighbors lend tools, timber, and trust to one another."},
	{"tag": "FIELD ADVICE", "text": "Forging stronger tools at the Pandayan Workshop speeds up tilling, watering, and homestead repairs."},
	{"tag": "FARMING TIP", "text": "Refill your Watering Can at the courtyard well whenever it runs low during morning chores."},
	{"tag": "HERITAGE NOTE", "text": "Every fence mended and furrow tended honors the promise left behind in the soil of this family homestead."},
	{"tag": "FIELD ADVICE", "text": "Talk with villagers at different hours — morning, afternoon, and dusk routines reveal new stories."},
]

# Legacy fast portal overlay nodes
var _root: Control
var _bg_rect: TextureRect
var _dim_rect: ColorRect
var _card_panel: PanelContainer
var _anim_rect: TextureRect
var _title_lbl: Label
var _tip_lbl: Label
var _progress_bar: ProgressBar

# Featured seamless 6s loading screen nodes
var _featured_root: Control
var _live_bg: MainMenuBackground
var _blur_copy: BackBufferCopy
var _blur_rect: ColorRect
var _logo_glow: ColorRect
var _logo_rect: TextureRect
var _rice_rect: TextureRect
var _rice_ground_rule: ColorRect
var _feat_title_lbl: Label
var _feat_pct_lbl: Label
var _bar_frame_rect: TextureRect
var _bar_clip: Control
var _bar_fill_rect: TextureRect
var _bar_shimmer: ColorRect
var _tip_plaque: PanelContainer
var _tip_inner: Control
var _tip_kicker_lbl: Label
var _tip_divider: ColorRect
var _tip_body_lbl: Label

# Fonts & textures
var _font_regular: Font
var _font_bold: Font
var _font_italic: Font
var _logo_frames: Array[Texture2D] = []
var _rice_stage_frames: Array[Texture2D] = [] # 32 frames: 0..15 growth, 16..31 golden sway
var _rice_frames: Array[Texture2D] = []       # legacy C17 frames for fast portal overlay
var _sway_frames: Array[Texture2D] = []
const SWAY_PINGPONG := [0, 1, 2, 3, 4, 5, 4, 3, 2, 1]

# Runtime state
var _active: bool = false
var _featured_active: bool = false
var _mode: String = "overlay" # "full" | "overlay" | "featured"
var _progress: float = 0.0
var _anim_timer: float = 0.0
var _sway_idx: int = 0
var _tip_idx: int = 0

var _logo_elapsed: float = 0.0
var _logo_frame_idx: int = -1
var _rice_sway_elapsed: float = 0.0
var _rice_frame_idx: int = -1
var _feat_elapsed: float = 0.0
var _feat_tip_timer: float = 0.0
var _feat_tip_order: Array[int] = []
var _feat_tip_cursor: int = 0
var _feat_tip_swapping: bool = false
var _feat_current_tip_text: String = ""
var _feat_tip_changes: int = 0
var _last_featured_duration: float = 0.0


func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_fonts()
	_preload_frames()
	_build_ui()


func _load_fonts() -> void:
	var peso_fb := FontFile.new()
	if peso_fb.load_dynamic_font(FONT_PESO_FALLBACK_PATH) != OK:
		peso_fb = null

	var f_reg := FontFile.new()
	if f_reg.load_dynamic_font(FONT_REGULAR_PATH) == OK:
		if peso_fb != null:
			f_reg.fallbacks = [peso_fb]
		_font_regular = f_reg
	else:
		_font_regular = ThemeDB.fallback_font

	var f_bold := FontFile.new()
	if f_bold.load_dynamic_font(FONT_BOLD_PATH) == OK:
		if peso_fb != null:
			f_bold.fallbacks = [peso_fb]
		_font_bold = f_bold
	else:
		_font_bold = _font_regular

	var f_ital := FontFile.new()
	if f_ital.load_dynamic_font(FONT_ITALIC_PATH) == OK:
		if peso_fb != null:
			f_ital.fallbacks = [peso_fb]
		_font_italic = f_ital
	else:
		_font_italic = _font_regular


func _preload_frames() -> void:
	for i in range(1, 13):
		var t := PamanaUITheme.load_tex("%sPAMANA_C17_rice_growth_%02d.png" % [C17_DIR, i])
		if t:
			_rice_frames.append(t)
	for i in range(1, 7):
		var t := PamanaUITheme.load_tex("%sPAMANA_C17_seedling_sway_%02d.png" % [C17_DIR, i])
		if t:
			_sway_frames.append(t)


func _ensure_featured_assets() -> void:
	if _logo_frames.is_empty():
		for i in range(1, LOGO_FRAME_COUNT + 1):
			var lt := PamanaUITheme.load_tex("%slogo_F%02d.png" % [MENU_LOGO_DIR, i])
			if lt:
				_logo_frames.append(lt)
	if _rice_stage_frames.is_empty():
		for i in range(1, RICE_TOTAL_COUNT + 1):
			var rt := PamanaUITheme.load_tex("%srice_growth_%02d.png" % [RICE_GROWTH_DIR, i])
			if rt:
				_rice_stage_frames.append(rt)


func _build_ui() -> void:
	# ---------------------------------------------------------
	# 1. Legacy lightweight portal transition overlay
	# ---------------------------------------------------------
	_root = Control.new()
	_root.name = "PortalTransitionRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	_bg_rect = TextureRect.new()
	_bg_rect.position = Vector2(-4, -10)
	_bg_rect.size = Vector2(648, 380)
	_bg_rect.texture = PamanaUITheme.load_tex(BG_PATH)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_root.add_child(_bg_rect)

	_dim_rect = ColorRect.new()
	_dim_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim_rect.color = Color("#13241c", 0.92)
	_root.add_child(_dim_rect)

	_card_panel = PanelContainer.new()
	_card_panel.position = Vector2(150, 224)
	_card_panel.size = Vector2(340, 112)
	_card_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("timber"))
	_root.add_child(_card_panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	_card_panel.add_child(hbox)

	var anim_box := PanelContainer.new()
	anim_box.custom_minimum_size = Vector2(72, 72)
	anim_box.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("nested"))
	hbox.add_child(anim_box)

	_anim_rect = TextureRect.new()
	_anim_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_anim_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_anim_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	anim_box.add_child(_anim_rect)

	var vcol := VBoxContainer.new()
	vcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vcol.alignment = BoxContainer.ALIGNMENT_CENTER
	vcol.add_theme_constant_override("separation", 5)
	hbox.add_child(vcol)

	_title_lbl = Label.new()
	_title_lbl.text = "Traveling..."
	if _font_bold:
		_title_lbl.add_theme_font_override("font", _font_bold)
	_title_lbl.add_theme_font_size_override("font_size", 10)
	_title_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	vcol.add_child(_title_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 1.0
	_progress_bar.value = 0.0
	var c10_tr := PamanaUITheme.load_scaled_tex("res://art/ui/c10_loading/PAMANA_C10_progress_track.png", 0.34)
	var c10_fl := PamanaUITheme.load_scaled_tex("res://art/ui/c10_loading/PAMANA_C10_progress_fill.png", 0.34)
	if c10_tr and c10_fl:
		_progress_bar.add_theme_stylebox_override("background", PamanaUITheme.make_9slice(c10_tr, 8, 8, 5, 5, 2, 2, 2, 2))
		_progress_bar.add_theme_stylebox_override("fill", PamanaUITheme.make_9slice(c10_fl, 6, 6, 4, 4, 0, 0, 0, 0))
		_progress_bar.show_percentage = false
		_progress_bar.custom_minimum_size = Vector2(96, 14)
	else:
		PamanaUITheme.style_progress_bar(_progress_bar, "xp")
	vcol.add_child(_progress_bar)

	_tip_lbl = Label.new()
	_tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _font_regular:
		_tip_lbl.add_theme_font_override("font", _font_regular)
	_tip_lbl.add_theme_font_size_override("font_size", 8)
	_tip_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	vcol.add_child(_tip_lbl)


func _ensure_featured_ui() -> void:
	if _featured_root != null:
		return
	_ensure_featured_assets()

	_featured_root = Control.new()
	_featured_root.name = "FeaturedLoadingRoot"
	_featured_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_featured_root.visible = false
	_featured_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_featured_root)

	# Layer 1: Live Animated Main Menu Environment (reused directly, paused when hidden)
	_live_bg = MainMenuBackground.new()
	_live_bg.name = "LiveLoadingBackground"
	_live_bg.process_mode = Node.PROCESS_MODE_DISABLED
	_featured_root.add_child(_live_bg)

	# Layer 2: Soft Blur + Warm Forest-Emerald Dimming Veil & Vignette
	_blur_copy = BackBufferCopy.new()
	_blur_copy.name = "BgBlurCopy"
	_blur_copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	_featured_root.add_child(_blur_copy)

	_blur_rect = ColorRect.new()
	_blur_rect.name = "BgBlurDimVeil"
	_blur_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_blur_rect.color = Color(0.05, 0.11, 0.07, 0.56)
	_blur_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = BLUR_DIM_SHADER_CODE
	var smat := ShaderMaterial.new()
	smat.shader = sh
	smat.set_shader_parameter("blur_radius", 1.75)
	smat.set_shader_parameter("dim_color", Color(0.04, 0.10, 0.06, 1.0))
	smat.set_shader_parameter("dim_amount", 0.40)
	smat.set_shader_parameter("vignette_strength", 0.36)
	_blur_rect.material = smat
	_featured_root.add_child(_blur_rect)

	# Centered 640x360 composition stage (stays perfectly proportioned across 640x360 / 1280x720 / 1920x1080)
	var stage := Control.new()
	stage.name = "LoadingContentStage"
	stage.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	stage.offset_left = -320.0
	stage.offset_right = 320.0
	stage.offset_top = -180.0
	stage.offset_bottom = 180.0
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_featured_root.add_child(stage)

	# Soft radial warm dawn halo behind the logo (zero rectangular edges)
	_logo_glow = ColorRect.new()
	_logo_glow.name = "LogoSoftHalo"
	_logo_glow.position = Vector2(180, 0)
	_logo_glow.size = Vector2(280, 132)
	_logo_glow.color = Color.WHITE
	_logo_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glow_sh := Shader.new()
	glow_sh.code = RADIAL_GLOW_SHADER_CODE
	var glow_mat := ShaderMaterial.new()
	glow_mat.shader = glow_sh
	glow_mat.set_shader_parameter("glow_color", Color(0.98, 0.82, 0.38, 0.16))
	_logo_glow.material = glow_mat
	stage.add_child(_logo_glow)

	# Layer 3: Existing Live Animated PAMANA Logo (48 frames @ 8 FPS, exact 762x430 ratio -> 170x96)
	_logo_rect = TextureRect.new()
	_logo_rect.name = "LivePamanaLogo"
	_logo_rect.position = Vector2(235, 16)
	_logo_rect.size = Vector2(170, 96)
	_logo_rect.texture = _logo_frames[0] if not _logo_frames.is_empty() else null
	_logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_logo_rect)

	# Layer 4: Category 09 Root-Aligned Palay Rice Growth Centerpiece (96x96 centered above bar)
	_rice_rect = TextureRect.new()
	_rice_rect.name = "PalayRiceGrowth"
	_rice_rect.position = Vector2(272, 118)
	_rice_rect.size = Vector2(96, 96)
	_rice_rect.texture = _rice_stage_frames[0] if not _rice_stage_frames.is_empty() else null
	_rice_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_rice_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_rice_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_rice_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_rice_rect)

	# Delicate antique-gold soil baseline directly beneath the rice roots
	_rice_ground_rule = ColorRect.new()
	_rice_ground_rule.name = "RiceGroundAccent"
	_rice_ground_rule.position = Vector2(270, 211)
	_rice_ground_rule.size = Vector2(100, 1)
	_rice_ground_rule.color = Color(0.84, 0.67, 0.30, 0.52)
	_rice_ground_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_rice_ground_rule)

	# Layer 5: Destination / Status Caption + Live Percentage Readout (aligned cleanly to bar edges)
	_feat_title_lbl = Label.new()
	_feat_title_lbl.name = "LoadingTitleLabel"
	_feat_title_lbl.position = Vector2(138, 220)
	_feat_title_lbl.size = Vector2(314, 15)
	_feat_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_feat_title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font_bold:
		_feat_title_lbl.add_theme_font_override("font", _font_bold)
	_feat_title_lbl.add_theme_font_size_override("font_size", 9)
	_feat_title_lbl.add_theme_color_override("font_color", Color("#ffe68a"))
	_feat_title_lbl.add_theme_color_override("font_outline_color", Color("#0d1a11"))
	_feat_title_lbl.add_theme_constant_override("outline_size", 2)
	_feat_title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_feat_title_lbl)

	_feat_pct_lbl = Label.new()
	_feat_pct_lbl.name = "LoadingPercentLabel"
	_feat_pct_lbl.position = Vector2(452, 220)
	_feat_pct_lbl.size = Vector2(50, 15)
	_feat_pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_feat_pct_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_feat_pct_lbl.text = "0%"
	if _font_bold:
		_feat_pct_lbl.add_theme_font_override("font", _font_bold)
	_feat_pct_lbl.add_theme_font_size_override("font_size", 9)
	_feat_pct_lbl.add_theme_color_override("font_color", Color("#fbf3df"))
	_feat_pct_lbl.add_theme_color_override("font_outline_color", Color("#0d1a11"))
	_feat_pct_lbl.add_theme_constant_override("outline_size", 2)
	_feat_pct_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_feat_pct_lbl)

	# Layer 6: Category 09 Ornate Progress Bar Frame + Clipped Unstretched Gradient Fill
	_bar_frame_rect = TextureRect.new()
	_bar_frame_rect.name = "Category09BarFrame"
	_bar_frame_rect.position = BAR_FRAME_POS
	_bar_frame_rect.size = BAR_FRAME_SIZE
	_bar_frame_rect.texture = PamanaUITheme.load_tex(LOADING_UI_DIR + "loading_bar_frame.png")
	_bar_frame_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_bar_frame_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bar_frame_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bar_frame_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_bar_frame_rect)

	_bar_clip = Control.new()
	_bar_clip.name = "BarFillClip"
	_bar_clip.position = BAR_CAVITY_POS
	_bar_clip.size = Vector2(0.0, BAR_CAVITY_SIZE.y)
	_bar_clip.clip_contents = true
	_bar_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_frame_rect.add_child(_bar_clip)

	_bar_fill_rect = TextureRect.new()
	_bar_fill_rect.name = "Category09BarFill"
	_bar_fill_rect.position = Vector2.ZERO
	_bar_fill_rect.size = BAR_CAVITY_SIZE
	_bar_fill_rect.texture = PamanaUITheme.load_tex(LOADING_UI_DIR + "loading_bar_fill.png")
	_bar_fill_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_bar_fill_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bar_fill_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_bar_fill_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar_clip.add_child(_bar_fill_rect)

	# Soft feathered luminous gold highlight at leading edge of fill
	_bar_shimmer = ColorRect.new()
	_bar_shimmer.name = "BarLeadingGlow"
	_bar_shimmer.position = Vector2(0, 0)
	_bar_shimmer.size = Vector2(16, BAR_CAVITY_SIZE.y)
	_bar_shimmer.color = Color.WHITE
	_bar_shimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shim_sh := Shader.new()
	shim_sh.code = BAR_SHIMMER_SHADER_CODE
	var shim_mat := ShaderMaterial.new()
	shim_mat.shader = shim_sh
	shim_mat.set_shader_parameter("shimmer_color", Color(1.0, 0.97, 0.78, 0.42))
	_bar_shimmer.material = shim_mat
	_bar_clip.add_child(_bar_shimmer)

	# Layer 7: Rotating Heritage Farming Tips Plaque (440x58, centered cleanly at y=268..326)
	_tip_plaque = PanelContainer.new()
	_tip_plaque.name = "HeritageTipPlaque"
	_tip_plaque.position = Vector2(100, 268)
	_tip_plaque.size = Vector2(440, 58)
	_tip_plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plaque_sb := StyleBoxFlat.new()
	plaque_sb.bg_color = Color(0.055, 0.135, 0.088, 0.88)
	plaque_sb.border_color = Color(0.82, 0.65, 0.28, 0.78)
	plaque_sb.set_border_width_all(1)
	plaque_sb.set_corner_radius_all(4)
	plaque_sb.content_margin_left = 14
	plaque_sb.content_margin_right = 14
	plaque_sb.content_margin_top = 6
	plaque_sb.content_margin_bottom = 6
	plaque_sb.shadow_color = Color(0.01, 0.02, 0.01, 0.48)
	plaque_sb.shadow_size = 4
	plaque_sb.shadow_offset = Vector2(0, 2)
	_tip_plaque.add_theme_stylebox_override("panel", plaque_sb)
	stage.add_child(_tip_plaque)

	_tip_inner = Control.new()
	_tip_inner.name = "TipFadeGroup"
	_tip_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_plaque.add_child(_tip_inner)

	_tip_kicker_lbl = Label.new()
	_tip_kicker_lbl.name = "TipKicker"
	_tip_kicker_lbl.position = Vector2(0, 0)
	_tip_kicker_lbl.size = Vector2(412, 12)
	_tip_kicker_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_kicker_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if _font_bold:
		_tip_kicker_lbl.add_theme_font_override("font", _font_bold)
	_tip_kicker_lbl.add_theme_font_size_override("font_size", 7)
	_tip_kicker_lbl.add_theme_color_override("font_color", Color("#edd07c"))
	_tip_kicker_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_inner.add_child(_tip_kicker_lbl)

	_tip_divider = ColorRect.new()
	_tip_divider.name = "TipGoldRule"
	_tip_divider.position = Vector2(166, 15)
	_tip_divider.size = Vector2(80, 1)
	_tip_divider.color = Color(0.84, 0.67, 0.30, 0.52)
	_tip_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_inner.add_child(_tip_divider)

	_tip_body_lbl = Label.new()
	_tip_body_lbl.name = "TipBodyText"
	_tip_body_lbl.position = Vector2(0, 19)
	_tip_body_lbl.size = Vector2(412, 27)
	_tip_body_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_body_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_tip_body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if _font_italic:
		_tip_body_lbl.add_theme_font_override("font", _font_italic)
	_tip_body_lbl.add_theme_font_size_override("font_size", 8)
	_tip_body_lbl.add_theme_constant_override("line_spacing", 1)
	_tip_body_lbl.add_theme_color_override("font_color", Color("#faf2dc"))
	_tip_body_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip_inner.add_child(_tip_body_lbl)


func run_featured_transition(
	title_txt: String,
	scene_path: String,
	on_before_scene_swap: Callable = Callable(),
	on_after_scene_ready: Callable = Callable(),
	min_duration: float = DEFAULT_FEATURED_DURATION,
	time_tint: Color = Color.WHITE,
	logo_elapsed_start: float = 0.0
) -> bool:
	if _active:
		return false
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		push_warning("[LoadingTransition] Missing target scene: %s" % scene_path)
		return false

	_ensure_featured_ui()
	_active = true
	_featured_active = true
	_mode = "featured"
	_progress = 0.0
	_feat_elapsed = 0.0
	_feat_tip_timer = 0.0
	_feat_tip_swapping = false
	_feat_tip_changes = 0
	_last_featured_duration = 0.0
	_logo_elapsed = fposmod(logo_elapsed_start, float(LOGO_FRAME_COUNT) / LOGO_FPS)
	_logo_frame_idx = -1
	_rice_sway_elapsed = 0.0
	_rice_frame_idx = -1

	if _root:
		_root.visible = false

	_live_bg.process_mode = Node.PROCESS_MODE_ALWAYS
	_live_bg.visible = true
	_live_bg.set_time_tint(time_tint)

	_feat_title_lbl.text = title_txt if not title_txt.is_empty() else "Loading Journey..."
	_prepare_shuffled_tips()
	_apply_featured_tip(_feat_tip_order[0])
	_tip_inner.modulate = Color.WHITE
	_set_featured_progress(0.0)
	_update_logo_frame(0.0)
	_update_rice_frame(0.0)

	_featured_root.visible = true
	_featured_root.modulate = Color(1.0, 1.0, 1.0, 0.0)
	featured_transition_started.emit(title_txt)

	# 1. Start Godot's background worker thread immediately at t=0.0s to decode ~95% of the destination scene's
	#    textures in parallel while the main thread runs live bg, live logo, and rice growth at 60 FPS.
	# 2. Incrementally prewarm protagonist + area NPC SpriteFrames (1 anim function/frame) during t=0..4.4s.
	# 3. At t=5.0s, finalize the PackedScene cleanly (~120ms since background thread already decoded textures!)
	#    so at t=6.0s the loading screen hands off DIRECTLY into Map 1 with zero long hang.
	ResourceLoader.load_threaded_request(scene_path, "PackedScene", false, ResourceLoader.CACHE_MODE_REUSE)
	var prewarm_ids: Array[String] = []
	var gsm := get_node_or_null("/root/GameStateManager")
	if gsm and gsm.has_method("get_mc_char_id"):
		prewarm_ids.append(str(gsm.call("get_mc_char_id")))
	if gsm and gsm.has_method("get_active_guide_id"):
		prewarm_ids.append(str(gsm.call("get_active_guide_id")))
	if scene_path.contains("map01a_family_farm"):
		prewarm_ids.append("PAM-ALING-ROSA")
	CharacterLibrary.begin_incremental_prewarm(prewarm_ids)

	var scene_ready := false
	var loaded_packed: PackedScene = null
	var load_prog: Array = [0.0]
	var duration := maxf(1.0, min_duration)
	var start_msec := Time.get_ticks_msec()
	_feat_tip_timer = 0.0
	var next_tip_mark := TIP_ROTATION_INTERVAL

	# Smooth fade-in from Main Menu / Cutscene
	var ml := Engine.get_main_loop() as SceneTree
	if not PamanaUITheme._is_reduced_motion():
		var tw_in := create_tween()
		tw_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_in.tween_property(_featured_root, "modulate:a", 1.0, FADE_IN_DUR).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await tw_in.finished
	else:
		_featured_root.modulate.a = 1.0

	# Reset wall-clock right after fade-in so the 6-second bar & 3-second tip cadence stay exact
	start_msec = Time.get_ticks_msec()

	while true:
		if not ml:
			break
		await ml.process_frame
		var elapsed := float(Time.get_ticks_msec() - start_msec) / 1000.0
		_feat_elapsed = elapsed

		# Rotate tip cleanly every 3.0s (2 distinct tips during 6s; continues rotating if load extends)
		if elapsed >= (next_tip_mark - TIP_FADE_DUR) and (not scene_ready or elapsed < duration - 0.45):
			next_tip_mark += TIP_ROTATION_INTERVAL
			_trigger_next_tip_crossfade()

		# Incrementally prewarm 1 character animation function per frame while t < 4.4s
		if elapsed < (duration - 1.5):
			CharacterLibrary.step_incremental_prewarm()

		# Poll background thread; once loaded OR at t=5.0s (after background thread decoded assets), finalize cleanly (~120ms)
		if not scene_ready:
			var st := ResourceLoader.load_threaded_get_status(scene_path, load_prog)
			if st == ResourceLoader.THREAD_LOAD_LOADED:
				loaded_packed = ResourceLoader.load_threaded_get(scene_path) as PackedScene
				scene_ready = true
			elif elapsed >= (duration - 1.0) or st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
				loaded_packed = ResourceLoader.load(scene_path, "PackedScene", ResourceLoader.CACHE_MODE_REUSE) as PackedScene
				scene_ready = true

		# Smooth continuous eased progress across the 6s window; live bg, logo, and golden harvest rice loop continuously!
		var t_norm := clampf(elapsed / duration, 0.0, 1.0)
		var eased := t_norm * 0.72 + (t_norm * t_norm * (3.0 - 2.0 * t_norm)) * 0.28
		var display_p := eased if scene_ready else minf(eased, 0.96)
		_set_featured_progress(display_p)

		if scene_ready and elapsed >= duration:
			break

	_set_featured_progress(1.0)
	_last_featured_duration = float(Time.get_ticks_msec() - start_msec) / 1000.0

	if on_before_scene_swap.is_valid():
		on_before_scene_swap.call()

	if loaded_packed != null:
		get_tree().change_scene_to_packed(loaded_packed)
	else:
		get_tree().change_scene_to_file(scene_path)

	# Allow destination scene's _ready() and camera/spawn setup to settle invisibly behind the veil
	if ml:
		await ml.process_frame
		await ml.process_frame

	if on_after_scene_ready.is_valid():
		on_after_scene_ready.call()

	# Smooth fade-out directly into the live destination world
	if not PamanaUITheme._is_reduced_motion():
		var tw_out := create_tween()
		tw_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw_out.tween_property(_featured_root, "modulate:a", 0.0, FADE_OUT_DUR).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await tw_out.finished

	_featured_root.visible = false
	_featured_root.modulate = Color.WHITE
	_live_bg.visible = false
	_live_bg.process_mode = Node.PROCESS_MODE_DISABLED
	_featured_active = false
	_active = false
	featured_transition_finished.emit(scene_path)
	return true


func _prepare_shuffled_tips() -> void:
	_feat_tip_order.clear()
	for i in range(FEATURED_TIPS.size()):
		_feat_tip_order.append(i)
	_feat_tip_order.shuffle()
	_feat_tip_cursor = 0


func _apply_featured_tip(idx: int) -> void:
	var rec: Dictionary = FEATURED_TIPS[clampi(idx, 0, FEATURED_TIPS.size() - 1)]
	_tip_kicker_lbl.text = str(rec.get("tag", "HERITAGE NOTE"))
	_feat_current_tip_text = str(rec.get("text", ""))
	_tip_body_lbl.text = _feat_current_tip_text
	featured_transition_tip_changed.emit(idx, _feat_current_tip_text)


func _trigger_next_tip_crossfade() -> void:
	if _feat_tip_swapping or _feat_tip_order.is_empty():
		return
	_feat_tip_swapping = true
	_feat_tip_cursor = (_feat_tip_cursor + 1) % _feat_tip_order.size()
	var next_idx := _feat_tip_order[_feat_tip_cursor]
	_feat_tip_changes += 1

	if PamanaUITheme._is_reduced_motion():
		_apply_featured_tip(next_idx)
		_feat_tip_swapping = false
		return

	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_tip_inner, "modulate:a", 0.0, TIP_FADE_DUR).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if _featured_active:
			_apply_featured_tip(next_idx)
	)
	tw.tween_property(_tip_inner, "modulate:a", 1.0, TIP_FADE_DUR).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		_feat_tip_swapping = false
	)


func _set_featured_progress(p: float) -> void:
	_progress = clampf(p, 0.0, 1.0)
	var fill_w := BAR_CAVITY_SIZE.x * _progress
	if _bar_clip:
		_bar_clip.size = Vector2(fill_w, BAR_CAVITY_SIZE.y)
	if _bar_shimmer:
		_bar_shimmer.visible = fill_w > 10.0 and _progress < 0.995
		_bar_shimmer.position.x = maxf(0.0, fill_w - 14.0)
	if _feat_pct_lbl:
		_feat_pct_lbl.text = "%d%%" % int(round(_progress * 100.0))


func _update_logo_frame(delta: float) -> void:
	if not _logo_rect or _logo_frames.is_empty():
		return
	if PamanaUITheme._is_reduced_motion():
		if _logo_frame_idx != 0:
			_logo_frame_idx = 0
			_logo_rect.texture = _logo_frames[0]
		return
	_logo_elapsed = fposmod(_logo_elapsed + delta, float(LOGO_FRAME_COUNT) / LOGO_FPS)
	var next_idx := clampi(int(floor(_logo_elapsed * LOGO_FPS)), 0, _logo_frames.size() - 1)
	if next_idx != _logo_frame_idx:
		_logo_frame_idx = next_idx
		_logo_rect.texture = _logo_frames[next_idx]


func _update_rice_frame(delta: float) -> void:
	if not _rice_rect or _rice_stage_frames.is_empty():
		return
	var reduced := PamanaUITheme._is_reduced_motion()
	var idx := 0
	if reduced:
		idx = mini(RICE_GROWTH_COUNT - 1, _rice_stage_frames.size() - 1)
	elif _progress < 0.80:
		# Smoothly grow from golden seed (frame 0) -> lush stalks -> ripening golden panicles (frame 15)
		var g_norm := clampf(_progress / 0.80, 0.0, 1.0)
		idx = clampi(int(floor(g_norm * float(RICE_GROWTH_COUNT - 1))), 0, RICE_GROWTH_COUNT - 1)
	else:
		# Full golden harvest gently swaying with sparkles (frames 16..31), loops seamlessly if load extends
		_rice_sway_elapsed = fposmod(_rice_sway_elapsed + delta, float(RICE_SWAY_COUNT) / RICE_SWAY_FPS)
		var sway_off := clampi(int(floor(_rice_sway_elapsed * RICE_SWAY_FPS)), 0, RICE_SWAY_COUNT - 1)
		idx = mini(RICE_GROWTH_COUNT + sway_off, _rice_stage_frames.size() - 1)

	if idx != _rice_frame_idx:
		_rice_frame_idx = idx
		_rice_rect.texture = _rice_stage_frames[idx]


# ==============================================================================
# Legacy fast door/portal transition API (preserved 100% for regular map travel)
# ==============================================================================
func begin_transition(area_title: String, use_full_background: bool = true) -> void:
	if _featured_active:
		return
	_active = true
	_mode = "full" if use_full_background else "overlay"
	_progress = 0.0
	_anim_timer = 0.0
	_sway_idx = 0
	_bg_rect.visible = use_full_background
	_dim_rect.color = Color(0.06, 0.11, 0.08, 0.30) if use_full_background else Color("#13241c", 0.94)
	_title_lbl.text = "Traveling to %s..." % area_title if not area_title.is_empty() else "Loading..."
	_tip_idx = (_tip_idx + 1) % TIPS.size()
	_tip_lbl.text = TIPS[_tip_idx]
	_progress_bar.value = 0.12
	_refresh_anim_frame()
	_root.visible = true
	_root.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(_root, "modulate:a", 1.0, 0.14)


func set_progress(p: float) -> void:
	_progress = clampf(p, 0.0, 1.0)
	if _featured_active:
		_set_featured_progress(_progress)
		return
	if _progress_bar:
		_progress_bar.value = _progress
	_refresh_anim_frame()


func end_transition() -> void:
	if _featured_active or not _active:
		return
	set_progress(1.0)
	var ml := Engine.get_main_loop() as SceneTree
	if ml and not PamanaUITheme._is_reduced_motion():
		var tw := create_tween()
		tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(_root, "modulate:a", 0.0, 0.12)
		await ml.create_timer(0.13).timeout
	if is_instance_valid(_root):
		_root.visible = false
		_root.modulate = Color.WHITE
	_active = false


func is_active() -> bool:
	return _active


func is_featured_active() -> bool:
	return _featured_active


func get_featured_stats() -> Dictionary:
	return {
		"active": _featured_active,
		"progress": _progress,
		"elapsed": _feat_elapsed,
		"last_duration": _last_featured_duration,
		"tip_changes": _feat_tip_changes,
		"current_tip": _feat_current_tip_text,
		"logo_frame": _logo_frame_idx,
		"rice_frame": _rice_frame_idx,
	}


func _process(delta: float) -> void:
	if not _active:
		return
	if _featured_active and _featured_root and _featured_root.visible:
		_update_logo_frame(delta)
		_update_rice_frame(delta)
		if _logo_glow:
			_logo_glow.modulate.a = 0.85 + 0.15 * sin(_feat_elapsed * 2.1)
		if _bar_shimmer and _bar_shimmer.visible:
			_bar_shimmer.modulate.a = 0.75 + 0.25 * sin(_feat_elapsed * 5.5)
		return

	if not _root or not _root.visible:
		return
	if PamanaUITheme._is_reduced_motion():
		_refresh_anim_frame()
		return
	_anim_timer += delta
	if _anim_timer >= 0.20: # 5 fps matching Animation_Registry.json
		_anim_timer = 0.0
		_sway_idx = (_sway_idx + 1) % SWAY_PINGPONG.size()
		_refresh_anim_frame()


func _refresh_anim_frame() -> void:
	if not _anim_rect:
		return
	var reduced := PamanaUITheme._is_reduced_motion()
	if _mode == "full" and not _rice_frames.is_empty():
		var idx := 11 if reduced else clampi(int(round(_progress * float(_rice_frames.size() - 1))), 0, _rice_frames.size() - 1)
		_anim_rect.texture = _rice_frames[idx]
	elif not _sway_frames.is_empty():
		var frame_idx: int = 3 if reduced else int(SWAY_PINGPONG[_sway_idx % SWAY_PINGPONG.size()])
		_anim_rect.texture = _sway_frames[clampi(frame_idx, 0, _sway_frames.size() - 1)]
