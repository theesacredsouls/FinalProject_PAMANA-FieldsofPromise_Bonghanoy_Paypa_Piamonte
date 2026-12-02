@tool
extends Node2D
class_name Map01BVisualProps
## PAMANA MAP 01B: Full Modular World Composition over `map01b_terrain_foundation.png` (2304x1792)
## Reconstructs all 14 visual categories faithfully to the approved Map 01B visual foundation:
## TileMapLayer ground details, western & southern irrigation canals, 3 bridges, SE reservoir,
## NW Barn, Poultry/Livestock pens, 6 Eastern Orchard nodes, Utility Shelter, Upgrade structures,
## Perimeter fences (north exit only), and animated livestock/water/foliage.

const WIND_SHADER := preload("res://art/shaders/pamana_foliage_wind.gdshader")

# 01 Terrain & TileSet Atlas
const TEX_OUTER_CANOPY := preload("res://art/map01b/01_terrain/outer_canopy_grass.png")
const TEX_FOUNDATION := preload("res://art/map01b/01_terrain/map01b_terrain_foundation.png")
const TEX_GROUND_ATLAS := preload("res://art/map01b/01_terrain/tileset_ground_atlas.png")
const TEX_TUFT_1 := preload("res://art/map01b/01_terrain/grass_tuft_1.png")
const TEX_TUFT_2 := preload("res://art/map01b/01_terrain/grass_tuft_2.png")
const TEX_FLW_PINK := preload("res://art/map01b/01_terrain/flowers_pink.png")
const TEX_FLW_YEL := preload("res://art/map01b/01_terrain/flowers_yellow.png")
const TEX_FLW_WHT := preload("res://art/map01b/01_terrain/flowers_white.png")
const TEX_PEBBLES_1 := preload("res://art/map01b/01_terrain/pebbles_1.png")
const TEX_PEBBLES_2 := preload("res://art/map01b/01_terrain/pebbles_2.png")

# 02 Water, Irrigation & Bridges
const TEX_CANAL_V := preload("res://art/map01b/02_water_irrigation/canal_v.png")
const TEX_CANAL_H := preload("res://art/map01b/02_water_irrigation/canal_h.png")
const TEX_CANAL_SW := preload("res://art/map01b/02_water_irrigation/canal_corner_sw.png")
const TEX_WATER_0 := preload("res://art/map01b/02_water_irrigation/water_tile_0.png")
const TEX_WATER_1 := preload("res://art/map01b/02_water_irrigation/water_tile_1.png")
const TEX_WATER_2 := preload("res://art/map01b/02_water_irrigation/water_tile_2.png")
const TEX_WATER_3 := preload("res://art/map01b/02_water_irrigation/water_tile_3.png")
const TEX_BRIDGE_H := preload("res://art/map01b/02_water_irrigation/bridge_h.png")
const TEX_BRIDGE_V := preload("res://art/map01b/02_water_irrigation/bridge_v.png")
const TEX_RESERVOIR := preload("res://art/map01b/02_water_irrigation/reservoir_pond.png")
const TEX_CASCADE := preload("res://art/map01b/02_water_irrigation/reservoir_cascade.png")
const TEX_REED_1 := preload("res://art/map01b/02_water_irrigation/water_reed_1.png")
const TEX_REED_2 := preload("res://art/map01b/02_water_irrigation/water_reed_2.png")

# 03 Structures
const TEX_BARN := preload("res://art/map01b/03_structures/barn_main.png")
const TEX_UTILITY := preload("res://art/map01b/03_structures/utility_shelter.png")
const TEX_STORAGE := preload("res://art/map01b/03_structures/storage_shed.png")

# 04 Poultry & Livestock Housing
const TEX_COOP := preload("res://art/map01b/04_poultry_livestock/chicken_coop.png")
const TEX_DUCK_PEN := preload("res://art/map01b/04_poultry_livestock/duck_pen.png")
const TEX_GOAT_SHED := preload("res://art/map01b/04_poultry_livestock/goat_shed.png")
const TEX_TROUGH := preload("res://art/map01b/04_poultry_livestock/pen_trough.png")
const TEX_WATER_BOWL := preload("res://art/map01b/04_poultry_livestock/pen_water_bowl.png")
const TEX_WATER_TUB := preload("res://art/map01b/04_poultry_livestock/pen_water_tub.png")
const TEX_EGG_NEST := preload("res://art/map01b/04_poultry_livestock/egg_nest.png")
const TEX_HAYSTACK := preload("res://art/map01b/04_poultry_livestock/haystack_round.png")

# 06 Orchard
const ORCHARD_TEX := {
	"mango": [
		preload("res://art/map01b/06_orchard/mango_0.png"),
		preload("res://art/map01b/06_orchard/mango_1.png"),
		preload("res://art/map01b/06_orchard/mango_2.png"),
		preload("res://art/map01b/06_orchard/mango_3.png"),
	],
	"banana": [
		preload("res://art/map01b/06_orchard/banana_0.png"),
		preload("res://art/map01b/06_orchard/banana_1.png"),
		preload("res://art/map01b/06_orchard/banana_2.png"),
		preload("res://art/map01b/06_orchard/banana_3.png"),
	],
	"papaya": [
		preload("res://art/map01b/06_orchard/papaya_0.png"),
		preload("res://art/map01b/06_orchard/papaya_1.png"),
		preload("res://art/map01b/06_orchard/papaya_2.png"),
		preload("res://art/map01b/06_orchard/papaya_3.png"),
	],
}

# 08 Fences & Gates
const TEX_FENCE_H := preload("res://art/map01b/08_fences_gates/fence_h.png")
const TEX_FENCE_V := preload("res://art/map01b/08_fences_gates/fence_v.png")
const TEX_FENCE_POST := preload("res://art/map01b/08_fences_gates/fence_post.png")
const TEX_GATE_L := preload("res://art/map01b/08_fences_gates/gate_open_l.png")
const TEX_GATE_R := preload("res://art/map01b/08_fences_gates/gate_open_r.png")
const TEX_SIGNPOST := preload("res://art/map01b/08_fences_gates/signpost_north.png")

# 09 Irrigation & Upgrade Structures
const TEX_SPRINKLER_ON_0 := preload("res://art/map01b/09_upgrades/sprinkler_on_0.png")
const TEX_SPRINKLER_ON_1 := preload("res://art/map01b/09_upgrades/sprinkler_on_1.png")
const TEX_SEED_MAKER_0 := preload("res://art/map01b/09_upgrades/seed_maker_0.png")
const TEX_SEED_MAKER_1 := preload("res://art/map01b/09_upgrades/seed_maker_1.png")
const TEX_WATER_PUMP := preload("res://art/map01b/09_upgrades/water_pump.png")
const TEX_SLUICE_1 := preload("res://art/map01b/09_upgrades/sluice_gate_1.png")

# 10 Trees & Vegetation
const TEX_TREE_BIG_1 := preload("res://art/map01b/10_vegetation/tree_canopy_large_1.png")
const TEX_TREE_BIG_2 := preload("res://art/map01b/10_vegetation/tree_canopy_large_2.png")
const TEX_TREE_MED := preload("res://art/map01b/10_vegetation/tree_shade_med.png")
const TEX_TREE_CITRUS := preload("res://art/map01b/10_vegetation/tree_citrus_accent.png")
const TEX_PALM_STR := preload("res://art/map01b/10_vegetation/palm_straight.png")
const TEX_PALM_L := preload("res://art/map01b/10_vegetation/palm_curved_l.png")
const TEX_PALM_R := preload("res://art/map01b/10_vegetation/palm_curved_r.png")
const TEX_BANANA_ORN := preload("res://art/map01b/10_vegetation/banana_ornamental.png")
const TEX_BUSH_GRN := preload("res://art/map01b/10_vegetation/bush_green.png")
const TEX_BUSH_RED := preload("res://art/map01b/10_vegetation/bush_flowers_red.png")
const TEX_BUSH_PINK := preload("res://art/map01b/10_vegetation/bush_flowers_pink.png")
const TEX_FERN := preload("res://art/map01b/10_vegetation/fern_cluster.png")
const TEX_ROCK_1 := preload("res://art/map01b/10_vegetation/rock_mossy_1.png")
const TEX_ROCK_2 := preload("res://art/map01b/10_vegetation/rock_mossy_2.png")

# 11 Props
const TEX_HAY_STACK := preload("res://art/map01b/11_props/hay_bale_stack.png")
const TEX_SACK_OPEN := preload("res://art/map01b/11_props/grain_sack_open.png")
const TEX_SACKS_PILE := preload("res://art/map01b/11_props/grain_sacks_pile.png")
const TEX_BARREL := preload("res://art/map01b/11_props/barrel_wood.png")
const TEX_CRATE := preload("res://art/map01b/11_props/crate_wood.png")
const TEX_WHEELBARROW := preload("res://art/map01b/11_props/wheelbarrow.png")
const TEX_CLAY_JAR := preload("res://art/map01b/11_props/clay_jar.png")
const TEX_LANTERN := preload("res://art/map01b/11_props/lantern_post.png")
const TEX_FLOWER_BOX := preload("res://art/map01b/11_props/flower_box.png")

# 12 Animal Frames
const ANIMAL_FRAMES := {
	"chicken_white": [preload("res://art/map01b/12_animals/chicken_white_0.png"), preload("res://art/map01b/12_animals/chicken_white_1.png")],
	"chicken_brown": [preload("res://art/map01b/12_animals/chicken_brown_0.png"), preload("res://art/map01b/12_animals/chicken_brown_1.png")],
	"rooster": [preload("res://art/map01b/12_animals/rooster_0.png"), preload("res://art/map01b/12_animals/rooster_1.png")],
	"duck_white": [preload("res://art/map01b/12_animals/duck_white_0.png"), preload("res://art/map01b/12_animals/duck_white_1.png")],
	"duck_mallard": [preload("res://art/map01b/12_animals/duck_mallard_0.png"), preload("res://art/map01b/12_animals/duck_mallard_1.png")],
	"goat_white": [preload("res://art/map01b/12_animals/goat_white_0.png"), preload("res://art/map01b/12_animals/goat_white_1.png")],
	"goat_brown": [preload("res://art/map01b/12_animals/goat_brown_0.png"), preload("res://art/map01b/12_animals/goat_brown_1.png")],
}

const ORCHARD_POSITIONS: Array[Dictionary] = [
	{"slot": 0, "species": "mango",  "pos": Vector2(1962, 598)},
	{"slot": 1, "species": "mango",  "pos": Vector2(2084, 732)},
	{"slot": 2, "species": "banana", "pos": Vector2(1902, 785)},
	{"slot": 3, "species": "banana", "pos": Vector2(2064, 916)},
	{"slot": 4, "species": "papaya", "pos": Vector2(1902, 990)},
	{"slot": 5, "species": "papaya", "pos": Vector2(2062, 1054)},
]

var _lyr_terrain: Node2D
var _lyr_water: Node2D
var _lyr_scatter: Node2D
var _lyr_fences: Node2D
var _lyr_structures: Node2D
var _lyr_orchard: Node2D
var _lyr_animals: Node2D
var _lyr_vegetation: Node2D
var _colliders: StaticBody2D

var _wind_pool: Array[ShaderMaterial] = []
var _water_sprites: Array[Sprite2D] = []
var _sprinkler_sprites: Array[Sprite2D] = []
var _orchard_sprites: Array[Sprite2D] = []
var _orchard_cols: Array[CollisionShape2D] = []
var _animal_actors: Array[Dictionary] = []

var _storage_sprite: Sprite2D
var _coop_sprite: Sprite2D
var _duck_pen_sprite: Sprite2D
var _goat_shed_sprite: Sprite2D
var _seed_maker_sprite: Sprite2D
var _egg_nest_sprite: Sprite2D
var _decor_group: Node2D
var _cosmetics_group: Node2D
var _sluice_sprite: Sprite2D

var _anim_t: float = 0.0
var _water_frame: int = 0


func _ready() -> void:
	rebuild_world()


func _make_layer(layer_name: String, y_sort: bool = true) -> Node2D:
	var n := Node2D.new()
	n.name = layer_name
	n.y_sort_enabled = y_sort
	add_child(n)
	return n


func _make_wind_material(phase: float) -> ShaderMaterial:
	if _wind_pool.is_empty():
		for i: int in range(6):
			var mat := ShaderMaterial.new()
			mat.shader = WIND_SHADER
			mat.set_shader_parameter("wind_speed", 1.35 + float(i % 3) * 0.16)
			mat.set_shader_parameter("wind_strength_px", 1.15)
			mat.set_shader_parameter("phase_offset", float(i) * 1.05)
			mat.set_shader_parameter("root_anchor_uv_y", 0.88)
			mat.set_shader_parameter("vertical_breath_px", 0.20)
			_wind_pool.append(mat)
	return _wind_pool[int(absf(phase * 2.0)) % _wind_pool.size()]


func _add_sprite(
	parent_node: Node,
	s_name: String,
	tex: Texture2D,
	pos: Vector2,
	offset: Vector2 = Vector2.ZERO,
	sc: float = 1.0,
	z: int = 0,
	wind_phase: float = -1.0
) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = s_name
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.offset = offset
	sp.scale = Vector2(sc, sc)
	sp.z_index = z
	if wind_phase >= 0.0:
		sp.material = _make_wind_material(wind_phase)
	parent_node.add_child(sp)
	return sp


func _add_rect_collider(col_name: String, center: Vector2, sz: Vector2) -> CollisionShape2D:
	if not _colliders:
		return null
	var cs := CollisionShape2D.new()
	cs.name = col_name
	var r := RectangleShape2D.new()
	r.size = sz
	cs.shape = r
	cs.position = center
	_colliders.add_child(cs)
	return cs


func rebuild_world() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	_wind_pool.clear()
	_water_sprites.clear()
	_sprinkler_sprites.clear()
	_orchard_sprites.clear()
	_orchard_cols.clear()
	_animal_actors.clear()

	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	_lyr_terrain = _make_layer("01_Terrain", false)
	_lyr_water = _make_layer("02_WaterAndBridges", false)
	_lyr_scatter = _make_layer("03_GroundScatter", false)
	_lyr_fences = _make_layer("04_FencesAndGates", true)
	_lyr_structures = _make_layer("05_StructuresAndFacilities", true)
	_lyr_orchard = _make_layer("06_Orchard", true)
	_lyr_animals = _make_layer("07_Animals", true)
	_lyr_vegetation = _make_layer("08_Vegetation", true)
	var lyr_cols := _make_layer("09_Colliders", false)
	_colliders = StaticBody2D.new()
	_colliders.name = "WorldColliders"
	_colliders.collision_layer = 2
	lyr_cols.add_child(_colliders)

	_build_terrain()
	_build_water_and_bridges()
	_build_ground_scatter()
	_build_fences_and_gates()
	_build_structures_and_upgrades()
	_build_orchard_nodes()
	_build_vegetation()
	_build_colliders()


func _build_terrain() -> void:
	# Seamless lush backdrop extending beyond camera limits (zero black outer void!)
	var backdrop := Sprite2D.new()
	backdrop.name = "OuterCanopyBackdrop"
	backdrop.z_index = -16
	backdrop.texture = TEX_OUTER_CANOPY
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	backdrop.region_enabled = true
	backdrop.region_rect = Rect2(0, 0, 3200, 2600)
	backdrop.centered = false
	backdrop.position = Vector2(-420, -380)
	backdrop.modulate = Color(0.68, 0.80, 0.64, 1.0)
	_lyr_terrain.add_child(backdrop)

	# Full Base Land Terrain Foundation (1428x1101 -> 2285x1762 @ 1.6x, offset (10,15) inside 2304x1792)
	var base := Sprite2D.new()
	base.name = "TerrainFoundation"
	base.z_index = -10
	base.texture = TEX_FOUNDATION
	base.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	base.centered = false
	base.position = Vector2(10, 15)
	base.scale = Vector2(1.6, 1.6)
	_lyr_terrain.add_child(base)

	# Modular TileMapLayer & TileSetAtlasSource for subtle ground surface variation
	var tmap := TileMapLayer.new()
	tmap.name = "GroundDetailTileMap"
	tmap.z_index = -8
	tmap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tmap.modulate = Color(1.0, 1.0, 1.0, 0.34)
	var tset := TileSet.new()
	tset.tile_size = Vector2i(32, 32)
	var src := TileSetAtlasSource.new()
	src.texture = TEX_GROUND_ATLAS
	src.texture_region_size = Vector2i(32, 32)
	for ax: int in range(4):
		for ay: int in range(2):
			src.create_tile(Vector2i(ax, ay))
	tset.add_source(src, 0)
	tmap.tile_set = tset
	for gx: int in range(5, 68, 5):
		for gy: int in range(6, 50, 5):
			var cpos := Vector2(float(gx * 32), float(gy * 32))
			# Only place grass variation inside quiet meadow margins (never on dirt roads or beds)
			if cpos.x > 190 and cpos.x < 1850 and cpos.y > 490 and cpos.y < 1560:
				continue
			if cpos.x > 1060 and cpos.x < 1270:
				continue
			if cpos.x > 980 and cpos.x < 1140 and cpos.y > 1470:
				continue
			if cpos.x > 1580 and cpos.y > 1220:
				continue
			tmap.set_cell(Vector2i(gx, gy), 0, Vector2i(2, 1) if ((gx + gy) % 2 == 0) else Vector2i(1, 0))
	_lyr_terrain.add_child(tmap)


func _build_water_and_bridges() -> void:
	var w_frames: Array[Texture2D] = [TEX_WATER_0, TEX_WATER_1, TEX_WATER_2, TEX_WATER_3]

	# Western north-south irrigation canal along x = 143 down seamlessly into SW corner bend
	var wy := 240.0
	while wy <= 1554.0:
		_add_sprite(_lyr_water, "CanalV_%d" % int(wy), TEX_CANAL_V, Vector2(143, wy), Vector2.ZERO, 1.25, -4)
		var anim_sp := _add_sprite(_lyr_water, "CanalVWater_%d" % int(wy), w_frames[0], Vector2(143, wy), Vector2.ZERO, 0.72, -3)
		anim_sp.modulate.a = 0.55
		_water_sprites.append(anim_sp)
		wy += 64.0

	# Southwest stone bend connecting N-S canal seamlessly to E-W canal
	_add_sprite(_lyr_water, "CanalCornerSW", TEX_CANAL_SW, Vector2(145, 1580), Vector2.ZERO, 1.28, -4)
	var anim_sw := _add_sprite(_lyr_water, "CanalCornerSWWater", w_frames[2], Vector2(146, 1580), Vector2.ZERO, 0.68, -3)
	anim_sw.modulate.a = 0.55
	_water_sprites.append(anim_sw)

	# Southern east-west irrigation canal along y = 1581
	var wx := 204.0
	while wx <= 1626.0:
		_add_sprite(_lyr_water, "CanalH_%d" % int(wx), TEX_CANAL_H, Vector2(wx, 1581), Vector2.ZERO, 1.25, -4)
		var anim_h := _add_sprite(_lyr_water, "CanalHWater_%d" % int(wx), w_frames[1], Vector2(wx, 1581), Vector2.ZERO, 0.72, -3)
		anim_h.modulate.a = 0.55
		_water_sprites.append(anim_h)
		wx += 64.0

	# Southeastern agricultural water reservoir + water cascade + sluice connector
	_add_sprite(_lyr_water, "ReservoirPond", TEX_RESERVOIR, Vector2(1908, 1482), Vector2.ZERO, 1.56, -4)
	_add_sprite(_lyr_water, "ReservoirCascade", TEX_CASCADE, Vector2(1928, 1365), Vector2.ZERO, 1.05, -2)
	_sluice_sprite = _add_sprite(_lyr_water, "ReservoirSluice", TEX_SLUICE_1, Vector2(1672, 1574), Vector2.ZERO, 0.85, -1)

	# Two Western Horizontal Wooden Bridges (exact bridge stub coords y=740, y=1125)
	_add_sprite(_lyr_water, "WestBridgeNorth", TEX_BRIDGE_H, Vector2(143, 740), Vector2.ZERO, 1.05, -1)
	_add_sprite(_lyr_water, "WestBridgeSouth", TEX_BRIDGE_H, Vector2(143, 1125), Vector2.ZERO, 1.05, -1)

	# One Southern Vertical Wooden Bridge crossing southern canal at x=1061
	_add_sprite(_lyr_water, "SouthBridge", TEX_BRIDGE_V, Vector2(1061, 1581), Vector2.ZERO, 1.05, -1)

	# Reeds around reservoir & canal corners
	for rp: Vector2 in [Vector2(1705, 1412), Vector2(2115, 1425), Vector2(1720, 1520), Vector2(204, 1525)]:
		_add_sprite(_lyr_water, "WaterReed_%d" % int(rp.x), TEX_REED_1 if int(rp.x) % 2 == 0 else TEX_REED_2, rp, Vector2(0, -14), 0.95, 0, rp.x * 0.01)


func _build_ground_scatter() -> void:
	var scatter_specs: Array[Dictionary] = [
		{"tex": TEX_FLW_PINK, "pos": Vector2(235, 225)}, {"tex": TEX_FLW_YEL, "pos": Vector2(738, 220)},
		{"tex": TEX_FLW_WHT, "pos": Vector2(1245, 225)}, {"tex": TEX_TUFT_1, "pos": Vector2(205, 515)},
		{"tex": TEX_TUFT_2, "pos": Vector2(1795, 520)}, {"tex": TEX_PEBBLES_1, "pos": Vector2(1130, 195)},
		{"tex": TEX_PEBBLES_2, "pos": Vector2(1195, 285)}, {"tex": TEX_FLW_YEL, "pos": Vector2(1790, 1185)},
		{"tex": TEX_TUFT_1, "pos": Vector2(960, 1650)}, {"tex": TEX_FLW_PINK, "pos": Vector2(1160, 1650)},
		{"tex": TEX_PEBBLES_1, "pos": Vector2(1800, 1345)}, {"tex": TEX_PEBBLES_2, "pos": Vector2(680, 1495)},
	]
	var idx := 0
	for sc: Dictionary in scatter_specs:
		_add_sprite(_lyr_scatter, "Scatter_%d" % idx, sc["tex"] as Texture2D, sc["pos"] as Vector2, Vector2.ZERO, 0.9, -6)
		idx += 1


func _build_fences_and_gates() -> void:
	# North-center open gates & return signpost back to MAP 01A
	_add_sprite(_lyr_fences, "NorthGateL", TEX_GATE_L, Vector2(1100, 72), Vector2(0, -18), 0.95)
	_add_sprite(_lyr_fences, "NorthGateR", TEX_GATE_R, Vector2(1224, 72), Vector2(0, -18), 0.95)
	_add_sprite(_lyr_fences, "SignpostToMap01A", TEX_SIGNPOST, Vector2(1062, 134), Vector2(0, -18), 1.0)

	# Northern outer fences (west & east of the north entrance)
	for fx: int in range(120, 1080, 56):
		_add_sprite(_lyr_fences, "NorthFenceW_%d" % fx, TEX_FENCE_H, Vector2(fx, 152), Vector2(0, -10), 1.0)
	for fx2: int in range(1252, 2190, 56):
		_add_sprite(_lyr_fences, "NorthFenceE_%d" % fx2, TEX_FENCE_H, Vector2(fx2, 152), Vector2(0, -10), 1.0)

	# Southern outer perimeter fence (closes southern road internally — NO unauthorized exit!)
	for sfx: int in range(135, 1640, 56):
		_add_sprite(_lyr_fences, "SouthFence_%d" % sfx, TEX_FENCE_H, Vector2(sfx, 1678), Vector2(0, -10), 1.0)
	for sfx2: int in range(1690, 2170, 56):
		_add_sprite(_lyr_fences, "SouthFenceR_%d" % sfx2, TEX_FENCE_H, Vector2(sfx2, 1692), Vector2(0, -10), 1.0)

	# Western & Eastern vertical boundary posts
	for wfy: int in range(175, 1645, 48):
		_add_sprite(_lyr_fences, "WestFence_%d" % wfy, TEX_FENCE_V, Vector2(68, wfy), Vector2(0, -18), 1.0)
	for efy: int in range(175, 1665, 48):
		_add_sprite(_lyr_fences, "EastFence_%d" % efy, TEX_FENCE_V, Vector2(2215, efy), Vector2(0, -18), 1.0)

	# Poultry yard enclosure (x=760..1076, y=210..476, front gate opening at x=918)
	for pfx: int in range(784, 1068, 56):
		_add_sprite(_lyr_fences, "PoultryN_%d" % pfx, TEX_FENCE_H, Vector2(pfx, 214), Vector2(0, -10), 0.92)
		if abs(pfx - 918) > 36:
			_add_sprite(_lyr_fences, "PoultryS_%d" % pfx, TEX_FENCE_H, Vector2(pfx, 474), Vector2(0, -10), 0.92)
	for pfy: int in range(240, 470, 44):
		_add_sprite(_lyr_fences, "PoultryW_%d" % pfy, TEX_FENCE_V, Vector2(760, pfy), Vector2(0, -18), 0.92)
		_add_sprite(_lyr_fences, "PoultryE_%d" % pfy, TEX_FENCE_V, Vector2(1078, pfy), Vector2(0, -18), 0.92)

	# Livestock yard enclosure (x=1262..1782, y=210..476, front gate opening at x=1522)
	for lfx: int in range(1290, 1775, 56):
		_add_sprite(_lyr_fences, "GoatN_%d" % lfx, TEX_FENCE_H, Vector2(lfx, 214), Vector2(0, -10), 0.92)
		if abs(lfx - 1522) > 40:
			_add_sprite(_lyr_fences, "GoatS_%d" % lfx, TEX_FENCE_H, Vector2(lfx, 474), Vector2(0, -10), 0.92)
	for lfy: int in range(240, 470, 44):
		_add_sprite(_lyr_fences, "GoatW_%d" % lfy, TEX_FENCE_V, Vector2(1262, lfy), Vector2(0, -18), 0.92)
		_add_sprite(_lyr_fences, "GoatE_%d" % lfy, TEX_FENCE_V, Vector2(1782, lfy), Vector2(0, -18), 0.92)


func _build_structures_and_upgrades() -> void:
	# NW Main Barn & agricultural yard props
	_add_sprite(_lyr_structures, "MainBarn", TEX_BARN, Vector2(510, 434), Vector2(0, -68), 1.56)
	_add_sprite(_lyr_structures, "BarnHayBale", TEX_HAY_STACK, Vector2(676, 448), Vector2(0, -32), 0.85)
	_add_sprite(_lyr_structures, "BarnSacks", TEX_SACKS_PILE, Vector2(362, 448), Vector2(0, -28), 0.88)
	_add_sprite(_lyr_structures, "BarnWheelbarrow", TEX_WHEELBARROW, Vector2(408, 468), Vector2(0, -12), 0.92)
	_add_sprite(_lyr_structures, "BarnBarrel", TEX_BARREL, Vector2(640, 456), Vector2(0, -18), 0.95)

	# Lv.13 Storage Shed annex west of barn
	_storage_sprite = _add_sprite(_lyr_structures, "StorageShed", TEX_STORAGE, Vector2(272, 434), Vector2(0, -56), 1.12)
	_storage_sprite.visible = false

	# Poultry Housing (Lv.10 Chicken Coop & Lv.12 Duck Pen)
	_coop_sprite = _add_sprite(_lyr_structures, "ChickenCoop", TEX_COOP, Vector2(855, 320), Vector2(0, -52), 1.0)
	_coop_sprite.visible = false
	_duck_pen_sprite = _add_sprite(_lyr_structures, "DuckPen", TEX_DUCK_PEN, Vector2(998, 326), Vector2(0, -48), 0.95)
	_duck_pen_sprite.visible = false
	_add_sprite(_lyr_structures, "PoultryWaterBowl", TEX_WATER_BOWL, Vector2(968, 412), Vector2(0, -12), 0.9)
	_egg_nest_sprite = _add_sprite(_lyr_structures, "PoultryEggNest", TEX_EGG_NEST, Vector2(812, 412), Vector2(0, -10), 0.9)
	_egg_nest_sprite.visible = false

	# Livestock Housing (Lv.14 Goat Shed)
	_goat_shed_sprite = _add_sprite(_lyr_structures, "GoatShed", TEX_GOAT_SHED, Vector2(1532, 322), Vector2(0, -68), 1.05)
	_goat_shed_sprite.visible = false
	_add_sprite(_lyr_structures, "GoatTrough", TEX_TROUGH, Vector2(1412, 416), Vector2(0, -10), 0.95)
	_add_sprite(_lyr_structures, "GoatWaterTub", TEX_WATER_TUB, Vector2(1658, 412), Vector2(0, -16), 0.95)
	_add_sprite(_lyr_structures, "GoatHaystack", TEX_HAYSTACK, Vector2(1335, 360), Vector2(0, -10), 0.95)

	# SE Utility Shelter + Seed Maker (Lv.13) + Water Pump
	_add_sprite(_lyr_structures, "UtilityShelter", TEX_UTILITY, Vector2(1988, 1288), Vector2(0, -58), 1.15)
	_add_sprite(_lyr_structures, "UtilityWaterPump", TEX_WATER_PUMP, Vector2(1844, 1326), Vector2(0, -24), 0.95)
	_add_sprite(_lyr_structures, "UtilityJar", TEX_CLAY_JAR, Vector2(1896, 1304), Vector2(0, -12), 0.95)
	_add_sprite(_lyr_structures, "UtilitySack", TEX_SACK_OPEN, Vector2(2090, 1296), Vector2(0, -22), 0.85)
	_seed_maker_sprite = _add_sprite(_lyr_structures, "SeedMaker", TEX_SEED_MAKER_0, Vector2(1802, 1296), Vector2(0, -34), 0.95)
	_seed_maker_sprite.visible = false

	# Lv.12 Sprinklers mounted at block corners
	var sp_coords: Array[Vector2] = [
		Vector2(476, 596), Vector2(990, 596), Vector2(1508, 596),
		Vector2(476, 920), Vector2(990, 920), Vector2(1508, 920),
	]
	for idx: int in range(sp_coords.size()):
		var sp := _add_sprite(_lyr_structures, "Sprinkler_%d" % idx, TEX_SPRINKLER_ON_0, sp_coords[idx], Vector2(0, -18), 0.88)
		sp.visible = false
		_sprinkler_sprites.append(sp)

	# Lv.10 Small Decorations
	_decor_group = Node2D.new()
	_decor_group.name = "SmallDecorations"
	_decor_group.y_sort_enabled = true
	_lyr_structures.add_child(_decor_group)
	for dp: Vector2 in [Vector2(738, 495), Vector2(1245, 495), Vector2(1112, 540), Vector2(1214, 540)]:
		_add_sprite(_decor_group, "Lantern_%d" % int(dp.x), TEX_LANTERN, dp, Vector2(0, -28), 0.95)
	for fp: Vector2 in [Vector2(436, 462), Vector2(586, 462), Vector2(1912, 1318)]:
		_add_sprite(_decor_group, "FlowerBox_%d" % int(fp.x), TEX_FLOWER_BOX, fp, Vector2(0, -10), 0.95)
	_decor_group.visible = false

	# Lv.15 Final Farm Cosmetics (extra lanterns & lush flower beds along roads)
	_cosmetics_group = Node2D.new()
	_cosmetics_group.name = "FarmhouseCosmetics"
	_cosmetics_group.y_sort_enabled = true
	_lyr_structures.add_child(_cosmetics_group)
	for cp: Vector2 in [Vector2(218, 558), Vector2(218, 1220), Vector2(1795, 558), Vector2(1795, 1185), Vector2(1018, 1520), Vector2(1108, 1520)]:
		_add_sprite(_cosmetics_group, "CosmLantern_%d_%d" % [int(cp.x), int(cp.y)], TEX_LANTERN, cp, Vector2(0, -28), 1.0)
		_add_sprite(_cosmetics_group, "CosmFlowers_%d_%d" % [int(cp.x), int(cp.y)], TEX_FLOWER_BOX, cp + Vector2(22, 6), Vector2(0, -10), 0.92)
	_cosmetics_group.visible = false


func _build_orchard_nodes() -> void:
	_orchard_sprites.clear()
	for spec: Dictionary in ORCHARD_POSITIONS:
		var slot := int(spec["slot"])
		var sp_name := str(spec["species"])
		var pos := spec["pos"] as Vector2
		var tex_arr := ORCHARD_TEX[sp_name] as Array
		var tr := _add_sprite(_lyr_orchard, "OrchardTree_%d" % slot, tex_arr[0] as Texture2D, pos, Vector2(0, -48), 1.18, 0, float(slot) * 0.7)
		tr.visible = false
		_orchard_sprites.append(tr)


func _build_vegetation() -> void:
	# Hero NW/NE tropical canopy trees matching visual reference
	_add_sprite(_lyr_vegetation, "NWCanopyTree", TEX_TREE_BIG_2, Vector2(290, 178), Vector2(0, -130), 1.12, 0, 0.2)
	_add_sprite(_lyr_vegetation, "NECanopyTree", TEX_TREE_BIG_2, Vector2(2042, 336), Vector2(0, -130), 1.24, 0, 1.4)
	_add_sprite(_lyr_vegetation, "NECitrusTree", TEX_TREE_CITRUS, Vector2(1882, 342), Vector2(0, -52), 1.12, 0, 2.2)
	_add_sprite(_lyr_vegetation, "NECitrusAccent", TEX_TREE_MED, Vector2(2054, 424), Vector2(0, -48), 1.02, 0, 2.6)

	# Western palm & shade borders cleanly left of the irrigation canal
	_add_sprite(_lyr_vegetation, "WestPalmNorth", TEX_PALM_L, Vector2(64, 348), Vector2(0, -76), 1.0, 0, 0.8)
	_add_sprite(_lyr_vegetation, "WestPalmMid", TEX_PALM_STR, Vector2(58, 672), Vector2(0, -78), 1.05, 0, 1.7)
	_add_sprite(_lyr_vegetation, "WestPalmSouth", TEX_PALM_R, Vector2(72, 1388), Vector2(0, -76), 0.98, 0, 2.5)
	_add_sprite(_lyr_vegetation, "NorthBananaW", TEX_BANANA_ORN, Vector2(728, 128), Vector2(0, -54), 1.05, 0, 0.4)
	_add_sprite(_lyr_vegetation, "NorthBananaE", TEX_BANANA_ORN, Vector2(1364, 134), Vector2(0, -54), 1.02, 0, 1.9)
	_add_sprite(_lyr_vegetation, "EastShadeSouth", TEX_TREE_MED, Vector2(2148, 1185), Vector2(0, -52), 1.05, 0, 2.9)

	# Perimeter flowering shrubs, ferns & mossy boulders
	var shrub_specs: Array[Array] = [
		[TEX_BUSH_RED, Vector2(170, 178)], [TEX_BUSH_PINK, Vector2(930, 118)], [TEX_BUSH_RED, Vector2(1295, 118)],
		[TEX_BUSH_GRN, Vector2(1595, 136)], [TEX_BUSH_PINK, Vector2(2152, 468)], [TEX_BUSH_RED, Vector2(2145, 1282)],
		[TEX_FERN, Vector2(68, 920)], [TEX_FERN, Vector2(68, 1220)], [TEX_BUSH_GRN, Vector2(68, 1495)],
		[TEX_BUSH_RED, Vector2(68, 1140)], [TEX_ROCK_1, Vector2(120, 1260)], [TEX_ROCK_2, Vector2(1742, 1515)],
		[TEX_BUSH_PINK, Vector2(1245, 1682)], [TEX_BUSH_GRN, Vector2(890, 1680)], [TEX_ROCK_1, Vector2(465, 1688)],
	]
	for i: int in range(shrub_specs.size()):
		var sp := shrub_specs[i]
		_add_sprite(_lyr_vegetation, "PerimeterVeg_%d" % i, sp[0] as Texture2D, sp[1] as Vector2, Vector2(0, -16), 1.0, 0, float(i) * 0.4)


func _build_colliders() -> void:
	# Outer viewport boundary walls
	_add_rect_collider("OuterNorth", Vector2(1152, -16), Vector2(2360, 48))
	_add_rect_collider("OuterSouth", Vector2(1152, 1808), Vector2(2360, 48))
	_add_rect_collider("OuterWest", Vector2(-16, 896), Vector2(48, 1840))
	_add_rect_collider("OuterEast", Vector2(2320, 896), Vector2(48, 1840))

	# Perimeter fences (leaving only North Entrance gap x=1100..1224 open!)
	_add_rect_collider("NorthFenceW", Vector2(580, 148), Vector2(990, 24))
	_add_rect_collider("NorthFenceE", Vector2(1725, 148), Vector2(980, 24))
	_add_rect_collider("NorthGateLCol", Vector2(1096, 72), Vector2(28, 86))
	_add_rect_collider("NorthGateRCol", Vector2(1228, 72), Vector2(28, 86))
	_add_rect_collider("SouthPerimeter", Vector2(1152, 1688), Vector2(2160, 26))
	_add_rect_collider("WestPerimeter", Vector2(66, 910), Vector2(24, 1540))
	_add_rect_collider("EastPerimeter", Vector2(2216, 910), Vector2(24, 1540))

	# Irrigation canals (leaving explicit walkable openings strictly over the 3 bridges!)
	_add_rect_collider("WestCanalTop", Vector2(143, 456), Vector2(54, 484))     # y=214..698
	_add_rect_collider("WestCanalMid", Vector2(143, 932), Vector2(54, 304))     # y=780..1084
	_add_rect_collider("WestCanalBot", Vector2(143, 1372), Vector2(54, 416))    # y=1164..1580
	_add_rect_collider("SouthCanalW", Vector2(578, 1581), Vector2(884, 52))     # x=136..1020
	_add_rect_collider("SouthCanalE", Vector2(1386, 1581), Vector2(570, 52))    # x=1101..1671
	_add_rect_collider("ReservoirCol", Vector2(1908, 1492), Vector2(410, 250))

	# Buildings & facility footprints (clean walkable clearance around doors & fronts)
	_add_rect_collider("MainBarnCol", Vector2(510, 396), Vector2(360, 74))
	_add_rect_collider("UtilityShelterCol", Vector2(1988, 1262), Vector2(168, 66))
	_add_rect_collider("WaterPumpCol", Vector2(1844, 1324), Vector2(40, 26))

	# Poultry pen perimeter (front gate open x=890..946)
	_add_rect_collider("PoultryFenceN", Vector2(918, 212), Vector2(320, 18))
	_add_rect_collider("PoultryFenceW", Vector2(760, 344), Vector2(16, 265))
	_add_rect_collider("PoultryFenceE", Vector2(1078, 344), Vector2(16, 265))
	_add_rect_collider("PoultryFenceSL", Vector2(825, 474), Vector2(126, 18))
	_add_rect_collider("PoultryFenceSR", Vector2(1012, 474), Vector2(128, 18))

	# Livestock pen perimeter (front gate open x=1488..1558)
	_add_rect_collider("GoatFenceN", Vector2(1522, 212), Vector2(520, 18))
	_add_rect_collider("GoatFenceW", Vector2(1262, 344), Vector2(16, 265))
	_add_rect_collider("GoatFenceE", Vector2(1782, 344), Vector2(16, 265))
	_add_rect_collider("GoatFenceSL", Vector2(1375, 474), Vector2(226, 18))
	_add_rect_collider("GoatFenceSR", Vector2(1670, 474), Vector2(226, 18))

	# Tree trunk footprints
	_add_rect_collider("NWTreeTrunk", Vector2(290, 174), Vector2(44, 24))
	_add_rect_collider("NETreeTrunk", Vector2(2042, 330), Vector2(52, 28))
	for spec: Dictionary in ORCHARD_POSITIONS:
		var pos := spec["pos"] as Vector2
		var col := _add_rect_collider("OrchardTrunk_%d" % int(spec["slot"]), pos, Vector2(24, 16))
		if col:
			col.disabled = true
			_orchard_cols.append(col)


func sync_state(m1b: Dictionary) -> void:
	var facs := m1b.get("facilities", {}) as Dictionary
	if _storage_sprite:
		_storage_sprite.visible = bool(facs.get("storage_upgrade", false))
	if _coop_sprite:
		_coop_sprite.visible = bool(facs.get("chicken_coop", false))
	if _duck_pen_sprite:
		_duck_pen_sprite.visible = bool(facs.get("duck_pen", false))
	if _goat_shed_sprite:
		_goat_shed_sprite.visible = bool(facs.get("goat_shed", false))
	if _seed_maker_sprite:
		_seed_maker_sprite.visible = bool(facs.get("seed_maker", false))
	if _decor_group:
		_decor_group.visible = bool(facs.get("small_decorations", false))
	if _cosmetics_group:
		_cosmetics_group.visible = bool(facs.get("farmhouse_cosmetics", false))

	var ready := m1b.get("animal_products_ready", {}) as Dictionary
	if _egg_nest_sprite:
		_egg_nest_sprite.visible = bool(facs.get("chicken_coop", false)) and (int(ready.get("eggs", 0)) > 0 or int((m1b.get("animals", {}) as Dictionary).get("chickens", 0)) > 0)

	var sp_on := bool(facs.get("sprinklers", false)) or bool(facs.get("irrigation_upgrade", false))
	for sp: Sprite2D in _sprinkler_sprites:
		sp.visible = sp_on

	# Sync Eastern Orchard growth stages (unplanted slots stay cleanly hidden)
	var orchard := m1b.get("orchard", []) as Array
	for i: int in range(mini(orchard.size(), _orchard_sprites.size())):
		var t := orchard[i] as Dictionary
		var sp_node := _orchard_sprites[i]
		var planted := bool(t.get("planted", false))
		sp_node.visible = planted
		if i < _orchard_cols.size() and is_instance_valid(_orchard_cols[i]):
			_orchard_cols[i].disabled = not planted
		if planted:
			var sp_name := str(t.get("species", ORCHARD_POSITIONS[i]["species"]))
			var tex_arr := ORCHARD_TEX.get(sp_name, ORCHARD_TEX["mango"]) as Array
			var stage := clampi(int(t.get("stage", 0)), 0, tex_arr.size() - 1)
			sp_node.texture = tex_arr[stage] as Texture2D

	_rebuild_animals(m1b)


func _rebuild_animals(m1b: Dictionary) -> void:
	for ch: Node in _lyr_animals.get_children():
		_lyr_animals.remove_child(ch)
		ch.queue_free()
	_animal_actors.clear()

	var facs := m1b.get("facilities", {}) as Dictionary
	var animals := m1b.get("animals", {}) as Dictionary

	if bool(facs.get("chicken_coop", false)):
		var ch_cnt := clampi(int(animals.get("chickens", 0)), 0, 6)
		for i: int in range(ch_cnt):
			var kind := "rooster" if i == 0 else ("chicken_white" if i % 2 == 1 else "chicken_brown")
			var base_p := Vector2(815 + (i % 3) * 44, 372 + (i / 3) * 42)
			_spawn_animal(kind, base_p, Rect2(784, 344, 128, 108), float(i) * 0.9)

	if bool(facs.get("duck_pen", false)):
		var dk_cnt := clampi(int(animals.get("ducks", 0)), 0, 4)
		for i: int in range(dk_cnt):
			var kind := "duck_mallard" if i % 2 == 0 else "duck_white"
			var base_p := Vector2(968 + (i % 2) * 46, 376 + (i / 2) * 38)
			_spawn_animal(kind, base_p, Rect2(944, 350, 108, 100), float(i) * 1.1)

	if bool(facs.get("goat_shed", false)):
		var gt_cnt := clampi(int(animals.get("goats", 0)), 0, 4)
		for i: int in range(gt_cnt):
			var kind := "goat_white" if i % 2 == 0 else "goat_brown"
			var base_p := Vector2(1375 + (i % 2) * 210, 392 + (i / 2) * 36)
			_spawn_animal(kind, base_p, Rect2(1305, 360, 430, 96), float(i) * 1.4)


func _spawn_animal(kind: String, pos: Vector2, roam_rect: Rect2, phase: float) -> void:
	var frames := ANIMAL_FRAMES.get(kind, ANIMAL_FRAMES["chicken_white"]) as Array
	var sp := _add_sprite(_lyr_animals, "%s_%d" % [kind, _animal_actors.size()], frames[0] as Texture2D, pos, Vector2(0, -10), 1.0)
	_animal_actors.append({
		"node": sp,
		"frames": frames,
		"home": pos,
		"rect": roam_rect,
		"target": pos,
		"phase": phase,
		"timer": 0.4 + fmod(phase, 1.5),
	})


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_anim_t += delta

	var next_wf := int(floor(_anim_t * 3.5)) % 4
	if next_wf != _water_frame:
		_water_frame = next_wf
		var w_frames: Array[Texture2D] = [TEX_WATER_0, TEX_WATER_1, TEX_WATER_2, TEX_WATER_3]
		for wsp: Sprite2D in _water_sprites:
			if is_instance_valid(wsp):
				wsp.texture = w_frames[next_wf]
		var sp_idx := next_wf % 2
		for sps: Sprite2D in _sprinkler_sprites:
			if is_instance_valid(sps) and sps.visible:
				sps.texture = TEX_SPRINKLER_ON_0 if sp_idx == 0 else TEX_SPRINKLER_ON_1
		if _seed_maker_sprite and _seed_maker_sprite.visible:
			_seed_maker_sprite.texture = TEX_SEED_MAKER_0 if sp_idx == 0 else TEX_SEED_MAKER_1

	for act: Dictionary in _animal_actors:
		var sp := act["node"] as Sprite2D
		if not is_instance_valid(sp):
			continue
		var t_rem := float(act["timer"]) - delta
		var rect := act["rect"] as Rect2
		var tgt := act["target"] as Vector2
		if t_rem <= 0.0:
			t_rem = 2.0 + fmod(float(act["phase"]) * 1.7 + _anim_t, 2.2)
			var rx := rect.position.x + fmod(absf(sin(_anim_t * 1.9 + float(act["phase"]))) * 997.0, maxf(16.0, rect.size.x))
			var ry := rect.position.y + fmod(absf(cos(_anim_t * 1.3 + float(act["phase"]))) * 991.0, maxf(16.0, rect.size.y))
			tgt = Vector2(rx, ry)
			act["target"] = tgt
		act["timer"] = t_rem

		var delta_p := tgt - sp.position
		if delta_p.length() > 3.0:
			var step := delta_p.normalized() * 18.0 * delta
			sp.position += step
			sp.flip_h = delta_p.x < 0.0
			var frames := act["frames"] as Array
			sp.texture = frames[int(floor(_anim_t * 4.5 + float(act["phase"]))) % frames.size()] as Texture2D
		else:
			var frames := act["frames"] as Array
			sp.texture = frames[0] as Texture2D
