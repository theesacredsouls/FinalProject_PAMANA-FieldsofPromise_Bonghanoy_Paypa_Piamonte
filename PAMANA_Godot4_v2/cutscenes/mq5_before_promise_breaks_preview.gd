extends Node
## Standalone Godot Editor (F6) Preview Launcher for Main Quest 5 ("Before the Promise Breaks")
## Seeds the verified MQ4-completed handoff state in Barangay Hall Interior so you can preview
## CS_MQ05_01, CS_MQ05_02, CS_MQ05_03, Rescue Readiness, or interactive SQ 5.1-5.3 immediately.

var _hall: Node2D = null
var _overlay: CanvasLayer = null
var _gender: String = "male"
var _sq1: bool = true
var _sq4: bool = false
var _sq5: bool = false
var _status_lbl: Label = null


func _ready() -> void:
	_build_preview_bar()
	_reload_hall_state()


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
		["CS_MQ05_01", func(): _play_scene("CS_MQ05_01")],
		["CS_MQ05_02", func(): _play_scene("CS_MQ05_02")],
		["CS_MQ05_03", func(): _play_scene("CS_MQ05_03")],
		["Readiness", func(): _open_readiness()],
		["Toggle MC", func(): _toggle_gender()],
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


func _reload_hall_state() -> void:
	if _hall and is_instance_valid(_hall):
		_hall.queue_free()
		await get_tree().process_frame
	GameStateManager.setup_mq5_preview_handoff(_gender, "", _sq1, _sq4, _sq5)
	var packed := load("res://world/map02_barangay_hall_interior.tscn") as PackedScene
	_hall = packed.instantiate() as Node2D
	add_child(_hall)
	await get_tree().process_frame
	_update_status("MQ5 Preview Ready (%s + %s)" % [GameStateManager.mc_name, GameStateManager.get_active_guide_name()])


func _play_scene(scene_id: String) -> void:
	await _reload_hall_state()
	if scene_id == "CS_MQ05_02":
		GameStateManager.mq5_state["sq51_reviewed_docs"] = ["doc_correspondence_chavez_a", "doc_correspondence_intermediary_b"]
		GameStateManager.mq5_state["sq51_compared"] = true
		QuestManager.commit_cs_mq05_01()
		QuestManager.commit_sq51_link()
		GameStateManager.mq5_state["sq52_records_verified"] = true
	elif scene_id == "CS_MQ05_03":
		GameStateManager.mq5_state["sq51_reviewed_docs"] = ["doc_correspondence_chavez_a", "doc_correspondence_intermediary_b"]
		GameStateManager.mq5_state["sq51_compared"] = true
		QuestManager.commit_cs_mq05_01()
		QuestManager.commit_sq51_link()
		GameStateManager.mq5_state["sq52_records_verified"] = true
		QuestManager.commit_cs_mq05_02()
		QuestManager.commit_sq53_report()
	var dir := _hall.get_node_or_null("MQ5CutsceneDirector") as MQ5CutsceneDirector
	if dir == null:
		dir = MQ5CutsceneDirector.new()
		dir.name = "MQ5CutsceneDirector"
		_hall.add_child(dir)
		var p_node := _hall.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
		var hud := _hall.get("_hud") as Map01AHud
		var npc_coord := _hall.get("_npc_coord") as NpcSceneCoordinator
		dir.bind_world(_hall, p_node, hud, npc_coord, Callable(), func(): _open_readiness())
	if dir:
		dir.request_scene(scene_id, true)
		_update_status("Playing %s" % scene_id)


func _open_readiness() -> void:
	await _reload_hall_state()
	GameStateManager.setup_mq6_preview_handoff(_gender, "", _sq1, _sq4, _sq5)
	var modal := _hall.get_node_or_null("UI/RescueReadinessModal") as RescueReadinessModal
	if modal == null:
		var ui_layer := _hall.get_node_or_null("UI")
		if ui_layer:
			modal = RescueReadinessModal.new()
			modal.name = "RescueReadinessModal"
			ui_layer.add_child(modal)
	if modal:
		modal.open_readiness()
		_update_status("Rescue Readiness Opened")


func _toggle_gender() -> void:
	_gender = "female" if _gender == "male" else "male"
	_reload_hall_state()


func _hide_bar_for_play() -> void:
	if _overlay:
		_overlay.visible = false


func _update_status(txt: String) -> void:
	if _status_lbl:
		_status_lbl.text = txt
