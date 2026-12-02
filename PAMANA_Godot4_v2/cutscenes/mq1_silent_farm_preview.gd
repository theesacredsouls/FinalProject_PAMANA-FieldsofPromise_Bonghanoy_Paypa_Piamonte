extends Node
## Standalone preview runner for Main Quest 1 — "The Silent Farm" real-time cutscenes.
## Press F6 in Godot Editor on res://cutscenes/mq1_silent_farm_preview.tscn to preview
## CS_MQ01_02 ("Aling Rosa's Warning") and CS_MQ01_03 ("Renewing the Promise") live on Map 01A,
## toggle Male / Female MC, or launch full manual MQ1 gameplay from SQ 1.1.

var _farm: Node2D = null
var _ui_layer: CanvasLayer
var _panel: PanelContainer
var _status_lbl: Label


func _ready() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 60
	add_child(_ui_layer)
	_build_preview_menu()


func _build_preview_menu() -> void:
	var bg := ColorRect.new()
	bg.name = "MenuBackdrop"
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color("#0c1712")
	_ui_layer.add_child(bg)

	_panel = PanelContainer.new()
	_panel.position = Vector2(116, 76)
	_panel.size = Vector2(408, 208)
	_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	_ui_layer.add_child(_panel)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 7)
	_panel.add_child(vb)

	var title := Label.new()
	title.text = "Main Quest 1 — The Silent Farm (Cutscene Preview)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 10)
	title.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	vb.add_child(title)

	_status_lbl = Label.new()
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_size_override("font_size", 8)
	_status_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	vb.add_child(_status_lbl)
	_refresh_status()

	var row1 := HBoxContainer.new()
	row1.alignment = BoxContainer.ALIGNMENT_CENTER
	row1.add_theme_constant_override("separation", 8)
	vb.add_child(row1)

	var b_rosa := Button.new()
	b_rosa.text = "Play CS_MQ01_02 (Rosa)"
	PamanaUITheme.style_button(b_rosa, "primary", Vector2(168, 24), "dialogue")
	b_rosa.pressed.connect(func(): _launch_cutscene_preview("CS_MQ01_02"))
	row1.add_child(b_rosa)

	var b_prom := Button.new()
	b_prom.text = "Play CS_MQ01_03 (Promise)"
	PamanaUITheme.style_button(b_prom, "primary", Vector2(174, 24), "quest")
	b_prom.pressed.connect(func(): _launch_cutscene_preview("CS_MQ01_03"))
	row1.add_child(b_prom)

	var row2 := HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 8)
	vb.add_child(row2)

	var b_mc := Button.new()
	b_mc.text = "Toggle Male / Female MC"
	PamanaUITheme.style_button(b_mc, "secondary", Vector2(168, 24), "continue")
	b_mc.pressed.connect(func():
		var next_g := "female" if GameStateManager.mc_gender == "male" else "male"
		GameStateManager.set_protagonist(next_g, "Lia" if next_g == "female" else "Marco")
		_refresh_status()
	)
	row2.add_child(b_mc)

	var b_play := Button.new()
	b_play.text = "Play Full MQ1 (SQ 1.1)"
	PamanaUITheme.style_button(b_play, "secondary", Vector2(174, 24), "sprout")
	b_play.pressed.connect(func():
		GameStateManager.start_fresh_game(GameStateManager.mc_gender, GameStateManager.mc_name)
		GameStateManager.mark_cutscene_played("cutscene_01")
		GameStateManager.mark_cutscene_played("CS_INTRO_02")
		WorldRouter.travel_to("map01a_farm", "default")
	)
	row2.add_child(b_play)

	var b_menu := Button.new()
	b_menu.text = "Return to Main Menu"
	PamanaUITheme.style_button(b_menu, "minimal", Vector2(150, 22), "back")
	b_menu.pressed.connect(func(): get_tree().change_scene_to_file("res://ui/main_menu.tscn"))
	vb.add_child(b_menu)


func _refresh_status() -> void:
	if _status_lbl:
		_status_lbl.text = "Protagonist: %s (%s • %s)" % [
			GameStateManager.mc_name,
			GameStateManager.mc_gender.capitalize(),
			GameStateManager.get_mc_char_id(),
		]


func _launch_cutscene_preview(scene_id: String) -> void:
	if _farm and is_instance_valid(_farm):
		_farm.queue_free()
		_farm = null
		await get_tree().process_frame

	# Stage clean authentic MQ1 prerequisites (repaired fence + 3 watered pechay tiles!)
	var g := GameStateManager.mc_gender
	var n := GameStateManager.mc_name
	GameStateManager.start_fresh_game(g, n)
	GameStateManager.mark_cutscene_played("cutscene_01")
	GameStateManager.mark_cutscene_played("CS_INTRO_02")
	TimeManager.set_time(1, 510.0, true) # 8:30 AM sunlit morning
	GameStateManager.mq1_state["interior_entered"] = true
	GameStateManager.mq1_state["clue_photo"] = true
	GameStateManager.mq1_state["clue_desk"] = true
	GameStateManager.mq1_state["clue_journal"] = true
	GameStateManager.mq1_state["sq11_enter_line_shown"] = true
	GameStateManager.mq1_state["sq12_intro_line_shown"] = true
	GameStateManager.mq1_state["sq12_wood_ready_line_shown"] = true
	GameStateManager.mq1_state["sq13_intro_line_shown"] = true
	GameStateManager.mq1_state["cleared_debris_ids"] = QuestManager.MQ1_STARTER_DEBRIS_IDS.duplicate()
	GameStateManager.mq1_state["fence_repaired"] = true
	QuestManager.completed_subquests = {"1.1": true, "1.2": true, "1.3": true}
	QuestManager.current_subquest_id = "1.4"

	# Stage actual 3 planted & watered starter pechay tiles
	WorldRouter.pending_farm_plots = []
	for cell: Vector2i in QuestManager.MQ1_DESIGNATED_SOIL_CELLS:
		WorldRouter.pending_farm_plots.append({
			"x": cell.x,
			"y": cell.y,
			"tilled": true,
			"watered": true,
			"watered_today_xp": true,
			"crop_id": "pechay",
			"watered_nights": 0,
			"mature": false,
		})

	if scene_id == "CS_MQ01_03":
		GameStateManager.mark_cutscene_played("CS_MQ01_02")
		GameStateManager.mq1_state["cs_mq01_02_done"] = true
		GameStateManager.mq1_state["rosa_met"] = true
		QuestManager.completed_subquests["1.4"] = true

	var bg := _ui_layer.get_node_or_null("MenuBackdrop") as ColorRect
	if bg:
		bg.visible = false
	_panel.visible = false

	var packed := load("res://world/map01a_family_farm.tscn") as PackedScene
	_farm = packed.instantiate() as Node2D
	add_child(_farm)
	await get_tree().process_frame
	await get_tree().process_frame

	var director: MQ1CutsceneDirector = null
	if _farm.has_method("get_cutscene_director"):
		director = _farm.call("get_cutscene_director") as MQ1CutsceneDirector
	if director == null:
		director = MQ1CutsceneDirector.new()
		director.name = "MQ1CutsceneDirector"
		_farm.add_child(director)
		var hud := _farm.get("_hud") as Map01AHud
		var npc_coord := _farm.get("_npc_coord") as NpcSceneCoordinator
		var farm_grid := _farm.get_node_or_null("FarmPlotGrid") as FarmPlotGrid
		var p_node := _farm.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
		director.bind_world(_farm, p_node, hud, npc_coord, farm_grid, Vector2(452, 114), Vector2(598, 356))
	var player := _farm.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
	if scene_id == "CS_MQ01_02" and player:
		player.global_position = Vector2(388, 372)
		player.facing = "right"
	elif scene_id == "CS_MQ01_03" and player:
		player.global_position = Vector2(598, 356)
		player.facing = "down"

	if director:
		director.cutscene_finished.connect(func(sid: String, skipped: bool):
			if _farm and is_instance_valid(_farm):
				_farm.queue_free()
				_farm = null
			if bg:
				bg.visible = true
			_panel.visible = true
			_status_lbl.text = "%s: %s • %s (%s)" % [
				sid,
				"Skipped" if skipped else "Completed",
				GameStateManager.mc_name,
				GameStateManager.mc_gender.capitalize(),
			]
		, CONNECT_ONE_SHOT)
		if not director.is_playing():
			director.request_scene(scene_id)
