extends Node
## Standalone Godot Editor (F6) Preview Launcher for PAMANA Good & Bad Ending Cutscenes
## Plays Cutscene #5 ("Good Ending — A Home Worth Keeping") and Cutscene #6 ("Bad Ending — Promise Unfulfilled"),
## then hands off cleanly to EndingCreditsScreen ("good" / "bad" / "credits").

var _hud: Map01AHud = null
var _ending_dir: EndingCutsceneDirector = null
var _overlay: CanvasLayer = null
var _status_lbl: Label = null
var _gender: String = "male"


func _ready() -> void:
	GameStateManager.setup_mq6_preview_handoff(_gender, "", true, true, true)
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)

	_hud = Map01AHud.new()
	_hud.setup(func(): pass)
	ui.add_child(_hud)

	_ending_dir = EndingCutsceneDirector.new()
	add_child(_ending_dir)
	_ending_dir.bind_hud(_hud)
	_build_preview_bar()


func _build_preview_bar() -> void:
	_overlay = CanvasLayer.new()
	_overlay.layer = 60
	add_child(_overlay)

	var bar := PanelContainer.new()
	bar.position = Vector2(8, 318)
	bar.size = Vector2(624, 36)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#102118", 0.94)
	sb.border_color = Color("#d89a3c")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	bar.add_theme_stylebox_override("panel", sb)
	_overlay.add_child(bar)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 6)
	bar.add_child(hb)

	var btns := [
		["Good Ending (#5)", func(): _play("good")],
		["Bad Ending (#6)", func(): _play("bad")],
		["Credits", func(): _hud.open_ending("credits")],
		["Toggle MC (Marco/Lia)", func(): _toggle_mc()],
	]
	for spec: Array in btns:
		var b := Button.new()
		b.text = str(spec[0])
		b.add_theme_font_size_override("font_size", 7)
		b.pressed.connect(spec[1] as Callable)
		hb.add_child(b)

	_status_lbl = Label.new()
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_status_lbl.add_theme_font_size_override("font_size", 7)
	_status_lbl.add_theme_color_override("font_color", Color("#f2d58a"))
	_status_lbl.text = "Endings Ready (%s + %s)" % [GameStateManager.mc_name, GameStateManager.get_active_guide_name()]
	hb.add_child(_status_lbl)


func _play(kind: String) -> void:
	if _ending_dir and not _ending_dir.is_playing():
		_ending_dir.request_ending(kind)
		_status_lbl.text = "Playing %s Ending (%s)" % [kind.capitalize(), GameStateManager.mc_name]


func _toggle_mc() -> void:
	_gender = "female" if _gender == "male" else "male"
	GameStateManager.setup_mq6_preview_handoff(_gender, "", true, true, true)
	_status_lbl.text = "Endings Ready (%s + %s)" % [GameStateManager.mc_name, GameStateManager.get_active_guide_name()]
