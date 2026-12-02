@tool
extends Node2D
class_name Map04VisualProps
## PAMANA MAP 04: NewDawn Development Site Visual Composition (World Space 1920x1440)
## Full 15-Category Integration matching `MAP 04 — NewDawn Development Site` approved visual foundation
## and MAP 02 Barangay Village RPG architectural & character scaling baseline.
## Non-destructive @tool: baked into map04_newdawn_site.tscn for full Godot Scene Dock editing.

const WORLD_SIZE := Vector2(1920.0, 1440.0)
const WIND_SHADER := preload("res://art/shaders/pamana_foliage_wind.gdshader")

# 01 Base Terrain & 02 Smooth Non-Gridded Transitions
const TEX_OUTER_CANOPY := preload("res://art/map04/02_roads_transitions/grass_tile_forest.png")
const TEX_TERRAIN_FOUNDATION := preload("res://art/map04/01_terrain/map04_terrain_foundation.png")
const TEX_GRASS_MEADOW := preload("res://art/map04/02_roads_transitions/grass_meadow_accent.png")
const TEX_CONCRETE_SMOOTH := preload("res://art/map04/02_roads_transitions/concrete_walkway_smooth.png")
const TEX_GRAVEL_APRON := preload("res://art/map04/02_roads_transitions/gravel_apron_smooth.png")
const TEX_GRAVEL_YARD := preload("res://art/map04/02_roads_transitions/gravel_yard_smooth.png")
const TEX_DIRT_COMPACT := preload("res://art/map04/02_roads_transitions/dirt_compacted_smooth.png")
const TEX_DIRT_RUTTED := preload("res://art/map04/02_roads_transitions/dirt_rutted_smooth.png")

# Western Terraced Rice Paddies & Category 03 Streams
const TEX_PADDY_WIDE := preload("res://art/map02/11_paddies_gardens/paddy_wide_green.png")
const TEX_PADDY_DUAL := preload("res://art/map02/11_paddies_gardens/paddy_dual_large.png")
const TEX_STREAM_GRASS_V := preload("res://art/map04/03_river_terrain/stream_grass_v.png")
const TEX_STREAM_GRASS_CURVED := preload("res://art/map04/03_river_terrain/stream_grass_curved.png")
const TEX_STREAM_SPRING_POOL := preload("res://art/map04/03_river_terrain/stream_spring_pool.png")
const TEX_STREAM_STONE_V := preload("res://art/map04/03_river_terrain/stream_stone_v.png")

# 03 River, Riverbanks & Natural Features
const TEX_WF_TALL := preload("res://art/map04/03_river_terrain/waterfall_tall.png")
const TEX_WF_DOUBLE := preload("res://art/map04/03_river_terrain/waterfall_double.png")
const TEX_RAPIDS := preload("res://art/map04/03_river_terrain/rapids_cluster.png")
const TEX_BOULDER_LG1 := preload("res://art/map04/03_river_terrain/boulder_moss_lg1.png")
const TEX_BOULDER_LG2 := preload("res://art/map04/03_river_terrain/boulder_moss_lg2.png")
const TEX_BOULDER_MD := preload("res://art/map04/03_river_terrain/boulder_moss_md.png")
const TEX_BOULDER_SM1 := preload("res://art/map04/03_river_terrain/boulder_sm1.png")
const TEX_BOULDER_SM2 := preload("res://art/map04/03_river_terrain/boulder_sm2.png")
const TEX_BOULDER_BANK := preload("res://art/map04/03_river_terrain/boulder_bank_rock.png")
const TEX_PEBBLES := preload("res://art/map04/03_river_terrain/pebbles_cluster.png")
const TEX_STUMP := preload("res://art/map04/03_river_terrain/stump_old.png")
const TEX_LOG := preload("res://art/map04/03_river_terrain/log_mossy.png")
const TEX_BRANCH := preload("res://art/map04/03_river_terrain/branch_fallen.png")
const TEX_REEDS_CAT := preload("res://art/map04/03_river_terrain/reeds_cattail.png")
const TEX_REEDS_PLUME := preload("res://art/map04/03_river_terrain/reeds_plume.png")
const TEX_FERN_BANK := preload("res://art/map04/03_river_terrain/fern_bank.png")
const TEX_LILYPAD := preload("res://art/map04/03_river_terrain/lilypad_group.png")
const TEX_LILYPAD_LOTUS := preload("res://art/map04/03_river_terrain/lilypad_lotus.png")
const TEX_WATER_ROCK1 := preload("res://art/map04/03_river_terrain/water_rock_1.png")
const TEX_WATER_ROCK2 := preload("res://art/map04/03_river_terrain/water_rock_2.png")

# 04 Administration Office
const TEX_ADMIN_OFFICE := preload("res://art/map04/04_admin_office/admin_office_main.png")
const TEX_OFFICE_AC := preload("res://art/map04/04_admin_office/office_ac_unit.png")
const TEX_OFFICE_POT := preload("res://art/map04/04_admin_office/office_potted_plant.png")

# 05 Main Entrance, Guard Booth & New Continuous Compound Walls
const TEX_GUARD_BOOTH := preload("res://art/map04/05_gate_boundaries/guard_booth_front.png")
const TEX_WALL_NEW_NW_CURVE := preload("res://art/map04/05_gate_boundaries/wall_new_nw_curve.png")
const TEX_WALL_NEW_WEST_VERT := preload("res://art/map04/05_gate_boundaries/wall_new_west_vert.png")
const TEX_WALL_NEW_SW_CURVE := preload("res://art/map04/05_gate_boundaries/wall_new_sw_curve.png")
const TEX_WALL_NEW_H6 := preload("res://art/map04/05_gate_boundaries/wall_new_h6.png")
const TEX_WALL_NEW_H3 := preload("res://art/map04/05_gate_boundaries/wall_new_h3.png")
const TEX_WALL_NEW_TAPER_L := preload("res://art/map04/05_gate_boundaries/wall_new_taper_l.png")
const TEX_WALL_NEW_TAPER_R := preload("res://art/map04/05_gate_boundaries/wall_new_taper_r.png")
const TEX_GATE_OPEN_L := preload("res://art/map04/05_gate_boundaries/gate_open_left.png")
const TEX_GATE_OPEN_R := preload("res://art/map04/05_gate_boundaries/gate_open_right.png")
const TEX_GATE_APRON := preload("res://art/map04/05_gate_boundaries/gate_apron_stone.png")

# 06 Construction Structures & Scaffolding
const TEX_BUILDING_HERO := preload("res://art/map04/06_construction/building_concrete_hero.png")
const TEX_SCAFF_STAIR := preload("res://art/map04/06_construction/scaffold_stair_tower.png")
const TEX_SCAFF_TALL := preload("res://art/map04/06_construction/scaffold_tall.png")
const TEX_SCAFF_LADDER := preload("res://art/map04/06_construction/scaffold_ladder.png")
const TEX_SCAFF_NARROW := preload("res://art/map04/06_construction/scaffold_narrow.png")
const TEX_TARP_SCREEN := preload("res://art/map04/06_construction/tarp_screen.png")
const TEX_HOIST := preload("res://art/map04/06_construction/hoist_frame.png")
const TEX_WORKLIGHT := preload("res://art/map04/06_construction/worklight_tripod.png")
const TEX_GENERATOR := preload("res://art/map04/06_construction/generator_red.png")

# 07 Construction Machinery & Equipment
const TEX_EXCAVATOR := preload("res://art/map04/07_machinery/excavator_side.png")
const TEX_DUMP_TRUCK := preload("res://art/map04/07_machinery/dump_truck_side.png")
const TEX_LOADER_L := preload("res://art/map04/07_machinery/loader_left.png")
const TEX_LOADER_R := preload("res://art/map04/07_machinery/loader_right.png")
const TEX_WHEELBARROW_G := preload("res://art/map04/07_machinery/wheelbarrow_gravel.png")
const TEX_WHEELBARROW_E := preload("res://art/map04/07_machinery/wheelbarrow_empty.png")
const TEX_CEMENT_MIXER := preload("res://art/map04/07_machinery/cement_mixer.png")
const TEX_HANDCART := preload("res://art/map04/07_machinery/handcart_blocks.png")

# 08 Materials Storage & Construction Supplies
const TEX_STORAGE_SHED := preload("res://art/map04/08_materials/storage_shed_open.png")
const TEX_LUMBER_1 := preload("res://art/map04/08_materials/lumber_stack_1.png")
const TEX_LUMBER_2 := preload("res://art/map04/08_materials/lumber_stack_2.png")
const TEX_IBEAMS := preload("res://art/map04/08_materials/ibeams_stack.png")
const TEX_REBAR := preload("res://art/map04/08_materials/rebar_bundle.png")
const TEX_CEMENT_BAGS := preload("res://art/map04/08_materials/cement_bags_pallet.png")
const TEX_BRICKS := preload("res://art/map04/08_materials/bricks_pallet.png")
const TEX_HOLLOW_BLOCKS := preload("res://art/map04/08_materials/hollow_blocks.png")
const TEX_PIPES := preload("res://art/map04/08_materials/concrete_pipes.png")
const TEX_SHEETS := preload("res://art/map04/08_materials/corrugated_sheets.png")
const TEX_CABLE := preload("res://art/map04/08_materials/cable_coil.png")
const TEX_CRATE := preload("res://art/map04/08_materials/wood_crate.png")
const TEX_PALLET := preload("res://art/map04/08_materials/empty_pallet.png")
const TEX_BLUE_DRUM := preload("res://art/map04/08_materials/blue_drum.png")
const TEX_JERRYCAN := preload("res://art/map04/08_materials/red_jerrycan.png")
const TEX_TOOLBOX := preload("res://art/map04/08_materials/toolbox_red.png")
const TEX_SANDBAGS := preload("res://art/map04/08_materials/sandbags_stack.png")
const TEX_SAND_PILE := preload("res://art/map04/08_materials/sand_pile.png")
const TEX_GRAVEL_PILE := preload("res://art/map04/08_materials/gravel_pile_sm.png")
const TEX_RUBBLE_PILE := preload("res://art/map04/08_materials/rubble_pile.png")

# 09 Parking, Delivery Vehicles & Utility Structures
const TEX_DELIVERY_L := preload("res://art/map04/09_vehicles_utility/delivery_truck_l.png")
const TEX_PICKUP_L := preload("res://art/map04/09_vehicles_utility/pickup_white_l.png")
const TEX_UTILITY_SHED := preload("res://art/map04/09_vehicles_utility/utility_shed_blue.png")

# 10 Restricted Annex
const TEX_ANNEX_MAIN := preload("res://art/map04/10_restricted_annex/restricted_annex_main.png")
const TEX_ANNEX_PLAQUE := preload("res://art/map04/10_restricted_annex/annex_sign_plaque.png")
const TEX_ANNEX_BOXES := preload("res://art/map04/10_restricted_annex/annex_boxes.png")

# 11 Signage & Noticeboard
const TEX_BOARD_INFO := preload("res://art/map04/11_signage/board_construction_info.png")
const TEX_SIGNPOST_DIR := preload("res://art/map04/11_signage/signpost_directions.png")
const TEX_BOARD_NOTICE := preload("res://art/map04/11_signage/board_public_notice.png")
const TEX_SIGN_ANNEX := preload("res://art/map04/11_signage/sign_restricted_annex.png")
const TEX_SIGN_ELEC := preload("res://art/map04/11_signage/sign_electrical_warning.png")

# 12 Diverse Tropical Trees, Flora & Stone Planters
const TEX_TREE_WIDE := preload("res://art/map04/12_vegetation/tree_canopy_wide.png")
const TEX_TREE_TALL := preload("res://art/map04/12_vegetation/tree_canopy_tall.png")
const TEX_TREE_BANYAN := preload("res://art/map04/12_vegetation/tree_banyan.png")
const TEX_TREE_SLENDER := preload("res://art/map04/12_vegetation/tree_slender_tall.png")
const TEX_TREE_ROUND := preload("res://art/map04/12_vegetation/tree_canopy_round.png")
const TEX_TREE_BRANCHED := preload("res://art/map04/12_vegetation/tree_canopy_branched.png")
const TEX_PALM_STRAIGHT := preload("res://art/map04/12_vegetation/palm_straight.png")
const TEX_PALM_CURVED := preload("res://art/map04/12_vegetation/palm_curved.png")
const TEX_BAMBOO := preload("res://art/map04/12_vegetation/bamboo_clump.png")
const TEX_BANANA := preload("res://art/map04/12_vegetation/banana_plant.png")
const TEX_BANANA_BUNCH := preload("res://art/map04/12_vegetation/banana_bunches.png")
const TEX_BIRD_PARADISE := preload("res://art/map04/12_vegetation/bird_paradise.png")
const TEX_FERN := preload("res://art/map04/12_vegetation/fern_lush.png")
const TEX_CROTON := preload("res://art/map04/12_vegetation/croton_red.png")
const TEX_PALM_YOUNG := preload("res://art/map04/12_vegetation/palm_young.png")
const TEX_BUSH_GREEN := preload("res://art/map04/12_vegetation/bush_green.png")
const TEX_BUSH_HIBISCUS := preload("res://art/map04/12_vegetation/bush_hibiscus.png")
const TEX_BUSH_RED_HIB := preload("res://art/map04/12_vegetation/bush_red_hibiscus.png")
const TEX_BUSH_WHITE := preload("res://art/map04/12_vegetation/bush_white_flowers.png")
const TEX_FLOWERS_PINK := preload("res://art/map04/12_vegetation/flowers_pink.png")
const TEX_FLOWERS_PURP := preload("res://art/map04/12_vegetation/flowers_purple.png")
const TEX_FLOWERS_YEL := preload("res://art/map04/12_vegetation/flowers_yellow.png")
const TEX_WF_WHITE_SM := preload("res://art/map04/12_vegetation/wildflowers_white_sm.png")
const TEX_WF_PINK_SM := preload("res://art/map04/12_vegetation/wildflowers_pink_sm.png")
const TEX_WF_YEL_SM := preload("res://art/map04/12_vegetation/wildflowers_yellow_sm.png")
const TEX_GRASS_TALL := preload("res://art/map04/12_vegetation/grass_tall.png")
const TEX_GRASS_TUFT := preload("res://art/map04/12_vegetation/grass_tuft_sm.png")
const TEX_GRASS_PAMPAS := preload("res://art/map04/12_vegetation/grass_pampas.png")
const TEX_GRASS_PURPLE := preload("res://art/map04/12_vegetation/grass_purple_plume.png")
const TEX_HELICONIA_RED := preload("res://art/map04/12_vegetation/heliconia_red.png")
const TEX_GINGER_RED := preload("res://art/map04/12_vegetation/ginger_red.png")
const TEX_FLOWERBED_GINGER := preload("res://art/map04/12_vegetation/flowerbed_stone_ginger.png")
const TEX_FLOWERBED_HIB := preload("res://art/map04/12_vegetation/flowerbed_stone_hibiscus.png")
const TEX_STEP_STONES_1 := preload("res://art/map04/12_vegetation/stepping_stones_1.png")
const TEX_STEP_STONES_2 := preload("res://art/map04/12_vegetation/stepping_stones_2.png")
const TEX_PEBBLE_PATCH := preload("res://art/map04/12_vegetation/pebble_path_patch.png")
const TEX_POTTED_PALM := preload("res://art/map04/12_vegetation/potted_palm.png")
const TEX_POTTED_PINK := preload("res://art/map04/12_vegetation/potted_pink.png")
const TEX_PLANTER_PINK := preload("res://art/map04/12_vegetation/planter_box_pink.png")
const TEX_HEDGE_LONG := preload("res://art/map04/12_vegetation/hedge_long.png")

# 13 Site Props & Roadside Details
const TEX_CONE := preload("res://art/map04/13_site_props/cone_orange.png")
const TEX_BARRICADE_W := preload("res://art/map04/13_site_props/barricade_wide.png")
const TEX_BARRICADE_T := preload("res://art/map04/13_site_props/barricade_tall.png")
const TEX_BARRIER_CONC := preload("res://art/map04/13_site_props/barrier_concrete.png")
const TEX_ROADSIDE_POST := preload("res://art/map04/13_site_props/roadside_post_red.png")
const TEX_BAMBOO_FENCE_H := preload("res://art/map04/13_site_props/bamboo_fence_h.png")
const TEX_BAMBOO_FENCE_S := preload("res://art/map04/13_site_props/bamboo_fence_short.png")
const TEX_BAMBOO_FENCE_C := preload("res://art/map04/13_site_props/bamboo_fence_corner.png")
const TEX_CULVERT_BRIDGE := preload("res://art/map04/13_site_props/culvert_bridge.png")
const TEX_BOLLARD := preload("res://art/map04/13_site_props/bollard_yellow.png")
const TEX_CONCRETE_PLANTER := preload("res://art/map04/13_site_props/concrete_planter.png")

# 14 Animated River & Site NPCs
const FRAMES_WF: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/wf_anim_0.png"),
	preload("res://art/map04/14_characters_anim/wf_anim_1.png"),
	preload("res://art/map04/14_characters_anim/wf_anim_2.png"),
	preload("res://art/map04/14_characters_anim/wf_anim_3.png"),
]
const FRAMES_RAPIDS: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/rapids_anim_0.png"),
	preload("res://art/map04/14_characters_anim/rapids_anim_1.png"),
	preload("res://art/map04/14_characters_anim/rapids_anim_2.png"),
	preload("res://art/map04/14_characters_anim/rapids_anim_3.png"),
]
const FRAMES_RIPPLE: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/ripple_anim_0.png"),
	preload("res://art/map04/14_characters_anim/ripple_anim_1.png"),
	preload("res://art/map04/14_characters_anim/ripple_anim_2.png"),
	preload("res://art/map04/14_characters_anim/ripple_anim_3.png"),
]
const FRAMES_NPC_SHOVEL: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/npc_worker_shovel_0.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_shovel_1.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_shovel_2.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_shovel_3.png"),
]
const FRAMES_NPC_CRATES: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/npc_worker_crates_0.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_crates_1.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_crates_2.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_crates_3.png"),
]
const FRAMES_NPC_MASON: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/npc_worker_mason_0.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_mason_1.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_mason_2.png"),
	preload("res://art/map04/14_characters_anim/npc_worker_mason_3.png"),
]
const FRAMES_NPC_ENGINEER: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/npc_engineer_clip_0.png"),
	preload("res://art/map04/14_characters_anim/npc_engineer_clip_1.png"),
	preload("res://art/map04/14_characters_anim/npc_engineer_clip_2.png"),
	preload("res://art/map04/14_characters_anim/npc_engineer_clip_3.png"),
]
const FRAMES_NPC_CARPENTER: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/npc_carpenter_0.png"),
	preload("res://art/map04/14_characters_anim/npc_carpenter_1.png"),
	preload("res://art/map04/14_characters_anim/npc_carpenter_2.png"),
	preload("res://art/map04/14_characters_anim/npc_carpenter_3.png"),
]
const FRAMES_NPC_MANAGER: Array[Texture2D] = [
	preload("res://art/map04/14_characters_anim/npc_manager_0.png"),
	preload("res://art/map04/14_characters_anim/npc_manager_1.png"),
	preload("res://art/map04/14_characters_anim/npc_manager_2.png"),
	preload("res://art/map04/14_characters_anim/npc_manager_3.png"),
]

@export_tool_button("Rebuild / Reset Layout from Code", "Reload") var rebuild_layout_action := _rebuild_from_editor

var _lyr_terrain: Node2D
var _lyr_roads_pads: Node2D
var _lyr_river_paddies: Node2D
var _lyr_walls: Node2D
var _lyr_buildings: Node2D
var _lyr_machinery: Node2D
var _lyr_materials: Node2D
var _lyr_flora: Node2D
var _lyr_npcs: Node2D
var _lyr_colliders: Node2D
var _collider_body: StaticBody2D
var _wind_pool: Array[ShaderMaterial] = []
var _tree_colliders: Array[Dictionary] = []


func _ready() -> void:
	if has_node("01_Terrain"):
		_bind_existing_nodes()
		return
	_build_all(Engine.is_editor_hint())


func _rebuild_from_editor() -> void:
	_build_all(Engine.is_editor_hint())


func _bind_existing_nodes() -> void:
	_lyr_terrain = get_node_or_null("01_Terrain") as Node2D
	_lyr_roads_pads = get_node_or_null("02_RoadsAndPads") as Node2D
	_lyr_river_paddies = get_node_or_null("03_RiverAndPaddies") as Node2D
	_lyr_walls = get_node_or_null("04_CompoundWalls") as Node2D
	_lyr_buildings = get_node_or_null("05_BuildingsAndZones") as Node2D
	_lyr_machinery = get_node_or_null("06_MachineryAndVehicles") as Node2D
	_lyr_materials = get_node_or_null("07_MaterialsAndSiteProps") as Node2D
	_lyr_flora = get_node_or_null("08_CanopyAndFlora") as Node2D
	_lyr_npcs = get_node_or_null("09_SiteNPCs") as Node2D
	_lyr_colliders = get_node_or_null("10_Colliders") as Node2D
	_collider_body = find_child("Map04SolidBodies", true, false) as StaticBody2D
	for container: Node in [_lyr_river_paddies, _lyr_npcs]:
		if container:
			for ch: Node in container.get_children():
				if ch is AnimatedSprite2D:
					var asp := ch as AnimatedSprite2D
					if not asp.is_playing():
						asp.play(&"default")


func _clear_generated_children() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.free()
	_collider_body = null
	_tree_colliders.clear()


func _make_layer(node_name: String, y_sorted: bool = false) -> Node2D:
	var n := Node2D.new()
	n.name = node_name
	n.z_index = 0
	n.y_sort_enabled = y_sorted
	add_child(n)
	return n


func _init_wind_pool() -> void:
	_wind_pool.clear()
	for i in range(6):
		var mat := ShaderMaterial.new()
		mat.shader = WIND_SHADER
		mat.set_shader_parameter("wind_speed", 1.45 + float(i % 3) * 0.14)
		mat.set_shader_parameter("wind_strength_px", 1.25)
		mat.set_shader_parameter("phase_offset", float(i) * 1.05)
		mat.set_shader_parameter("root_anchor_uv_y", 0.88)
		mat.set_shader_parameter("vertical_breath_px", 0.22)
		_wind_pool.append(mat)


func _build_all(assign_editor_owner: bool = false) -> void:
	_clear_generated_children()
	_init_wind_pool()
	y_sort_enabled = true

	_lyr_terrain = _make_layer("01_Terrain", false)
	_lyr_roads_pads = _make_layer("02_RoadsAndPads", false)
	_lyr_river_paddies = _make_layer("03_RiverAndPaddies", true)
	_lyr_walls = _make_layer("04_CompoundWalls", true)
	_lyr_buildings = _make_layer("05_BuildingsAndZones", true)
	_lyr_machinery = _make_layer("06_MachineryAndVehicles", true)
	_lyr_materials = _make_layer("07_MaterialsAndSiteProps", true)
	_lyr_flora = _make_layer("08_CanopyAndFlora", true)
	_lyr_npcs = _make_layer("09_SiteNPCs", true)
	_lyr_colliders = _make_layer("10_Colliders", false)

	_spawn_terrain_foundation()
	_spawn_category02_pads_and_transitions()
	_spawn_river_and_western_paddies()
	_spawn_compound_walls_and_gate()
	_spawn_buildings_and_zones()
	_spawn_machinery_and_vehicles()
	_spawn_materials_and_site_props()
	_spawn_canopy_and_flora()
	_spawn_animated_site_npcs()
	_spawn_colliders()

	if assign_editor_owner and Engine.is_editor_hint() and get_tree() and get_tree().edited_scene_root:
		var root_owner := get_tree().edited_scene_root
		for ch: Node in get_children():
			_set_owner_recursive(ch, root_owner)


func _set_owner_recursive(node: Node, root_owner: Node) -> void:
	node.owner = root_owner
	if not node.scene_file_path.is_empty() and node != root_owner:
		return
	for ch: Node in node.get_children():
		_set_owner_recursive(ch, root_owner)


func _add_foot_sprite(node_name: String, tex: Texture2D, pos: Vector2, sc: float, parent: Node, z: int = 0, sway_idx: int = -1, flip_h: bool = false) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.scale = Vector2(sc, sc)
	sp.flip_h = flip_h
	if tex:
		sp.offset = Vector2(0.0, -float(tex.get_height()) * 0.5)
	sp.z_index = z
	if sway_idx >= 0 and not _wind_pool.is_empty():
		sp.material = _wind_pool[sway_idx % _wind_pool.size()]
	parent.add_child(sp)
	return sp


func _add_ground_sprite(node_name: String, tex: Texture2D, pos: Vector2, sc: Vector2, alpha: float, parent: Node, z: int = -8, flip_h: bool = false) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.scale = sc
	sp.flip_h = flip_h
	sp.modulate.a = alpha
	sp.z_index = z
	parent.add_child(sp)
	return sp


func _add_anim_sprite(node_name: String, frames: Array[Texture2D], pos: Vector2, sc: float, fps: float, parent: Node, z: int = 0, bottom_anchored: bool = true) -> AnimatedSprite2D:
	var asp := AnimatedSprite2D.new()
	asp.name = node_name
	asp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var sf := SpriteFrames.new()
	sf.set_animation_speed(&"default", fps)
	sf.set_animation_loop(&"default", true)
	for tex: Texture2D in frames:
		sf.add_frame(&"default", tex)
	asp.sprite_frames = sf
	asp.position = pos
	asp.scale = Vector2(sc, sc)
	if bottom_anchored and not frames.is_empty() and frames[0]:
		asp.offset = Vector2(0.0, -float(frames[0].get_height()) * 0.5)
	asp.z_index = z
	asp.play(&"default")
	parent.add_child(asp)
	return asp


func _spawn_terrain_foundation() -> void:
	var canopy_bg := Sprite2D.new()
	canopy_bg.name = "OuterCanopyBackdrop"
	canopy_bg.texture = TEX_OUTER_CANOPY
	canopy_bg.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	canopy_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canopy_bg.region_enabled = true
	canopy_bg.region_rect = Rect2(0, 0, 2600, 2000)
	canopy_bg.position = WORLD_SIZE * 0.5
	canopy_bg.modulate = Color("#23471c")
	canopy_bg.z_index = -15
	_lyr_terrain.add_child(canopy_bg)

	var foundation := Sprite2D.new()
	foundation.name = "TerrainFoundation"
	foundation.texture = TEX_TERRAIN_FOUNDATION
	foundation.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	foundation.position = WORLD_SIZE * 0.5
	if TEX_TERRAIN_FOUNDATION:
		foundation.scale = Vector2(
			WORLD_SIZE.x / float(TEX_TERRAIN_FOUNDATION.get_width()),
			WORLD_SIZE.y / float(TEX_TERRAIN_FOUNDATION.get_height())
		)
	foundation.z_index = -10
	_lyr_terrain.add_child(foundation)


func _spawn_category02_pads_and_transitions() -> void:
	var accents: Array[Dictionary] = [
		{"tex": TEX_GRAVEL_YARD,     "pos": Vector2(1245, 682), "sc": Vector2(1.42, 1.12), "a": 0.42},
		{"tex": TEX_GRAVEL_YARD,     "pos": Vector2(1460, 682), "sc": Vector2(1.42, 1.12), "a": 0.42},
		{"tex": TEX_GRAVEL_APRON,    "pos": Vector2(926, 756),  "sc": Vector2(1.18, 0.88), "a": 0.42},
		{"tex": TEX_DIRT_COMPACT,    "pos": Vector2(926, 895),  "sc": Vector2(1.42, 1.05), "a": 0.36},
		{"tex": TEX_CONCRETE_SMOOTH, "pos": Vector2(575, 692),  "sc": Vector2(1.24, 0.54), "a": 0.72},
		{"tex": TEX_DIRT_COMPACT,    "pos": Vector2(490, 405),  "sc": Vector2(1.55, 1.15), "a": 0.34},
		{"tex": TEX_DIRT_RUTTED,     "pos": Vector2(985, 435),  "sc": Vector2(1.75, 1.25), "a": 0.36},
		{"tex": TEX_DIRT_COMPACT,    "pos": Vector2(1505, 376), "sc": Vector2(1.48, 1.08), "a": 0.34},
		{"tex": TEX_GRASS_MEADOW,    "pos": Vector2(520, 1020), "sc": Vector2(1.38, 1.12), "a": 0.45},
		{"tex": TEX_GRASS_MEADOW,    "pos": Vector2(1280, 995), "sc": Vector2(1.42, 1.12), "a": 0.45},
		{"tex": TEX_GRASS_MEADOW,    "pos": Vector2(1740, 560), "sc": Vector2(1.25, 1.08), "a": 0.45},
		{"tex": TEX_GRASS_MEADOW,    "pos": Vector2(180, 480),  "sc": Vector2(1.15, 1.45), "a": 0.42},
		{"tex": TEX_GRASS_MEADOW,    "pos": Vector2(126, 615),  "sc": Vector2(1.05, 0.92), "a": 0.44},
		{"tex": TEX_GRASS_MEADOW,    "pos": Vector2(1780, 390), "sc": Vector2(1.08, 1.32), "a": 0.42},
		{"tex": TEX_DIRT_COMPACT,    "pos": Vector2(215, 764),  "sc": Vector2(0.85, 0.62), "a": 0.28},
		{"tex": TEX_DIRT_COMPACT,    "pos": Vector2(1735, 728), "sc": Vector2(0.82, 0.58), "a": 0.26},
	]
	for i in range(accents.size()):
		var item: Dictionary = accents[i]
		_add_ground_sprite("GroundPad_%d" % i, item["tex"] as Texture2D, item["pos"] as Vector2, item["sc"] as Vector2, float(item["a"]), _lyr_roads_pads, -8)

	_add_ground_sprite("MainGateStoneApron", TEX_GATE_APRON, Vector2(926, 758), Vector2(0.225, 0.34), 0.94, _lyr_roads_pads, -7)
	# Organic stepping stone accents near guardhouse / noticeboard & annex entrance
	_add_ground_sprite("NoticeSteppingStones", TEX_STEP_STONES_1, Vector2(1208, 858), Vector2(0.26, 0.24), 0.92, _lyr_roads_pads, -6)
	_add_ground_sprite("AnnexSteppingStones", TEX_STEP_STONES_2, Vector2(1455, 404), Vector2(0.28, 0.26), 0.88, _lyr_roads_pads, -6)
	_add_ground_sprite("SouthJunctionCobbles", TEX_PEBBLE_PATCH, Vector2(898, 922), Vector2(0.26, 0.24), 0.72, _lyr_roads_pads, -7)


func _spawn_river_and_western_paddies() -> void:
	# Upper & Lower Western Terraced Rice Paddies + Organic Category 03 Waterways
	var paddies: Array[Dictionary] = [
		{"tex": TEX_PADDY_WIDE, "pos": Vector2(84, 514),  "sc": Vector2(0.72, 0.92)},
		{"tex": TEX_PADDY_WIDE, "pos": Vector2(84, 608),  "sc": Vector2(0.74, 0.96)},
		{"tex": TEX_PADDY_WIDE, "pos": Vector2(166, 924), "sc": Vector2(1.32, 1.05)},
		{"tex": TEX_PADDY_WIDE, "pos": Vector2(166, 1038),"sc": Vector2(1.32, 1.05)},
		{"tex": TEX_PADDY_DUAL, "pos": Vector2(166, 1184),"sc": Vector2(1.22, 1.15)},
		{"tex": TEX_PADDY_WIDE, "pos": Vector2(166, 1326),"sc": Vector2(1.32, 1.12)},
	]
	for i in range(paddies.size()):
		var pd: Dictionary = paddies[i]
		_add_ground_sprite("WestPaddy_%d" % i, pd["tex"] as Texture2D, pd["pos"] as Vector2, pd["sc"] as Vector2, 0.96, _lyr_river_paddies, -7)

	# Upper hillside spring & single-span seamless grass-banked creek beside terraces (x=162, clear of paddies & Wall_West x=199)
	_add_ground_sprite("WestUpperSpringPool", TEX_STREAM_SPRING_POOL, Vector2(162, 464), Vector2(0.32, 0.32), 0.96, _lyr_river_paddies, -6)
	_add_ground_sprite("WestUpperStream_0", TEX_STREAM_GRASS_V, Vector2(162, 566), Vector2(0.36, 0.80), 0.96, _lyr_river_paddies, -6)

	# Lower irrigation canal using wide stone-curbed turquoise stream (spans meet under WestCulvertBridge x=336)
	_add_ground_sprite("WestCanalV_0", TEX_STREAM_STONE_V, Vector2(336, 976),  Vector2(0.46, 1.08), 0.98, _lyr_river_paddies, -6)
	_add_ground_sprite("WestCanalV_1", TEX_STREAM_STONE_V, Vector2(336, 1192), Vector2(0.46, 1.08), 0.98, _lyr_river_paddies, -6)
	_add_ground_sprite("WestCanalV_2", TEX_STREAM_STONE_V, Vector2(336, 1362), Vector2(0.46, 0.94), 0.98, _lyr_river_paddies, -6)
	_add_ground_sprite("WestCulvertBridge", TEX_CULVERT_BRIDGE, Vector2(336, 1096), Vector2(0.30, 0.28), 1.0, _lyr_river_paddies, -5)

	# Smooth rustic bamboo rail fence staying cleanly West of Wall_West_Vert and flanking road cleanly
	var fences: Array[Dictionary] = [
		{"tex": TEX_BAMBOO_FENCE_H, "pos": Vector2(72, 708),  "sc": 0.20, "flip": false},
		{"tex": TEX_BAMBOO_FENCE_S, "pos": Vector2(138, 712), "sc": 0.19, "flip": false},
		{"tex": TEX_BAMBOO_FENCE_H, "pos": Vector2(72, 824),  "sc": 0.20, "flip": false},
		{"tex": TEX_BAMBOO_FENCE_H, "pos": Vector2(148, 828), "sc": 0.20, "flip": false},
		{"tex": TEX_BAMBOO_FENCE_S, "pos": Vector2(228, 836), "sc": 0.19, "flip": false},
	]
	for f_i in range(fences.size()):
		var fn: Dictionary = fences[f_i]
		_add_foot_sprite("WestRoadFence_%d" % f_i, fn["tex"] as Texture2D, fn["pos"] as Vector2, float(fn["sc"]), _lyr_river_paddies, 0, -1, bool(fn["flip"]))

	# SE Cascading Rocky River & Rapids along terrain waterway (NE (1910, 1015) -> SW (1020, 1440))
	_add_anim_sprite("SERiverWaterfall_1", FRAMES_WF, Vector2(1776, 1084), 0.46, 6.0, _lyr_river_paddies, -5, false)
	_add_anim_sprite("SERiverRapids_1", FRAMES_RAPIDS, Vector2(1612, 1182), 0.50, 6.0, _lyr_river_paddies, -5, false)
	_add_anim_sprite("SERiverWaterfall_2", FRAMES_WF, Vector2(1425, 1278), 0.44, 5.5, _lyr_river_paddies, -5, false)
	_add_anim_sprite("SERiverRapids_2", FRAMES_RAPIDS, Vector2(1245, 1368), 0.50, 6.0, _lyr_river_paddies, -5, false)
	_add_anim_sprite("SERiverRipple_1", FRAMES_RIPPLE, Vector2(1845, 1048), 0.38, 5.0, _lyr_river_paddies, -4, false)
	_add_anim_sprite("SERiverRipple_2", FRAMES_RIPPLE, Vector2(1520, 1230), 0.42, 5.0, _lyr_river_paddies, -4, false)
	_add_anim_sprite("SERiverRipple_3", FRAMES_RIPPLE, Vector2(1148, 1404), 0.38, 5.0, _lyr_river_paddies, -4, false)

	_add_ground_sprite("RiverWaterRock_1", TEX_WATER_ROCK1, Vector2(1692, 1138), Vector2(0.38, 0.38), 0.96, _lyr_river_paddies, -4)
	_add_ground_sprite("RiverWaterRock_2", TEX_WATER_ROCK2, Vector2(1348, 1322), Vector2(0.38, 0.38), 0.96, _lyr_river_paddies, -4)
	_add_ground_sprite("RiverLily_1", TEX_LILYPAD_LOTUS, Vector2(1556, 1262), Vector2(0.34, 0.34), 0.96, _lyr_river_paddies, -4)
	_add_ground_sprite("RiverLily_2", TEX_LILYPAD, Vector2(1306, 1392), Vector2(0.34, 0.34), 0.96, _lyr_river_paddies, -4)

	var river_props: Array[Dictionary] = [
		# Upper SE Riverbank boulders, waterfall ledge & reeds (boulders flank waterfalls organically)
		{"tex": TEX_BOULDER_LG1,  "pos": Vector2(1826, 1014), "sc": 0.45, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(1704, 1086), "sc": 0.42, "flip": true},
		{"tex": TEX_BOULDER_SM1,  "pos": Vector2(1728, 1082), "sc": 0.36, "flip": false},
		{"tex": TEX_BOULDER_LG2,  "pos": Vector2(1564, 1152), "sc": 0.45, "flip": false},
		{"tex": TEX_BOULDER_BANK, "pos": Vector2(1386, 1244), "sc": 0.44, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(1468, 1286), "sc": 0.38, "flip": true},
		{"tex": TEX_BOULDER_LG1,  "pos": Vector2(1248, 1304), "sc": 0.42, "flip": true},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(1108, 1380), "sc": 0.42, "flip": false},
		# Lower SE Riverbank boulders
		{"tex": TEX_BOULDER_LG2,  "pos": Vector2(1838, 1162), "sc": 0.45, "flip": false},
		{"tex": TEX_BOULDER_SM1,  "pos": Vector2(1692, 1255), "sc": 0.42, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(1532, 1335), "sc": 0.42, "flip": true},
		{"tex": TEX_BOULDER_BANK, "pos": Vector2(1390, 1412), "sc": 0.42, "flip": false},
		# Bank vegetation, reeds, fallen logs & stumps
		{"tex": TEX_REEDS_CAT,    "pos": Vector2(1748, 1054), "sc": 0.44, "flip": false},
		{"tex": TEX_REEDS_PLUME,  "pos": Vector2(1624, 1126), "sc": 0.42, "flip": false},
		{"tex": TEX_REEDS_CAT,    "pos": Vector2(1460, 1212), "sc": 0.44, "flip": true},
		{"tex": TEX_REEDS_PLUME,  "pos": Vector2(1290, 1292), "sc": 0.42, "flip": false},
		{"tex": TEX_FERN_BANK,    "pos": Vector2(1188, 1348), "sc": 0.40, "flip": false},
		{"tex": TEX_LOG,          "pos": Vector2(1494, 1178), "sc": 0.36, "flip": false},
		{"tex": TEX_STUMP,        "pos": Vector2(1352, 1244), "sc": 0.34, "flip": false},
		{"tex": TEX_PEBBLES,      "pos": Vector2(1642, 1094), "sc": 0.36, "flip": false},
		{"tex": TEX_BRANCH,       "pos": Vector2(1216, 1268), "sc": 0.34, "flip": false},
		# North Cliff Taper Shoulders, Canal/Creek Termini & Road Boulders
		{"tex": TEX_BOULDER_LG1,  "pos": Vector2(1826, 616),  "sc": 0.44, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(1816, 658),  "sc": 0.38, "flip": true},
		{"tex": TEX_BOULDER_SM2,  "pos": Vector2(918, 962),   "sc": 0.38, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(268, 868),   "sc": 0.40, "flip": false},
		{"tex": TEX_BOULDER_LG2,  "pos": Vector2(454, 1222),  "sc": 0.44, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(624, 1356),  "sc": 0.44, "flip": true},
		{"tex": TEX_BOULDER_LG1,  "pos": Vector2(752, 114),   "sc": 0.46, "flip": false},
		{"tex": TEX_BOULDER_LG2,  "pos": Vector2(1180, 106),  "sc": 0.46, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(1592, 184),  "sc": 0.44, "flip": false},
		# North Cliff wall-taper boulders & ferns (grounds Wall_NorthW_Taper & Wall_NorthE_Taper into cliff rock)
		{"tex": TEX_BOULDER_LG1,  "pos": Vector2(824, 232),   "sc": 0.42, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(796, 246),   "sc": 0.36, "flip": true},
		{"tex": TEX_FERN_BANK,    "pos": Vector2(784, 254),   "sc": 0.34, "flip": false},
		{"tex": TEX_BOULDER_LG2,  "pos": Vector2(1150, 232),  "sc": 0.42, "flip": false},
		{"tex": TEX_BOULDER_SM1,  "pos": Vector2(1178, 246),  "sc": 0.36, "flip": false},
		{"tex": TEX_FERN_BANK,    "pos": Vector2(1188, 254),  "sc": 0.34, "flip": true},
		# Upper & Lower Western Stream termini (reeds/ferns/boulders framing spring end & culvert channel head)
		{"tex": TEX_REEDS_CAT,    "pos": Vector2(158, 650),   "sc": 0.34, "flip": false},
		{"tex": TEX_PEBBLES,      "pos": Vector2(160, 654),   "sc": 0.30, "flip": false},
		{"tex": TEX_BOULDER_SM2,  "pos": Vector2(146, 646),   "sc": 0.28, "flip": false},
		{"tex": TEX_BOULDER_MD,   "pos": Vector2(312, 876),   "sc": 0.36, "flip": false},
		{"tex": TEX_REEDS_CAT,    "pos": Vector2(358, 886),   "sc": 0.38, "flip": false},
		{"tex": TEX_PEBBLES,      "pos": Vector2(336, 878),   "sc": 0.32, "flip": false},
		{"tex": TEX_FERN_BANK,    "pos": Vector2(362, 872),   "sc": 0.34, "flip": true},
	]
	for r_i in range(river_props.size()):
		var rp: Dictionary = river_props[r_i]
		_add_foot_sprite("RiverProp_%d" % r_i, rp["tex"] as Texture2D, rp["pos"] as Vector2, float(rp["sc"]), _lyr_river_paddies, 0, -1, bool(rp["flip"]))


func _spawn_compound_walls_and_gate() -> void:
	# Continuous Elongated Oval Perimeter Wall (d57/fc0 matching proportions & unified ~67px height)
	# 1. South-West Front Wall + Curved SW Corner (Y-sort anchored slightly above bottom so players outside never clip)
	var wall_sw := _add_foot_sprite("Wall_SW_Curve", TEX_WALL_NEW_SW_CURVE, Vector2(385.5, 738.0), 0.42, _lyr_walls, 0, -1, false)
	wall_sw.offset.y = -float(TEX_WALL_NEW_SW_CURVE.get_height()) * 0.5 + (766.5 - 738.0) / 0.42
	_add_foot_sprite("Wall_SouthW_0", TEX_WALL_NEW_H3, Vector2(669.8, 766.5), 0.50, _lyr_walls)
	_add_foot_sprite("Wall_SouthW_1", TEX_WALL_NEW_H3, Vector2(733.3, 766.5), 0.50, _lyr_walls)

	# 2. Main Entrance Gate & Flush Security Guardhouse (centered x=926, driveway x=865..985)
	_add_foot_sprite("MainGateLeftOpen",  TEX_GATE_OPEN_L, Vector2(842, 774), 0.34, _lyr_walls)
	_add_foot_sprite("MainGateRightOpen", TEX_GATE_OPEN_R, Vector2(1010, 774), 0.34, _lyr_walls)
	_add_foot_sprite("GuardBooth",        TEX_GUARD_BOOTH, Vector2(1108, 762), 0.285, _lyr_walls)

	# 3. South-East Front Wall + Mirrored Curved SE Corner
	_add_foot_sprite("Wall_SouthE_0", TEX_WALL_NEW_H3, Vector2(1230.2, 766.5), 0.50, _lyr_walls)
	_add_foot_sprite("Wall_SouthE_1", TEX_WALL_NEW_H3, Vector2(1293.7, 766.5), 0.50, _lyr_walls)
	var wall_se := _add_foot_sprite("Wall_SE_Curve", TEX_WALL_NEW_SW_CURVE, Vector2(1577.5, 738.0), 0.42, _lyr_walls, 0, -1, true)
	wall_se.offset.y = -float(TEX_WALL_NEW_SW_CURVE.get_height()) * 0.5 + (766.5 - 738.0) / 0.42

	# 4. West Side Elongated NW Curve + Seamless Vertical Edge-On Wall (stacked cleanly on exact pillar caps)
	_add_foot_sprite("Wall_NW_Curve",   TEX_WALL_NEW_NW_CURVE,  Vector2(342.0, 273.4), 0.42, _lyr_walls, 0, -1, false)
	_add_foot_sprite("Wall_West_Vert_0",TEX_WALL_NEW_WEST_VERT, Vector2(199.0, 407.4), 0.42, _lyr_walls, 0, -1, false)
	_add_foot_sprite("Wall_West_Vert_1",TEX_WALL_NEW_WEST_VERT, Vector2(199.0, 548.5), 0.42, _lyr_walls, 0, -1, false)
	_add_foot_sprite("Wall_West_Vert_2",TEX_WALL_NEW_WEST_VERT, Vector2(199.0, 689.6), 0.42, _lyr_walls, 0, -1, false)

	# 5. North-West & North-East Back Walls + Tapered Cliff Shoulders (pillar-locked, zero double pillars)
	_add_foot_sprite("Wall_NorthW_0", TEX_WALL_NEW_H3, Vector2(578.0, 228.0), 0.50, _lyr_walls)
	var wall_nw_taper := _add_foot_sprite("Wall_NorthW_Taper", TEX_WALL_NEW_TAPER_R, Vector2(745.0, 226.0), 0.54, _lyr_walls)
	wall_nw_taper.offset.y = -float(TEX_WALL_NEW_TAPER_R.get_height()) * 0.5 + (240.0 - 226.0) / 0.54
	var wall_ne_taper := _add_foot_sprite("Wall_NorthE_Taper", TEX_WALL_NEW_TAPER_L, Vector2(1222.0, 226.0), 0.54, _lyr_walls)
	wall_ne_taper.offset.y = -float(TEX_WALL_NEW_TAPER_L.get_height()) * 0.5 + (240.0 - 226.0) / 0.54
	_add_foot_sprite("Wall_NorthE_0", TEX_WALL_NEW_H3, Vector2(1384.0, 228.0), 0.50, _lyr_walls)

	# 6. East Side Mirrored Elongated NE Curve + Vertical Edge-On Wall
	_add_foot_sprite("Wall_NE_Curve",   TEX_WALL_NEW_NW_CURVE,  Vector2(1620.6, 273.4), 0.42, _lyr_walls, 0, -1, true)
	_add_foot_sprite("Wall_East_Vert_0",TEX_WALL_NEW_WEST_VERT, Vector2(1764.0, 407.4), 0.42, _lyr_walls, 0, -1, true)
	_add_foot_sprite("Wall_East_Vert_1",TEX_WALL_NEW_WEST_VERT, Vector2(1764.0, 548.5), 0.42, _lyr_walls, 0, -1, true)
	_add_foot_sprite("Wall_East_Vert_2",TEX_WALL_NEW_WEST_VERT, Vector2(1764.0, 689.6), 0.42, _lyr_walls, 0, -1, true)

	# 7. Internal Parking Divider Wall (1-bay pitch overlap, zero twin pillars, clear before ElectricalWarningSign)
	_add_foot_sprite("Wall_ParkDiv_0", TEX_WALL_NEW_H3, Vector2(1224.0, 598), 0.50, _lyr_walls)
	_add_foot_sprite("Wall_ParkDiv_1", TEX_WALL_NEW_H3, Vector2(1286.5, 598), 0.50, _lyr_walls)


func _spawn_buildings_and_zones() -> void:
	# Administration Office (MAP 02 House/Hall baseline proportions: 381x140 vs MAP 02 296x168 / 340x248)
	_add_foot_sprite("AdminOffice", TEX_ADMIN_OFFICE, Vector2(575, 668), 0.55, _lyr_buildings)
	_add_foot_sprite("OfficeACUnit", TEX_OFFICE_AC, Vector2(400, 664), 0.32, _lyr_buildings)
	_add_foot_sprite("OfficePlanterL", TEX_PLANTER_PINK, Vector2(468, 674), 0.35, _lyr_buildings)
	_add_foot_sprite("OfficePlanterR", TEX_PLANTER_PINK, Vector2(682, 674), 0.35, _lyr_buildings)
	_add_foot_sprite("OfficePotL", TEX_OFFICE_POT, Vector2(525, 676), 0.37, _lyr_buildings)
	_add_foot_sprite("OfficePotR", TEX_OFFICE_POT, Vector2(625, 676), 0.37, _lyr_buildings)

	# Main 2-Story Concrete Construction Frame (473x250 hero scale matching MAP 02 BarangayHall height)
	_add_foot_sprite("MainConstructionBuilding", TEX_BUILDING_HERO, Vector2(985, 428), 0.64, _lyr_buildings)
	_add_foot_sprite("ScaffoldLeftTall",   TEX_SCAFF_TALL,   Vector2(766, 434), 0.54, _lyr_buildings)
	_add_foot_sprite("ScaffoldLeftLadder", TEX_SCAFF_LADDER, Vector2(822, 438), 0.53, _lyr_buildings)
	_add_foot_sprite("ScaffoldRightStair", TEX_SCAFF_STAIR,  Vector2(1162, 436), 0.54, _lyr_buildings)
	_add_foot_sprite("ScaffoldRightNarrow",TEX_SCAFF_NARROW, Vector2(1224, 432), 0.52, _lyr_buildings)
	_add_foot_sprite("ScaffoldTarp",       TEX_TARP_SCREEN,  Vector2(792, 450), 0.37, _lyr_buildings)
	_add_foot_sprite("ScaffoldHoist",      TEX_HOIST,        Vector2(1252, 428), 0.37, _lyr_buildings)

	# Materials Storage Shed (NW Compound, 362x149 open timber bay)
	_add_foot_sprite("MaterialsStorageShed", TEX_STORAGE_SHED, Vector2(476, 392), 0.37, _lyr_buildings)

	# Restricted Annex (NE Compound, 360x122 corrugated annex)
	_add_foot_sprite("RestrictedAnnex", TEX_ANNEX_MAIN, Vector2(1505, 368), 0.35, _lyr_buildings)
	_add_foot_sprite("AnnexSignPlaque", TEX_ANNEX_PLAQUE, Vector2(1505, 294), 0.28, _lyr_buildings, 1)
	_add_foot_sprite("AnnexSignStand",  TEX_SIGN_ANNEX, Vector2(1424, 412), 0.22, _lyr_buildings)
	_add_foot_sprite("AnnexBoxes",      TEX_ANNEX_BOXES, Vector2(1656, 386), 0.31, _lyr_buildings)

	# Blue Electrical Utility Shed (171x104 inside SE Parking Compound)
	_add_foot_sprite("UtilityShedBlue",       TEX_UTILITY_SHED, Vector2(1522, 614), 0.41, _lyr_buildings)
	_add_foot_sprite("ElectricalWarningSign", TEX_SIGN_ELEC,    Vector2(1424, 624), 0.22, _lyr_buildings)


func _spawn_machinery_and_vehicles() -> void:
	# Construction Heavy Machinery (realistically proportioned to human player & buildings)
	_add_foot_sprite("YellowExcavator",   TEX_EXCAVATOR,    Vector2(656, 488), 0.38, _lyr_machinery, 0, -1, true)
	_add_foot_sprite("YellowDumpTruck",   TEX_DUMP_TRUCK,   Vector2(1306, 466), 0.37, _lyr_machinery)
	_add_foot_sprite("YellowWheelLoader", TEX_LOADER_L,     Vector2(1184, 542), 0.35, _lyr_machinery)
	_add_foot_sprite("CementMixer",       TEX_CEMENT_MIXER, Vector2(848, 504), 0.27, _lyr_machinery)
	_add_foot_sprite("WheelbarrowGravel", TEX_WHEELBARROW_G,Vector2(890, 524), 0.21, _lyr_machinery)
	_add_foot_sprite("HandcartBlocks",    TEX_HANDCART,     Vector2(1086, 486), 0.21, _lyr_machinery)

	# Delivery Truck & Service Pickups in Parking Bays (cleanly parked above front wall coping)
	_add_foot_sprite("DeliveryBoxTruck", TEX_DELIVERY_L, Vector2(1254, 690), 0.40, _lyr_machinery)
	_add_foot_sprite("PickupTruck_1",    TEX_PICKUP_L,   Vector2(1412, 698), 0.34, _lyr_machinery)
	_add_foot_sprite("PickupTruck_2",    TEX_PICKUP_L,   Vector2(1546, 698), 0.34, _lyr_machinery)


func _spawn_materials_and_site_props() -> void:
	var mats: Array[Dictionary] = [
		{"name": "ConcretePipes",        "tex": TEX_PIPES,         "pos": Vector2(734, 536), "sc": 0.27},
		{"name": "GravelPileNorth",      "tex": TEX_GRAVEL_PILE,   "pos": Vector2(740, 294), "sc": 0.40},
		{"name": "RubblePileCenter",     "tex": TEX_RUBBLE_PILE,   "pos": Vector2(920, 498), "sc": 0.38},
		{"name": "GravelPileEast1",      "tex": TEX_GRAVEL_PILE,   "pos": Vector2(1312, 372), "sc": 0.42},
		{"name": "SandPileEast2",        "tex": TEX_SAND_PILE,     "pos": Vector2(1372, 412), "sc": 0.38},
		{"name": "LumberYard1",          "tex": TEX_LUMBER_1,      "pos": Vector2(1038, 512), "sc": 0.24},
		{"name": "LumberYard2",          "tex": TEX_LUMBER_2,      "pos": Vector2(666, 290),  "sc": 0.24},
		{"name": "IBeamsStack",          "tex": TEX_IBEAMS,        "pos": Vector2(636, 406),  "sc": 0.23},
		{"name": "RebarBundle",          "tex": TEX_REBAR,         "pos": Vector2(800, 466),  "sc": 0.23},
		{"name": "CementBagsPallet",     "tex": TEX_CEMENT_BAGS,   "pos": Vector2(1088, 456), "sc": 0.23},
		{"name": "HollowBlocks1",        "tex": TEX_HOLLOW_BLOCKS, "pos": Vector2(1306, 336), "sc": 0.23},
		{"name": "BricksPallet",         "tex": TEX_BRICKS,        "pos": Vector2(1366, 344), "sc": 0.22},
		{"name": "CorrugatedSheets",     "tex": TEX_SHEETS,        "pos": Vector2(732, 356),  "sc": 0.23},
		{"name": "CableCoil",            "tex": TEX_CABLE,         "pos": Vector2(1622, 624), "sc": 0.22},
		{"name": "SandbagsStack",        "tex": TEX_SANDBAGS,      "pos": Vector2(578, 416),  "sc": 0.24},
		{"name": "WoodCrate1",           "tex": TEX_CRATE,         "pos": Vector2(1394, 622), "sc": 0.24},
		{"name": "WoodCrate2",           "tex": TEX_CRATE,         "pos": Vector2(1368, 632), "sc": 0.22},
		{"name": "EmptyPallet",          "tex": TEX_PALLET,        "pos": Vector2(310, 412),  "sc": 0.23},
		{"name": "SandbagsWest",         "tex": TEX_SANDBAGS,      "pos": Vector2(288, 456),  "sc": 0.24},
		{"name": "WoodCrateWest",        "tex": TEX_CRATE,         "pos": Vector2(282, 502),  "sc": 0.24},
		{"name": "HollowBlocksEast",     "tex": TEX_HOLLOW_BLOCKS, "pos": Vector2(1666, 466), "sc": 0.23},
		{"name": "CorrugatedSheetsEast", "tex": TEX_SHEETS,        "pos": Vector2(1674, 514), "sc": 0.23},
		{"name": "BlueDrum1",            "tex": TEX_BLUE_DRUM,     "pos": Vector2(1596, 628), "sc": 0.23},
		{"name": "RedJerrycan",          "tex": TEX_JERRYCAN,      "pos": Vector2(1576, 630), "sc": 0.22},
		{"name": "RedToolbox",           "tex": TEX_TOOLBOX,       "pos": Vector2(954, 540),  "sc": 0.20},
		{"name": "WorklightTripod",      "tex": TEX_WORKLIGHT,     "pos": Vector2(1134, 434), "sc": 0.33},
		{"name": "RedGenerator",         "tex": TEX_GENERATOR,     "pos": Vector2(1656, 624), "sc": 0.30},
		{"name": "WheelbarrowEmpty",     "tex": TEX_WHEELBARROW_E, "pos": Vector2(636, 354),  "sc": 0.20},
	]
	for m: Dictionary in mats:
		_add_foot_sprite(str(m["name"]), m["tex"] as Texture2D, m["pos"] as Vector2, float(m["sc"]), _lyr_materials)

	var safety: Array[Dictionary] = [
		{"name": "Barricade_1",   "tex": TEX_BARRICADE_W,      "pos": Vector2(812, 502), "sc": 0.165},
		{"name": "Barricade_2",   "tex": TEX_BARRICADE_W,      "pos": Vector2(1046, 554),"sc": 0.165},
		{"name": "Barricade_East","tex": TEX_BARRICADE_W,      "pos": Vector2(1612, 498),"sc": 0.165},
		{"name": "BarrierConc_1", "tex": TEX_BARRIER_CONC,     "pos": Vector2(1102, 516),"sc": 0.18},
		{"name": "Cone_1",        "tex": TEX_CONE,             "pos": Vector2(582, 492), "sc": 0.135},
		{"name": "Cone_2",        "tex": TEX_CONE,             "pos": Vector2(932, 544), "sc": 0.135},
		{"name": "Cone_3",        "tex": TEX_CONE,             "pos": Vector2(1090, 550),"sc": 0.135},
		{"name": "Cone_4",        "tex": TEX_CONE,             "pos": Vector2(1400, 424),"sc": 0.135},
		{"name": "Cone_West1",    "tex": TEX_CONE,             "pos": Vector2(326, 494), "sc": 0.135},
		{"name": "Bollard_GateL", "tex": TEX_BOLLARD,          "pos": Vector2(868, 778), "sc": 0.165},
		{"name": "Bollard_GateR", "tex": TEX_BOLLARD,          "pos": Vector2(984, 778), "sc": 0.165},
		{"name": "PlanterGate",   "tex": TEX_CONCRETE_PLANTER, "pos": Vector2(1176, 782),"sc": 0.20},
	]
	for sf_item: Dictionary in safety:
		_add_foot_sprite(str(sf_item["name"]), sf_item["tex"] as Texture2D, sf_item["pos"] as Vector2, float(sf_item["sc"]), _lyr_materials)

	# Public Noticeboard, Info Board, Directional Signpost & East Road Mileposts
	_add_foot_sprite("PublicNoticeboard",     TEX_BOARD_NOTICE,  Vector2(1208, 838), 0.29, _lyr_materials)
	_add_foot_sprite("ConstructionInfoBoard", TEX_BOARD_INFO,    Vector2(768, 798),  0.24, _lyr_materials)
	_add_foot_sprite("DirectionalSignpost",   TEX_SIGNPOST_DIR,  Vector2(842, 922),  0.22, _lyr_materials)

	var posts: Array[Vector2] = [
		Vector2(1284, 904), Vector2(1424, 916), Vector2(1558, 890), Vector2(1666, 836),
		Vector2(1748, 768), Vector2(1692, 956), Vector2(1804, 842),
	]
	for p_i in range(posts.size()):
		_add_foot_sprite("RoadsidePost_%d" % p_i, TEX_ROADSIDE_POST, posts[p_i], 0.205, _lyr_materials)


func _spawn_canopy_and_flora() -> void:
	# Multi-species tropical forest (6 broadleaf species + 2 palms + bamboo = non-repetitive lush nature!)
	# solid=true flags walkable trees/bamboo that receive snug trunk colliders
	var trees: Array[Dictionary] = [
		# Northern Mountain & Cliff Woods (impassable upper border, rich canopy overlap)
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(148, 168),  "sc": 0.45, "flip": false, "solid": false},
		{"tex": TEX_TREE_ROUND,    "pos": Vector2(278, 146),  "sc": 0.44, "flip": false, "solid": false},
		{"tex": TEX_TREE_SLENDER,  "pos": Vector2(408, 134),  "sc": 0.44, "flip": false, "solid": false},
		{"tex": TEX_TREE_BRANCHED, "pos": Vector2(546, 122),  "sc": 0.45, "flip": true,  "solid": false},
		{"tex": TEX_PALM_STRAIGHT, "pos": Vector2(676, 138),  "sc": 0.46, "flip": false, "solid": false},
		{"tex": TEX_TREE_TALL,     "pos": Vector2(820, 114),  "sc": 0.43, "flip": false, "solid": false},
		{"tex": TEX_TREE_WIDE,     "pos": Vector2(972, 104),  "sc": 0.44, "flip": true,  "solid": false},
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(1118, 108), "sc": 0.42, "flip": true,  "solid": false},
		{"tex": TEX_TREE_BRANCHED, "pos": Vector2(1284, 118), "sc": 0.44, "flip": false, "solid": false},
		{"tex": TEX_TREE_SLENDER,  "pos": Vector2(1438, 126), "sc": 0.44, "flip": true,  "solid": false},
		{"tex": TEX_TREE_ROUND,    "pos": Vector2(1608, 148), "sc": 0.44, "flip": false, "solid": false},
		{"tex": TEX_PALM_CURVED,   "pos": Vector2(1748, 218), "sc": 0.47, "flip": false, "solid": false},
		{"tex": TEX_TREE_TALL,     "pos": Vector2(1825, 236), "sc": 0.45, "flip": false, "solid": false},
		# West & North-West Countryside Grove (spaced well clear of Wall_West_Vert & Wall_NW_Curve)
		{"tex": TEX_TREE_BRANCHED, "pos": Vector2(92, 326),   "sc": 0.44, "flip": false, "solid": true},
		{"tex": TEX_PALM_STRAIGHT, "pos": Vector2(148, 338),  "sc": 0.48, "flip": false, "solid": true},
		{"tex": TEX_PALM_CURVED,   "pos": Vector2(198, 206),  "sc": 0.46, "flip": true,  "solid": false},
		{"tex": TEX_TREE_SLENDER,  "pos": Vector2(86, 474),   "sc": 0.42, "flip": false, "solid": true},
		# East Woods Ridge (outside perimeter wall cleanly!)
		{"tex": TEX_TREE_ROUND,    "pos": Vector2(1824, 386), "sc": 0.44, "flip": true,  "solid": true},
		{"tex": TEX_TREE_BRANCHED, "pos": Vector2(1824, 530), "sc": 0.43, "flip": false, "solid": true},
		{"tex": TEX_TREE_WIDE,     "pos": Vector2(1854, 938), "sc": 0.44, "flip": false, "solid": true},
		# South-West Orchard, Paddies & Lush Bamboo Cluster (matching ref SW zone!)
		{"tex": TEX_PALM_STRAIGHT, "pos": Vector2(484, 1002), "sc": 0.46, "flip": false, "solid": true},
		{"tex": TEX_BAMBOO,        "pos": Vector2(548, 1148), "sc": 0.48, "flip": false, "solid": false},
		{"tex": TEX_BAMBOO,        "pos": Vector2(610, 1168), "sc": 0.50, "flip": true,  "solid": false},
		{"tex": TEX_BAMBOO,        "pos": Vector2(666, 1144), "sc": 0.45, "flip": false, "solid": false},
		{"tex": TEX_TREE_ROUND,    "pos": Vector2(498, 1298), "sc": 0.42, "flip": false, "solid": true},
		{"tex": TEX_TREE_BRANCHED, "pos": Vector2(682, 1280), "sc": 0.40, "flip": true,  "solid": true},
		{"tex": TEX_TREE_WIDE,     "pos": Vector2(408, 922),  "sc": 0.38, "flip": false, "solid": true},
		# South-East Forest & Riverside Woods (trees spaced cleanly off NewDawn Service Road curve!)
		{"tex": TEX_PALM_CURVED,   "pos": Vector2(908, 1304), "sc": 0.42, "flip": false, "solid": true},
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(1018, 1192),"sc": 0.43, "flip": false, "solid": true},
		{"tex": TEX_TREE_ROUND,    "pos": Vector2(1158, 1094),"sc": 0.42, "flip": true,  "solid": true},
		{"tex": TEX_TREE_SLENDER,  "pos": Vector2(1142, 1286),"sc": 0.39, "flip": false, "solid": true},
		{"tex": TEX_PALM_STRAIGHT, "pos": Vector2(1322, 1162),"sc": 0.47, "flip": false, "solid": true},
		{"tex": TEX_TREE_SLENDER,  "pos": Vector2(1436, 1104),"sc": 0.40, "flip": false, "solid": true},
		{"tex": TEX_TREE_BRANCHED, "pos": Vector2(1572, 1072),"sc": 0.41, "flip": true,  "solid": true},
		{"tex": TEX_TREE_WIDE,     "pos": Vector2(1288, 1074),"sc": 0.38, "flip": true,  "solid": true},
		{"tex": TEX_TREE_TALL,     "pos": Vector2(996, 1362), "sc": 0.40, "flip": false, "solid": true},
		{"tex": TEX_TREE_WIDE,     "pos": Vector2(1390, 854), "sc": 0.36, "flip": false, "solid": true},
		{"tex": TEX_TREE_TALL,     "pos": Vector2(1720, 1326),"sc": 0.40, "flip": true,  "solid": false},
		{"tex": TEX_TREE_ROUND,    "pos": Vector2(1584, 838), "sc": 0.34, "flip": true,  "solid": true},
	]
	for t_i in range(trees.size()):
		var tr: Dictionary = trees[t_i]
		var pos_v: Vector2 = tr["pos"] as Vector2
		var sc_f: float = float(tr["sc"])
		var tex_t: Texture2D = tr["tex"] as Texture2D
		_add_foot_sprite("Tree_%d" % t_i, tex_t, pos_v, sc_f, _lyr_flora, 0, t_i, bool(tr["flip"]))
		if bool(tr["solid"]):
			var rad := 16.0 if (tex_t == TEX_PALM_STRAIGHT or tex_t == TEX_PALM_CURVED) else 22.0
			_tree_colliders.append({"name": "TreeTrunk_%d" % t_i, "pos": pos_v + Vector2(0.0, -10.0), "r": rad})

	# Rich Ground Flora, Banana Fruit Plants, Flowerbeds, Pampas Plumes & Wildflowers (pass-through!)
	var shrubs: Array[Dictionary] = [
		# Compound Front Landscaping (hugs front perimeter walls & gate cleanly)
		{"tex": TEX_BUSH_HIBISCUS,    "pos": Vector2(454, 794), "sc": 0.30, "flip": false},
		{"tex": TEX_FLOWERBED_HIB,    "pos": Vector2(575, 792), "sc": 0.31, "flip": false},
		{"tex": TEX_BUSH_RED_HIB,     "pos": Vector2(704, 794), "sc": 0.29, "flip": true},
		{"tex": TEX_BUSH_WHITE,       "pos": Vector2(1268, 792),"sc": 0.29, "flip": false},
		{"tex": TEX_FLOWERBED_GINGER, "pos": Vector2(1386, 792),"sc": 0.29, "flip": false},
		{"tex": TEX_BUSH_HIBISCUS,    "pos": Vector2(1494, 792),"sc": 0.30, "flip": true},
		{"tex": TEX_BUSH_GREEN,       "pos": Vector2(1590, 774),"sc": 0.29, "flip": false},
		{"tex": TEX_BUSH_RED_HIB,     "pos": Vector2(316, 682), "sc": 0.29, "flip": false},
		# Tropical Understory Banana Trees, Crotons, Ferns & Heliconia (outside compound walls only)
		{"tex": TEX_BANANA_BUNCH,     "pos": Vector2(958, 1172),"sc": 0.35, "flip": false},
		{"tex": TEX_BANANA,           "pos": Vector2(1506, 1112),"sc": 0.33, "flip": true},
		{"tex": TEX_BANANA_BUNCH,     "pos": Vector2(1248, 1154),"sc": 0.33, "flip": false},
		{"tex": TEX_FERN,             "pos": Vector2(622, 964), "sc": 0.30, "flip": false},
		{"tex": TEX_CROTON,           "pos": Vector2(698, 924), "sc": 0.27, "flip": false},
		{"tex": TEX_HELICONIA_RED,    "pos": Vector2(1110, 862),"sc": 0.28, "flip": false},
		{"tex": TEX_GINGER_RED,       "pos": Vector2(1264, 868),"sc": 0.27, "flip": true},
		{"tex": TEX_PALM_YOUNG,       "pos": Vector2(1240, 874),"sc": 0.29, "flip": false},
		# Wildflower Meadow Clusters (outside walls, trails & riverbanks — 100% pass-through!)
		{"tex": TEX_WF_PINK_SM,       "pos": Vector2(524, 818), "sc": 0.32, "flip": false},
		{"tex": TEX_WF_WHITE_SM,      "pos": Vector2(666, 824), "sc": 0.32, "flip": false},
		{"tex": TEX_WF_YEL_SM,        "pos": Vector2(1344, 816),"sc": 0.34, "flip": false},
		{"tex": TEX_FLOWERS_PINK,     "pos": Vector2(1532, 1166),"sc": 0.28, "flip": false},
		{"tex": TEX_FLOWERS_PURP,     "pos": Vector2(1132, 1272),"sc": 0.28, "flip": false},
		{"tex": TEX_WF_PINK_SM,       "pos": Vector2(1312, 1126),"sc": 0.32, "flip": true},
		{"tex": TEX_WF_WHITE_SM,      "pos": Vector2(1686, 1054),"sc": 0.32, "flip": false},
		{"tex": TEX_WF_YEL_SM,        "pos": Vector2(1246, 1222),"sc": 0.32, "flip": false},
		{"tex": TEX_FERN,             "pos": Vector2(1198, 1218),"sc": 0.28, "flip": true},
		{"tex": TEX_GRASS_PAMPAS,     "pos": Vector2(724, 1058),"sc": 0.32, "flip": false},
		{"tex": TEX_GRASS_PURPLE,     "pos": Vector2(898, 1084),"sc": 0.32, "flip": false},
		{"tex": TEX_GRASS_TUFT,       "pos": Vector2(442, 1072),"sc": 0.30, "flip": false},
		{"tex": TEX_GRASS_TALL,       "pos": Vector2(768, 1142),"sc": 0.30, "flip": false},
		{"tex": TEX_POTTED_PALM,      "pos": Vector2(826, 702), "sc": 0.28, "flip": false},
		{"tex": TEX_POTTED_PINK,      "pos": Vector2(1042, 784),"sc": 0.28, "flip": false},
		{"tex": TEX_FERN,             "pos": Vector2(396, 786), "sc": 0.29, "flip": false},
	]
	for s_i in range(shrubs.size()):
		var sh: Dictionary = shrubs[s_i]
		_add_foot_sprite("Shrub_%d" % s_i, sh["tex"] as Texture2D, sh["pos"] as Vector2, float(sh["sc"]), _lyr_flora, 0, s_i + 2, bool(sh["flip"]))


func _spawn_animated_site_npcs() -> void:
	# Canonical animated NewDawn NPCs (Rogelio, Ramon, Benjie, Workers 01-03, and 7 Guards)
	# are spawned dynamically on World/NPCLayer via NpcRosterFactory so all daily schedules,
	# portraits, proportions, and independent FootShadows remain unified without overlaps.
	pass


func _add_rect_collider(col_name: String, center: Vector2, sz: Vector2) -> void:
	var col := CollisionShape2D.new()
	col.name = col_name
	var r := RectangleShape2D.new()
	r.size = sz
	col.shape = r
	col.position = center
	_collider_body.add_child(col)


func _add_circle_collider(col_name: String, center: Vector2, rad: float) -> void:
	var col := CollisionShape2D.new()
	col.name = col_name
	var c := CircleShape2D.new()
	c.radius = rad
	col.shape = c
	col.position = center
	_collider_body.add_child(col)


func _add_poly_collider(col_name: String, pts: Array[Vector2]) -> void:
	var col := CollisionPolygon2D.new()
	col.name = col_name
	col.polygon = PackedVector2Array(pts)
	_collider_body.add_child(col)


func _spawn_colliders() -> void:
	_collider_body = StaticBody2D.new()
	_collider_body.name = "Map04SolidBodies"
	_lyr_colliders.add_child(_collider_body)

	# 1. Natural Cliff, River & Paddy Boundaries (matching 1920x1440 terrain cleanly!)
	_add_poly_collider("NorthCliffBounds", [
		Vector2(576, 206), Vector2(820, 212), Vector2(985, 192), Vector2(1150, 212), Vector2(1580, 212),
		Vector2(1580, 74), Vector2(576, 74),
	])

	_add_poly_collider("SERiverBounds", [
		Vector2(1920, 1010), Vector2(1778, 1062), Vector2(1638, 1152), Vector2(1454, 1250),
		Vector2(1208, 1362), Vector2(1088, 1440), Vector2(1920, 1440),
	])

	_add_rect_collider("WestRicePaddiesSouth",   Vector2(166, 1138), Vector2(276, 476))
	_add_rect_collider("WestLowerCanalUpper",    Vector2(336, 970),  Vector2(66, 170))
	_add_rect_collider("WestLowerCanalLower",    Vector2(336, 1275), Vector2(66, 290))
	_add_rect_collider("WestRicePaddyNursery_1", Vector2(84, 514),   Vector2(78, 72))
	_add_rect_collider("WestRicePaddyNursery_2", Vector2(84, 608),   Vector2(80, 72))
	_add_rect_collider("WestUpperStreamCol",     Vector2(162, 538),  Vector2(42, 185))

	# Outer forest map borders (leaving WestExit y=710..830, SouthExit x=755..865, EastExit y=650..770 clean!)
	_add_rect_collider("Perimeter_North",   Vector2(960, 45),   Vector2(1920, 90))
	_add_rect_collider("Perimeter_SouthW",  Vector2(380, 1396), Vector2(760, 88))
	_add_rect_collider("Perimeter_SouthE",  Vector2(1400, 1396),Vector2(1040, 88))
	_add_rect_collider("Perimeter_WestTop", Vector2(42, 355),   Vector2(84, 710))
	_add_rect_collider("Perimeter_WestBot", Vector2(42, 1135),  Vector2(84, 610))
	_add_rect_collider("Perimeter_EastTop", Vector2(1878, 322), Vector2(84, 644))
	_add_rect_collider("Perimeter_EastBot", Vector2(1878, 1105),Vector2(84, 670))

	# 2. Leak-Proof Elongated Compound Perimeter Walls, Gate Piers & Tapered Cliff Links
	_add_rect_collider("WallCol_SouthW",  Vector2(575, 754),  Vector2(470, 24))
	_add_rect_collider("WallCol_SouthE",  Vector2(1380, 754), Vector2(444, 24))
	_add_rect_collider("WallCol_GateL",   Vector2(820, 762),  Vector2(56, 30))
	_add_rect_collider("WallCol_GateR",   Vector2(1032, 762), Vector2(56, 30))
	_add_rect_collider("WallCol_NorthW",  Vector2(572, 215),  Vector2(284, 38))
	_add_rect_collider("WallCol_NorthE",  Vector2(1392, 215), Vector2(284, 38))
	_add_poly_collider("WallCol_NorthWTaper", [
		Vector2(676, 196), Vector2(834, 210), Vector2(834, 252), Vector2(676, 238),
	])
	_add_poly_collider("WallCol_NorthETaper", [
		Vector2(1134, 210), Vector2(1290, 196), Vector2(1290, 238), Vector2(1134, 252),
	])
	_add_rect_collider("WallCol_ParkDiv", Vector2(1255, 590), Vector2(274, 22))

	# Non-self-intersecting C-ring polygons (inner top->bot, outer bot->top) for clean convex decomposition
	_add_poly_collider("WallCol_WestCurve", [
		Vector2(455, 234), Vector2(312, 238), Vector2(234, 260), Vector2(213, 282),
		Vector2(213, 676), Vector2(236, 710), Vector2(278, 734), Vector2(354, 744),
		Vector2(354, 768), Vector2(264, 762), Vector2(212, 736), Vector2(185, 686),
		Vector2(185, 270), Vector2(214, 238), Vector2(306, 212), Vector2(455, 208),
	])
	_add_poly_collider("WallCol_EastCurve", [
		Vector2(1505, 234), Vector2(1650, 238), Vector2(1728, 260), Vector2(1750, 282),
		Vector2(1750, 676), Vector2(1726, 710), Vector2(1684, 734), Vector2(1608, 744),
		Vector2(1608, 768), Vector2(1700, 762), Vector2(1752, 736), Vector2(1778, 686),
		Vector2(1778, 270), Vector2(1748, 238), Vector2(1656, 212), Vector2(1505, 208),
	])

	# 3. Buildings, Scaffolding, Machinery, Vehicles, Storage Piles, Barriers, Fences & NPCs
	var solids: Array[Array] = [
		["Col_AdminOffice",          Vector2(575, 636),  Vector2(352, 78)],
		["Col_GuardBooth",           Vector2(1108, 744), Vector2(96, 54)],
		["Col_MainBuilding",         Vector2(985, 378),  Vector2(436, 122)],
		["Col_ScaffoldLeft",         Vector2(792, 418),  Vector2(118, 66)],
		["Col_ScaffoldRight",        Vector2(1192, 412), Vector2(132, 58)],
		["Col_StorageShed",          Vector2(476, 356),  Vector2(326, 84)],
		["Col_RestrictedAnnex",      Vector2(1505, 342), Vector2(336, 68)],
		["Col_AnnexSign",            Vector2(1424, 402), Vector2(34, 14)],
		["Col_UtilityShed",          Vector2(1522, 592), Vector2(146, 56)],
		["Col_Excavator",            Vector2(656, 466),  Vector2(144, 52)],
		["Col_DumpTruck",            Vector2(1306, 446), Vector2(126, 48)],
		["Col_WheelLoader",          Vector2(1184, 522), Vector2(116, 44)],
		["Col_CementMixer",          Vector2(848, 492),  Vector2(52, 34)],
		["Col_DeliveryTruck",        Vector2(1254, 668), Vector2(142, 52)],
		["Col_Pickup1",              Vector2(1412, 682), Vector2(104, 34)],
		["Col_Pickup2",              Vector2(1546, 682), Vector2(104, 34)],
		["Col_PublicNotice",         Vector2(1208, 824), Vector2(88, 32)],
		["Col_InfoBoard",            Vector2(768, 784),  Vector2(108, 28)],
		["Col_Signpost",             Vector2(842, 912),  Vector2(32, 20)],
		["Col_ConcretePipes",        Vector2(734, 522),  Vector2(78, 30)],
		["Col_GravelNorth",          Vector2(740, 286),  Vector2(68, 32)],
		["Col_LumberNorth",          Vector2(666, 282),  Vector2(68, 28)],
		["Col_CorrugatedWest",       Vector2(732, 346),  Vector2(64, 28)],
		["Col_IBeams",               Vector2(636, 398),  Vector2(66, 26)],
		["Col_SandbagsCenter",       Vector2(578, 408),  Vector2(46, 24)],
		["Col_WheelbarrowEmpty",     Vector2(636, 348),  Vector2(34, 20)],
		["Col_RebarBundle",          Vector2(800, 458),  Vector2(66, 22)],
		["Col_WheelbarrowGravel",    Vector2(886, 514),  Vector2(36, 22)],
		["Col_RubbleCenter",         Vector2(920, 488),  Vector2(64, 30)],
		["Col_LumberCenter",         Vector2(1038, 502), Vector2(72, 30)],
		["Col_CementBags",           Vector2(1088, 446), Vector2(64, 30)],
		["Col_HandcartBlocks",       Vector2(1086, 478), Vector2(42, 24)],
		["Col_Worklight",            Vector2(1134, 428), Vector2(22, 16)],
		["Col_HollowBlocksNorth",    Vector2(1306, 326), Vector2(54, 28)],
		["Col_BricksNorth",          Vector2(1366, 334), Vector2(52, 26)],
		["Col_GravelEast",           Vector2(1312, 362), Vector2(72, 32)],
		["Col_SandEast",             Vector2(1372, 402), Vector2(66, 30)],
		["Col_AnnexBoxes",           Vector2(1656, 378), Vector2(48, 26)],
		["Col_WestStagingPallet",    Vector2(310, 404),  Vector2(54, 24)],
		["Col_WestStagingSandbags",  Vector2(288, 448),  Vector2(48, 24)],
		["Col_WestStagingCrate",     Vector2(282, 492),  Vector2(40, 26)],
		["Col_EastStagingBlocks",    Vector2(1666, 456), Vector2(54, 28)],
		["Col_EastStagingSheets",    Vector2(1674, 504), Vector2(64, 28)],
		["Col_Barricade1",           Vector2(812, 494),  Vector2(54, 18)],
		["Col_Barricade2",           Vector2(1046, 546), Vector2(54, 18)],
		["Col_BarrierConc1",         Vector2(1102, 508), Vector2(60, 22)],
		["Col_BarricadeEast",        Vector2(1612, 490), Vector2(54, 18)],
		["Col_UtilityCrates",        Vector2(1382, 618), Vector2(58, 28)],
		["Col_ElecSign",             Vector2(1424, 616), Vector2(36, 18)],
		["Col_UtilityPropsRight",    Vector2(1622, 618), Vector2(108, 28)],
		["Col_BollardGateL",         Vector2(868, 774),  Vector2(14, 10)],
		["Col_BollardGateR",         Vector2(984, 774),  Vector2(14, 10)],
		["Col_PlanterGate",          Vector2(1176, 774), Vector2(32, 20)],
		["Col_WestFenceNorth",       Vector2(104, 706),  Vector2(126, 12)],
		["Col_WestFenceSouth",       Vector2(146, 828),  Vector2(210, 12)],
		["Col_BambooGrove",          Vector2(604, 1142), Vector2(190, 68)],
	]
	for item: Array in solids:
		_add_rect_collider(str(item[0]), item[1] as Vector2, item[2] as Vector2)

	# 4. Walkable Shade Tree & Palm Trunk Colliders (small bushes/flowers remain 100% pass-through!)
	for tc: Dictionary in _tree_colliders:
		_add_circle_collider(str(tc["name"]), tc["pos"] as Vector2, float(tc["r"]))
