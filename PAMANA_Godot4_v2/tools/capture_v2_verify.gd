extends Node

const PROJ_TOOLS := "C:/Users/ADMIN/.gemini/antigravity/scratch/PAMANA_Godot4_v2/tools/"


func _ready() -> void:
	await _run_captures()
	get_tree().quit(0)


func _run_captures() -> void:
	# 1. Load MAP 01A Exterior
	var farm_scene := load("res://world/map01a_family_farm.tscn") as PackedScene
	var farm := farm_scene.instantiate()
	add_child(farm)
	await _wait_frames(5)

	# Shot 1: Gameplay Close-up around House, Toolshed, Well, Courtyard & Plots
	var player := farm.get_node_or_null("MapExplorerPlayer") as MapExplorerPlayer
	if player:
		player.global_position = Vector2(450, 390)
		player.facing = "down"
	await _wait_frames(6)
	_save_shot(PROJ_TOOLS + "verify_map01a_closeup.png")

	# Shot 2: Full-Map Overview (Stage 0 Game Start)
	var cap_cam := Camera2D.new()
	cap_cam.position = Vector2(512, 450)
	cap_cam.zoom = Vector2(0.38, 0.38)
	farm.add_child(cap_cam)
	cap_cam.make_current()
	var ui := farm.get_node_or_null("UI") as CanvasLayer
	if ui:
		ui.visible = false
	await _wait_frames(5)
	_save_shot(PROJ_TOOLS + "verify_map01a_overview_stage0.png")

	# Shot 3: Full-Map Overview (Stage 2 Showcase matching Reference 01_Family_Farm_and_Free_Farming.png!)
	farm.call("_cycle_preview_stage")
	farm.call("_cycle_preview_stage")
	await _wait_frames(5)
	_save_shot(PROJ_TOOLS + "verify_map01a_overview_stage2.png")

	farm.queue_free()
	await _wait_frames(3)

	# 2. Load Farmhouse Interior
	var int_scene := load("res://world/map01a_farmhouse_interior.tscn") as PackedScene
	var interior := int_scene.instantiate()
	add_child(interior)
	await _wait_frames(5)
	var icam := Camera2D.new()
	icam.position = Vector2(192, 120)
	icam.zoom = Vector2(1.25, 1.25)
	interior.add_child(icam)
	icam.make_current()
	await _wait_frames(5)
	_save_shot(PROJ_TOOLS + "verify_map01a_interior.png")


func _wait_frames(n: int) -> void:
	for _i in range(n):
		await get_tree().process_frame


func _save_shot(path: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img:
		img.save_png(path)
		print("[CAPTURE] Saved: ", path)
