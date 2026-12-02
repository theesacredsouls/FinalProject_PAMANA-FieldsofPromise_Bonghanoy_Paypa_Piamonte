@tool
extends Node2D
## PAMANA MAP 01A: Elias's Farmhouse Interior (384x240 px, Category 10 Assets)
## Supports MQ1.1 investigation (Family Photo, Disturbed Desk & Journal), Sleep, and clean exterior return.

const SOURCE_ID := 0
const ROOM_COLS := 24
const ROOM_ROWS := 15

const TEX_WINDOW_CAPIZ := preload("res://art/map01a/10_interior/window_capiz.png")
const TEX_WINDOW_CURT := preload("res://art/map01a/10_interior/window_curtain.png")
const TEX_BED_DMG := preload("res://art/map01a/10_interior/bed_damaged.png")
const TEX_BED_CLEAN := preload("res://art/map01a/10_interior/bed_clean.png")
const TEX_DESK_DIST := preload("res://art/map01a/10_interior/desk_disturbed.png")
const TEX_DESK_TIDY := preload("res://art/map01a/10_interior/desk_tidy.png")
const TEX_JOURNAL := preload("res://art/map01a/10_interior/elias_journal.png")
const TEX_PHOTO := preload("res://art/map01a/10_interior/family_photo.png")
const TEX_ALTAR := preload("res://art/map01a/10_interior/home_altar.png")
const TEX_PAINTING := preload("res://art/map01a/10_interior/painting_farm.png")
const TEX_GARLIC := preload("res://art/map01a/10_interior/hanging_garlic_corn.png")
const TEX_TABLE := preload("res://art/map01a/10_interior/table_dining.png")
const TEX_CHAIR := preload("res://art/map01a/10_interior/chair_wood.png")
const TEX_CABINET := preload("res://art/map01a/10_interior/cabinet_dishes.png")
const TEX_CABINET_DMG := preload("res://art/map01a/10_interior/cabinet_damaged.png")
const TEX_CABINET_CLEAN := preload("res://art/map01a/10_interior/cabinet_clean.png")
const TEX_CHEST := preload("res://art/map01a/10_interior/chest_wood.png")
const TEX_KALAN := preload("res://art/map01a/10_interior/kalan_lit.png")
const TEX_KALAN_COLD := preload("res://art/map01a/10_interior/kalan_stove.png")
const TEX_SCATTER_PAPERS := preload("res://art/map01a/10_interior/scattered_papers.png")
const TEX_COUNTER := preload("res://art/map01a/10_interior/prep_counter.png")
const TEX_BANGA := preload("res://art/map01a/10_interior/banga_jar.png")
const TEX_WALIS := preload("res://art/map01a/10_interior/walis_tambo.png")
const TEX_RUG_RED := preload("res://art/map01a/10_interior/rug_banig_red.png")
const TEX_RUG_BLUE := preload("res://art/map01a/10_interior/rug_banig_blue.png")
const TEX_RUG_PLAIN := preload("res://art/map01a/10_interior/rug_banig_plain.png")
const TEX_DOOR := preload("res://art/map01a/10_interior/door_wood.png")
const TEX_PLANT := preload("res://art/map01a/10_interior/potted_indoor_pink.png")
const TEX_PLANT_GRN := preload("res://art/map01a/10_interior/potted_indoor_green.png")
const TEX_SHELF_JARS := preload("res://art/map01a/10_interior/shelf_jars.png")
const TEX_STOOL := preload("res://art/map01a/10_interior/stool_wood.png")
const TEX_SANTO := preload("res://art/map01a/10_interior/santo_frame.png")
const TEX_KITCHEN_RACK := preload("res://art/map01a/10_interior/kitchen_rack.png")
const TEX_HANGING_GREEN := preload("res://art/map01a/10_interior/hanging_plant_green.png")
const TEX_HANGING_PINK := preload("res://art/map01a/10_interior/hanging_plant_pink.png")
const TEX_PAINTING_BAHAY := preload("res://art/map01a/10_interior/painting_bahay.png")
const TEX_FIREWOOD_INT := preload("res://art/map01a/10_interior/firewood_bundle_int.png")
const TEX_RICE_BASKET_INT := preload("res://art/map01a/10_interior/rice_basket_int.png")
const TEX_CRUCIFIX := preload("res://art/map01a/10_interior/crucifix_wall.png")
const TEX_BOOKS_STACK := preload("res://art/map01a/10_interior/books_stack_int.png")
const TEX_BASKET_LAUNDRY := preload("res://art/map01a/10_interior/basket_laundry_int.png")
const TEX_SALAKOT_INT := preload("res://art/map01a/10_interior/salakot_hat_int.png")
const TEX_MORTAR_PESTLE := preload("res://art/map01a/10_interior/mortar_pestle_int.png")
const TEX_RUG_RUNNER := preload("res://art/map01a/10_interior/rug_runner_warm.png")
const TEX_RUG_OVAL := preload("res://art/map01a/10_interior/rug_oval_banig.png")
const TEX_WALL_TOWELS := preload("res://art/map01a/10_interior/wall_towels.png")

@onready var world_modulate: CanvasModulate = $WorldModulate
@onready var tilemap: TileMapLayer = $InteriorTileMap
@onready var props_root: Node2D = $InteriorProps
@onready var exit_area: Area2D = $ExitDoorArea
@onready var exit_hint: Label = $ExitDoorArea/ExitHint
@onready var player: MapExplorerPlayer = $MapExplorerPlayer
@onready var ui_layer: CanvasLayer = $UI

@export_tool_button("Refresh Editor Preview", "Reload") var _refresh_preview_action: Callable = _rebuild_editor_preview

var _hud: Map01AHud
var _dialogue: PamanaDialogueBox
var _markers: ObjectiveMarkerLayer
var _bed_sprite: Sprite2D
var _desk_sprite: Sprite2D
var _cabinet_sprite: Sprite2D
var _kalan_sprite: Sprite2D
var _chair_r_sprite: Sprite2D
var _stool_desk_sprite: Sprite2D
var _glow_kalan: Sprite2D
var _glow_lamp: Sprite2D
var _clutter_group: Node2D
var _inspected_photo: bool = false
var _portal_cooldown: float = 0.25
var _exit_triggered: bool = false


func _ready() -> void:
	if Engine.is_editor_hint():
		if not props_root or not props_root.has_node("01_RugsAndFloor"):
			_rebuild_editor_preview()
		else:
			_bind_existing_interior()
		return
	WorldRouter.current_area_id = "map01a_interior"
	if tilemap and tilemap.get_used_cells().is_empty():
		_paint_interior_tiles(tilemap)
	if props_root and not props_root.has_node("01_RugsAndFloor"):
		_populate_interior_props()
	else:
		_bind_existing_interior()

	if player and player.cam:
		player.cam.limit_left = -80
		player.cam.limit_top = -40
		player.cam.limit_right = 464
		player.cam.limit_bottom = 290
		player.global_position = Vector2(192, 190)
		player.facing = "up"

	_hud = Map01AHud.new()
	_hud.setup(_sleep_overnight)
	ui_layer.add_child(_hud)

	_dialogue = PamanaDialogueBox.new()
	ui_layer.add_child(_dialogue)

	_markers = ObjectiveMarkerLayer.new()
	_markers.name = "InteriorObjectiveMarkers"
	add_child(_markers)

	GameStateManager.mq1_state["interior_entered"] = true
	QuestManager.set_objective_flag("sq1_1_entered", true)
	_inspected_photo = bool(GameStateManager.mq1_state.get("clue_photo", false))

	if exit_area:
		exit_area.body_entered.connect(_on_exit_entered)
	if exit_hint:
		exit_hint.modulate.a = 0.0

	if not QuestManager.quest_updated.is_connected(_on_quest_updated):
		QuestManager.quest_updated.connect(_on_quest_updated)

	_refresh_interior_markers()
	_hud.refresh()
	if not QuestManager.completed_subquests.has("1.1"):
		_hud.show_toast("Elias's Farmhouse | [E] Inspect the Family Photo and the disturbed Desk & Journal.")
	else:
		_hud.show_toast("Elias's Farmhouse | [E] Inspect belongings, rest at the Bed, or Exit outside.")


func _exit_tree() -> void:
	if QuestManager.quest_updated.is_connected(_on_quest_updated):
		QuestManager.quest_updated.disconnect(_on_quest_updated)


func _on_quest_updated(_id: String) -> void:
	_apply_home_state()
	_refresh_interior_markers()


func _refresh_interior_markers() -> void:
	if not _markers:
		return
	_markers.clear_all()
	var desk_done := bool(GameStateManager.mq1_state.get("clue_desk", false)) or QuestManager.completed_subquests.has("1.1")
	var photo_done := bool(GameStateManager.mq1_state.get("clue_photo", false))
	if not desk_done:
		var hl: Array[Dictionary] = [{"pos": Vector2(322, 92), "radius": 18.0, "label": "Elias's Desk"}]
		if not photo_done:
			hl.append({"pos": Vector2(146, 48), "radius": 13.0, "label": "Family Photo"})
		_markers.set_object_highlights(hl)
		_markers.set_destination_ring(true, Vector2(316, 114), "Desk")
	elif QuestManager.is_rosa_intro_eligible():
		_markers.set_destination_ring(true, Vector2(192, 218), "Exit Door")
		_markers.set_object_highlights([{"pos": Vector2(192, 222), "radius": 16.0, "label": "Step Outside"}])


func _bind_existing_interior() -> void:
	if not props_root:
		return
	_bed_sprite = props_root.find_child("Bed", true, false) as Sprite2D
	_desk_sprite = props_root.find_child("Desk", true, false) as Sprite2D
	_cabinet_sprite = props_root.find_child("Cabinet", true, false) as Sprite2D
	_kalan_sprite = props_root.find_child("Kalan", true, false) as Sprite2D
	_chair_r_sprite = props_root.find_child("ChairR", true, false) as Sprite2D
	_stool_desk_sprite = props_root.find_child("StoolDesk", true, false) as Sprite2D
	_glow_kalan = props_root.find_child("GlowKalanFire", true, false) as Sprite2D
	_glow_lamp = props_root.find_child("GlowDeskLamp", true, false) as Sprite2D
	_clutter_group = props_root.find_child("HurriedDepartureClutter", true, false) as Node2D
	_apply_home_state()
	if not Engine.is_editor_hint():
		if not QuestManager.completed_subquests.has("1.1") and props_root.find_child("WorldBeacon*", true, false) == null:
			props_root.add_child(PamanaVFXSpawner.create_world_beacon("inspect", Vector2(322, 52)))


func _apply_home_state() -> void:
	var clean_home := false if Engine.is_editor_hint() else (QuestManager.completed_subquests.has("1.2") or QuestManager.is_toolshed_repaired())
	if _bed_sprite:
		_bed_sprite.texture = TEX_BED_CLEAN if clean_home else TEX_BED_DMG
	if _desk_sprite:
		_desk_sprite.texture = TEX_DESK_TIDY if clean_home else TEX_DESK_DIST
	if _cabinet_sprite:
		_cabinet_sprite.texture = TEX_CABINET_CLEAN if clean_home else TEX_CABINET_DMG
	if _kalan_sprite:
		_kalan_sprite.texture = TEX_KALAN if clean_home else TEX_KALAN_COLD
	if _glow_kalan:
		_glow_kalan.visible = clean_home
	if _glow_lamp:
		_glow_lamp.modulate.a = 1.0 if clean_home else 0.55
	if _clutter_group:
		_clutter_group.visible = not clean_home
	if _chair_r_sprite:
		_chair_r_sprite.rotation = 0.0 if clean_home else -0.24
	if _stool_desk_sprite:
		_stool_desk_sprite.rotation = 0.0 if clean_home else 0.30
		_stool_desk_sprite.position = Vector2(316, 118) if clean_home else Vector2(302, 124)


func _rebuild_editor_preview() -> void:
	for ch: Node in get_children():
		if ch.name == "EditorTilePreview":
			remove_child(ch)
			ch.queue_free()
	if tilemap and tilemap.tile_set:
		_paint_interior_tiles(tilemap)
	_populate_interior_props()
	if Engine.is_editor_hint() and get_tree() and get_tree().edited_scene_root and props_root:
		var root_owner := get_tree().edited_scene_root
		_set_owner_rec(props_root, root_owner)


func _set_owner_rec(n: Node, root_owner: Node) -> void:
	for ch: Node in n.get_children():
		ch.owner = root_owner
		_set_owner_rec(ch, root_owner)


func _paint_interior_tiles(target_layer: TileMapLayer = tilemap) -> void:
	target_layer.clear()
	for y in range(ROOM_ROWS):
		for x in range(ROOM_COLS):
			if y <= 2:
				var wall_tile := Vector2i(5, 0) if (x % 3 != 0) else Vector2i(4, 0)
				if (x == 5 or x == 18) and y == 1:
					wall_tile = Vector2i(6, 0)
				target_layer.set_cell(Vector2i(x, y), SOURCE_ID, wall_tile)
			else:
				var floor_tile := Vector2i(0, 0) if ((x + y) % 2 == 0) else Vector2i(1, 0)
				if x >= 2 and x <= 8 and y >= 4 and y <= 8:
					floor_tile = Vector2i(2, 0)
				target_layer.set_cell(Vector2i(x, y), SOURCE_ID, floor_tile)


func _populate_interior_props() -> void:
	if props_root:
		for ch: Node in props_root.get_children():
			props_root.remove_child(ch)
			ch.queue_free()
	var lyr_floor := Node2D.new()
	lyr_floor.name = "01_RugsAndFloor"
	lyr_floor.y_sort_enabled = true
	props_root.add_child(lyr_floor)

	var lyr_wall := Node2D.new()
	lyr_wall.name = "02_WallDecor"
	lyr_wall.y_sort_enabled = true
	props_root.add_child(lyr_wall)

	var lyr_furniture := Node2D.new()
	lyr_furniture.name = "03_Furniture"
	lyr_furniture.y_sort_enabled = true
	props_root.add_child(lyr_furniture)

	# Floor rugs & warm doorway/window sunlight pools first (low z)
	_add_prop("RugDining",  TEX_RUG_RED,    Vector2(182, 134), Vector2.ZERO, 1.0, -7, lyr_floor)
	_add_prop("RugBed",     TEX_RUG_BLUE,   Vector2(88, 102),  Vector2.ZERO, 0.85, -7, lyr_floor)
	_add_prop("RugKitchen", TEX_RUG_OVAL,   Vector2(88, 178),  Vector2.ZERO, 0.80, -7, lyr_floor)
	_add_prop("RugDesk",    TEX_RUG_RUNNER, Vector2(318, 114), Vector2.ZERO, 0.84, -7, lyr_floor)
	_add_prop("DoorMat",    TEX_RUG_PLAIN,  Vector2(192, 224), Vector2.ZERO, 0.56, -6, lyr_floor)

	for beam_pts: Array in [
		["SunBeamLeft",  PackedVector2Array([Vector2(82, 42), Vector2(110, 42), Vector2(126, 98), Vector2(74, 98)])],
		["SunBeamRight", PackedVector2Array([Vector2(272, 42), Vector2(304, 42), Vector2(320, 94), Vector2(264, 94)])],
	]:
		var beam := Polygon2D.new()
		beam.name = str(beam_pts[0])
		beam.z_index = -5
		beam.color = Color(1.0, 0.93, 0.68, 0.13)
		beam.polygon = beam_pts[1] as PackedVector2Array
		lyr_floor.add_child(beam)

	var thresh := Polygon2D.new()
	thresh.name = "DoorSunThreshold"
	thresh.z_index = -6
	thresh.color = Color(1.0, 0.92, 0.66, 0.22)
	thresh.polygon = PackedVector2Array([Vector2(170, 214), Vector2(214, 214), Vector2(220, 242), Vector2(164, 242)])
	lyr_floor.add_child(thresh)

	var dust := CPUParticles2D.new()
	dust.name = "InteriorSunDust"
	dust.z_index = 9
	dust.position = Vector2(192, 120)
	dust.amount = 14
	dust.lifetime = 5.5
	dust.preprocess = 2.0
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2(160, 80)
	dust.direction = Vector2(0.4, 0.25)
	dust.spread = 35.0
	dust.gravity = Vector2.ZERO
	dust.initial_velocity_min = 3.0
	dust.initial_velocity_max = 7.0
	dust.scale_amount_min = 1.0
	dust.scale_amount_max = 1.8
	dust.color = Color(1.0, 0.95, 0.72, 0.30)
	lyr_floor.add_child(dust)

	# Warm timber cutaway interior borders framing 384x240 room (doorway open at x=166..218)
	_add_trim_frame(lyr_floor)

	# Soft floor contact shadows under standing furniture
	for sh: Array in [
		["ShBed",     Vector2(54, 100),  30.0, 10.0],
		["ShTable",   Vector2(182, 144), 40.0, 10.0],
		["ShDesk",    Vector2(322, 98),  36.0, 10.0],
		["ShKalan",   Vector2(54, 208),  28.0, 8.0],
		["ShCounter", Vector2(114, 208), 32.0, 8.0],
		["ShAltar",   Vector2(244, 58),  26.0, 7.0],
		["ShChest",   Vector2(346, 148), 22.0, 7.0],
		["ShCabinet", Vector2(344, 210), 24.0, 8.0],
		["ShBanga",   Vector2(18, 166),  11.0, 5.0],
		["ShPlant",   Vector2(262, 210), 11.0, 5.0],
	]:
		_add_shadow(str(sh[0]), sh[1] as Vector2, float(sh[2]), float(sh[3]), lyr_floor)

	# North wall gallery: windows, hanging vines, family photo, santo, crucifix, bahay painting & pantry rack
	_add_prop("KitchenRack",       TEX_KITCHEN_RACK,   Vector2(22,  30), Vector2.ZERO, 0.56, -4, lyr_wall)
	_add_prop("Garlic",            TEX_GARLIC,         Vector2(52,  28), Vector2.ZERO, 0.70, -4, lyr_wall)
	_add_prop("HangingPlantLeft",  TEX_HANGING_GREEN,  Vector2(74,  20), Vector2.ZERO, 0.66, -4, lyr_wall)
	_add_prop("WinLeft",           TEX_WINDOW_CURT,    Vector2(98,  24), Vector2.ZERO, 0.85, -4, lyr_wall)
	_add_prop("HangingPlantPink",  TEX_HANGING_PINK,   Vector2(122, 20), Vector2.ZERO, 0.66, -4, lyr_wall)
	_add_prop("Photo",             TEX_PHOTO,          Vector2(146, 26), Vector2.ZERO, 0.68, -4, lyr_wall)
	_add_prop("Painting",          TEX_PAINTING,       Vector2(180, 24), Vector2.ZERO, 0.68, -4, lyr_wall)
	_add_prop("Crucifix",          TEX_CRUCIFIX,       Vector2(204, 22), Vector2.ZERO, 0.66, -4, lyr_wall)
	_add_prop("SantoFrame",        TEX_SANTO,          Vector2(220, 24), Vector2.ZERO, 0.62, -4, lyr_wall)
	_add_prop("WinRight",          TEX_WINDOW_CAPIZ,   Vector2(288, 24), Vector2.ZERO, 0.85, -4, lyr_wall)
	_add_prop("PaintingBahay",     TEX_PAINTING_BAHAY, Vector2(326, 24), Vector2.ZERO, 0.66, -4, lyr_wall)
	_add_prop("WallTowels",        TEX_WALL_TOWELS,    Vector2(360, 22), Vector2.ZERO, 0.56, -4, lyr_wall)

	# Standing furniture & lived-in pass-through accents (14-day hurried departure until MQ1.2 restoration)
	_bed_sprite = _add_prop("Bed", TEX_BED_DMG, Vector2(54, 104), Vector2(0, -32), 0.88, 0, lyr_furniture)
	_add_prop("BasketLaundry", TEX_BASKET_LAUNDRY, Vector2(94, 72), Vector2(0, -10), 0.72, 0, lyr_furniture)
	_add_prop("Altar", TEX_ALTAR, Vector2(244, 62), Vector2(0, -24), 0.72, 0, lyr_furniture)
	_desk_sprite = _add_prop("Desk", TEX_DESK_DIST, Vector2(322, 102), Vector2(0, -24), 0.90, 0, lyr_furniture)
	_stool_desk_sprite = _add_prop("StoolDesk", TEX_STOOL, Vector2(302, 124), Vector2(0, -10), 0.78, 0, lyr_furniture)
	_add_prop("BooksStack", TEX_BOOKS_STACK, Vector2(354, 118), Vector2(0, -10), 0.68, 0, lyr_furniture)
	_add_prop("ShelfJars", TEX_SHELF_JARS, Vector2(360, 62), Vector2(0, -24), 0.68, 0, lyr_furniture)
	_add_prop("Chest", TEX_CHEST, Vector2(346, 152), Vector2(0, -16), 0.82, 0, lyr_furniture)
	_cabinet_sprite = _add_prop("Cabinet", TEX_CABINET_DMG, Vector2(344, 214), Vector2(0, -24), 0.82, 0, lyr_furniture)

	# Dining & Kitchen area
	_add_prop("Table", TEX_TABLE, Vector2(182, 148), Vector2(0, -24), 0.88, 0, lyr_furniture)
	_add_prop("ChairL", TEX_CHAIR, Vector2(132, 138), Vector2(0, -14), 0.85, 0, lyr_furniture)
	_chair_r_sprite = _add_prop("ChairR", TEX_CHAIR, Vector2(232, 138), Vector2(0, -14), 0.85, 0, lyr_furniture)
	_chair_r_sprite.flip_h = true
	_add_prop("FirewoodInt", TEX_FIREWOOD_INT, Vector2(22, 212), Vector2(0, -10), 0.72, 0, lyr_furniture)
	_kalan_sprite = _add_prop("Kalan", TEX_KALAN_COLD, Vector2(54, 212), Vector2(0, -20), 0.86, 0, lyr_furniture)
	_add_prop("Counter", TEX_COUNTER, Vector2(114, 212), Vector2(0, -20), 0.86, 0, lyr_furniture)
	_add_prop("MortarPestle", TEX_MORTAR_PESTLE, Vector2(100, 214), Vector2(0, -28), 0.66, 0, lyr_furniture)
	_add_prop("RiceBasketInt", TEX_RICE_BASKET_INT, Vector2(142, 214), Vector2(0, -10), 0.66, 0, lyr_furniture)
	_add_prop("PlantGreen", TEX_PLANT_GRN, Vector2(18, 130), Vector2(0, -14), 0.78, 0, lyr_furniture)
	_add_prop("Banga", TEX_BANGA, Vector2(18, 170), Vector2(0, -14), 0.80, 0, lyr_furniture)
	_add_prop("Walis", TEX_WALIS, Vector2(156, 206), Vector2(0, -14), 0.85, 0, lyr_furniture)
	_add_prop("SalakotInt", TEX_SALAKOT_INT, Vector2(228, 216), Vector2(0, -10), 0.68, 0, lyr_furniture)
	_add_prop("Plant", TEX_PLANT, Vector2(262, 214), Vector2(0, -14), 0.85, 0, lyr_furniture)
	_add_prop("PlantDeskCorner", TEX_PLANT_GRN, Vector2(368, 98), Vector2(0, -12), 0.64, 0, lyr_furniture)

	# Floor papers & hurried-departure clutter around desk, bed, and doorway
	_clutter_group = Node2D.new()
	_clutter_group.name = "HurriedDepartureClutter"
	_clutter_group.z_index = -5
	lyr_floor.add_child(_clutter_group)
	var sp1 := _add_prop("ScatteredPapers_Desk", TEX_SCATTER_PAPERS, Vector2(280, 114), Vector2.ZERO, 0.96, -5, _clutter_group)
	sp1.rotation = 0.20
	var sp2 := _add_prop("ScatteredPapers_Floor", TEX_SCATTER_PAPERS, Vector2(328, 134), Vector2.ZERO, 0.92, -5, _clutter_group)
	sp2.rotation = -0.32
	var sp3 := _add_prop("ScatteredPapers_Bed", TEX_SCATTER_PAPERS, Vector2(114, 126), Vector2.ZERO, 0.90, -5, _clutter_group)
	sp3.rotation = 0.14

	# Warm amber glows (kalan fire turns on once home is restored)
	_glow_lamp = _add_warm_glow("GlowDeskLamp", Vector2(342, 74), 92.0, Color(1.0, 0.76, 0.34, 0.28), lyr_furniture)
	_glow_kalan = _add_warm_glow("GlowKalanFire", Vector2(54, 206), 80.0, Color(1.0, 0.48, 0.18, 0.24), lyr_furniture)
	_add_warm_glow("GlowAltarCandle", Vector2(234, 42), 54.0, Color(1.0, 0.88, 0.50, 0.22), lyr_furniture)
	_apply_home_state()

	if not Engine.is_editor_hint() and not QuestManager.completed_subquests.has("1.1"):
		props_root.add_child(PamanaVFXSpawner.create_world_beacon("inspect", Vector2(322, 52)))


func _add_trim_frame(parent_node: Node) -> void:
	var outer := Color("#3b2312")
	var inner := Color("#7c4d28")
	var strips: Array[Array] = [
		["TrimTopOuter",    Rect2(-6, -6, 396, 8),   outer, 12],
		["TrimTopInner",    Rect2(-2, -2, 388, 4),   inner, 12],
		["TrimLeftOuter",   Rect2(-6, 0, 8, 246),    outer, 12],
		["TrimLeftInner",   Rect2(-2, 0, 4, 242),    inner, 12],
		["TrimRightOuter",  Rect2(382, 0, 8, 246),   outer, 12],
		["TrimRightInner",  Rect2(382, 0, 4, 242),   inner, 12],
		["TrimBotLOuter",   Rect2(-6, 236, 174, 10), outer, 12],
		["TrimBotLInner",   Rect2(-2, 236, 168, 5),  inner, 12],
		["TrimBotROuter",   Rect2(216, 236, 174, 10),outer, 12],
		["TrimBotRInner",   Rect2(218, 236, 168, 5), inner, 12],
	]
	for st: Array in strips:
		var rc := st[1] as Rect2
		var poly := Polygon2D.new()
		poly.name = str(st[0])
		poly.color = st[2] as Color
		poly.z_index = int(st[3])
		poly.polygon = PackedVector2Array([
			rc.position,
			Vector2(rc.end.x, rc.position.y),
			rc.end,
			Vector2(rc.position.x, rc.end.y),
		])
		parent_node.add_child(poly)


func _add_shadow(shadow_name: String, pos: Vector2, rx: float, ry: float, parent_node: Node) -> void:
	var pts := PackedVector2Array()
	for i in range(12):
		var a := float(i) * TAU / 12.0
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	var poly := Polygon2D.new()
	poly.name = shadow_name
	poly.position = pos
	poly.z_index = -6
	poly.color = Color(0.10, 0.05, 0.02, 0.24)
	poly.polygon = pts
	parent_node.add_child(poly)


func _add_warm_glow(glow_name: String, pos: Vector2, sz: float, tint: Color, parent_node: Node) -> Sprite2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([tint, Color(tint.r, tint.g, tint.b, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.width = int(sz)
	gtex.height = int(sz)
	gtex.fill = GradientTexture2D.FILL_RADIAL
	gtex.fill_from = Vector2(0.5, 0.5)
	gtex.fill_to = Vector2(1.0, 0.5)
	gtex.gradient = grad
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var sp := Sprite2D.new()
	sp.name = glow_name
	sp.texture = gtex
	sp.position = pos
	sp.z_index = 8
	sp.material = mat
	parent_node.add_child(sp)
	return sp


func _add_prop(node_name: String, tex: Texture2D, pos: Vector2, offset: Vector2, sc: float, z: int, parent_node: Node = null) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.offset = offset
	sp.scale = Vector2(sc, sc)
	sp.z_index = z
	var target: Node = parent_node if parent_node != null else props_root
	target.add_child(sp)
	return sp


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _portal_cooldown > 0.0:
		_portal_cooldown -= delta
	if world_modulate:
		world_modulate.color = TimeManager.get_ambient_tint()
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map01a_interior", player, _hud, _dialogue)
	var blocked := (_dialogue != null and _dialogue.is_dialogue_active()) or (_hud != null and _hud.is_modal_open()) or TimeManager.is_paused()
	if player:
		player.set_physics_process(not blocked)
		if blocked:
			player.velocity = Vector2.ZERO
		if coord:
			coord.step_frame(delta, blocked)
		if exit_hint and exit_area:
			var target_a := 1.0 if player.global_position.distance_to(exit_area.global_position) <= 28.0 else 0.0
			exit_hint.modulate.a = move_toward(exit_hint.modulate.a, target_a, delta * 9.0)
		if not blocked and not _exit_triggered and _portal_cooldown <= 0.0 and exit_area and exit_area.overlaps_body(player):
			_trigger_exit()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if (_dialogue and _dialogue.is_dialogue_active()) or (_hud and _hud.is_modal_open()):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var coord := NpcSceneCoordinator.ensure_for_world(self, "map01a_interior", player, _hud, _dialogue)
		if coord and coord.handle_shortcut_key(event):
			return
		if event.keycode == KEY_N:
			_hud.open_sleep_modal()
		elif event.keycode in [KEY_E, KEY_SPACE]:
			_handle_interact()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var click_pos := get_global_mouse_position()
		if player and click_pos.distance_to(Vector2(192, 222)) <= 34.0 and player.global_position.distance_to(Vector2(192, 218)) <= 64.0:
			_trigger_exit()


func _handle_interact() -> void:
	var ppos := player.global_position
	# 1. Exit back to MAP 01A Exterior Porch
	if ppos.distance_to(Vector2(192, 218)) <= 44.0:
		_trigger_exit()
		return
	# 1.5 Post-rescue Kuya Elias inside farmhouse
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map01a_interior", player, _hud, _dialogue)
	if coord and coord.try_interact_nearest(50.0):
		return
	# 2. Elias's Disturbed Desk & Open Journal (MQ1.1)
	if ppos.distance_to(Vector2(312, 108)) <= 56.0:
		_inspect_desk_and_journal()
		return
	# 3. Framed Family Photo (North wall)
	if ppos.distance_to(Vector2(150, 60)) <= 52.0:
		_inspected_photo = true
		GameStateManager.mq1_state["clue_photo"] = true
		QuestManager.set_objective_flag("sq1_1_photo", true)
		_refresh_interior_markers()
		_dialogue.start_dialogue([
			{"speaker": "Family Photo", "text": "A warm framed photograph of Kuya Elias and the family standing in front of these same rice fields before NewDawn arrived."},
		])
		return
	# 4. Bed -> Sleep Confirmation
	if ppos.distance_to(Vector2(76, 114)) <= 56.0:
		_hud.open_sleep_modal()
		return
	# 5. Home Altar / Kalan / Chest
	if ppos.distance_to(Vector2(232, 74)) <= 46.0:
		_dialogue.start_dialogue([{"speaker": "Home Altar", "text": "A candle flickers quietly beside fresh hibiscus blossoms."}])
		return
	if ppos.distance_to(Vector2(78, 198)) <= 58.0:
		_dialogue.start_dialogue([{"speaker": "Clay Kalan Stove", "text": "The embers inside the kalan have long cooled — Elias left in a hurry."}])
		return
	if ppos.distance_to(Vector2(336, 176)) <= 50.0:
		_hud.show_toast("Storage Chest: Starter seeds & tools are already packed in your hotbar [1-6].")


func _inspect_desk_and_journal() -> void:
	InventoryManager.log_evidence(
		"ev_elias_journal",
		"Elias's Disturbed Journal",
		"Final entry mentions an unsettling meeting about NewDawn survey markers before 14 days of silence."
	)
	GameStateManager.mq1_state["clue_desk"] = true
	GameStateManager.mq1_state["clue_journal"] = true
	QuestManager.set_objective_flag("sq1_1_desk", true)
	QuestManager.set_objective_flag("sq1_1_journal", true)
	var first_time := not QuestManager.completed_subquests.has("1.1")
	if first_time:
		if QuestManager.current_subquest_id.is_empty():
			QuestManager.activate_subquest("1.1")
		QuestManager.complete_subquest("1.1")
		PamanaVFXSpawner.spawn_quest_complete(self, Vector2(318, 72))
	_refresh_interior_markers()
	_dialogue.start_dialogue([
		{"speaker": "Elias's Desk", "text": "Papers are scattered across the table, and Elias's leather journal lies open beside a half-burned oil lamp."},
		{"speaker": "Elias's Journal (Last Entry)", "text": "\"The survey stakes along the river don't match the barangay map. I have to check NewDawn's fence tonight before anyone signs anything.\""},
		{"speaker": GameStateManager.mc_name, "text": "Kuya left in a hurry... I've noted his journal entry. Let me head back outside to look over the yard."},
	])


func _sleep_overnight() -> void:
	var grown := WorldRouter.advance_pending_plots_overnight(CropData.create_story_catalog())
	if GameStateManager.is_good_ending_finalized():
		var m1b := GameStateManager.advance_map01b_overnight()
		grown += int(m1b.get("crops_grown", 0))
	TimeManager.advance_to_morning()
	_hud.refresh()
	_hud.show_toast("Good morning, Day %d! %d watered crop(s) grew overnight outside." % [TimeManager.current_day, grown])


func _trigger_exit() -> void:
	if _exit_triggered:
		return
	_exit_triggered = true
	WorldRouter.travel_to("map01a_farm", "from_interior")


func _on_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_trigger_exit()
