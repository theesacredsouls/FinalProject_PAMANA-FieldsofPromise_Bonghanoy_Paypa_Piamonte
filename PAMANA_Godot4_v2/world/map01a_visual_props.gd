@tool
extends Node2D
class_name Map01AVisualProps
## PAMANA MAP 01A: Full Layered World Composition over Terrain Foundation (1024x900)
## Strictly matches `01_Family_Farm_and_Free_Farming.png` (MAP A, Landmarks 1–8)
## and `media_1795663784239_6aeca442.jpg` terrain geometry.

const WIND_SHADER := preload("res://art/shaders/pamana_foliage_wind.gdshader")
const TEX_OUTER_CANOPY := preload("res://art/map01a/01_terrain/outer_canopy_grass.png")
const TEX_TERRAIN_FOUNDATION := preload("res://art/map01a/01_terrain/map01a_terrain_foundation.png")

# Structures (Category 03)
const TEX_HOUSE_S0 := preload("res://art/map01a/03_structures/elias_house_stage0_damaged.png")
const TEX_HOUSE_S1 := preload("res://art/map01a/03_structures/elias_house_stage1_repaired.png")
const TEX_HOUSE_S2 := preload("res://art/map01a/03_structures/elias_house_stage2_restored.png")
const TEX_SHED_DMG := preload("res://art/map01a/03_structures/toolshed_damaged.png")
const TEX_SHED_REP := preload("res://art/map01a/03_structures/toolshed_repaired.png")
const TEX_LEANTO := preload("res://art/map01a/03_structures/firewood_leanto.png")
const TEX_CHOPPING := preload("res://art/map01a/03_structures/chopping_block.png")
const TEX_WORKBENCH := preload("res://art/map01a/03_structures/workbench.png")
const TEX_PORCH_SHELF_CANOPY := preload("res://art/map01a/03_structures/porch_shelf_canopy.png")
const TEX_PORCH_LANTERN := preload("res://art/map01a/03_structures/porch_lantern_hanging.png")
const TEX_STONE_BORDER_MOSSY := preload("res://art/map01a/03_structures/stone_border_mossy.png")
const TEX_STEPPING_STONE := preload("res://art/map01a/03_structures/stepping_stone_flat.png")

# Fences & Gates (Category 06)
const TEX_FENCE_BAMBOO := preload("res://art/map01a/06_fences_gates/fence_bamboo_h.png")
const TEX_FENCE_VINE := preload("res://art/map01a/06_fences_gates/fence_bamboo_vine.png")
const TEX_FENCE_FLOWER := preload("res://art/map01a/06_fences_gates/fence_bamboo_flower.png")
const TEX_FENCE_POST := preload("res://art/map01a/06_fences_gates/fence_bamboo_post.png")
const TEX_GATE_LOCKED := preload("res://art/map01a/06_fences_gates/gate_south_locked.png")
const TEX_GATE_OPEN_L := preload("res://art/map01a/06_fences_gates/gate_south_open_left.png")
const TEX_GATE_OPEN_R := preload("res://art/map01a/06_fences_gates/gate_south_open_right.png")
const TEX_ARCH_NORTH := preload("res://art/map01a/06_fences_gates/arch_north_sign.png")
const TEX_SIGNPOST := preload("res://art/map01a/06_fences_gates/signpost_dir.png")
const TEX_GATE_EAST_VILLAGE := preload("res://art/map01a/06_fences_gates/gate_east_village.png")
const TEX_LANTERN_POST := preload("res://art/map01a/06_fences_gates/lantern_post.png")
const TEX_SIGN_ELIAS_FARMLAND := preload("res://art/map01a/06_fences_gates/sign_elias_farmland.png")

# Well (Category 08)
const TEX_WELL_EMPTY := preload("res://art/map01a/08_well_water/well_empty.png")
const TEX_WELL_DIPPED := preload("res://art/map01a/08_well_water/well_dipped.png")
const TEX_WELL_FULL := preload("res://art/map01a/08_well_water/well_full.png")

# Props & Scatter (Categories 01, 02, 09)
const TEX_BARREL_L := preload("res://art/map01a/09_props/barrel_large.png")
const TEX_BARREL_M := preload("res://art/map01a/09_props/barrel_med.png")
const TEX_CRATE_CLOSED := preload("res://art/map01a/09_props/crate_closed.png")
const TEX_CRATE_TOMATO := preload("res://art/map01a/09_props/crate_tomatoes.png")
const TEX_CRATE_PECHAY := preload("res://art/map01a/09_props/crate_pechay.png")
const TEX_SACK_PALAY := preload("res://art/map01a/09_props/sack_palay.png")
const TEX_SACK_SEED := preload("res://art/map01a/09_props/sack_seed.png")
const TEX_BENCH := preload("res://art/map01a/09_props/bench_wood.png")
const TEX_WHEELBARROW := preload("res://art/map01a/09_props/wheelbarrow.png")
const TEX_CLAY_JAR := preload("res://art/map01a/09_props/clay_jar.png")
const TEX_BILAO := preload("res://art/map01a/09_props/bilao.png")
const TEX_SALAKOT := preload("res://art/map01a/09_props/salakot.png")
const TEX_WOOD_STACK := preload("res://art/map01a/09_props/firewood_stack.png")
const TEX_POTTED_PINK := preload("res://art/map01a/09_props/potted_pink.png")
const TEX_POTTED_YEL := preload("res://art/map01a/09_props/potted_yellow.png")
const TEX_REPAIR_WOOD := preload("res://art/map01a/09_props/repair_materials_wood.png")
const TEX_PEBBLES_1 := preload("res://art/map01a/01_terrain/scatter/pebbles_1.png")
const TEX_PEBBLES_2 := preload("res://art/map01a/01_terrain/scatter/pebbles_2.png")
const TEX_FLW_PINK := preload("res://art/map01a/02_roads/roadside_flowers_pink.png")
const TEX_FLW_WHITE := preload("res://art/map01a/02_roads/roadside_flowers_white.png")
const TEX_FLW_YEL := preload("res://art/map01a/02_roads/roadside_flowers_yellow.png")
const TEX_TUFT_1 := preload("res://art/map01a/01_terrain/scatter/tuft_1.png")
const TEX_TUFT_2 := preload("res://art/map01a/01_terrain/scatter/tuft_2.png")
const TEX_MOSS_1 := preload("res://art/map01a/01_terrain/scatter/moss_tuft_1.png")
const TEX_ROADSIDE_1 := preload("res://art/map01a/02_roads/roadside_cluster_1.png")
const TEX_ROADSIDE_2 := preload("res://art/map01a/02_roads/roadside_cluster_2.png")

# Tropical Vegetation (Category 07)
const TEX_TREE_NARRA1 := preload("res://art/map01a/07_vegetation/tree_narra_1.png")
const TEX_TREE_NARRA2 := preload("res://art/map01a/07_vegetation/tree_narra_2.png")
const TEX_TREE_MANGO := preload("res://art/map01a/07_vegetation/tree_mango.png")
const TEX_TREE_CITRUS := preload("res://art/map01a/07_vegetation/tree_citrus.png")
const TEX_TREE_PINK1 := preload("res://art/map01a/07_vegetation/tree_pink_blossom_1.png")
const TEX_TREE_PINK2 := preload("res://art/map01a/07_vegetation/tree_pink_blossom_2.png")
const TEX_PALM_GREEN := preload("res://art/map01a/07_vegetation/palm_green.png")
const TEX_PALM_BROWN := preload("res://art/map01a/07_vegetation/palm_brown.png")
const TEX_PALM_CURVED := preload("res://art/map01a/07_vegetation/palm_curved.png")
const TEX_BANANA_FRUIT := preload("res://art/map01a/07_vegetation/banana_fruiting.png")
const TEX_BANANA_LEAF := preload("res://art/map01a/07_vegetation/banana_leafy.png")
const TEX_BANANA_YOUNG := preload("res://art/map01a/07_vegetation/banana_young.png")
const TEX_SAPLING := preload("res://art/map01a/07_vegetation/sapling_1.png")
const TEX_BOULDER_1 := preload("res://art/map01a/07_vegetation/boulder_mossy_1.png")
const TEX_BOULDER_CLUST := preload("res://art/map01a/07_vegetation/boulder_cluster.png")
const TEX_ROCK_FLOWERS := preload("res://art/map01a/07_vegetation/rock_flowers_pink.png")
const TEX_BUSH_HIB := preload("res://art/map01a/07_vegetation/bush_hibiscus.png")
const TEX_BUSH_YEL := preload("res://art/map01a/07_vegetation/bush_yellow.png")
const TEX_BUSH_GRN := preload("res://art/map01a/07_vegetation/bush_green.png")
const TEX_FERN := preload("res://art/map01a/07_vegetation/fern_1.png")

# Upgraded Authentic MAP 01A Boundary & Rural Details (Categories 06, 09, 12, 14)
const TEX_ARCH_NORTH_LUSH := preload("res://art/map01a/06_fences_gates/arch_north_vines_lantern.png")
const TEX_FENCE_POST_VINE := preload("res://art/map01a/06_fences_gates/fence_post_vine.png")
const TEX_FENCE_CORNER_TL := preload("res://art/map01a/06_fences_gates/fence_corner_tl.png")
const TEX_FENCE_CORNER_TR := preload("res://art/map01a/06_fences_gates/fence_corner_tr.png")
const TEX_STONE_WALL_LOW := preload("res://art/map01a/06_fences_gates/stone_wall_low.png")
const TEX_WASH_TUB := preload("res://art/map01a/09_props/wash_tub_batya.png")
const TEX_BASKET_TOM := preload("res://art/map01a/09_props/basket_tomatoes.png")
const TEX_BASKET_CORN := preload("res://art/map01a/09_props/basket_corn.png")
const TEX_TOOL_RACK := preload("res://art/map01a/09_props/tool_rack_wood.png")
const TEX_DRYING_RACK := preload("res://art/map01a/09_props/drying_rack_grain.png")
const TEX_NEST_EGGS := preload("res://art/map01a/12_animals/nest_eggs.png")
const TEX_WIND_LEAF := preload("res://art/map01a/14_vfx/wind_leaf_0.png")

# Newly Sliced Floral, Cottage Garden & Homestead Upgrades (Categories 07 & 09)
const TEX_FLOWER_BOX_PINK := preload("res://art/map01a/09_props/flower_box_pink.png")
const TEX_FLOWER_BOX_YELLOW := preload("res://art/map01a/09_props/flower_box_yellow.png")
const TEX_POTTED_WHITE := preload("res://art/map01a/09_props/potted_white_flowers.png")
const TEX_PORCELAIN_VASE := preload("res://art/map01a/09_props/porcelain_vase_blue.png")
const TEX_BENCH_BACKREST := preload("res://art/map01a/09_props/bench_backrest.png")
const TEX_POTTED_PALM_LUSH := preload("res://art/map01a/09_props/potted_palm_lush.png")
const TEX_POTTED_ANTHURIUM := preload("res://art/map01a/09_props/potted_anthurium.png")
const TEX_BARREL_FLOWER := preload("res://art/map01a/09_props/barrel_flower_planter.png")
const TEX_WATERING_CAN_GARDEN := preload("res://art/map01a/09_props/watering_can_garden.png")
const TEX_POTTED_IVY := preload("res://art/map01a/09_props/potted_ivy_hanging.png")
const TEX_BUSH_ORANGE := preload("res://art/map01a/07_vegetation/bush_orange_flowers.png")
const TEX_BUSH_CROTON := preload("res://art/map01a/07_vegetation/bush_croton_red.png")
const TEX_FLOWER_BED_PINK := preload("res://art/map01a/07_vegetation/flower_bed_pink_lg.png")
const TEX_FLOWER_BED_WHT := preload("res://art/map01a/07_vegetation/flower_bed_white_lg.png")
const TEX_FLOWER_BED_YEL := preload("res://art/map01a/07_vegetation/flower_bed_yellow_lg.png")
const TEX_ROCK_FLOWERS_MIXED := preload("res://art/map01a/07_vegetation/rock_flowers_mixed.png")
const TEX_BUSH_PINK_BLOOM := preload("res://art/map01a/07_vegetation/bush_pink_bloom_lg.png")

# GDD Stage 0 Neglected & Chaotic Arrival Layer
const TEX_FENCE_BROKEN_1 := preload("res://art/map01a/06_fences_gates/fence_damaged_broken1.png")
const TEX_FENCE_BROKEN_2 := preload("res://art/map01a/06_fences_gates/fence_damaged_broken2.png")
const TEX_MUD_PATCH := preload("res://art/map01a/01_terrain/scatter/mud_patch.png")
const TEX_DIRT_PATCH := preload("res://art/map01a/01_terrain/scatter/dirt_patch_1.png")
const TEX_BRANCH_1 := preload("res://art/map01a/01_terrain/scatter/branch_broken_1.png")
const TEX_BRANCH_2 := preload("res://art/map01a/01_terrain/scatter/branch_broken_2.png")
const TEX_LEAVES_SCATTER := preload("res://art/map01a/01_terrain/scatter/leaves_scattered.png")

@export_tool_button("Rebuild / Reset Layout from Code", "Reload") var _refresh_preview_action: Callable = _rebuild_from_editor

var _house_sprite: Sprite2D
var _toolshed_sprite: Sprite2D
var _well_sprite: Sprite2D
var _gate_locked_sprite: Sprite2D
var _gate_open_l: Sprite2D
var _gate_open_r: Sprite2D
var _prop_colliders: StaticBody2D
var _lyr_fences: Node2D
var _lyr_landmarks: Node2D
var _lyr_props: Node2D
var _lyr_vegetation: Node2D
var _stage0_clutter_root: Node2D
var _broken_fence_nodes: Array[Dictionary] = []
var _wind_pool: Array[ShaderMaterial] = []


func _ready() -> void:
	if has_node("01_Terrain"):
		_bind_existing_nodes()
		return
	_rebuild_world_preview()


func _rebuild_from_editor() -> void:
	_rebuild_world_preview()
	if Engine.is_editor_hint() and get_tree() and get_tree().edited_scene_root:
		var root_owner := get_tree().edited_scene_root
		for ch: Node in get_children():
			_set_owner_recursive(ch, root_owner)


func _set_owner_recursive(node: Node, root_owner: Node) -> void:
	node.owner = root_owner
	if not node.scene_file_path.is_empty() and node != root_owner:
		return
	for ch: Node in node.get_children():
		_set_owner_recursive(ch, root_owner)


func _bind_existing_nodes() -> void:
	_lyr_fences = get_node_or_null("04_FencesAndGates") as Node2D
	_lyr_landmarks = get_node_or_null("05_Landmarks") as Node2D
	_lyr_props = get_node_or_null("06_CourtyardProps") as Node2D
	_lyr_vegetation = get_node_or_null("07_Vegetation") as Node2D
	_house_sprite = find_child("HouseSprite", true, false) as Sprite2D
	_toolshed_sprite = find_child("ToolshedSprite", true, false) as Sprite2D
	_well_sprite = find_child("WellSprite", true, false) as Sprite2D
	_gate_locked_sprite = find_child("GateLockedSprite", true, false) as Sprite2D
	_gate_open_l = find_child("GateOpenLeft", true, false) as Sprite2D
	_gate_open_r = find_child("GateOpenRight", true, false) as Sprite2D
	_prop_colliders = find_child("PropColliders", true, false) as StaticBody2D
	_stage0_clutter_root = find_child("Stage0NeglectedClutter", true, false) as Node2D
	_broken_fence_nodes.clear()
	for b_spec: Array in [
		["NorthFence_200", TEX_FENCE_VINE, TEX_FENCE_BROKEN_1],
		["NorthFence_644", TEX_FENCE_BAMBOO, TEX_FENCE_BROKEN_2],
		["SouthFence_262", TEX_FENCE_BAMBOO, TEX_FENCE_BROKEN_1],
	]:
		var bsp := find_child(str(b_spec[0]), true, false) as Sprite2D
		if bsp:
			_broken_fence_nodes.append({"node": bsp, "repaired": b_spec[1], "broken": b_spec[2]})


func _make_layer(layer_name: String, y_sort: bool = true) -> Node2D:
	var n := Node2D.new()
	n.name = layer_name
	n.y_sort_enabled = y_sort
	add_child(n)
	return n


func _rebuild_world_preview() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_wind_pool.clear()
	_broken_fence_nodes.clear()
	_stage0_clutter_root = null
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var lyr_terrain := _make_layer("01_Terrain", false)
	var lyr_outer_forest := _make_layer("02_OuterForest", false)
	var lyr_scatter := _make_layer("03_GroundScatter", false)
	_lyr_fences = _make_layer("04_FencesAndGates", true)
	_lyr_landmarks = _make_layer("05_Landmarks", true)
	_lyr_props = _make_layer("06_CourtyardProps", true)
	_lyr_vegetation = _make_layer("07_Vegetation", true)
	var lyr_overhead := _make_layer("08_ExitCanopyOverhead", false)
	var lyr_colliders := _make_layer("09_Colliders", false)
	_prop_colliders = StaticBody2D.new()
	_prop_colliders.name = "PropColliders"
	lyr_colliders.add_child(_prop_colliders)
	_spawn_terrain_layers(lyr_terrain)
	_spawn_outer_canopy_frame(lyr_outer_forest)
	_spawn_scatter_decals(lyr_scatter)
	_spawn_perimeter_fences_and_gates()
	_spawn_landmarks()
	_spawn_courtyard_props()
	_spawn_stage0_neglected_clutter()
	_spawn_tropical_vegetation()
	_spawn_exit_canopy_overhangs(lyr_overhead)
	move_child(lyr_colliders, get_child_count() - 1)
	var lyr_vfx := _make_layer("10_AmbientVFX", false)
	_spawn_ambient_particles(lyr_vfx)


func _add_rect_collider(col_name: String, center: Vector2, size: Vector2) -> void:
	if not _prop_colliders:
		return
	var cs := CollisionShape2D.new()
	cs.name = col_name
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	cs.position = center
	_prop_colliders.add_child(cs)


func _spawn_terrain_layers(parent_node: Node = self) -> void:
	# 1. Deep tropical canopy backdrop extending cleanly past camera bounds (no black edge voids)
	var backdrop := Sprite2D.new()
	backdrop.name = "OuterCanopyBackdrop"
	backdrop.z_index = -15
	backdrop.texture = TEX_OUTER_CANOPY
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	backdrop.region_enabled = true
	backdrop.region_rect = Rect2(0, 0, 1800, 1600)
	backdrop.centered = false
	backdrop.position = Vector2(-380, -350)
	backdrop.modulate = Color(0.62, 0.76, 0.60, 1.0)
	parent_node.add_child(backdrop)

	# 2. User's Official Base Land & Terrain Foundation (2048x1800 @ 0.5x = 1024x900 crisp 2x)
	var base := Sprite2D.new()
	base.name = "TerrainFoundation"
	base.z_index = -10
	base.texture = TEX_TERRAIN_FOUNDATION
	base.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	base.centered = false
	base.position = Vector2.ZERO
	base.scale = Vector2(0.5, 0.5)
	parent_node.add_child(base)


func _make_wind_material(speed: float, strength: float, phase: float, anchor_uv_y: float = 0.86, vbreath: float = 0.25) -> ShaderMaterial:
	if _wind_pool.is_empty():
		for i in range(6):
			var mat := ShaderMaterial.new()
			mat.shader = WIND_SHADER
			mat.set_shader_parameter("wind_speed", 1.35 + float(i % 3) * 0.16)
			mat.set_shader_parameter("wind_strength_px", 1.25)
			mat.set_shader_parameter("phase_offset", float(i) * 1.05)
			mat.set_shader_parameter("root_anchor_uv_y", anchor_uv_y)
			mat.set_shader_parameter("vertical_breath_px", vbreath)
			_wind_pool.append(mat)
	return _wind_pool[int(absf(phase * 2.0)) % _wind_pool.size()]


func _spawn_outer_canopy_frame(parent_node: Node = self) -> void:
	## Dense multi-tiered tropical forest surrounding MAP 01A margins while keeping N/E/S trail exits open.
	var frame := Node2D.new()
	frame.name = "OuterCanopyFrame"
	frame.z_index = -9
	frame.y_sort_enabled = true
	parent_node.add_child(frame)

	var north_pool: Array[Texture2D] = [TEX_TREE_NARRA1, TEX_TREE_MANGO, TEX_TREE_NARRA2, TEX_TREE_CITRUS, TEX_PALM_GREEN, TEX_PALM_BROWN]
	var south_pool: Array[Texture2D] = [TEX_TREE_MANGO, TEX_TREE_NARRA1, TEX_TREE_CITRUS, TEX_PALM_GREEN, TEX_PALM_BROWN, TEX_PALM_CURVED, TEX_TREE_NARRA2, TEX_BANANA_FRUIT]
	var side_pool: Array[Texture2D] = [TEX_TREE_MANGO, TEX_TREE_NARRA1, TEX_TREE_CITRUS, TEX_PALM_CURVED, TEX_PALM_GREEN, TEX_PALM_BROWN, TEX_BANANA_FRUIT, TEX_BANANA_LEAF, TEX_TREE_NARRA2]
	var bush_pool: Array[Texture2D] = [TEX_BUSH_GRN, TEX_BUSH_HIB, TEX_BUSH_YEL, TEX_FERN, TEX_SAPLING]
	var idx := 0

	# North Forest Band (3 tiers y=-115, -38, 36 spanning x=-236..1250)
	for band: Array in [[-115.0, 106.0, 0.74], [-38.0, 98.0, 0.84], [36.0, 104.0, 0.92]]:
		var base_y := float(band[0])
		var step_x := float(band[1])
		var tint := float(band[2])
		var x := -236.0 + fmod(absf(base_y) * 0.65, 48.0)
		while x <= 1250.0:
			if not (base_y > 0.0 and x > 312.0 and x < 424.0):
				var tex: Texture2D = north_pool[(idx * 3 + int(absf(base_y))) % north_pool.size()]
				var sp := Sprite2D.new()
				sp.texture = tex
				sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				sp.position = Vector2(x, base_y + float((idx * 29) % 30) - 15.0)
				sp.offset = Vector2(0, -tex.get_height() * 0.45)
				var sc := 0.94 + float((idx * 17) % 22) * 0.01
				sp.scale = Vector2(sc, sc)
				sp.flip_h = (idx % 2 == 1)
				sp.modulate = Color(tint, minf(1.0, tint + 0.08), tint + 0.02, 1.0)
				sp.material = _make_wind_material(1.15 + float(idx % 5) * 0.08, 1.05, float(idx) * 0.65, 0.88, 0.22)
				frame.add_child(sp)
			idx += 1
			x += step_x

	# Iconic NE Pink Flowering Tree accent (kept strictly in NE near Elias's Farmhouse)
	var ne_pink := Sprite2D.new()
	ne_pink.name = "OuterNEPinkAccent"
	ne_pink.texture = TEX_TREE_PINK1
	ne_pink.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ne_pink.position = Vector2(948, 116)
	ne_pink.offset = Vector2(0, -TEX_TREE_PINK1.get_height() * 0.45)
	ne_pink.scale = Vector2(0.96, 0.96)
	ne_pink.modulate = Color(0.92, 0.96, 0.92, 1.0)
	ne_pink.material = _make_wind_material(1.15, 1.05, 0.9, 0.88, 0.22)
	frame.add_child(ne_pink)

	# West & East Forest Belts (4 staggered columns each side for rich frame even in [Z] zoom)
	for side_cfg: Array in [[-228.0, -152.0, -72.0, 12.0], [1006.0, 1084.0, 1164.0, 1242.0]]:
		for col_idx in range(side_cfg.size()):
			var cx := float(side_cfg[col_idx])
			var y := 65.0 + float(col_idx * 30)
			while y <= 935.0:
				var skip_east := (cx < 1045.0 and y > 325.0 and y < 442.0)
				if not skip_east:
					var tex2: Texture2D = side_pool[(idx * 5 + col_idx) % side_pool.size()]
					var sp2 := Sprite2D.new()
					sp2.texture = tex2
					sp2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					sp2.position = Vector2(cx + float((idx * 19) % 26) - 13.0, y)
					sp2.offset = Vector2(0, -tex2.get_height() * 0.45)
					var sc2 := 0.92 + float((idx * 13) % 22) * 0.01
					sp2.scale = Vector2(sc2, sc2)
					sp2.flip_h = ((idx + col_idx) % 2 == 1)
					var dt := 0.76 + float((idx + col_idx) % 3) * 0.07
					sp2.modulate = Color(dt, minf(1.0, dt + 0.08), dt + 0.02, 1.0)
					sp2.material = _make_wind_material(1.10 + float(idx % 4) * 0.1, 1.0, float(idx) * 0.55, 0.86, 0.20)
					frame.add_child(sp2)
				idx += 1
				y += 96.0

	# South Forest Belt (lush green/fruit canopy — zero pink blossom trees on southern edge)
	for s_band: Array in [[888.0, 102.0, 0.90], [964.0, 98.0, 0.82], [1036.0, 110.0, 0.74]]:
		var sy := float(s_band[0])
		var sstep := float(s_band[1])
		var stint := float(s_band[2])
		var sx := -236.0 + fmod(sy, 52.0)
		while sx <= 1250.0:
			if not (sy < 920.0 and sx > 426.0 and sx < 550.0):
				var tex3: Texture2D = south_pool[(idx * 7 + int(sy)) % south_pool.size()]
				var sp3 := Sprite2D.new()
				sp3.texture = tex3
				sp3.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				sp3.position = Vector2(sx, sy + float((idx * 23) % 26) - 13.0)
				sp3.offset = Vector2(0, -tex3.get_height() * 0.45)
				var sc3 := 0.94 + float((idx * 11) % 20) * 0.01
				sp3.scale = Vector2(sc3, sc3)
				sp3.flip_h = (idx % 2 == 0)
				sp3.modulate = Color(stint, minf(1.0, stint + 0.08), stint + 0.02, 1.0)
				sp3.material = _make_wind_material(1.20 + float(idx % 4) * 0.09, 1.05, float(idx) * 0.7, 0.88, 0.22)
				frame.add_child(sp3)
			idx += 1
			sx += sstep

	# Rim forest underbrush bushes & ferns (non-blocking)
	var rim_shrubs: Array[Vector2] = [
		Vector2(88, 62), Vector2(220, 56), Vector2(610, 56), Vector2(820, 60), Vector2(968, 88),
		Vector2(36, 260), Vector2(34, 520), Vector2(38, 760),
		Vector2(982, 240), Vector2(986, 488), Vector2(982, 660), Vector2(980, 810),
		Vector2(140, 874), Vector2(340, 878), Vector2(650, 876), Vector2(870, 872),
	]
	for si in range(rim_shrubs.size()):
		var btex: Texture2D = bush_pool[si % bush_pool.size()]
		var bsp := Sprite2D.new()
		bsp.texture = btex
		bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bsp.position = rim_shrubs[si]
		bsp.offset = Vector2(0, -btex.get_height() * 0.45)
		bsp.modulate = Color(0.86, 0.94, 0.86, 1.0)
		bsp.material = _make_wind_material(1.45, 0.9, float(si) * 0.8, 0.86, 0.15)
		frame.add_child(bsp)


func _spawn_exit_canopy_overhangs(parent_node: Node = self) -> void:
	## Overhead tropical leaf canopies framing N/E/S road exits so pathways blend naturally into forest shade (z=20).
	var overhead := Node2D.new()
	overhead.name = "ExitCanopyOverhead"
	overhead.z_index = 20
	parent_node.add_child(overhead)

	var overhangs: Array[Dictionary] = [
		# East Barangay Village trail canopy shade arch (blends cutoff edge smoothly into forest)
		{"tex": TEX_TREE_NARRA1, "pos": Vector2(1018, 336), "sc": 1.06, "flip": false},
		{"tex": TEX_PALM_CURVED, "pos": Vector2(1034, 386), "sc": 1.04, "flip": true},
		{"tex": TEX_TREE_MANGO,  "pos": Vector2(1018, 444), "sc": 1.05, "flip": false},
		# North road trail canopy arch
		{"tex": TEX_TREE_NARRA2, "pos": Vector2(314, -4),   "sc": 1.02, "flip": false},
		{"tex": TEX_PALM_GREEN,  "pos": Vector2(422, 10),   "sc": 1.02, "flip": true},
		# South gate trail canopy arch
		{"tex": TEX_TREE_MANGO,  "pos": Vector2(428, 902),  "sc": 1.04, "flip": false},
		{"tex": TEX_PALM_CURVED, "pos": Vector2(548, 906),  "sc": 1.02, "flip": true},
	]
	for i in range(overhangs.size()):
		var oh: Dictionary = overhangs[i]
		var tex: Texture2D = oh["tex"] as Texture2D
		var sc: float = float(oh["sc"])
		var sp := Sprite2D.new()
		sp.name = "ExitCanopy_%d" % i
		sp.texture = tex
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = oh["pos"] as Vector2
		sp.offset = Vector2(0, -tex.get_height() * 0.45)
		sp.scale = Vector2(sc, sc)
		sp.flip_h = bool(oh["flip"])
		sp.modulate = Color(0.92, 0.98, 0.92, 1.0)
		sp.material = _make_wind_material(1.25, 1.2, float(i) * 0.75, 0.86, 0.25)
		overhead.add_child(sp)


func _spawn_ambient_particles(parent_node: Node = self) -> void:
	## Subtle sunlit pollen breeze matching MAP 02 atmosphere.
	var motes := CPUParticles2D.new()
	motes.name = "AmbientCountrysideBreeze"
	motes.z_index = 25
	motes.position = Vector2(512, 450)
	motes.amount = 30
	motes.lifetime = 6.5
	motes.preprocess = 3.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(490, 420)
	motes.direction = Vector2(1.0, 0.35)
	motes.spread = 28.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 9.0
	motes.initial_velocity_max = 19.0
	motes.scale_amount_min = 1.5
	motes.scale_amount_max = 2.8
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(1.0, 0.96, 0.76, 0.0),
		Color(1.0, 0.95, 0.72, 0.40),
		Color(1.0, 0.95, 0.72, 0.0),
	])
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	motes.color_ramp = grad
	parent_node.add_child(motes)

	# Gentle drifting countryside leaf particles from Category 14
	var leaves := CPUParticles2D.new()
	leaves.name = "AmbientDriftingLeaves"
	leaves.z_index = 25
	leaves.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	leaves.texture = TEX_WIND_LEAF
	leaves.position = Vector2(512, 430)
	leaves.amount = 10
	leaves.lifetime = 9.0
	leaves.preprocess = 4.0
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(490, 420)
	leaves.direction = Vector2(1.0, 0.42)
	leaves.spread = 22.0
	leaves.gravity = Vector2.ZERO
	leaves.initial_velocity_min = 12.0
	leaves.initial_velocity_max = 22.0
	leaves.angular_velocity_min = -40.0
	leaves.angular_velocity_max = 40.0
	leaves.scale_amount_min = 0.22
	leaves.scale_amount_max = 0.34
	var lgrad := Gradient.new()
	lgrad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, 0.85),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	lgrad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	leaves.color_ramp = lgrad
	parent_node.add_child(leaves)


func _add_ellipse_shadow(shadow_name: String, pos: Vector2, rx: float, ry: float, parent_node: Node) -> void:
	var pts := PackedVector2Array()
	for i in range(14):
		var a := float(i) * TAU / 14.0
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	var poly := Polygon2D.new()
	poly.name = shadow_name
	poly.position = pos
	poly.z_index = -7
	poly.color = Color(0.05, 0.08, 0.03, 0.24)
	poly.polygon = pts
	parent_node.add_child(poly)


func _add_warm_glow(glow_name: String, pos: Vector2, sz: float, tint: Color, parent_node: Node) -> void:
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
	sp.z_index = 4
	sp.material = mat
	parent_node.add_child(sp)


func _spawn_scatter_decals(parent_node: Node = self) -> void:
	var scatter := Node2D.new()
	scatter.name = "GroundScatter"
	scatter.z_index = -8
	parent_node.add_child(scatter)

	_add_ellipse_shadow("ShadowHouse", Vector2(598, 304), 152.0, 26.0, scatter)
	_add_ellipse_shadow("ShadowToolshed", Vector2(195, 306), 72.0, 16.0, scatter)
	_add_ellipse_shadow("ShadowWell", Vector2(244, 460), 42.0, 13.0, scatter)
	_add_ellipse_shadow("ShadowLeanTo", Vector2(786, 456), 54.0, 15.0, scatter)

	var decals: Array[Dictionary] = [
		{"tex": TEX_PEBBLES_1, "pos": Vector2(342, 165)},
		{"tex": TEX_PEBBLES_2, "pos": Vector2(348, 305)},
		{"tex": TEX_PEBBLES_1, "pos": Vector2(465, 416)},
		{"tex": TEX_PEBBLES_2, "pos": Vector2(820, 368)},
		{"tex": TEX_PEBBLES_1, "pos": Vector2(486, 822)},
		{"tex": TEX_FLW_PINK,  "pos": Vector2(302, 174)},
		{"tex": TEX_FLW_WHITE, "pos": Vector2(422, 148)},
		{"tex": TEX_FLW_YEL,   "pos": Vector2(790, 294)},
		{"tex": TEX_FLW_PINK,  "pos": Vector2(126, 488)},
		{"tex": TEX_FLW_WHITE, "pos": Vector2(694, 492)},
		{"tex": TEX_FLW_YEL,   "pos": Vector2(364, 796)},
		{"tex": TEX_FLW_PINK,  "pos": Vector2(612, 798)},
		{"tex": TEX_TUFT_1,    "pos": Vector2(180, 412)},
		{"tex": TEX_TUFT_2,    "pos": Vector2(520, 452)},
		{"tex": TEX_MOSS_1,    "pos": Vector2(142, 466)},
		{"tex": TEX_MOSS_1,    "pos": Vector2(842, 496)},
		{"tex": TEX_TUFT_1,    "pos": Vector2(344, 520)},
		{"tex": TEX_TUFT_2,    "pos": Vector2(624, 514)},
		{"tex": TEX_ROADSIDE_1,"pos": Vector2(316, 174)},
		{"tex": TEX_ROADSIDE_2,"pos": Vector2(418, 224)},
		{"tex": TEX_ROADSIDE_1,"pos": Vector2(932, 332)},
		{"tex": TEX_ROADSIDE_2,"pos": Vector2(932, 424)},
		{"tex": TEX_TUFT_2,    "pos": Vector2(358, 742)},
		{"tex": TEX_TUFT_1,    "pos": Vector2(620, 742)},
		# Crisp stepping stones leading to Elias's porch & East Cottage Garden
		{"tex": TEX_STEPPING_STONE, "pos": Vector2(598, 326)},
		{"tex": TEX_STEPPING_STONE, "pos": Vector2(598, 344)},
		{"tex": TEX_STEPPING_STONE, "pos": Vector2(582, 360)},
		{"tex": TEX_STEPPING_STONE, "pos": Vector2(742, 316)},
		{"tex": TEX_STEPPING_STONE, "pos": Vector2(772, 296)},
		{"tex": TEX_STEPPING_STONE, "pos": Vector2(804, 276)},
	]
	for i in range(decals.size()):
		var d: Dictionary = decals[i]
		var sp := Sprite2D.new()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.texture = d["tex"] as Texture2D
		sp.position = d["pos"] as Vector2
		scatter.add_child(sp)


func _spawn_perimeter_fences_and_gates() -> void:
	# North perimeter bamboo fence (y=114), framing the lush Northern Vine Entrance Arch at (368, 122)
	# Slot x=452 is reserved for the interactive MQ1.2 Damaged/Repaired Fence in map01a_family_farm.gd
	_add_prop("NorthRoadArch", TEX_ARCH_NORTH_LUSH, Vector2(368, 122), Vector2(0, -TEX_ARCH_NORTH_LUSH.get_height() * 0.46), 0.72, false, 0.0, _lyr_fences)
	_add_rect_collider("NorthArchPostL", Vector2(324, 118), Vector2(14, 16))
	_add_rect_collider("NorthArchPostR", Vector2(412, 118), Vector2(14, 16))
	for x: float in [136, 200, 264, 516, 580, 644, 708, 772, 836]:
		var tex := TEX_FENCE_VINE if (int(x) % 128 == 8) else (TEX_FENCE_FLOWER if int(x) == 772 else TEX_FENCE_BAMBOO)
		_add_prop("NorthFence_%d" % int(x), tex, Vector2(x, 114), Vector2(0, -18), 1.0, false, 0.0, _lyr_fences)

	# South perimeter bamboo fence (y=786), framing Landmark 8 South Gate at (488, 788)
	for x: float in [134, 198, 262, 326, 390, 586, 650, 714, 778, 842]:
		var tex := TEX_FENCE_FLOWER if (int(x) == 390 or int(x) == 586) else (TEX_FENCE_VINE if int(x) == 198 or int(x) == 778 else TEX_FENCE_BAMBOO)
		_add_prop("SouthFence_%d" % int(x), tex, Vector2(x, 786), Vector2(0, -18), 1.0, false, 0.0, _lyr_fences)

	# Landmark 8: South Gate (Locked chained double gate vs open double doors)
	_gate_locked_sprite = _add_prop("SouthGateLocked", TEX_GATE_LOCKED, Vector2(488, 788), Vector2(0, -24), 1.0, false, 0.0, _lyr_fences)
	_gate_open_l = _add_prop("SouthGateOpenL", TEX_GATE_OPEN_L, Vector2(442, 788), Vector2(0, -24), 1.0, false, 0.0, _lyr_fences)
	_gate_open_r = _add_prop("SouthGateOpenR", TEX_GATE_OPEN_R, Vector2(534, 788), Vector2(0, -24), 1.0, false, 0.0, _lyr_fences)
	set_south_gate_unlocked(false)

	# West & East bamboo corners + dense vine-wrapped boundary posts
	_add_prop("WestCornerTL", TEX_FENCE_CORNER_TL, Vector2(88, 122), Vector2(0, -22), 1.0, false, 0.0, _lyr_fences)
	_add_prop("EastCornerTR", TEX_FENCE_CORNER_TR, Vector2(890, 122), Vector2(0, -22), 1.0, false, 0.0, _lyr_fences)
	var west_ys := [156, 208, 260, 312, 364, 416, 468, 520, 572, 624, 676, 728]
	for wi in range(west_ys.size()):
		var y_pos := float(west_ys[wi])
		var wtex := TEX_FENCE_POST_VINE if (wi % 2 == 1) else TEX_FENCE_POST
		_add_prop("WestPost_%d" % int(y_pos), wtex, Vector2(76, y_pos), Vector2(0, -20), 1.0, false, 0.0, _lyr_fences)
	var east_ys := [156, 208, 260, 306, 456, 508, 560, 612, 664, 716]
	for ei in range(east_ys.size()):
		var y_pos := float(east_ys[ei])
		var etex := TEX_FENCE_POST_VINE if (ei % 2 == 0) else TEX_FENCE_POST
		_add_prop("EastPost_%d" % int(y_pos), etex, Vector2(902, y_pos), Vector2(0, -20), 1.0, false, 0.0, _lyr_fences)

	# Warm lantern posts framing pathways & farmhouse left porch
	_add_prop("LanternNorthEntry", TEX_LANTERN_POST, Vector2(316, 154), Vector2(0, -24), 0.92, false, 0.0, _lyr_fences)
	_add_warm_glow("GlowNorthEntry", Vector2(324, 130), 74.0, Color(1.0, 0.80, 0.36, 0.24), _lyr_fences)
	_add_prop("LanternEastTrail", TEX_LANTERN_POST, Vector2(878, 436), Vector2(0, -24), 0.92, false, 0.0, _lyr_fences)
	_add_warm_glow("GlowEastTrail", Vector2(886, 412), 74.0, Color(1.0, 0.80, 0.36, 0.24), _lyr_fences)
	_add_prop("LanternPorchLeft", TEX_LANTERN_POST, Vector2(450, 306), Vector2(0, -24), 0.90, false, 0.0, _lyr_fences)
	_add_warm_glow("GlowPorchLeft", Vector2(458, 282), 68.0, Color(1.0, 0.80, 0.36, 0.22), _lyr_fences)

	_add_prop("EastExitSign", TEX_GATE_EAST_VILLAGE, Vector2(930, 336), Vector2(0, -TEX_GATE_EAST_VILLAGE.get_height() * 0.45), 0.48, false, 0.0, _lyr_fences)
	_add_rect_collider("EastExitSignCol", Vector2(930, 332), Vector2(66, 14))
	_add_prop("EastExitShoulderFlower", TEX_BUSH_HIB, Vector2(904, 430), Vector2(0, -TEX_BUSH_HIB.get_height() * 0.45), 0.92, true, 1.1, _lyr_fences)

	# Starting North Pathway Entrance Signboard ("ELIAS'S FARMLAND / FAMILY HOMESTEAD")
	_add_prop("SignEliasFarmland", TEX_SIGN_ELIAS_FARMLAND, Vector2(292, 198), Vector2(0, -TEX_SIGN_ELIAS_FARMLAND.get_height() * 0.45), 0.44, false, 0.0, _lyr_fences)
	_add_rect_collider("SignEliasFarmlandCol", Vector2(292, 194), Vector2(48, 12))
	_add_warm_glow("GlowSignFarmland", Vector2(262, 146), 62.0, Color(1.0, 0.80, 0.34, 0.22), _lyr_fences)
	_add_prop("SignFloralMixL", TEX_ROCK_FLOWERS_MIXED, Vector2(256, 208), Vector2(0, -TEX_ROCK_FLOWERS_MIXED.get_height() * 0.45), 0.84, true, 0.3, _lyr_fences)
	_add_prop("SignFlowerYelR", TEX_FLOWER_BED_YEL, Vector2(324, 206), Vector2(0, -TEX_FLOWER_BED_YEL.get_height() * 0.45), 0.80, true, 0.7, _lyr_fences)
	_add_prop("PathFlowerWhtR", TEX_FLOWER_BED_WHT, Vector2(420, 196), Vector2(0, -TEX_FLOWER_BED_WHT.get_height() * 0.45), 0.82, true, 1.1, _lyr_fences)
	_add_prop("PathFlowerPnkR", TEX_FLOWER_BED_PINK, Vector2(436, 232), Vector2(0, -TEX_FLOWER_BED_PINK.get_height() * 0.45), 0.80, true, 1.5, _lyr_fences)


func _spawn_landmarks() -> void:
	# Landmark 1: Elias's Farmhouse (0.85x fills NE grass pad cleanly while staying within 0.78..0.86)
	_house_sprite = _add_prop("HouseSprite", TEX_HOUSE_S0, Vector2(598, 304), Vector2(0, -TEX_HOUSE_S0.get_height() * 0.44), 0.85, false, 0.0, _lyr_landmarks)
	# Architectural Window Flower Boxes & Warm Hanging Eave Lantern (Y-sorted cleanly over facade)
	_add_prop("HouseWindowBoxR", TEX_FLOWER_BOX_YELLOW, Vector2(662, 305), Vector2(0, -56), 0.72, false, 0.0, _lyr_landmarks)
	_add_prop("HousePorchLantern", TEX_PORCH_LANTERN, Vector2(624, 306), Vector2(0, -64), 0.86, false, 0.0, _lyr_landmarks)
	_add_warm_glow("GlowHouseWindowL", Vector2(534, 240), 74.0, Color(1.0, 0.76, 0.34, 0.20), _lyr_landmarks)
	_add_warm_glow("GlowHouseWindowR", Vector2(662, 240), 74.0, Color(1.0, 0.76, 0.34, 0.22), _lyr_landmarks)
	_add_warm_glow("GlowHousePorch", Vector2(624, 242), 70.0, Color(1.0, 0.82, 0.40, 0.26), _lyr_landmarks)

	# Landmark 2: Repairable Toolshed (NW Pad center x=195, bottom y=306)
	_toolshed_sprite = _add_prop("ToolshedSprite", TEX_SHED_DMG, Vector2(195, 306), Vector2(0, -TEX_SHED_DMG.get_height() * 0.45), 1.0, false, 0.0, _lyr_landmarks)

	# Landmark 3: Stone Well (West-Center Courtyard ring at 244, 428)
	_well_sprite = _add_prop("WellSprite", TEX_WELL_EMPTY, Vector2(244, 466), Vector2(0, -48), 1.0, false, 0.0, _lyr_landmarks)

	# East Yard Firewood Lean-To (East grass pad x=784, y=456)
	_add_prop("EastFirewoodLeanTo", TEX_LEANTO, Vector2(786, 458), Vector2(0, -TEX_LEANTO.get_height() * 0.45), 1.0, false, 0.0, _lyr_landmarks)


func _spawn_courtyard_props() -> void:
	var props: Array[Dictionary] = [
		{"tex": TEX_BARREL_L,      "pos": Vector2(760, 300), "scale": 0.88, "col_offset": Vector2(0, -5), "col_size": Vector2(24, 16)},
		{"tex": TEX_POTTED_PINK,   "pos": Vector2(564, 476), "scale": 0.85, "col_offset": Vector2(0, -4), "col_size": Vector2(14, 12)},
		{"tex": TEX_CRATE_TOMATO,  "pos": Vector2(760, 324), "scale": 0.86, "col_offset": Vector2(0, -5), "col_size": Vector2(26, 16)},
		{"tex": TEX_POTTED_YEL,    "pos": Vector2(644, 476), "scale": 0.85, "col_offset": Vector2(0, -4), "col_size": Vector2(14, 12)},
		{"tex": TEX_CHOPPING,      "pos": Vector2(118, 322), "scale": 0.84, "col_offset": Vector2(0, -5), "col_size": Vector2(28, 16)},
		{"tex": TEX_WORKBENCH,     "pos": Vector2(196, 338), "scale": 0.84, "col_offset": Vector2(0, -5), "col_size": Vector2(38, 16)},
		{"tex": TEX_REPAIR_WOOD,   "pos": Vector2(252, 338), "scale": 0.84, "col_offset": Vector2(0, -4), "col_size": Vector2(30, 14)},
		{"tex": TEX_BARREL_M,      "pos": Vector2(714, 458), "scale": 0.86, "col_offset": Vector2(0, -5), "col_size": Vector2(22, 16)},
		{"tex": TEX_SACK_PALAY,    "pos": Vector2(752, 482), "scale": 0.86, "col_offset": Vector2(0, -4), "col_size": Vector2(24, 14)},
		{"tex": TEX_CRATE_PECHAY,  "pos": Vector2(860, 462), "scale": 0.86, "col_offset": Vector2(0, -4), "col_size": Vector2(26, 16)},
		{"tex": TEX_WOOD_STACK,    "pos": Vector2(806, 484), "scale": 0.86, "col_offset": Vector2(0, -4), "col_size": Vector2(34, 14)},
		{"tex": TEX_BENCH,         "pos": Vector2(604, 476), "scale": 0.86, "col_offset": Vector2(0, -4), "col_size": Vector2(44, 14)},
		{"tex": TEX_WHEELBARROW,   "pos": Vector2(492, 478), "scale": 0.85, "col_offset": Vector2(0, -4), "col_size": Vector2(42, 14)},
		{"tex": TEX_CLAY_JAR,      "pos": Vector2(292, 446), "scale": 0.84, "col_offset": Vector2(0, -4), "col_size": Vector2(20, 14)},
		{"tex": TEX_SACK_SEED,     "pos": Vector2(274, 308), "scale": 0.84, "col_offset": Vector2(0, -4), "col_size": Vector2(22, 14)},
		{"tex": TEX_BILAO,         "pos": Vector2(536, 484), "scale": 0.82, "col_offset": Vector2(0, -3), "col_size": Vector2(20, 12)},
		{"tex": TEX_SALAKOT,       "pos": Vector2(672, 484), "scale": 0.78, "col_offset": Vector2(0, -3), "col_size": Vector2(18, 12)},
		{"tex": TEX_CRATE_CLOSED,  "pos": Vector2(424, 310), "scale": 0.86, "col_offset": Vector2(0, -5), "col_size": Vector2(26, 16)},
		# Organically staggered porch flower boxes, anthuriums, white blooms, barrel planter & porcelain vase (clear of steps)
		{"tex": TEX_FLOWER_BOX_PINK,     "pos": Vector2(464, 308), "scale": 0.76, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_POTTED_ANTHURIUM,    "pos": Vector2(494, 308), "scale": 0.82, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_BARREL_FLOWER,       "pos": Vector2(526, 305), "scale": 0.80, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_POTTED_WHITE,        "pos": Vector2(556, 307), "scale": 0.82, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_PORCELAIN_VASE,      "pos": Vector2(624, 310), "scale": 0.78, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_POTTED_YEL,          "pos": Vector2(644, 307), "scale": 0.82, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_POTTED_PINK,         "pos": Vector2(674, 305), "scale": 0.82, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_POTTED_IVY,          "pos": Vector2(704, 308), "scale": 0.80, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_WATERING_CAN_GARDEN, "pos": Vector2(728, 310), "scale": 0.80, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		# East Cottage Garden beside Elias's House (roofed shelf, slatted bench, mossy borders & lush floral beds)
		{"tex": TEX_PORCH_SHELF_CANOPY,  "pos": Vector2(786, 244), "scale": 0.86, "col_offset": Vector2(0, -5), "col_size": Vector2(56, 16)},
		{"tex": TEX_BENCH_BACKREST,      "pos": Vector2(854, 232), "scale": 0.82, "col_offset": Vector2(0, -4), "col_size": Vector2(42, 14)},
		{"tex": TEX_STONE_BORDER_MOSSY,  "pos": Vector2(822, 260), "scale": 0.84, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_POTTED_PALM_LUSH,    "pos": Vector2(746, 270), "scale": 0.86, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_BARREL_FLOWER,       "pos": Vector2(886, 252), "scale": 0.82, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_POTTED_ANTHURIUM,    "pos": Vector2(826, 248), "scale": 0.78, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_FLOWER_BOX_PINK,     "pos": Vector2(744, 152), "scale": 0.80, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		# Newly sliced Category 06/09/12 farm living details (clear of FREE spawn/roam zones)
		{"tex": TEX_WASH_TUB,      "pos": Vector2(178, 456), "scale": 0.88, "col_offset": Vector2(0, -4), "col_size": Vector2(24, 14)},
		{"tex": TEX_TOOL_RACK,     "pos": Vector2(124, 286), "scale": 0.78, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_NEST_EGGS,     "pos": Vector2(138, 362), "scale": 0.72, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_DRYING_RACK,   "pos": Vector2(842, 498), "scale": 0.78, "col_offset": Vector2(0, -4), "col_size": Vector2(44, 14)},
		{"tex": TEX_BASKET_TOM,    "pos": Vector2(736, 324), "scale": 0.85, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_BASKET_CORN,   "pos": Vector2(844, 444), "scale": 0.85, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_STONE_WALL_LOW,"pos": Vector2(204, 134), "scale": 0.86, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
		{"tex": TEX_STONE_WALL_LOW,"pos": Vector2(782, 136), "scale": 0.86, "col_offset": Vector2.ZERO, "col_size": Vector2.ZERO, "no_col": true},
	]
	for i in range(props.size()):
		var p: Dictionary = props[i]
		var tex: Texture2D = p["tex"] as Texture2D
		var pos: Vector2 = p["pos"] as Vector2
		_add_prop("Prop_%d" % i, tex, pos, Vector2(0, -tex.get_height() * 0.44), float(p["scale"]), false, 0.0, _lyr_props)
		if bool(p.get("no_col", false)) or tex in [TEX_POTTED_PINK, TEX_POTTED_YEL, TEX_BILAO, TEX_SALAKOT]:
			continue
		_add_rect_collider("PropCol_%d" % i, pos + (p["col_offset"] as Vector2), p["col_size"] as Vector2)


func _spawn_stage0_neglected_clutter() -> void:
	## GDD Cutscene #2 arrival look: 14 days of storm litter, muddy wheel ruts, broken fence sections & disarray.
	for b_spec: Array in [
		["NorthFence_200", TEX_FENCE_VINE, TEX_FENCE_BROKEN_1],
		["NorthFence_644", TEX_FENCE_BAMBOO, TEX_FENCE_BROKEN_2],
		["SouthFence_262", TEX_FENCE_BAMBOO, TEX_FENCE_BROKEN_1],
	]:
		var bsp := _lyr_fences.get_node_or_null(str(b_spec[0])) as Sprite2D
		if bsp:
			_broken_fence_nodes.append({"node": bsp, "repaired": b_spec[1], "broken": b_spec[2]})

	_stage0_clutter_root = Node2D.new()
	_stage0_clutter_root.name = "Stage0NeglectedClutter"
	_stage0_clutter_root.z_index = -6
	_lyr_props.add_child(_stage0_clutter_root)

	var clutter: Array[Dictionary] = [
		{"tex": TEX_MUD_PATCH,      "pos": Vector2(358, 178), "sc": 0.92, "rot": 0.0,   "a": 0.85},
		{"tex": TEX_MUD_PATCH,      "pos": Vector2(376, 256), "sc": 0.88, "rot": 0.15,  "a": 0.82},
		{"tex": TEX_MUD_PATCH,      "pos": Vector2(212, 464), "sc": 0.90, "rot": -0.10, "a": 0.85},
		{"tex": TEX_MUD_PATCH,      "pos": Vector2(516, 408), "sc": 1.05, "rot": 0.08,  "a": 0.84},
		{"tex": TEX_MUD_PATCH,      "pos": Vector2(656, 398), "sc": 1.00, "rot": -0.12, "a": 0.84},
		{"tex": TEX_DIRT_PATCH,     "pos": Vector2(378, 326), "sc": 0.95, "rot": 0.0,   "a": 0.78},
		{"tex": TEX_DIRT_PATCH,     "pos": Vector2(452, 134), "sc": 0.92, "rot": 0.05,  "a": 0.78},
		{"tex": TEX_DIRT_PATCH,     "pos": Vector2(196, 316), "sc": 0.90, "rot": -0.08, "a": 0.76},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(364, 152), "sc": 0.88, "rot": 0.08,  "a": 0.92},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(392, 232), "sc": 0.84, "rot": -0.12, "a": 0.90},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(544, 324), "sc": 0.82, "rot": 0.05,  "a": 0.90},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(652, 324), "sc": 0.82, "rot": -0.06, "a": 0.90},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(252, 534), "sc": 0.90, "rot": 0.10,  "a": 0.92},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(526, 534), "sc": 0.92, "rot": -0.08, "a": 0.92},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(758, 536), "sc": 0.90, "rot": 0.04,  "a": 0.92},
		{"tex": TEX_BRANCH_1,       "pos": Vector2(464, 128), "sc": 0.86, "rot": 0.18,  "a": 0.95},
		{"tex": TEX_BRANCH_2,       "pos": Vector2(166, 318), "sc": 0.78, "rot": -0.15, "a": 0.95},
		{"tex": TEX_BRANCH_1,       "pos": Vector2(722, 468), "sc": 0.82, "rot": -0.22, "a": 0.95},
		{"tex": TEX_REPAIR_WOOD,    "pos": Vector2(228, 326), "sc": 0.70, "rot": -0.25, "a": 0.96},
		{"tex": TEX_WOOD_STACK,     "pos": Vector2(756, 444), "sc": 0.65, "rot": 0.18,  "a": 0.96},
	]
	for ci in range(clutter.size()):
		var c: Dictionary = clutter[ci]
		var sp := Sprite2D.new()
		sp.name = "ChaosDecal_%d" % ci
		sp.texture = c["tex"] as Texture2D
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = c["pos"] as Vector2
		var sc: float = float(c["sc"])
		sp.scale = Vector2(sc, sc)
		sp.rotation = float(c["rot"])
		sp.modulate.a = float(c["a"])
		_stage0_clutter_root.add_child(sp)
	set_neglected_state(true)


func _spawn_tropical_vegetation() -> void:
	var plants: Array[Dictionary] = [
		# Iconic Northeast Pink Flowering Tree (matches official MAP A reference!)
		{"tex": TEX_TREE_PINK1,   "pos": Vector2(816, 152), "sway": true},
		{"tex": TEX_TREE_PINK2,   "pos": Vector2(898, 178), "sway": true},
		# Northwest Coconut Palms & Mango framing Toolshed
		{"tex": TEX_PALM_CURVED,  "pos": Vector2(76,  190), "sway": true},
		{"tex": TEX_PALM_GREEN,   "pos": Vector2(138, 128), "sway": true},
		{"tex": TEX_TREE_MANGO,   "pos": Vector2(256, 118), "sway": true},
		{"tex": TEX_BANANA_FRUIT, "pos": Vector2(96,  274), "sway": true},
		# North canopy behind Elias's Farmhouse
		{"tex": TEX_TREE_NARRA1,  "pos": Vector2(464, 112), "sway": true},
		{"tex": TEX_TREE_NARRA2,  "pos": Vector2(598, 108), "sway": true},
		{"tex": TEX_TREE_CITRUS,  "pos": Vector2(716, 118), "sway": true},
		# West tropical border
		{"tex": TEX_TREE_MANGO,   "pos": Vector2(48,  356), "sway": true},
		{"tex": TEX_PALM_BROWN,   "pos": Vector2(50,  474), "sway": true},
		{"tex": TEX_BANANA_LEAF,  "pos": Vector2(64,  588), "sway": true},
		{"tex": TEX_PALM_GREEN,   "pos": Vector2(62,  732), "sway": true},
		# East tropical border
		{"tex": TEX_TREE_NARRA1,  "pos": Vector2(944, 286), "sway": true},
		{"tex": TEX_BANANA_YOUNG, "pos": Vector2(930, 464), "sway": true},
		{"tex": TEX_TREE_CITRUS,  "pos": Vector2(946, 568), "sway": true},
		{"tex": TEX_PALM_BROWN,   "pos": Vector2(936, 728), "sway": true},
		# South treeline flanking Landmark 8 South Gate
		{"tex": TEX_TREE_MANGO,   "pos": Vector2(158, 846), "sway": true},
		{"tex": TEX_BANANA_FRUIT, "pos": Vector2(288, 848), "sway": true},
		{"tex": TEX_SAPLING,      "pos": Vector2(394, 834), "sway": true},
		{"tex": TEX_SAPLING,      "pos": Vector2(582, 834), "sway": true},
		{"tex": TEX_BANANA_LEAF,  "pos": Vector2(692, 848), "sway": true},
		{"tex": TEX_PALM_CURVED,  "pos": Vector2(832, 838), "sway": true},
		# Hibiscus bushes, boulders & wildflowers along fences/corners
		{"tex": TEX_BUSH_HIB,     "pos": Vector2(118, 146), "sway": true},
		{"tex": TEX_BUSH_YEL,     "pos": Vector2(288, 142), "sway": true},
		{"tex": TEX_BUSH_HIB,     "pos": Vector2(436, 134), "sway": true},
		{"tex": TEX_BUSH_GRN,     "pos": Vector2(752, 138), "sway": true},
		{"tex": TEX_BOULDER_CLUST,"pos": Vector2(214, 804), "sway": false},
		{"tex": TEX_ROCK_FLOWERS, "pos": Vector2(344, 816), "sway": false},
		{"tex": TEX_ROCK_FLOWERS, "pos": Vector2(628, 816), "sway": false},
		{"tex": TEX_BOULDER_1,    "pos": Vector2(856, 796), "sway": false},
		{"tex": TEX_BUSH_HIB,          "pos": Vector2(416, 798), "sway": true},
		{"tex": TEX_BUSH_HIB,          "pos": Vector2(560, 798), "sway": true},
		{"tex": TEX_FERN,              "pos": Vector2(876, 512), "sway": true},
		{"tex": TEX_BUSH_YEL,          "pos": Vector2(880, 650), "sway": true},
		# Rich Floral & Cottage Garden Landscaping around Elias's House (all pass-through)
		{"tex": TEX_BUSH_CROTON,       "pos": Vector2(746, 186), "sway": true},
		{"tex": TEX_BUSH_ORANGE,       "pos": Vector2(822, 286), "sway": true},
		{"tex": TEX_BUSH_PINK_BLOOM,   "pos": Vector2(878, 298), "sway": true},
		{"tex": TEX_FLOWER_BED_PINK,   "pos": Vector2(752, 284), "sway": true},
		{"tex": TEX_FLOWER_BED_WHT,    "pos": Vector2(824, 210), "sway": true},
		{"tex": TEX_ROCK_FLOWERS_MIXED,"pos": Vector2(728, 216), "sway": false},
		{"tex": TEX_FLOWER_BED_PINK,   "pos": Vector2(466, 280), "sway": true},
		{"tex": TEX_FLOWER_BED_YEL,    "pos": Vector2(448, 326), "sway": true},
		{"tex": TEX_FLOWER_BED_WHT,    "pos": Vector2(744, 344), "sway": true},
	]
	for i in range(plants.size()):
		var pl: Dictionary = plants[i]
		var tex: Texture2D = pl["tex"] as Texture2D
		var pos: Vector2 = pl["pos"] as Vector2
		var sway := bool(pl["sway"])
		_add_prop("Veg_%d" % i, tex, pos, Vector2(0, -tex.get_height() * 0.45), 1.0, sway, float(i) * 0.65, _lyr_vegetation)
		if tex in [TEX_SAPLING, TEX_BUSH_HIB, TEX_BUSH_YEL, TEX_BUSH_GRN, TEX_FERN, TEX_BUSH_ORANGE, TEX_BUSH_CROTON, TEX_BUSH_PINK_BLOOM, TEX_FLOWER_BED_PINK, TEX_FLOWER_BED_WHT, TEX_FLOWER_BED_YEL, TEX_ROCK_FLOWERS_MIXED]:
			continue
		var col_spec := _get_veg_collider(tex, pos)
		_add_rect_collider("VegCol_%d" % i, pos + (col_spec["offset"] as Vector2), col_spec["size"] as Vector2)


func _get_veg_collider(tex: Texture2D, pos: Vector2) -> Dictionary:
	if tex == TEX_TREE_PINK1 or tex == TEX_TREE_PINK2 or tex == TEX_TREE_MANGO or tex == TEX_TREE_NARRA1 or tex == TEX_TREE_NARRA2 or tex == TEX_TREE_CITRUS:
		return {"offset": Vector2(0, -8), "size": Vector2(34, 20)}
	if tex == TEX_PALM_CURVED:
		return {"offset": Vector2(-10, -8), "size": Vector2(26, 18)}
	if tex == TEX_PALM_GREEN or tex == TEX_PALM_BROWN:
		return {"offset": Vector2(0, -8), "size": Vector2(26, 18)}
	if tex == TEX_BANANA_FRUIT or tex == TEX_BANANA_LEAF or tex == TEX_BANANA_YOUNG:
		return {"offset": Vector2(0, -8), "size": Vector2(32, 18)}
	if tex == TEX_SAPLING:
		return {"offset": Vector2(0, -6), "size": Vector2(20, 14)}
	if tex == TEX_BUSH_HIB or tex == TEX_BUSH_YEL or tex == TEX_BUSH_GRN:
		# Keep the east Plot 7 border bush strictly east of Plot 7 (x <= 872)
		if pos.is_equal_approx(Vector2(880, 650)):
			return {"offset": Vector2(6, -6), "size": Vector2(26, 16)}
		return {"offset": Vector2(0, -7), "size": Vector2(38, 18)}
	if tex == TEX_FERN:
		return {"offset": Vector2(0, -5), "size": Vector2(26, 12)}
	if tex == TEX_BOULDER_CLUST:
		return {"offset": Vector2(0, -8), "size": Vector2(62, 22)}
	if tex == TEX_BOULDER_1:
		return {"offset": Vector2(0, -8), "size": Vector2(46, 20)}
	return {"offset": Vector2(0, -7), "size": Vector2(46, 18)}


func _add_prop(node_name: String, tex: Texture2D, pos: Vector2, offset: Vector2, sc: float, sway: bool, phase: float = 0.0, parent_node: Node = null) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.offset = offset
	sp.scale = Vector2(sc, sc)
	if sway:
		sp.material = _make_wind_material(1.65, 1.35, phase, 0.86, 0.25)
	var target: Node = parent_node if parent_node != null else self
	target.add_child(sp)
	return sp


func set_house_stage(stage: int) -> void:
	if not _house_sprite:
		return
	var tex := TEX_HOUSE_S0 if stage <= 0 else (TEX_HOUSE_S1 if stage == 1 else TEX_HOUSE_S2)
	_house_sprite.texture = tex
	_house_sprite.offset = Vector2(0, -tex.get_height() * 0.44)


func set_toolshed_repaired(repaired: bool) -> void:
	if not _toolshed_sprite:
		return
	var tex := TEX_SHED_REP if repaired else TEX_SHED_DMG
	_toolshed_sprite.texture = tex
	_toolshed_sprite.offset = Vector2(0, -tex.get_height() * 0.45)


func set_well_state(state: String) -> void:
	if not _well_sprite:
		return
	if state == "dipped":
		_well_sprite.texture = TEX_WELL_DIPPED
	elif state == "full":
		_well_sprite.texture = TEX_WELL_FULL
	else:
		_well_sprite.texture = TEX_WELL_EMPTY


func set_south_gate_unlocked(unlocked: bool) -> void:
	if _gate_locked_sprite:
		_gate_locked_sprite.visible = not unlocked
	if _gate_open_l:
		_gate_open_l.visible = unlocked
	if _gate_open_r:
		_gate_open_r.visible = unlocked


func set_neglected_state(neglected: bool) -> void:
	if _stage0_clutter_root:
		_stage0_clutter_root.visible = neglected
	for bf: Dictionary in _broken_fence_nodes:
		var sp := bf["node"] as Sprite2D
		if sp:
			sp.texture = (bf["broken"] as Texture2D) if neglected else (bf["repaired"] as Texture2D)
			sp.offset = Vector2(0, -18)
