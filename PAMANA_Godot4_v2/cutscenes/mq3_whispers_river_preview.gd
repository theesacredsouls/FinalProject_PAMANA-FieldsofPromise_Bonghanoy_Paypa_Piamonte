extends Node
## Standalone Godot Editor (F6) Preview Launcher for Main Quest 3 ("Whispers Along the River")
## Seeds verified MQ2-complete state on MAP 03 Riverside & Forest so you can preview
## CS_MQ03_01, CS_MQ03_02, CS_MQ03_03 with Maya (Male MC) or Miko (Female MC).

var _world: Node2D = null
var _overlay: CanvasLayer = null
var _gender: String = "male"
var _status_lbl: Label = null


func _ready() -> void:
	_build_preview_bar()
	_reload_world_state()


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
	hb.add_theme_constant_override("separation", 5)
	bar.add_child(hb)

	var btns := [
		["CS_MQ03_01", func(): _play_scene("CS_MQ03_01")],
		["CS_MQ03_02", func(): _play_scene("CS_MQ03_02")],
		["CS_MQ03_03", func(): _play_scene("CS_MQ03_03")],
		["Toggle MC/Guide", func(): _toggle_gender()],
		["Interactive", func(): _hide_bar_for_play()],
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
	hb.add_child(_status_lbl)


func _reload_world_state() -> void:
	if _world and is_instance_valid(_world):
		_world.queue_free()
		await get_tree().process_frame
	GameStateManager.setup_mq3_preview_handoff(_gender, "")
	TimeManager.set_time(4, 540.0, true)
	var packed := load("res://world/map03_riverside_forest.tscn") as PackedScene
	_world = packed.instantiate() as Node2D
	add_child(_world)
	await get_tree().process_frame
	_update_status("MQ3 Preview Ready (%s + %s)" % [GameStateManager.mc_name, GameStateManager.get_active_guide_name()])


func _play_scene(scene_id: String) -> void:
	await _reload_world_state()
	QuestManager.commit_sq31_tomatoes_planted()
	if scene_id in ["CS_MQ03_02", "CS_MQ03_03"]:
		QuestManager.commit_cs_mq03_01()
		for i in range(QuestManager.MQ3_GUIDE_WAYPOINTS.size()):
			QuestManager.validate_sq32_waypoint(i)
		QuestManager.record_sq33_survey_marker("ev_survey_marker_1", "Riverside Survey Marker (Δ-01)", "Marker 1")
		QuestManager.record_sq33_survey_marker("ev_survey_marker_2", "Forest Trail Survey Marker (Δ-02)", "Marker 2")
		QuestManager.record_sq33_survey_marker("ev_survey_marker_3", "Distant Survey Marker (Δ-03)", "Marker 3")
		QuestManager.commit_sq33_comparison()
	if scene_id == "CS_MQ03_03":
		QuestManager.commit_cs_mq03_02()
	var dir := _world.get_node_or_null("MQ3CutsceneDirector") as MQ3CutsceneDirector
	if dir == null:
		dir = MQ3CutsceneDirector.new()
		dir.name = "MQ3CutsceneDirector"
		_world.add_child(dir)
		var p_node := _world.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
		var hud := _world.get("_hud") as Map01AHud
		var npc_coord := _world.get("_npc_coord") as NpcSceneCoordinator
		dir.bind_world(_world, p_node, hud, npc_coord)
	if dir:
		dir.request_scene(scene_id, true)
		_update_status("Playing %s (%s)" % [scene_id, GameStateManager.get_active_guide_name()])


func _toggle_gender() -> void:
	_gender = "female" if _gender == "male" else "male"
	_reload_world_state()


func _hide_bar_for_play() -> void:
	if _overlay:
		_overlay.visible = false


func _update_status(txt: String) -> void:
	if _status_lbl:
		_status_lbl.text = txt
