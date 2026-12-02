extends Node
## Standalone F6 Preview Scene for Voiced Narrative Intro Part 1 & Part 2.
## Press F6 on res://cutscenes/intro_part1_and_2_preview.tscn in Godot Editor to:
##   - Play Intro Part 1 ("The Promise") -> seamlessly hand off into real-time Intro Part 2 ("Arrival at Elias's Farm")
##   - Jump directly to Intro Part 1 or Intro Part 2
##   - Switch Male (Marco) / Female (Lia) voice & sprite variants

var _cutscene1: CutscenePrologueOverlay
var _menu_panel: PanelContainer
var _status_lbl: Label
var _chain_to_part2: bool = true


func _ready() -> void:
	var bg_layer := CanvasLayer.new()
	bg_layer.layer = 1
	add_child(bg_layer)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#0b1410")
	bg_layer.add_child(bg)

	_build_panel(bg_layer)

	_cutscene1 = CutscenePrologueOverlay.new()
	_cutscene1.cutscene_finished.connect(_on_part1_finished)
	add_child(_cutscene1)

	_refresh_status()


func _build_panel(parent_layer: CanvasLayer) -> void:
	_menu_panel = PanelContainer.new()
	_menu_panel.position = Vector2(116, 68)
	_menu_panel.size = Vector2(408, 224)
	_menu_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	parent_layer.add_child(_menu_panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	_menu_panel.add_child(vb)

	var title := Label.new()
	title.text = "PAMANA — Intro Part 1 & Part 2 Preview"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 11)
	title.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	vb.add_child(title)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 8)
	_status_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	vb.add_child(_status_lbl)

	var full_btn := Button.new()
	full_btn.text = "Play Full Intro (Part 1 → Part 2)"
	PamanaUITheme.style_button(full_btn, "primary", Vector2(280, 26), "continue")
	full_btn.pressed.connect(func():
		_chain_to_part2 = true
		_start_fresh_and_play_part1()
	)
	var r0 := HBoxContainer.new()
	r0.alignment = BoxContainer.ALIGNMENT_CENTER
	r0.add_child(full_btn)
	vb.add_child(r0)

	var row1 := HBoxContainer.new()
	row1.alignment = BoxContainer.ALIGNMENT_CENTER
	row1.add_theme_constant_override("separation", 8)
	vb.add_child(row1)

	var p1_btn := Button.new()
	p1_btn.text = "Intro Part 1 Only"
	PamanaUITheme.style_button(p1_btn, "secondary", Vector2(146, 24), "dialogue")
	p1_btn.pressed.connect(func():
		_chain_to_part2 = false
		_start_fresh_and_play_part1()
	)
	row1.add_child(p1_btn)

	var p2_btn := Button.new()
	p2_btn.text = "Intro Part 2 Only (Farm)"
	PamanaUITheme.style_button(p2_btn, "secondary", Vector2(160, 24), "sprout")
	p2_btn.pressed.connect(_launch_part2_on_farm)
	row1.add_child(p2_btn)

	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 8)
	vb.add_child(row2)

	var swap_btn := Button.new()
	swap_btn.text = "Toggle Male / Female MC"
	PamanaUITheme.style_button(swap_btn, "secondary", Vector2(174, 24), "dialogue")
	swap_btn.pressed.connect(func():
		var next_g := "female" if GameStateManager.mc_gender == "male" else "male"
		GameStateManager.set_protagonist(next_g, "Lia" if next_g == "female" else "Marco")
		_refresh_status()
	)
	row2.add_child(swap_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Main Menu"
	PamanaUITheme.style_button(menu_btn, "minimal", Vector2(104, 24), "back")
	menu_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://ui/main_menu.tscn"))
	row2.add_child(menu_btn)


func _refresh_status() -> void:
	if _status_lbl:
		_status_lbl.text = "Active Protagonist: %s (%s) • 6 Unique Illustrated Scenes (Part 1) + Live Farm Arrival (Part 2)" % [
			GameStateManager.mc_name,
			GameStateManager.mc_gender.capitalize(),
		]


func _start_fresh_and_play_part1() -> void:
	GameStateManager.start_fresh_game(GameStateManager.mc_gender, GameStateManager.mc_name)
	if _menu_panel:
		_menu_panel.visible = false
	_cutscene1.play_prologue()


func _launch_part2_on_farm() -> void:
	GameStateManager.start_fresh_game(GameStateManager.mc_gender, GameStateManager.mc_name)
	GameStateManager.mark_cutscene_played("cutscene_01")
	GameStateManager.mark_cutscene_played("CS_INTRO_01")
	GameStateManager.set_intro_part2_pending(true)
	WorldRouter.travel_to("map01a_farm", "intro_north")


func _on_part1_finished(_skipped: bool) -> void:
	if _chain_to_part2:
		GameStateManager.mark_cutscene_played("cutscene_01")
		GameStateManager.mark_cutscene_played("CS_INTRO_01")
		GameStateManager.set_intro_part2_pending(true)
		WorldRouter.travel_to("map01a_farm", "intro_north")
		return
	_refresh_status()
	if _menu_panel:
		_menu_panel.visible = true
