extends Node
## Standalone runner for Cutscene #1 ("Promise and Separation").
## Press F6 in Godot Editor on res://cutscenes/cutscene_01_promise_and_separation.tscn
## to preview Cutscene #1 directly, switch Male/Female MC, replay, or continue to MAP 01A.

var _cutscene: CutscenePrologueOverlay
var _end_panel: PanelContainer
var _status_lbl: Label


func _ready() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#0b1410")
	var bg_layer := CanvasLayer.new()
	bg_layer.layer = 1
	bg_layer.add_child(bg)
	add_child(bg_layer)

	_build_review_panel(bg_layer)

	_cutscene = CutscenePrologueOverlay.new()
	_cutscene.cutscene_finished.connect(_on_finished)
	add_child(_cutscene)

	call_deferred("_start_cutscene")


func _start_cutscene() -> void:
	if _end_panel:
		_end_panel.visible = false
	_cutscene.play_prologue()


func _build_review_panel(parent_layer: CanvasLayer) -> void:
	_end_panel = PanelContainer.new()
	_end_panel.position = Vector2(140, 102)
	_end_panel.size = Vector2(360, 156)
	_end_panel.visible = false
	_end_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	parent_layer.add_child(_end_panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 8)
	_end_panel.add_child(vb)

	var title := Label.new()
	title.text = "Cutscene #1 — Promise and Separation"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 11)
	title.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	vb.add_child(title)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 8)
	_status_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	vb.add_child(_status_lbl)

	var row1 := HBoxContainer.new()
	row1.alignment = BoxContainer.ALIGNMENT_CENTER
	row1.add_theme_constant_override("separation", 8)
	vb.add_child(row1)

	var replay_btn := Button.new()
	replay_btn.text = "Replay Cutscene #1"
	PamanaUITheme.style_button(replay_btn, "primary", Vector2(140, 24), "continue")
	replay_btn.pressed.connect(_start_cutscene)
	row1.add_child(replay_btn)

	var swap_btn := Button.new()
	swap_btn.text = "Toggle Male / Female"
	PamanaUITheme.style_button(swap_btn, "secondary", Vector2(146, 24), "dialogue")
	swap_btn.pressed.connect(func():
		var next_g := "female" if GameStateManager.mc_gender == "male" else "male"
		GameStateManager.set_protagonist(next_g, "Lia" if next_g == "female" else "Marco")
		_start_cutscene()
	)
	row1.add_child(swap_btn)

	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 8)
	vb.add_child(row2)

	var farm_btn := Button.new()
	farm_btn.text = "Continue to Intro Part 2 (Farm)"
	PamanaUITheme.style_button(farm_btn, "secondary", Vector2(184, 24), "sprout")
	farm_btn.pressed.connect(func():
		GameStateManager.start_fresh_game(GameStateManager.mc_gender, GameStateManager.mc_name)
		GameStateManager.mark_cutscene_played("cutscene_01")
		GameStateManager.mark_cutscene_played("CS_INTRO_01")
		GameStateManager.set_intro_part2_pending(true)
		WorldRouter.travel_to("map01a_farm", "intro_north")
	)
	row2.add_child(farm_btn)

	var menu_btn := Button.new()
	menu_btn.text = "Main Menu"
	PamanaUITheme.style_button(menu_btn, "minimal", Vector2(96, 24), "back")
	menu_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://ui/main_menu.tscn"))
	row2.add_child(menu_btn)


func _on_finished(skipped: bool) -> void:
	if _status_lbl:
		_status_lbl.text = "%s • Protagonist: %s (%s)" % [
			"Skipped" if skipped else "Completed",
			GameStateManager.mc_name,
			GameStateManager.mc_gender.capitalize(),
		]
	if _end_panel:
		_end_panel.visible = true
