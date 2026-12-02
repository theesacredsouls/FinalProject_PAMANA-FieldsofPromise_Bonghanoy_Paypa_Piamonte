extends Node2D
## PAMANA MAP 01A: Family Farm Exterior Controller (1024x900)
## Connects Terrain Foundation + Visual Props + FarmPlotGrid + Poultry + Farmhouse Interior.

const CLICK_FARM_RADIUS := 96.0
const INTERACT_RADIUS := 68.0

const TEX_WEEDS := preload("res://art/map01a/09_props/clearable_weeds.png")
const TEX_DEBRIS := preload("res://art/map01a/09_props/clearable_debris.png")
const TEX_OVERGROWN_WEEDS_1 := preload("res://art/map01a/09_props/overgrown_weeds_1.png")
const TEX_OVERGROWN_WEEDS_2 := preload("res://art/map01a/09_props/overgrown_weeds_2.png")
const TEX_BRANCH_1 := preload("res://art/map01a/01_terrain/scatter/branch_broken_1.png")
const TEX_BRANCH_2 := preload("res://art/map01a/01_terrain/scatter/branch_broken_2.png")
const TEX_STONE_CLUST := preload("res://art/map01a/01_terrain/scatter/stone_cluster_1.png")
const TEX_FENCE_DMG := preload("res://art/map01a/06_fences_gates/fence_damaged.png")
const TEX_FENCE_REP := preload("res://art/map01a/06_fences_gates/fence_repaired.png")

@onready var world_modulate: CanvasModulate = $WorldModulate
@onready var visual_props: Map01AVisualProps = $VisualProps
@onready var farm_grid: FarmPlotGrid = $FarmPlotGrid
@onready var poultry: PamanaCourtyardPoultry = $CourtyardPoultry
@onready var south_gate_collision: CollisionShape2D = $Landmark8_SouthGate/Collision
@onready var south_gate_sign: Label = $Landmark8_SouthGate/GateSign
@onready var door_area: Area2D = $DoorToInterior
@onready var door_sign: Label = $DoorToInterior/DoorSign
@onready var east_sign: Label = $EastExitArea/EastSign
@onready var player: MapExplorerPlayer = $MapExplorerPlayer
@onready var ui_layer: CanvasLayer = $UI
@onready var east_exit: Area2D = $EastExitArea
@onready var south_exit: Area2D = $SouthExitArea

var _hud: Map01AHud
var _dialogue: PamanaDialogueBox
var _npc_coord: NpcSceneCoordinator
var _intro2_director: IntroPart2CutsceneDirector
var _director: MQ1CutsceneDirector
var _markers: ObjectiveMarkerLayer
var _arrival_spawn_tag: String = "default"
var _fence_sprite: Sprite2D
var _fence_repaired: bool = false
var _clearables: Array[Dictionary] = []
var _door_beacon: AnimatedSprite2D
var _fence_beacon: AnimatedSprite2D
var _well_beacon: AnimatedSprite2D
var _well_busy: bool = false
var _preview_stage: int = 0
var _portal_cooldown: float = 0.55


func _ready() -> void:
	WorldRouter.current_area_id = "map01a_farm"
	if not WorldRouter.pending_farm_plots.is_empty():
		farm_grid.deserialize(WorldRouter.pending_farm_plots)
		WorldRouter.pending_farm_plots.clear()

	_arrival_spawn_tag = WorldRouter.pending_spawn_tag
	_apply_spawn()
	if player and player.cam:
		player.cam.limit_left = -16
		player.cam.limit_top = -16
		player.cam.limit_right = 1028
		player.cam.limit_bottom = 910
	_spawn_interactive_objects()

	_hud = Map01AHud.new()
	_hud.name = "Map01AHud"
	_hud.setup(_sleep_overnight)
	ui_layer.add_child(_hud)

	_dialogue = PamanaDialogueBox.new()
	_dialogue.name = "PamanaDialogueBox"
	ui_layer.add_child(_dialogue)

	# Verified native Map 01A arrival markers for CS_INTRO_02
	var north_marker := Marker2D.new()
	north_marker.name = "IntroArrivalNorthEntry"
	north_marker.position = IntroPart2CutsceneDirector.NORTH_ENTRY_POS
	add_child(north_marker)

	var porch_marker := Marker2D.new()
	porch_marker.name = "IntroArrivalSafeAnchor"
	porch_marker.position = IntroPart2CutsceneDirector.SAFE_EXTERIOR_ANCHOR
	add_child(porch_marker)

	_npc_coord = NpcSceneCoordinator.ensure_for_world(self, "map01a_farm", player, _hud, _dialogue)

	_markers = ObjectiveMarkerLayer.new()
	_markers.name = "FarmObjectiveMarkers"
	add_child(_markers)

	_intro2_director = IntroPart2CutsceneDirector.new()
	_intro2_director.name = "IntroPart2CutsceneDirector"
	add_child(_intro2_director)
	_intro2_director.bind_world(self, player, _hud, _sync_progression_visuals)

	_director = MQ1CutsceneDirector.new()
	_director.name = "MQ1CutsceneDirector"
	_director.bind_world(self, player, _hud, _npc_coord, farm_grid, Vector2(452, 114), Vector2(598, 356), _sync_progression_visuals)
	add_child(_director)

	_sync_progression_visuals()

	if door_sign:
		door_sign.modulate.a = 0.0
	if south_gate_sign:
		south_gate_sign.modulate.a = 0.0
	if east_sign:
		east_sign.modulate.a = 0.0
	if east_exit:
		east_exit.body_entered.connect(_on_east_exit_entered)
	if south_exit:
		south_exit.body_entered.connect(_on_south_exit_entered)

	QuestManager.quest_updated.connect(_on_quest_updated)
	if QuestManager.has_signal("objective_flag_changed"):
		QuestManager.objective_flag_changed.connect(_on_objective_flag_changed)

	call_deferred("_check_entry_cutscenes")


func _exit_tree() -> void:
	if QuestManager.quest_updated.is_connected(_on_quest_updated):
		QuestManager.quest_updated.disconnect(_on_quest_updated)
	if QuestManager.has_signal("objective_flag_changed") and QuestManager.objective_flag_changed.is_connected(_on_objective_flag_changed):
		QuestManager.objective_flag_changed.disconnect(_on_objective_flag_changed)


func get_cutscene_director() -> MQ1CutsceneDirector:
	return _director


func get_intro2_director() -> IntroPart2CutsceneDirector:
	return _intro2_director


func sync_farm_plots_to_router() -> void:
	if farm_grid:
		WorldRouter.pending_farm_plots = farm_grid.serialize()


func _check_entry_cutscenes() -> void:
	if not is_instance_valid(self):
		return
	if (_intro2_director and _intro2_director.is_playing()) or (_director and _director.is_playing()) or CinematicCoordinator.is_active():
		return
	# 1. Dedicated Intro Part 2 arrival cutscene on first entry to Map 01A
	if _intro2_director and _intro2_director.can_play():
		_intro2_director.request_play()
		return
	# 2. Aling Rosa Farmhouse-Exit Introduction Cutscene (exact 5 trigger conditions)
	if _director and _arrival_spawn_tag == "from_interior" and _director.can_play_scene("CS_MQ01_ROSA_INTRO"):
		_director.request_scene("CS_MQ01_ROSA_INTRO")
		return
	if _hud and not QuestManager.is_mq1_complete():
		if not QuestManager.completed_subquests.has("1.1"):
			_hud.show_toast("14 days of neglect: Enter Elias's farmhouse [E] to investigate clues.")


func _apply_spawn() -> void:
	if not player:
		return
	var tag := WorldRouter.pending_spawn_tag
	if tag == "intro_north":
		player.global_position = IntroPart2CutsceneDirector.NORTH_ENTRY_POS
		player.facing = "down"
	elif tag == "from_interior":
		player.global_position = Vector2(598, 336)
		player.facing = "down"
	elif tag == "from_barangay":
		player.global_position = Vector2(852, 380)
		player.facing = "left"
	elif tag == "from_free_farm":
		player.global_position = Vector2(488, 742)
		player.facing = "up"
	else:
		player.global_position = Vector2(368, 224)
		player.facing = "down"
	WorldRouter.pending_spawn_tag = "default"


func _spawn_interactive_objects() -> void:
	_fence_repaired = QuestManager.completed_subquests.has("1.2")
	_fence_sprite = visual_props.find_child("MQ12BrokenFence", true, false) as Sprite2D
	if not _fence_sprite:
		_fence_sprite = Sprite2D.new()
		_fence_sprite.name = "MQ12BrokenFence"
		_fence_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_fence_sprite.position = Vector2(452, 114)
		_fence_sprite.offset = Vector2(0, -18)
		visual_props.add_child(_fence_sprite)
	_fence_sprite.texture = TEX_FENCE_REP if _fence_repaired else TEX_FENCE_DMG

	var clear_specs: Array[Dictionary] = [
		{"name": "YardWeeds1",      "tex": TEX_WEEDS,             "pos": Vector2(298, 366), "kind": "weeds"},
		{"name": "YardWeeds2",      "tex": TEX_WEEDS,             "pos": Vector2(708, 354), "kind": "weeds"},
		{"name": "YardDebris1",     "tex": TEX_DEBRIS,            "pos": Vector2(282, 488), "kind": "debris"},
		{"name": "EntryBranch",     "tex": TEX_BRANCH_1,          "pos": Vector2(382, 184), "kind": "branch"},
		{"name": "ToolshedRoot",    "tex": TEX_BRANCH_2,          "pos": Vector2(248, 354), "kind": "roots"},
		{"name": "ShedWeeds",       "tex": TEX_OVERGROWN_WEEDS_1, "pos": Vector2(150, 392), "kind": "weeds"},
		{"name": "CourtyardBranch", "tex": TEX_BRANCH_1,          "pos": Vector2(388, 514), "kind": "branch"},
		{"name": "CourtyardWeeds",  "tex": TEX_OVERGROWN_WEEDS_2, "pos": Vector2(544, 524), "kind": "weeds"},
		{"name": "CourtyardStones", "tex": TEX_STONE_CLUST,       "pos": Vector2(674, 518), "kind": "stones"},
		{"name": "Plot5Overgrowth", "tex": TEX_OVERGROWN_WEEDS_1, "pos": Vector2(188, 622), "kind": "weeds"},
		{"name": "Plot5Debris",     "tex": TEX_STONE_CLUST,       "pos": Vector2(244, 676), "kind": "stones"},
		{"name": "Plot6Overgrowth", "tex": TEX_BRANCH_2,          "pos": Vector2(464, 650), "kind": "branch"},
		{"name": "Plot6Weeds",      "tex": TEX_OVERGROWN_WEEDS_1, "pos": Vector2(526, 610), "kind": "weeds"},
		{"name": "Plot7Overgrowth", "tex": TEX_OVERGROWN_WEEDS_2, "pos": Vector2(746, 628), "kind": "weeds"},
		{"name": "Plot7Branch",     "tex": TEX_BRANCH_1,          "pos": Vector2(702, 682), "kind": "branch"},
	]
	var persisted_cleared: Array = []
	if GameStateManager.mq1_state.get("cleared_debris_ids", []) is Array:
		persisted_cleared = GameStateManager.mq1_state["cleared_debris_ids"] as Array
	for spec: Dictionary in clear_specs:
		var node_name := str(spec["name"])
		var kind := str(spec["kind"])
		var sp := visual_props.find_child(node_name, true, false) as Sprite2D
		if not sp:
			sp = Sprite2D.new()
			sp.name = node_name
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp.texture = spec["tex"] as Texture2D
			sp.position = spec["pos"] as Vector2
			sp.offset = Vector2(0, -12)
			visual_props.add_child(sp)
		var already_cleared := persisted_cleared.has(node_name)
		_clearables.append({"name": node_name, "node": sp, "pos": sp.position, "kind": kind, "cleared": already_cleared})

	_door_beacon = PamanaVFXSpawner.create_world_beacon("excl", Vector2(598, 256))
	add_child(_door_beacon)
	_fence_beacon = PamanaVFXSpawner.create_world_beacon("inspect", Vector2(452, 84))
	_fence_beacon.modulate.a = 0.82
	add_child(_fence_beacon)
	_well_beacon = PamanaVFXSpawner.create_world_beacon("inspect", Vector2(244, 368))
	_well_beacon.modulate.a = 0.78
	add_child(_well_beacon)


func _sync_progression_visuals() -> void:
	var house_stage := QuestManager.get_farmhouse_stage()
	if _preview_stage > house_stage:
		house_stage = _preview_stage
	var shed_repaired := QuestManager.is_toolshed_repaired() or _preview_stage >= 1
	var gate_open := bool(WorldRouter.can_access_free_farming().get("allowed", false))
	var is_neglected := (not _fence_repaired) and (not shed_repaired) and (_preview_stage == 0)

	if visual_props:
		visual_props.set_house_stage(house_stage)
		visual_props.set_toolshed_repaired(shed_repaired)
		visual_props.set_south_gate_unlocked(gate_open)
		if visual_props.has_method("set_neglected_state"):
			visual_props.set_neglected_state(is_neglected)

	if farm_grid:
		farm_grid.set("neglected_mode", is_neglected)
		farm_grid.queue_redraw()

	for entry: Dictionary in _clearables:
		var csp := entry.get("node", null) as Sprite2D
		if csp:
			csp.visible = (not bool(entry.get("cleared", false))) and is_neglected

	if south_gate_collision:
		south_gate_collision.disabled = gate_open
	if south_gate_sign:
		if gate_open:
			south_gate_sign.text = "v Open -> MAP 01B (Expanded Farm)"
			south_gate_sign.add_theme_color_override("font_color", Color("#9ef08a"))
		else:
			south_gate_sign.text = "[E] South Gate (Locked)"
			south_gate_sign.add_theme_color_override("font_color", Color("#ffe27a"))

	if east_sign:
		if WorldRouter.is_area_unlocked("map02_barangay"):
			east_sign.text = "-> Barangay Village (MAP 02)"
			east_sign.add_theme_color_override("font_color", Color("#9ef08a"))
		else:
			east_sign.text = "[Locked] Finish Farm Tasks First"
			east_sign.add_theme_color_override("font_color", Color("#ffe27a"))
	if _fence_sprite:
		var show_repaired := _fence_repaired or _preview_stage >= 1
		_fence_sprite.texture = TEX_FENCE_REP if show_repaired else TEX_FENCE_DMG
	var intro2_active := (_intro2_director != null and _intro2_director.is_playing())
	if _door_beacon:
		_door_beacon.visible = (not intro2_active) and (not QuestManager.completed_subquests.has("1.1"))
	if _fence_beacon:
		_fence_beacon.visible = (not intro2_active) and QuestManager.completed_subquests.has("1.1") and not _fence_repaired and _preview_stage == 0
	if _well_beacon:
		_well_beacon.visible = (not intro2_active) and QuestManager.completed_subquests.has("1.2") and not QuestManager.completed_subquests.has("1.3") and _preview_stage < 2
	_sync_world_guidance_markers()


func _sync_world_guidance_markers() -> void:
	if _npc_coord:
		var rosa := _npc_coord.get_npc("rosa_farm_visit")
		if rosa:
			if QuestManager.is_sq14_rosa_eligible():
				rosa.set_quest_badge("!", Color("#FFE27A"))
			else:
				rosa.set_quest_badge("")
	if not _markers:
		return
	_markers.clear_all()
	if (_intro2_director and _intro2_director.is_playing()) or (_director and _director.is_playing()):
		return

	var locked_exits: Array[Dictionary] = []
	if not WorldRouter.is_area_unlocked("map02_barangay"):
		locked_exits.append({"pos": Vector2(896, 380), "label": "Barangay Locked"})
	if not bool(WorldRouter.can_access_free_farming().get("allowed", false)):
		locked_exits.append({"pos": Vector2(488, 782), "label": "South Gate Locked"})
	if not locked_exits.is_empty():
		_markers.set_locked_exit_indicators(locked_exits)

	var sq := QuestManager.current_subquest_id
	if sq == "1.1" or (sq.is_empty() and not QuestManager.completed_subquests.has("1.1")):
		_markers.set_destination_ring(true, Vector2(598, 314), "Farmhouse")
		_markers.set_object_highlights([{"pos": Vector2(598, 314), "radius": 18.0}])
		_markers.set_offscreen_target(true, Vector2(598, 314), "Farmhouse")
	elif sq == "1.2":
		if InventoryManager.get_item_count("wood") >= QuestManager.MQ1_WOOD_REQUIRED:
			_markers.set_destination_ring(true, Vector2(452, 128), "Broken Fence")
			_markers.set_object_highlights([{"pos": Vector2(452, 114), "radius": 20.0}])
			_markers.set_offscreen_target(true, Vector2(452, 114), "Repair Fence")
		else:
			var hl_debris: Array[Dictionary] = []
			var nearest_pos := Vector2(382, 184)
			for entry: Dictionary in _clearables:
				if not bool(entry.get("cleared", false)):
					var ep := entry["pos"] as Vector2
					if hl_debris.is_empty():
						nearest_pos = ep
					if hl_debris.size() < 4:
						hl_debris.append({"pos": ep, "radius": 15.0})
			_markers.set_object_highlights(hl_debris)
			_markers.set_offscreen_target(true, nearest_pos, "Gather Wood")
	elif sq == "1.3" and farm_grid:
		var hl_plots: Array[Dictionary] = []
		for cell: Vector2i in QuestManager.MQ1_DESIGNATED_SOIL_CELLS:
			hl_plots.append({"pos": farm_grid.get_cell_center(cell), "radius": 15.0})
		_markers.set_object_highlights(hl_plots)
		var p_center := farm_grid.get_cell_center(Vector2i(3, 0))
		_markers.set_destination_ring(true, p_center, "Starter Bed")
		_markers.set_offscreen_target(true, p_center, "Starter Bed")
	elif sq == "1.4" and _npc_coord:
		var rosa := _npc_coord.get_npc("rosa_farm_visit")
		if rosa and rosa.is_present:
			_markers.set_destination_ring(true, rosa.global_position, "Aling Rosa")
			_markers.set_offscreen_target(true, rosa.global_position, "Aling Rosa")
	elif QuestManager.is_mq1_reflection_ready():
		_markers.set_destination_ring(true, Vector2(598, 356), "Porch Reflection")
		_markers.set_object_highlights([{"pos": Vector2(598, 356), "radius": 18.0}])
		_markers.set_offscreen_target(true, Vector2(598, 356), "Porch Reflection")


func _process(delta: float) -> void:
	if _portal_cooldown > 0.0:
		_portal_cooldown -= delta
	if world_modulate:
		world_modulate.color = TimeManager.get_ambient_tint()
	var blocked := (_intro2_director != null and _intro2_director.is_playing()) or (_director != null and _director.is_playing()) or CinematicCoordinator.is_active() or (_dialogue != null and _dialogue.is_dialogue_active()) or (_hud != null and _hud.is_modal_open()) or TimeManager.is_paused()
	if player:
		player.set_physics_process(not blocked)
		if blocked:
			player.velocity = Vector2.ZERO
		var ppos := player.global_position
		if _npc_coord:
			_npc_coord.step_frame(delta, blocked)
		if door_sign and door_area:
			var target_d := 1.0 if ((not blocked) and ppos.distance_to(door_area.global_position) <= 105.0) else 0.0
			door_sign.modulate.a = move_toward(door_sign.modulate.a, target_d, delta * 12.0)
		if south_gate_sign:
			var target_g := 1.0 if ((not blocked) and ppos.distance_to(Vector2(488, 788)) <= 110.0) else 0.0
			south_gate_sign.modulate.a = move_toward(south_gate_sign.modulate.a, target_g, delta * 12.0)
		if east_sign and east_exit:
			var target_e := 1.0 if ((not blocked) and ppos.distance_to(east_exit.global_position) <= 115.0) else 0.0
			east_sign.modulate.a = move_toward(east_sign.modulate.a, target_e, delta * 12.0)


func _unhandled_input(event: InputEvent) -> void:
	if (_intro2_director != null and _intro2_director.is_playing()) or (_director != null and _director.is_playing()) or CinematicCoordinator.is_active() or (_dialogue and _dialogue.is_dialogue_active()) or (_hud and _hud.is_modal_open()):
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if _npc_coord and _npc_coord.handle_shortcut_key(event):
			return
		match event.keycode:
			KEY_1: InventoryManager.select_slot(0)
			KEY_2: InventoryManager.select_slot(1)
			KEY_3: InventoryManager.select_slot(2)
			KEY_4: InventoryManager.select_slot(3)
			KEY_5: InventoryManager.select_slot(4)
			KEY_6: InventoryManager.select_slot(5)
			KEY_N: _hud.open_sleep_modal()
			KEY_Z:
				var zoomed := player.toggle_overview_zoom()
				_hud.show_toast("Overview Zoom: FULL MAP 01A" if zoomed else "Camera Zoom: Gameplay Close-Up")
			KEY_F6:
				_cycle_preview_stage()
			KEY_E, KEY_SPACE:
				_handle_interact()

	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var click_pos := get_global_mouse_position()
		if QuestManager.is_mq1_reflection_ready() and click_pos.distance_to(Vector2(598, 356)) <= 46.0 and player.global_position.distance_to(Vector2(598, 356)) <= 92.0:
			if _director and _director.can_play_scene("CS_MQ01_03"):
				_director.request_scene("CS_MQ01_03")
				return
		if click_pos.distance_to(Vector2(598, 308)) <= 42.0 and player.global_position.distance_to(Vector2(598, 316)) <= 92.0:
			_enter_farmhouse_interior()
			return
		if click_pos.distance_to(Vector2(244, 434)) <= 48.0 and player.global_position.distance_to(Vector2(244, 446)) <= 92.0:
			_interact_stone_well()
			return
		if click_pos.distance_to(Vector2(488, 788)) <= 56.0 and player.global_position.distance_to(Vector2(488, 788)) <= 96.0:
			_interact_south_gate()
			return
		if _try_clear_near(click_pos, player.global_position, 34.0, CLICK_FARM_RADIUS):
			player.perform_action("clear_weeds", click_pos)
			return
		if click_pos.distance_to(player.global_position) <= CLICK_FARM_RADIUS:
			_use_selected_tool_at(click_pos)
		else:
			_hud.show_toast("Walk closer to farm or interact there!")


func _try_clear_near(target_pos: Vector2, player_pos: Vector2, target_rad: float, reach_rad: float) -> bool:
	for entry: Dictionary in _clearables:
		if not bool(entry["cleared"]):
			var epos := entry["pos"] as Vector2
			if target_pos.distance_to(epos) <= target_rad and player_pos.distance_to(epos) <= reach_rad:
				_clear_entry(entry)
				return true
	return false


func _clear_entry(entry: Dictionary) -> void:
	entry["cleared"] = true
	var sp := entry["node"] as Sprite2D
	if sp:
		sp.visible = false
	var col_body := entry.get("collider", null) as StaticBody2D
	if col_body:
		col_body.queue_free()
		entry["collider"] = null
	InventoryManager.add_item("wood", 1)
	InventoryManager.add_farming_xp(2)
	var ename := str(entry.get("name", ""))
	if not ename.is_empty():
		var arr: Array = GameStateManager.mq1_state.get("cleared_debris_ids", []) as Array
		if not arr.has(ename):
			arr.append(ename)
		GameStateManager.mq1_state["cleared_debris_ids"] = arr
		GameStateManager.mq1_state["wood_collected_mq12"] = int(GameStateManager.mq1_state.get("wood_collected_mq12", 0)) + 1
		QuestManager.set_objective_flag("sq1_2_debris_cleared", arr.size())
	PamanaVFXSpawner.spawn_till_burst(self, entry["pos"] as Vector2)
	PamanaVFXSpawner.spawn_floating_text(self, (entry["pos"] as Vector2) + Vector2(0, -14), "+1 Wood", Color("#ffe27a"))
	_sync_world_guidance_markers()
	var wood_now := InventoryManager.get_item_count("wood")
	if QuestManager.is_subquest_active("1.2") and wood_now >= QuestManager.MQ1_WOOD_REQUIRED:
		_hud.show_toast("Cleared %s! You have %d Wood — repair the broken north fence [E]!" % [str(entry["kind"]), wood_now])
	else:
		_hud.show_toast("Cleared %s! Collected +1 Wood (%d/%d needed for fence repair)." % [str(entry["kind"]), mini(wood_now, QuestManager.MQ1_WOOD_REQUIRED), QuestManager.MQ1_WOOD_REQUIRED])


func _handle_interact() -> void:
	var ppos := player.global_position
	# 0. MQ1 Finale Farmhouse Porch Reflection Point (after SQ 1.4 / CS_MQ01_02)
	if QuestManager.is_mq1_reflection_ready() and ppos.distance_to(Vector2(598, 356)) <= 68.0:
		if _director and _director.can_play_scene("CS_MQ01_03"):
			_director.request_scene("CS_MQ01_03")
			return
	# 1. Enter Elias's Farmhouse Interior
	if ppos.distance_to(Vector2(598, 316)) <= INTERACT_RADIUS:
		_enter_farmhouse_interior()
		return
	# 2. Stone Well (Draw water & splash)
	if ppos.distance_to(Vector2(244, 444)) <= INTERACT_RADIUS:
		_interact_stone_well()
		return
	# 3. Landmark 8 South Gate
	if ppos.distance_to(Vector2(488, 788)) <= INTERACT_RADIUS:
		_interact_south_gate()
		return
	# 3.5 Canonical NPCs (Aling Rosa SQ 1.4 real-time cutscene & neighbor dialogue, Kuya Elias post-rescue)
	if _npc_coord:
		var nearest_npc := _npc_coord.find_nearest_interactable(56.0)
		if nearest_npc != null:
			if nearest_npc.npc_key == "rosa_farm_visit" and QuestManager.is_sq14_rosa_eligible() and _director and _director.can_play_scene("CS_MQ01_02"):
				_director.request_scene("CS_MQ01_02", nearest_npc)
				return
			_npc_coord.interact_with_npc(nearest_npc)
			return
	# 4. Clearable Yard Weeds, Branches, Stones & Debris
	if _try_clear_near(ppos, ppos, 56.0, 56.0):
		player.perform_action("clear_weeds", ppos)
		return
	# 5. Broken Fence (MQ1.2 — requires SQ 1.1 completed & required wood gathered manually)
	if _fence_sprite and ppos.distance_to(_fence_sprite.position) <= 58.0:
		if not _fence_repaired:
			if not QuestManager.completed_subquests.has("1.1"):
				PamanaUITheme.play_sfx("error")
				_hud.show_toast("Inspect Elias's farmhouse first (SQ 1.1) before repairing the north fence.")
				return
			var wood_have := InventoryManager.get_item_count("wood")
			if wood_have < QuestManager.MQ1_WOOD_REQUIRED:
				PamanaUITheme.play_sfx("error")
				_hud.show_toast("Gather %d more Wood by clearing yard debris & weeds first (%d/%d)." % [QuestManager.MQ1_WOOD_REQUIRED - wood_have, wood_have, QuestManager.MQ1_WOOD_REQUIRED])
				return
			InventoryManager.consume_item("wood", QuestManager.MQ1_WOOD_REQUIRED)
			_fence_repaired = true
			GameStateManager.mq1_state["fence_repaired"] = true
			player.perform_action("hammer_repair", _fence_sprite.position)
			QuestManager.complete_subquest("1.2")
			PamanaVFXSpawner.spawn_repair_sparks(self, _fence_sprite.position)
			PamanaVFXSpawner.spawn_quest_complete(self, _fence_sprite.position)
			PamanaVFXSpawner.spawn_floating_text(self, _fence_sprite.position + Vector2(0, -24), "Fence Repaired! SQ 1.2 Done", Color("#9ef08a"))
			_sync_progression_visuals()
			_hud.show_toast("Repaired the broken fence! Next: Plant & water 3 Pechay seeds (SQ 1.3).")
		else:
			_hud.show_toast("The repaired wooden fence stands sturdy.")
		return
	# 6. Courtyard Poultry
	if poultry:
		var petted := poultry.pet_nearest(ppos, 48.0)
		if not petted.is_empty():
			_hud.show_toast("Checked on %s in the courtyard." % petted)
			return
	# 7. Repairable Toolshed
	if ppos.distance_to(Vector2(195, 308)) <= 76.0:
		if QuestManager.is_toolshed_repaired():
			_hud.show_toast("Toolshed restored and dry — tools and supplies safely stored.")
		else:
			_hud.show_toast("West Toolshed: thatched roof needs repair materials from Barangay Pandayan (MQ2.3).")
		return
	# 8. Starting Pathway Homestead Notice Sign ("ELIAS'S FARMLAND")
	if ppos.distance_to(Vector2(292, 198)) <= 66.0:
		_dialogue.start_dialogue([
			{"speaker": "Elias's Farmland — Family Homestead", "text": "Notice Board: Kuya Elias tends these heirloom plots beside his nipa-and-timber home. Check inside the farmhouse for clues before heading east to Barangay Village."},
		])
		return
	# 9. Farm on facing tile
	_use_selected_tool_at(_get_facing_target_pos())


func _enter_farmhouse_interior() -> void:
	WorldRouter.pending_farm_plots = farm_grid.serialize()
	WorldRouter.travel_to("map01a_interior", "from_farm")


func _interact_stone_well() -> void:
	if _well_busy:
		return
	_well_busy = true
	player.perform_action("water", Vector2(244, 434))
	visual_props.set_well_state("dipped")
	PamanaVFXSpawner.spawn_water_splash(self, Vector2(244, 434))
	await get_tree().create_timer(0.45).timeout
	visual_props.set_well_state("full")
	PamanaVFXSpawner.spawn_floating_text(self, Vector2(244, 402), "Watering Can Refilled!", Color("#8ad4ff"))
	_hud.show_toast("Refilled Watering Can from the Stone Well.")
	await get_tree().create_timer(1.2).timeout
	visual_props.set_well_state("empty")
	_well_busy = false


func _interact_south_gate() -> void:
	var gate := WorldRouter.can_access_free_farming()
	if bool(gate.get("allowed", false)):
		_dialogue.start_dialogue([
			{"speaker": "South Gate (CON-003)", "text": "The padlock is gone and the double gates swing wide — leading south into our Expanded Farming Area (MAP 01B)."},
		])
	else:
		_dialogue.start_dialogue([
			{"speaker": "Locked Farm Gate", "text": "The heavy chain and padlock still seal the southern gate. You are not yet ready to expand into the southern fields."},
		])


func _get_facing_target_pos() -> Vector2:
	var offset := Vector2(0, 32)
	match player.facing:
		"up": offset = Vector2(0, -32)
		"left": offset = Vector2(-34, 0)
		"right": offset = Vector2(34, 0)
	return player.global_position + offset


func _use_selected_tool_at(world_pos: Vector2) -> void:
	var cell := farm_grid.world_to_cell(world_pos)
	if not farm_grid.is_valid_cell(cell):
		return
	var tool_item := InventoryManager.get_selected_hotbar_item()
	var msg := farm_grid.interact_cell(cell, tool_item)
	if not msg.is_empty():
		var cpos := farm_grid.get_cell_center(cell)
		var tool_id := str(tool_item.get("id", ""))
		var player_act := "hoe"
		if tool_id == "tool_hoe":
			player_act = "hoe"
			PamanaVFXSpawner.spawn_till_burst(self, cpos)
			PamanaVFXSpawner.spawn_floating_text(self, cpos, "Tilled!", RusticUITheme.COLOR_PARCHMENT)
		elif tool_id == "tool_watering_can":
			player_act = "water"
			PamanaVFXSpawner.spawn_water_drops(self, cpos)
			PamanaVFXSpawner.spawn_floating_text(self, cpos, "+1 XP", Color("#8ad4ff"))
			var watered_pechay := farm_grid.count_planted_watered_crops("pechay")
			QuestManager.set_objective_flag("sq1_3_watered_pechay", watered_pechay)
			if QuestManager.is_subquest_active("1.3") and watered_pechay >= 3:
				QuestManager.complete_subquest("1.3")
				PamanaVFXSpawner.spawn_quest_complete(self, cpos)
				msg = "SQ 1.3 Complete! 3 Pechay seeds planted & watered — speak with Aling Rosa!"
		elif msg.begins_with("Planted"):
			player_act = "plant"
			PamanaVFXSpawner.spawn_seed_pop(self, cpos)
			PamanaVFXSpawner.spawn_floating_text(self, cpos, msg, Color("#b8f28a"))
		elif msg.begins_with("Harvested"):
			player_act = "harvest"
			PamanaVFXSpawner.spawn_harvest_sparkle(self, cpos)
			PamanaVFXSpawner.spawn_floating_text(self, cpos, msg, Color("#ffe27a"))
			if msg.to_lower().contains("pechay") and QuestManager.is_subquest_active("2.1"):
				var hcnt := QuestManager.increment_objective_counter("sq2_1_harvested_pechay", 1)
				if hcnt >= 3:
					QuestManager.complete_subquest("2.1")
					PamanaVFXSpawner.spawn_quest_complete(self, cpos)
					msg = "SQ 2.1 Complete! Bring your first Pechay harvest east to Barangay Village!"
		player.perform_action(player_act, cpos)
		_hud.show_toast(msg)


func _sleep_overnight() -> void:
	var grown := farm_grid.advance_overnight()
	if GameStateManager.is_good_ending_finalized():
		var m1b := GameStateManager.advance_map01b_overnight()
		grown += int(m1b.get("crops_grown", 0))
	TimeManager.advance_to_morning()
	_hud.refresh()
	_hud.show_toast("Good morning, Day %d! %d watered crop(s) grew overnight." % [TimeManager.current_day, grown])


func _cycle_preview_stage() -> void:
	_preview_stage = (_preview_stage + 1) % 3
	farm_grid.populate_reference_showcase(_preview_stage)
	_sync_progression_visuals()
	var labels := [
		"Preview Stage 0: Damaged Start (Default)",
		"Preview Stage 1: Mid-Game Stabilized (Repaired Toolshed & Growing Plots)",
		"Preview Stage 2: Restored Red-Roof Farm + Open Gate + Reference Crops",
	]
	_hud.show_toast(labels[_preview_stage])


func _on_quest_updated(_id: String) -> void:
	_sync_progression_visuals()


func _on_objective_flag_changed(_flag_key: String, _value: Variant) -> void:
	_sync_world_guidance_markers()


func _on_east_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	var gate := WorldRouter.can_access_area("map02_barangay")
	if not bool(gate.get("allowed", false)):
		player.global_position.x -= 18.0
		WorldRouter.travel_blocked.emit("map02_barangay", str(gate.get("reason", "I should finish what I need to do here first.")))
		return
	WorldRouter.pending_farm_plots = farm_grid.serialize()
	WorldRouter.travel_to("map02_barangay", "from_farm")


func _on_south_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	var gate := WorldRouter.can_access_free_farming()
	if bool(gate.get("allowed", false)):
		WorldRouter.travel_to("map01b_free_farm", "from_farm")
		return
	if player:
		player.global_position.y = minf(player.global_position.y, 754.0)
	PamanaUITheme.play_sfx("error")
	if _hud:
		_hud.show_toast(str(gate.get("reason", "The southern gate is locked.")))
	_interact_south_gate()
