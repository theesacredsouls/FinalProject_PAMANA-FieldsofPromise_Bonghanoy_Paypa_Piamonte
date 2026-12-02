@tool
extends Node2D
class_name Map03VisualProps
## PAMANA MAP 03: Riverside & Forest Visual Composition over Full Base Terrain Foundation (1536x1024)
## Matches reference layout (Landmarks 1-7): West Village Entrance, Wooden Bridge, Riverside Clearing,
## Survey Landmarks 1-3 (MQ3), NW Bamboo Grove, SE Waterfall & Rapids, and Northeast NewDawn Forest Trail.
## Features fair hierarchical scaling across canopies, palms, signs & markers, plus pixel-accurate trunk colliders.

const WIND_SHADER := preload("res://art/shaders/pamana_foliage_wind.gdshader")

# 01 Terrain & River Overlay
const TEX_OUTER_CANOPY := preload("res://art/map03/01_terrain/grass_tile_dark.png")
const TEX_TERRAIN_FOUNDATION := preload("res://art/map03/01_terrain/map03_terrain_foundation.png")
const TEX_RIVER_OVERLAY := preload("res://art/map03/01_terrain/map03_river_water_layer.png")
const TEX_CLEAR_GRASS_LG := preload("res://art/map03/01_terrain/clearing_grass_lg.png")
const TEX_CLEAR_GRASS_MD := preload("res://art/map03/01_terrain/clearing_grass_md.png")
const TEX_CLEAR_DIRT_LG := preload("res://art/map03/01_terrain/clearing_dirt_lg.png")
const TEX_CLEAR_DIRT_MD := preload("res://art/map03/01_terrain/clearing_dirt_md.png")
const TEX_MEADOW_1 := preload("res://art/map03/01_terrain/meadow_patch_1.png")
const TEX_MEADOW_2 := preload("res://art/map03/01_terrain/meadow_patch_2.png")
const TEX_MEADOW_3 := preload("res://art/map03/01_terrain/meadow_patch_3.png")

# 02 Pathways & Trail Scatter
const TEX_BRIDGE_TH_L := preload("res://art/map03/02_pathways/bridge_threshold_left.png")
const TEX_BRIDGE_TH_R := preload("res://art/map03/02_pathways/bridge_threshold_right.png")
const TEX_TRAIL_PEBBLES_1 := preload("res://art/map03/02_pathways/trail_pebbles_1.png")
const TEX_TRAIL_PEBBLES_2 := preload("res://art/map03/02_pathways/trail_pebbles_2.png")
const TEX_TRAIL_MUD := preload("res://art/map03/02_pathways/trail_mud_1.png")
const TEX_TRAIL_LEAVES := preload("res://art/map03/02_pathways/trail_leaves_1.png")
const TEX_TRAIL_ROOT_1 := preload("res://art/map03/02_pathways/trail_root_1.png")
const TEX_TRAIL_ROOT_2 := preload("res://art/map03/02_pathways/trail_root_2.png")
const TEX_TRAIL_GRASS_1 := preload("res://art/map03/02_pathways/trail_grass_1.png")
const TEX_TRAIL_GRASS_2 := preload("res://art/map03/02_pathways/trail_grass_2.png")
const TEX_TRAIL_FLW_1 := preload("res://art/map03/02_pathways/trail_flowers_1.png")
const TEX_TRAIL_FLW_2 := preload("res://art/map03/02_pathways/trail_flowers_2.png")
const TEX_TRAIL_DAISY := preload("res://art/map03/02_pathways/trail_daisy_white.png")
const TEX_TRAIL_BLOSSOM := preload("res://art/map03/02_pathways/trail_blossom_pink.png")

# 03 River & 04 Rapids / Waterfalls
const TEX_BANK_ROCK_1 := preload("res://art/map03/03_river/bank_rocks_1.png")
const TEX_BANK_ROCK_2 := preload("res://art/map03/03_river/bank_rocks_2.png")
const TEX_BANK_ROCK_3 := preload("res://art/map03/03_river/bank_rocks_3.png")
const TEX_BANK_CASCADE_1 := preload("res://art/map03/03_river/bank_mini_cascade_1.png")
const TEX_BANK_CASCADE_2 := preload("res://art/map03/03_river/bank_mini_cascade_2.png")

const FRAMES_WF_DIAG: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_3.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_4.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_5.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_6.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_diag_7.png"),
]
const FRAMES_WF_FRONT: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_3.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_4.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_5.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_6.png"),
	preload("res://art/map03/04_rapids_waterfalls/waterfall_front_7.png"),
]
const FRAMES_RAPIDS_FOAM: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_3.png"),
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_4.png"),
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_5.png"),
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_6.png"),
	preload("res://art/map03/04_rapids_waterfalls/rapids_foam_7.png"),
]
const FRAMES_CURRENT_RIPPLE: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_3.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_4.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_5.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_6.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_7.png"),
]
const FRAMES_DIAG_RAPIDS: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/diag_rapids_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/diag_rapids_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/diag_rapids_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/diag_rapids_3.png"),
]
const FRAMES_ROCK_SPLASH: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/rock_splash_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/rock_splash_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/rock_splash_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/rock_splash_3.png"),
]
const FRAMES_EDDY: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/eddy_sparkle_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/eddy_sparkle_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/eddy_sparkle_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/eddy_sparkle_3.png"),
]

# 05 Wooden Bridge
const TEX_BRIDGE_DECK := preload("res://art/map03/05_bridges/bridge_deck_full.png")
const TEX_BRIDGE_RAIL_ROUND := preload("res://art/map03/05_bridges/bridge_rail_round.png")
const TEX_BRIDGE_RAIL_SQUARE := preload("res://art/map03/05_bridges/bridge_rail_square.png")
const TEX_BRIDGE_PIER := preload("res://art/map03/05_bridges/bridge_pier_xbrace.png")

# 06 Tropical Trees, Varied Woodland Canopies & Forest Groves
const TEX_PALM_COCO_TALL := preload("res://art/map03/06_trees/palm_coco_tall.png")
const TEX_PALM_SLIM := preload("res://art/map03/06_trees/palm_slim_tall.png")
const TEX_PALM_CURVE_L := preload("res://art/map03/06_trees/palm_curve_l.png")
const TEX_PALM_CURVE_R := preload("res://art/map03/06_trees/palm_curve_r.png")
const TEX_PALM_FULL := preload("res://art/map03/06_trees/palm_full_crown.png")
const TEX_PALM_MED := preload("res://art/map03/06_trees/palm_coco_med.png")
const TEX_PALM_YOUNG := preload("res://art/map03/06_trees/palm_young.png")
const TEX_PALM_HERO := preload("res://art/map03/06_trees/palm_hero_xl.png")

const TEX_TREE_GIANT := preload("res://art/map03/06_trees/tree_giant_xl.png")
const TEX_TREE_MED := preload("res://art/map03/06_trees/tree_med.png")
const TEX_TREE_YOUNG := preload("res://art/map03/06_trees/tree_young.png")
const TEX_TREE_UMBRELLA := preload("res://art/map03/06_trees/tree_umbrella_wide.png")
const TEX_TREE_WOODLAND := preload("res://art/map03/06_trees/tree_tall_woodland.png")
const TEX_TREE_SPREAD := preload("res://art/map03/06_trees/tree_spreading_canopy.png")
const TEX_TREE_DENSE := preload("res://art/map03/06_trees/tree_dense_round.png")
const TEX_TREE_TIERED := preload("res://art/map03/06_trees/tree_tall_tiered.png")
const TEX_TREE_LEAN_L := preload("res://art/map03/06_trees/tree_leaning_l.png")
const TEX_TREE_LEAN_R := preload("res://art/map03/06_trees/tree_leaning_r.png")
const TEX_TREE_MULTI := preload("res://art/map03/06_trees/tree_multi_trunk.png")
const TEX_TREE_BANYAN := preload("res://art/map03/06_trees/tree_ancient_banyan.png")

const TEX_GROVE_TRIPLE := preload("res://art/map03/06_trees/grove_triple_wide.png")
const TEX_GROVE_TWIN := preload("res://art/map03/06_trees/grove_twin_canopy.png")
const TEX_GROVE_BANYAN := preload("res://art/map03/06_trees/grove_banyan_tall.png")
const TEX_GROVE_PALMS := preload("res://art/map03/06_trees/grove_palms_combo.png")
const TEX_GROVE_RIVER := preload("res://art/map03/06_trees/grove_curving_river.png")

const TEX_BUSH_XL := preload("res://art/map03/06_trees/forest_bush_xl.png")
const TEX_UNDERBRUSH := preload("res://art/map03/06_trees/underbrush_fern.png")
const TEX_FOREST_STRIP_H1 := preload("res://art/map03/06_trees/forest_strip_h1.png")
const TEX_FOREST_STRIP_H2 := preload("res://art/map03/06_trees/forest_strip_h2.png")
const TEX_FOREST_STRIP_V1 := preload("res://art/map03/06_trees/forest_strip_v1.png")
const TEX_FOREST_STRIP_V2 := preload("res://art/map03/06_trees/forest_strip_v2.png")
const TEX_FOREST_CORNER_NW := preload("res://art/map03/06_trees/forest_corner_nw.png")
const TEX_FOREST_CORNER_NE := preload("res://art/map03/06_trees/forest_corner_ne.png")
const TEX_FOREST_GROVE_WIDE := preload("res://art/map03/06_trees/forest_grove_wide.png")
const TEX_FOREST_GROVE_M1 := preload("res://art/map03/06_trees/forest_grove_med1.png")
const TEX_FOREST_GROVE_M2 := preload("res://art/map03/06_trees/forest_grove_med2.png")
const TEX_CANOPY_ARCH_L := preload("res://art/map03/06_trees/canopy_arch_l.png")
const TEX_CANOPY_ARCH_R := preload("res://art/map03/06_trees/canopy_arch_r.png")
const TEX_CANOPY_HEDGE_1 := preload("res://art/map03/06_trees/canopy_hedge_1.png")
const TEX_CANOPY_HEDGE_2 := preload("res://art/map03/06_trees/canopy_hedge_2.png")

# 07 Bamboo Groves & Tropical Plants
const TEX_BAMBOO_CLUMP := preload("res://art/map03/07_bamboo_plants/bamboo_clump_tall.png")
const TEX_BAMBOO_WIDE1 := preload("res://art/map03/07_bamboo_plants/bamboo_grove_wide1.png")
const TEX_BAMBOO_WIDE2 := preload("res://art/map03/07_bamboo_plants/bamboo_grove_wide2.png")
const TEX_BAMBOO_LEAN_R := preload("res://art/map03/07_bamboo_plants/bamboo_grove_lean_r.png")
const TEX_BAMBOO_LEAN_L := preload("res://art/map03/07_bamboo_plants/bamboo_stalk_lean_l.png")
const TEX_BAMBOO_SHOOTS := preload("res://art/map03/07_bamboo_plants/bamboo_shoots.png")
const TEX_BANANA_LG := preload("res://art/map03/07_bamboo_plants/banana_large.png")
const TEX_BANANA_FRUIT := preload("res://art/map03/07_bamboo_plants/banana_fruiting.png")
const TEX_BANANA_YOUNG := preload("res://art/map03/07_bamboo_plants/banana_young.png")
const TEX_BANANA_CLUMP := preload("res://art/map03/07_bamboo_plants/banana_clump.png")
const TEX_ELEPHANT_EAR := preload("res://art/map03/07_bamboo_plants/elephant_ear_lg.png")
const TEX_HELICONIA := preload("res://art/map03/07_bamboo_plants/heliconia_red.png")
const TEX_GINGER_PINK := preload("res://art/map03/07_bamboo_plants/ginger_pink_flower.png")
const TEX_MONSTERA := preload("res://art/map03/07_bamboo_plants/monstera_clump.png")
const TEX_CROTON := preload("res://art/map03/07_bamboo_plants/croton_red.png")
const TEX_FERN_TROP := preload("res://art/map03/07_bamboo_plants/tropical_fern_lg.png")
const TEX_FLOWER_SHRUB := preload("res://art/map03/07_bamboo_plants/flowering_shrub.png")

# 08 Wild Undergrowth & Pixel-Art Wildflowers (pass-through ground flora)
const TEX_WILDFLOWER_WHITE := preload("res://art/map03/08_undergrowth/wildflower_white.png")
const TEX_WILDFLOWER_YELLOW := preload("res://art/map03/08_undergrowth/wildflower_yellow.png")
const TEX_WILDFLOWER_PINK := preload("res://art/map03/08_undergrowth/wildflower_pink.png")
const TEX_WILDFLOWER_HIBISCUS := preload("res://art/map03/08_undergrowth/wildflower_hibiscus.png")
const TEX_WILDFLOWER_PURPLE := preload("res://art/map03/08_undergrowth/wildflower_purple.png")
const TEX_FERN_WIDE := preload("res://art/map03/08_undergrowth/tropical_fern_wide.png")
const TEX_WILD_GRASS_1 := preload("res://art/map03/08_undergrowth/wild_grass_1.png")
const TEX_WILD_GRASS_GOLD := preload("res://art/map03/08_undergrowth/wild_grass_golden.png")
const TEX_WILD_FERN := preload("res://art/map03/08_undergrowth/wild_fern_1.png")
const TEX_FIDDLEHEAD := preload("res://art/map03/08_undergrowth/fiddlehead_fern.png")
const TEX_MOSS_MOUND := preload("res://art/map03/08_undergrowth/moss_mound.png")
const TEX_BERRY_BUSH := preload("res://art/map03/08_undergrowth/wild_berry_bush.png")
const TEX_WHITE_BUSH := preload("res://art/map03/08_undergrowth/wild_white_flower_bush.png")
const TEX_LAVENDER_BUSH := preload("res://art/map03/08_undergrowth/wild_lavender_bush.png")

# 09 Aquatic & Riverbank Vegetation
const TEX_DUCKWEED := preload("res://art/map03/09_aquatic/duckweed_patch.png")
const TEX_HYACINTH := preload("res://art/map03/09_aquatic/water_hyacinth.png")
const TEX_LOTUS_PINK := preload("res://art/map03/09_aquatic/lotus_pink.png")
const TEX_LOTUS_WHITE := preload("res://art/map03/09_aquatic/lotus_white.png")
const TEX_LOTUS_YELLOW := preload("res://art/map03/09_aquatic/lotus_yellow.png")
const TEX_CATTAILS := preload("res://art/map03/09_aquatic/cattails_tall.png")
const TEX_PAMPAS := preload("res://art/map03/09_aquatic/pampas_reeds.png")
const TEX_SEDGE_LEAN := preload("res://art/map03/09_aquatic/river_sedge_lean.png")
const TEX_SEDGE_LOW := preload("res://art/map03/09_aquatic/river_sedge_low.png")

# 10 Rocks & Boulders
const TEX_BOULDER_XL := preload("res://art/map03/10_rocks/boulder_mossy_xl.png")
const TEX_BOULDER_LG := preload("res://art/map03/10_rocks/boulder_mossy_lg.png")
const TEX_BOULDER_MD := preload("res://art/map03/10_rocks/boulder_mossy_md.png")
const TEX_BOULDER_SM := preload("res://art/map03/10_rocks/boulder_mossy_sm.png")
const TEX_WET_ROCK_1 := preload("res://art/map03/10_rocks/river_rock_wet_1.png")
const TEX_WET_ROCK_2 := preload("res://art/map03/10_rocks/river_rock_wet_2.png")
const TEX_SUB_ROCK_1 := preload("res://art/map03/10_rocks/river_rock_submerged_1.png")
const TEX_SUB_ROCK_2 := preload("res://art/map03/10_rocks/river_rock_submerged_2.png")
const TEX_ROCK_LEDGE := preload("res://art/map03/10_rocks/rock_ledge_1.png")
const TEX_PEBBLE_1 := preload("res://art/map03/10_rocks/pebble_cluster_1.png")
const TEX_PEBBLE_2 := preload("res://art/map03/10_rocks/pebble_cluster_2.png")

# 11 Forest Props
const TEX_LOG_HOLLOW := preload("res://art/map03/11_props/fallen_log_hollow.png")
const TEX_LOG_MOSSY := preload("res://art/map03/11_props/fallen_log_mossy.png")
const TEX_LOG_BAMBOO := preload("res://art/map03/11_props/fallen_log_bamboo.png")
const TEX_STUMP_FLAT := preload("res://art/map03/11_props/stump_flat.png")
const TEX_STUMP_MUSH := preload("res://art/map03/11_props/stump_mushroom.png")
const TEX_STUMP_ROOTS := preload("res://art/map03/11_props/stump_roots.png")
const TEX_MUSHROOMS := preload("res://art/map03/11_props/mushrooms_cluster.png")
const TEX_COCONUT := preload("res://art/map03/11_props/fallen_coconut.png")
const TEX_PALM_FROND := preload("res://art/map03/11_props/palm_frond_fallen.png")
const TEX_TWIGS := preload("res://art/map03/11_props/twigs_litter.png")

# 12 Survey Markers & 13 Signage
const TEX_MARKER_IDLE := preload("res://art/map03/12_survey_markers/survey_marker_idle.png")
const TEX_MARKER_INSPECTED := preload("res://art/map03/12_survey_markers/survey_marker_inspected.png")
const TEX_SIGN_WEST := preload("res://art/map03/13_signage/gate_west_village.png")
const TEX_SIGN_NE := preload("res://art/map03/13_signage/gate_ne_newdawn.png")

# 14 Environmental Wildlife Animations
const FRAMES_BUTTERFLY: Array[Texture2D] = [
	preload("res://art/map03/14_animations_story/butterfly_0.png"),
	preload("res://art/map03/14_animations_story/butterfly_1.png"),
	preload("res://art/map03/14_animations_story/butterfly_2.png"),
	preload("res://art/map03/14_animations_story/butterfly_3.png"),
	preload("res://art/map03/14_animations_story/butterfly_4.png"),
]
const FRAMES_DRAGONFLY: Array[Texture2D] = [
	preload("res://art/map03/14_animations_story/dragonfly_0.png"),
	preload("res://art/map03/14_animations_story/dragonfly_1.png"),
	preload("res://art/map03/14_animations_story/dragonfly_2.png"),
	preload("res://art/map03/14_animations_story/dragonfly_3.png"),
]
const FRAMES_BIRD: Array[Texture2D] = [
	preload("res://art/map03/14_animations_story/bird_0.png"),
	preload("res://art/map03/14_animations_story/bird_1.png"),
	preload("res://art/map03/14_animations_story/bird_2.png"),
	preload("res://art/map03/14_animations_story/bird_3.png"),
	preload("res://art/map03/14_animations_story/bird_4.png"),
]

# Pixel-measured trunk & rock base collision profiles (unscaled tex coords relative to horizontal center & ground base)
# Format: "filename.png": [cx_off_px, col_w_px, col_h_px]
const TRUNK_COLLIDER_PROFILES: Dictionary = {
	# Coconut Palms (cx_off accounts for leaning curved palm stems!)
	"palm_coco_tall.png":        [-0.5, 28.0, 14.0],
	"palm_slim_tall.png":        [-8.5, 26.0, 14.0],
	"palm_curve_l.png":          [-42.0, 28.0, 14.0],
	"palm_curve_r.png":          [37.0, 28.0, 14.0],
	"palm_full_crown.png":       [1.5, 28.0, 14.0],
	"palm_coco_med.png":         [-7.0, 26.0, 14.0],
	"palm_hero_xl.png":          [-11.5, 30.0, 14.0],
	"palm_young.png":            [-3.0, 22.0, 12.0],
	# Broadleaf Trees (tight trunk & root core ONLY — leaves remain walk-behind pass-through!)
	"tree_giant_xl.png":         [0.5, 44.0, 16.0],
	"tree_umbrella_wide.png":    [-9.5, 42.0, 16.0],
	"tree_ancient_banyan.png":   [-5.0, 52.0, 18.0],
	"tree_tall_woodland.png":    [4.5, 34.0, 16.0],
	"tree_spreading_canopy.png": [3.0, 32.0, 16.0],
	"tree_dense_round.png":      [-1.5, 28.0, 14.0],
	"tree_tall_tiered.png":      [1.5, 26.0, 14.0],
	"tree_leaning_l.png":        [46.5, 32.0, 14.0],
	"tree_leaning_r.png":        [-33.5, 32.0, 14.0],
	"tree_multi_trunk.png":      [4.0, 36.0, 14.0],
	"tree_med.png":              [0.5, 34.0, 16.0],
	"tree_young.png":            [3.5, 24.0, 14.0],
	# Woodland Groves (base strip spans clump roots cleanly)
	"grove_triple_wide.png":     [3.5, 220.0, 18.0],
	"grove_twin_canopy.png":     [4.0, 136.0, 18.0],
	"grove_banyan_tall.png":     [-1.0, 96.0, 16.0],
	"grove_palms_combo.png":     [-4.0, 126.0, 18.0],
	"grove_curving_river.png":   [0.5, 128.0, 18.0],
	# Bamboo Clumps (ground root strip ONLY — zero sky-high blocking box!)
	"bamboo_grove_wide1.png":    [-5.5, 152.0, 14.0],
	"bamboo_grove_wide2.png":    [-5.0, 132.0, 14.0],
	"bamboo_clump_tall.png":     [-3.0, 56.0, 14.0],
	"bamboo_grove_lean_r.png":   [-33.5, 86.0, 14.0],
	"bamboo_stalk_lean_l.png":   [5.5, 22.0, 12.0],
	# Solid Bananas & Large Shrubs
	"banana_clump.png":          [4.0, 110.0, 14.0],
	"banana_fruiting.png":       [6.5, 32.0, 14.0],
	"banana_large.png":          [-6.0, 34.0, 14.0],
	"forest_bush_xl.png":        [-2.5, 84.0, 16.0],
	# Boulders & Stumps
	"boulder_mossy_xl.png":      [-1.5, 96.0, 22.0],
	"boulder_mossy_lg.png":      [6.5, 78.0, 22.0],
	"boulder_mossy_md.png":      [-1.5, 68.0, 18.0],
	"boulder_mossy_sm.png":      [0.5, 38.0, 14.0],
	"stump_flat.png":            [0.0, 46.0, 16.0],
	"stump_mushroom.png":        [0.0, 48.0, 16.0],
	"stump_roots.png":           [0.0, 56.0, 16.0],
	"fallen_log_hollow.png":     [0.0, 96.0, 18.0],
	"fallen_log_mossy.png":      [0.0, 96.0, 18.0],
}

@export_tool_button("Rebuild / Reset Layout from Code", "Reload") var refresh_preview_action := _rebuild_from_editor

var _lyr_terrain: Node2D
var _lyr_outer_forest: Node2D
var _lyr_river_rapids: Node2D
var _lyr_bridge_trails: Node2D
var _lyr_landmarks: Node2D
var _lyr_rocks: Node2D
var _lyr_bamboo_trees: Node2D
var _lyr_undergrowth: Node2D
var _lyr_exit_canopy: Node2D
var _lyr_colliders: Node2D
var _lyr_vfx: Node2D

var _collider_body: StaticBody2D
var _survey_markers: Array[Sprite2D] = []
var _wildlife_agents: Array[Dictionary] = []
var _wind_pool: Array[ShaderMaterial] = []
var _pending_base_colliders: Array[Dictionary] = []


func _ready() -> void:
	if has_node("01_Terrain"):
		_bind_existing_nodes()
		return
	_build_all()


func _rebuild_from_editor() -> void:
	_build_all()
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
	_lyr_terrain = get_node_or_null("01_Terrain") as Node2D
	_lyr_outer_forest = get_node_or_null("02_OuterForest") as Node2D
	_lyr_river_rapids = get_node_or_null("03_RiverAndRapids") as Node2D
	_lyr_bridge_trails = get_node_or_null("04_BridgeAndTrailProps") as Node2D
	_lyr_landmarks = get_node_or_null("05_SurveyLandmarks") as Node2D
	_lyr_rocks = get_node_or_null("06_RocksAndFormations") as Node2D
	_lyr_bamboo_trees = get_node_or_null("07_BambooAndTrees") as Node2D
	_lyr_undergrowth = get_node_or_null("08_WildUndergrowth") as Node2D
	_lyr_exit_canopy = get_node_or_null("09_ExitCanopyOverhead") as Node2D
	_lyr_colliders = get_node_or_null("10_Colliders") as Node2D
	_lyr_vfx = get_node_or_null("11_AmbientVFX") as Node2D
	_collider_body = find_child("Map03SolidBodies", true, false) as StaticBody2D

	_survey_markers.clear()
	for m_name: String in ["SurveyMarker_1", "SurveyMarker_2", "SurveyMarker_3"]:
		var sp := find_child(m_name, true, false) as Sprite2D
		if sp:
			_survey_markers.append(sp)

	if _lyr_river_rapids:
		for ch: Node in _lyr_river_rapids.get_children():
			if ch is AnimatedSprite2D:
				(ch as AnimatedSprite2D).play("loop")

	_wildlife_agents.clear()
	var specs: Array[Dictionary] = [
		{"kind": "butterfly", "rad": Vector2(46, 22), "sp": 1.1},
		{"kind": "butterfly", "rad": Vector2(38, 20), "sp": 1.3},
		{"kind": "butterfly", "rad": Vector2(44, 24), "sp": 1.2},
		{"kind": "dragonfly", "rad": Vector2(34, 28), "sp": 1.8},
		{"kind": "dragonfly", "rad": Vector2(48, 24), "sp": 1.9},
		{"kind": "bird",      "rad": Vector2(0, 0),   "sp": 1.0},
	]
	for i in range(specs.size()):
		var anim := find_child("Wildlife_%d" % i, true, false) as AnimatedSprite2D
		if anim:
			anim.play("loop")
			var s: Dictionary = specs[i]
			_wildlife_agents.append({
				"kind": str(s["kind"]),
				"node": anim,
				"origin": anim.position,
				"radius": s["rad"] as Vector2,
				"speed": float(s["sp"]),
				"y_freq": 1.65,
				"phase": float(i) * 1.15,
				"t": float(i) * 0.8,
			})


func _rebuild_preview() -> void:
	_rebuild_from_editor()


func _clear_generated_children() -> void:
	for child: Node in get_children():
		remove_child(child)
		child.free()
	_survey_markers.clear()
	_wildlife_agents.clear()
	_wind_pool.clear()
	_pending_base_colliders.clear()
	_collider_body = null


func _make_layer(node_name: String, y_sorted: bool = false) -> Node2D:
	var n := Node2D.new()
	n.name = node_name
	n.z_index = 0
	n.y_sort_enabled = y_sorted
	add_child(n)
	return n


func _build_all() -> void:
	_clear_generated_children()
	y_sort_enabled = true

	_lyr_terrain = _make_layer("01_Terrain", false)
	_lyr_outer_forest = _make_layer("02_OuterForest", true)
	_lyr_river_rapids = _make_layer("03_RiverAndRapids", false)
	_lyr_bridge_trails = _make_layer("04_BridgeAndTrailProps", true)
	_lyr_landmarks = _make_layer("05_SurveyLandmarks", true)
	_lyr_rocks = _make_layer("06_RocksAndFormations", true)
	_lyr_bamboo_trees = _make_layer("07_BambooAndTrees", true)
	_lyr_undergrowth = _make_layer("08_WildUndergrowth", true)
	_lyr_exit_canopy = _make_layer("09_ExitCanopyOverhead", false)
	_lyr_colliders = _make_layer("10_Colliders", false)
	_lyr_vfx = _make_layer("11_AmbientVFX", false)

	_spawn_terrain_and_river()
	_spawn_outer_forest()
	_spawn_river_animations()
	_spawn_wooden_bridge_and_props()
	_spawn_survey_landmarks()
	_spawn_rocks_and_formations()
	_spawn_bamboo_palms_and_trees()
	_spawn_wild_undergrowth()
	_spawn_exit_canopies()
	_spawn_colliders()
	_spawn_ambient_vfx()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for item: Dictionary in _wildlife_agents:
		var sp := item["node"] as AnimatedSprite2D
		if not sp or not is_instance_valid(sp):
			continue
		var t: float = float(item["t"]) + delta * float(item["speed"])
		item["t"] = t
		var origin: Vector2 = item["origin"] as Vector2
		var radius: Vector2 = item["radius"] as Vector2
		var dx := sin(t) * radius.x
		var dy := sin(t * float(item["y_freq"]) + float(item["phase"])) * radius.y
		var next_pos := origin + Vector2(dx, dy)
		if item["kind"] == "bird":
			# Base bird_0..4 frames face LEFT; moving +X requires flip_h = true so beak leads forward!
			var gx := fmod(origin.x + t * 55.0, 1740.0) - 100.0
			next_pos = Vector2(gx, origin.y + sin(t * 1.4) * 18.0)
			sp.flip_h = true
		else:
			sp.flip_h = cos(t) < 0.0
		sp.position = next_pos


func set_marker_inspected(marker_num: int, inspected: bool) -> void:
	var idx := marker_num - 1
	if idx < 0 or idx >= _survey_markers.size():
		return
	var sp := _survey_markers[idx]
	if not sp or not is_instance_valid(sp):
		return
	sp.texture = TEX_MARKER_INSPECTED if inspected else TEX_MARKER_IDLE
	sp.modulate = Color(1.04, 1.06, 0.98) if inspected else Color.WHITE


func _make_wind_material(speed: float, strength: float, phase: float, anchor_y: float = 0.86, breath: float = 0.25) -> ShaderMaterial:
	if _wind_pool.is_empty():
		for i in range(6):
			var mat := ShaderMaterial.new()
			mat.shader = WIND_SHADER
			mat.set_shader_parameter("wind_speed", 1.35 + float(i % 3) * 0.14)
			mat.set_shader_parameter("wind_strength_px", 1.15)
			mat.set_shader_parameter("phase_offset", float(i) * 1.05)
			mat.set_shader_parameter("root_anchor_uv_y", anchor_y)
			mat.set_shader_parameter("vertical_breath_px", breath)
			_wind_pool.append(mat)
	return _wind_pool[int(absf(phase * 2.0)) % _wind_pool.size()]


func _add_prop(node_name: String, tex: Texture2D, pos: Vector2, offset: Vector2, sc: float, sway: bool, phase: float = 0.0, parent_node: Node = null, z_ord: int = 0) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.offset = offset
	sp.scale = Vector2(sc, sc)
	sp.z_index = z_ord
	if sway:
		sp.material = _make_wind_material(1.55, 1.15, phase, 0.86, 0.25)
	var target: Node = parent_node if parent_node != null else self
	target.add_child(sp)
	return sp


func _register_profile_collider(node_name: String, tex: Texture2D, pos: Vector2, sc: float, flip_h: bool = false) -> void:
	if not tex:
		return
	var fname := tex.resource_path.get_file()
	if not TRUNK_COLLIDER_PROFILES.has(fname):
		return
	var prof: Array = TRUNK_COLLIDER_PROFILES[fname] as Array
	var cx_off := float(prof[0]) * (-1.0 if flip_h else 1.0)
	var col_w := maxf(14.0, float(prof[1]) * sc)
	var col_h := clampf(float(prof[2]) * clampf(sc, 0.78, 1.05), 12.0, 22.0)
	# Root bottom of sprite sits near pos.y (with -0.45*h offset), so collider center aligns strictly at ground roots
	var cpos := Vector2(pos.x + cx_off * sc, pos.y - col_h * 0.45)
	_pending_base_colliders.append({
		"name": "Col_" + node_name,
		"pos": cpos,
		"size": Vector2(col_w, col_h),
	})


func _add_solid_nature(node_name: String, tex: Texture2D, pos: Vector2, sc: float, sway: bool, phase: float, parent_node: Node, flip_h: bool = false, solid: bool = true) -> Sprite2D:
	var off_y := -tex.get_height() * 0.45
	var sp := _add_prop(node_name, tex, pos, Vector2(0, off_y), sc, sway, phase, parent_node)
	sp.flip_h = flip_h
	if solid:
		_register_profile_collider(node_name, tex, pos, sc, flip_h)
	return sp


func _add_anim_sprite(node_name: String, frames: Array[Texture2D], pos: Vector2, fps: float, sc: float, parent_node: Node, z_ord: int = 0, centered_y_off: float = 0.0) -> AnimatedSprite2D:
	var sf := SpriteFrames.new()
	sf.add_animation("loop")
	sf.set_animation_speed("loop", fps)
	sf.set_animation_loop("loop", true)
	for tex: Texture2D in frames:
		sf.add_frame("loop", tex)
	var anim := AnimatedSprite2D.new()
	anim.name = node_name
	anim.sprite_frames = sf
	anim.animation = &"loop"
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.position = pos
	anim.offset = Vector2(0.0, centered_y_off)
	anim.scale = Vector2(sc, sc)
	anim.z_index = z_ord
	anim.play("loop")
	parent_node.add_child(anim)
	return anim


func _spawn_terrain_and_river() -> void:
	var canopy_bg := Sprite2D.new()
	canopy_bg.name = "OuterCanopyBackdrop"
	canopy_bg.texture = TEX_OUTER_CANOPY
	canopy_bg.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	canopy_bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	canopy_bg.region_enabled = true
	canopy_bg.region_rect = Rect2(0, 0, 2240, 1560)
	canopy_bg.position = Vector2(768, 512)
	canopy_bg.modulate = Color("#204019")
	canopy_bg.z_index = -15
	_lyr_terrain.add_child(canopy_bg)

	var foundation := Sprite2D.new()
	foundation.name = "TerrainFoundation"
	foundation.texture = TEX_TERRAIN_FOUNDATION
	foundation.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	foundation.position = Vector2(768, 512)
	foundation.scale = Vector2.ONE
	foundation.z_index = -10
	_lyr_terrain.add_child(foundation)

	var river_overlay := Sprite2D.new()
	river_overlay.name = "RiverWaterOverlay"
	river_overlay.texture = TEX_RIVER_OVERLAY
	river_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	river_overlay.position = Vector2(768, 512)
	river_overlay.scale = Vector2.ONE
	river_overlay.z_index = -9
	_lyr_terrain.add_child(river_overlay)

	# Subtle sunlit clearing patches & trail surface scatter details (z=-8)
	var ground_accents: Array[Dictionary] = [
		{"tex": TEX_CLEAR_GRASS_LG, "pos": Vector2(315, 808),  "sc": 0.74, "a": 0.44},
		{"tex": TEX_CLEAR_GRASS_MD, "pos": Vector2(598, 166),  "sc": 0.68, "a": 0.38},
		{"tex": TEX_CLEAR_DIRT_MD,  "pos": Vector2(1218, 442), "sc": 0.65, "a": 0.40},
		{"tex": TEX_CLEAR_DIRT_LG,  "pos": Vector2(354, 718),  "sc": 0.56, "a": 0.28},
		{"tex": TEX_MEADOW_2,       "pos": Vector2(280, 678),  "sc": 0.72, "a": 0.52},
		{"tex": TEX_MEADOW_1,       "pos": Vector2(842, 650),  "sc": 0.72, "a": 0.48},
		{"tex": TEX_MEADOW_3,       "pos": Vector2(1148, 368), "sc": 0.68, "a": 0.42},
		{"tex": TEX_TRAIL_PEBBLES_1,"pos": Vector2(120, 594),  "sc": 0.64, "a": 0.78},
		{"tex": TEX_TRAIL_PEBBLES_2,"pos": Vector2(455, 592),  "sc": 0.60, "a": 0.78},
		{"tex": TEX_TRAIL_LEAVES,   "pos": Vector2(860, 590),  "sc": 0.62, "a": 0.80},
		{"tex": TEX_TRAIL_ROOT_1,   "pos": Vector2(1070, 392), "sc": 0.58, "a": 0.78},
		{"tex": TEX_TRAIL_ROOT_2,   "pos": Vector2(540, 336),  "sc": 0.58, "a": 0.78},
		{"tex": TEX_TRAIL_MUD,      "pos": Vector2(354, 712),  "sc": 0.58, "a": 0.68},
		{"tex": TEX_TRAIL_FLW_1,    "pos": Vector2(246, 558),  "sc": 0.64, "a": 0.92},
		{"tex": TEX_TRAIL_FLW_2,    "pos": Vector2(1292, 232), "sc": 0.64, "a": 0.92},
		{"tex": TEX_TRAIL_DAISY,    "pos": Vector2(490, 556),  "sc": 0.66, "a": 0.92},
		{"tex": TEX_TRAIL_BLOSSOM,  "pos": Vector2(812, 622),  "sc": 0.66, "a": 0.92},
		{"tex": TEX_TRAIL_DAISY,    "pos": Vector2(968, 536),  "sc": 0.64, "a": 0.92},
		{"tex": TEX_TRAIL_BLOSSOM,  "pos": Vector2(598, 294),  "sc": 0.64, "a": 0.92},
		{"tex": TEX_TRAIL_DAISY,    "pos": Vector2(1170, 292), "sc": 0.64, "a": 0.92},
		{"tex": TEX_TRAIL_BLOSSOM,  "pos": Vector2(314, 754),  "sc": 0.66, "a": 0.92},
		{"tex": TEX_TRAIL_GRASS_1,  "pos": Vector2(1096, 514), "sc": 0.60, "a": 0.88},
		{"tex": TEX_TRAIL_GRASS_2,  "pos": Vector2(582, 240),  "sc": 0.60, "a": 0.88},
	]
	for i in range(ground_accents.size()):
		var g: Dictionary = ground_accents[i]
		var sp := _add_prop("TerrainDetail_%d" % i, g["tex"] as Texture2D, g["pos"] as Vector2, Vector2.ZERO, float(g["sc"]), false, 0.0, _lyr_terrain, -8)
		sp.modulate.a = float(g["a"])


func _spawn_outer_forest() -> void:
	# Fairly scaled dense woodland rims & outer canopies sealing all 4 borders cleanly (openings at West Exit & NE Exit)
	var rim_strips: Array[Dictionary] = [
		{"tex": TEX_FOREST_CORNER_NW,  "pos": Vector2(74, 78),   "sc": 1.08},
		{"tex": TEX_FOREST_GROVE_M2,   "pos": Vector2(158, 62),  "sc": 1.02},
		{"tex": TEX_FOREST_GROVE_WIDE, "pos": Vector2(285, 66),  "sc": 1.04},
		{"tex": TEX_FOREST_GROVE_M1,   "pos": Vector2(465, 62),  "sc": 1.02},
		{"tex": TEX_FOREST_GROVE_M2,   "pos": Vector2(650, 58),  "sc": 1.02},
		{"tex": TEX_FOREST_GROVE_WIDE, "pos": Vector2(855, 62),  "sc": 1.04},
		{"tex": TEX_FOREST_GROVE_M2,   "pos": Vector2(1020, 62), "sc": 1.02},
		{"tex": TEX_FOREST_GROVE_M1,   "pos": Vector2(1145, 58), "sc": 1.00},
		{"tex": TEX_FOREST_CORNER_NE,  "pos": Vector2(1424, 78), "sc": 1.08},
		{"tex": TEX_TREE_BANYAN,       "pos": Vector2(1388, 64), "sc": 0.88},
		{"tex": TEX_FOREST_GROVE_WIDE, "pos": Vector2(145, 996), "sc": 1.04},
		{"tex": TEX_FOREST_GROVE_M2,   "pos": Vector2(368, 1002),"sc": 1.02},
		{"tex": TEX_FOREST_GROVE_WIDE, "pos": Vector2(582, 998), "sc": 1.04},
		{"tex": TEX_FOREST_GROVE_M1,   "pos": Vector2(788, 994), "sc": 1.02},
		{"tex": TEX_FOREST_GROVE_M2,   "pos": Vector2(952, 992), "sc": 1.00},
		{"tex": TEX_FOREST_GROVE_WIDE, "pos": Vector2(1365, 990),"sc": 1.04},
		{"tex": TEX_FOREST_STRIP_V1,   "pos": Vector2(46, 222),  "sc": 1.02},
		{"tex": TEX_FOREST_STRIP_V2,   "pos": Vector2(44, 412),  "sc": 1.02},
		{"tex": TEX_CANOPY_ARCH_L,     "pos": Vector2(72, 498),  "sc": 0.98},
		{"tex": TEX_CANOPY_ARCH_R,     "pos": Vector2(76, 720),  "sc": 0.98},
		{"tex": TEX_FOREST_STRIP_V1,   "pos": Vector2(44, 875),  "sc": 1.02},
		{"tex": TEX_FOREST_STRIP_V2,   "pos": Vector2(1484, 215),"sc": 1.04},
		{"tex": TEX_FOREST_STRIP_V1,   "pos": Vector2(1488, 415),"sc": 1.04},
		{"tex": TEX_FOREST_STRIP_V2,   "pos": Vector2(1486, 615),"sc": 1.04},
		{"tex": TEX_FOREST_STRIP_V1,   "pos": Vector2(1480, 825),"sc": 1.04},
	]
	for i in range(rim_strips.size()):
		var item: Dictionary = rim_strips[i]
		var tex: Texture2D = item["tex"] as Texture2D
		_add_prop("OuterForest_%d" % i, tex, item["pos"] as Vector2, Vector2(0, -tex.get_height() * 0.42), float(item["sc"]), true, float(i) * 0.43, _lyr_outer_forest)

	# Rich multi-species perimeter canopy framing around dark edges (all outside Perimeter_* colliders)
	var extra_rim_trees: Array[Dictionary] = [
		{"tex": TEX_TREE_UMBRELLA, "pos": Vector2(126, 126),  "sc": 0.88},
		{"tex": TEX_TREE_WOODLAND, "pos": Vector2(44, 305),   "sc": 0.88},
		{"tex": TEX_GROVE_TWIN,    "pos": Vector2(72, 106),   "sc": 0.88},
		{"tex": TEX_BUSH_XL,       "pos": Vector2(96, 488),   "sc": 0.78},
		{"tex": TEX_BUSH_XL,       "pos": Vector2(92, 686),   "sc": 0.78},
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(82, 882),   "sc": 0.88},
		{"tex": TEX_TREE_WOODLAND, "pos": Vector2(1440, 325), "sc": 0.88},
		{"tex": TEX_TREE_UMBRELLA, "pos": Vector2(1432, 520), "sc": 0.88},
		{"tex": TEX_TREE_SPREAD,   "pos": Vector2(1436, 725), "sc": 0.88},
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(1386, 924), "sc": 0.88},
		{"tex": TEX_TREE_WOODLAND, "pos": Vector2(925, 92),   "sc": 0.86},
		{"tex": TEX_TREE_GIANT,    "pos": Vector2(1145, 95),  "sc": 0.86},
		{"tex": TEX_GROVE_PALMS,   "pos": Vector2(1430, 148), "sc": 0.86},
		{"tex": TEX_GROVE_RIVER,   "pos": Vector2(692, 102),  "sc": 0.86},
		{"tex": TEX_PALM_YOUNG,    "pos": Vector2(1272, 956), "sc": 0.68},
	]
	for i in range(extra_rim_trees.size()):
		var t: Dictionary = extra_rim_trees[i]
		var tex: Texture2D = t["tex"] as Texture2D
		_add_prop("OuterTree_%d" % i, tex, t["pos"] as Vector2, Vector2(0, -tex.get_height() * 0.44), float(t["sc"]), true, float(i) * 0.61, _lyr_outer_forest)


func _spawn_river_animations() -> void:
	var river_anims: Array[Dictionary] = [
		{"frames": FRAMES_CURRENT_RIPPLE, "pos": Vector2(392, 376), "sc": 0.56, "fps": 6.0},
		{"frames": FRAMES_DIAG_RAPIDS,    "pos": Vector2(485, 424), "sc": 0.76, "fps": 8.0},
		{"frames": FRAMES_CURRENT_RIPPLE, "pos": Vector2(548, 474), "sc": 0.54, "fps": 6.5},
		{"frames": FRAMES_ROCK_SPLASH,    "pos": Vector2(582, 530), "sc": 0.66, "fps": 7.5},
		{"frames": FRAMES_CURRENT_RIPPLE, "pos": Vector2(648, 668), "sc": 0.56, "fps": 6.5},
		{"frames": FRAMES_ROCK_SPLASH,    "pos": Vector2(592, 718), "sc": 0.68, "fps": 7.5},
		{"frames": FRAMES_EDDY,           "pos": Vector2(724, 782), "sc": 0.72, "fps": 7.0},
		{"frames": FRAMES_RAPIDS_FOAM,    "pos": Vector2(855, 815), "sc": 0.66, "fps": 8.0},
		{"frames": FRAMES_DIAG_RAPIDS,    "pos": Vector2(978, 862), "sc": 0.80, "fps": 8.5},
		{"frames": FRAMES_WF_DIAG,        "pos": Vector2(1072, 922),"sc": 0.92, "fps": 9.0},
		{"frames": FRAMES_WF_FRONT,       "pos": Vector2(1118, 956),"sc": 0.66, "fps": 8.5},
		{"frames": FRAMES_RAPIDS_FOAM,    "pos": Vector2(1152, 984),"sc": 0.62, "fps": 8.5},
	]
	for i in range(river_anims.size()):
		var w: Dictionary = river_anims[i]
		_add_anim_sprite("RiverAnim_%d" % i, w["frames"] as Array[Texture2D], w["pos"] as Vector2, float(w["fps"]), float(w["sc"]), _lyr_river_rapids, -7)

	# Natural foam ripples, splash pools & wet riverbank stones (zero square tile edges!)
	var floaters: Array[Dictionary] = [
		{"tex": TEX_LOTUS_PINK,   "pos": Vector2(362, 392), "sc": 0.44},
		{"tex": TEX_DUCKWEED,     "pos": Vector2(448, 384), "sc": 0.50},
		{"tex": TEX_LOTUS_WHITE,  "pos": Vector2(525, 496), "sc": 0.42},
		{"tex": TEX_HYACINTH,     "pos": Vector2(560, 742), "sc": 0.44},
		{"tex": TEX_LOTUS_YELLOW, "pos": Vector2(805, 825), "sc": 0.44},
		{"tex": TEX_LOTUS_PINK,   "pos": Vector2(1008, 898),"sc": 0.42},
		{"tex": TEX_LOTUS_WHITE,  "pos": Vector2(658, 706), "sc": 0.40},
		{"tex": TEX_DUCKWEED,     "pos": Vector2(898, 845), "sc": 0.48},
	]
	for i in range(floaters.size()):
		var fl: Dictionary = floaters[i]
		_add_prop("WaterFlora_%d" % i, fl["tex"] as Texture2D, fl["pos"] as Vector2, Vector2.ZERO, float(fl["sc"]), true, float(i) * 0.9, _lyr_river_rapids, -6)


func _spawn_wooden_bridge_and_props() -> void:
	# 1. Landmark 2 — Wooden Bridge centered at (640, 608), spanning x=562..718
	_add_prop("BridgeThreshold_W", TEX_BRIDGE_TH_L, Vector2(558, 610), Vector2.ZERO, 0.45, false, 0.0, _lyr_bridge_trails, -6)
	_add_prop("BridgeThreshold_E", TEX_BRIDGE_TH_R, Vector2(722, 610), Vector2.ZERO, 0.45, false, 0.0, _lyr_bridge_trails, -6)
	_add_prop("BridgePier_W", TEX_BRIDGE_PIER, Vector2(604, 648), Vector2.ZERO, 0.28, false, 0.0, _lyr_bridge_trails, -5)
	_add_prop("BridgePier_E", TEX_BRIDGE_PIER, Vector2(676, 648), Vector2.ZERO, 0.28, false, 0.0, _lyr_bridge_trails, -5)
	_add_prop("WoodenBridgeDeck", TEX_BRIDGE_DECK, Vector2(640, 614), Vector2.ZERO, 0.56, false, 0.0, _lyr_bridge_trails, -4)
	_add_prop("WoodenBridgeRail_North", TEX_BRIDGE_RAIL_ROUND, Vector2(640, 580), Vector2(0, -14), 0.56, false, 0.0, _lyr_bridge_trails, 0)
	_add_prop("WoodenBridgeRail_South", TEX_BRIDGE_RAIL_ROUND, Vector2(640, 634), Vector2(0, -16), 0.56, false, 0.0, _lyr_bridge_trails, 0)

	# 2. Fair-scaled Directional Exit Signs (0.36 -> ~75x67 px, proportional to trees & player!)
	_add_prop("Sign_WestVillage", TEX_SIGN_WEST, Vector2(150, 536), Vector2(0, -TEX_SIGN_WEST.get_height() * 0.46), 0.36, false, 0.0, _lyr_bridge_trails)
	_add_prop("Sign_NENewDawn", TEX_SIGN_NE, Vector2(1358, 98), Vector2(0, -TEX_SIGN_NE.get_height() * 0.46), 0.36, false, 0.0, _lyr_bridge_trails)

	# 3. Category 11 Forest Floor Logs, Stumps & Litter (logs & stumps register exact base colliders)
	var trail_props: Array[Dictionary] = [
		{"tex": TEX_LOG_HOLLOW,  "pos": Vector2(888, 502),  "sc": 0.44, "solid": true},
		{"tex": TEX_LOG_MOSSY,   "pos": Vector2(226, 738),  "sc": 0.44, "solid": true},
		{"tex": TEX_LOG_BAMBOO,  "pos": Vector2(460, 294),  "sc": 0.38, "solid": false},
		{"tex": TEX_STUMP_MUSH,  "pos": Vector2(476, 682),  "sc": 0.40, "solid": true},
		{"tex": TEX_STUMP_FLAT,  "pos": Vector2(1042, 466), "sc": 0.38, "solid": true},
		{"tex": TEX_STUMP_ROOTS, "pos": Vector2(860, 212),  "sc": 0.42, "solid": true},
		{"tex": TEX_MUSHROOMS,   "pos": Vector2(492, 692),  "sc": 0.40, "solid": false},
		{"tex": TEX_MUSHROOMS,   "pos": Vector2(864, 514),  "sc": 0.38, "solid": false},
		{"tex": TEX_COCONUT,     "pos": Vector2(136, 272),  "sc": 0.36, "solid": false},
		{"tex": TEX_PALM_FROND,  "pos": Vector2(692, 424),  "sc": 0.38, "solid": false},
		{"tex": TEX_TWIGS,       "pos": Vector2(1152, 238), "sc": 0.42, "solid": false},
	]
	for i in range(trail_props.size()):
		var p: Dictionary = trail_props[i]
		var tex: Texture2D = p["tex"] as Texture2D
		_add_solid_nature("ForestProp_%d" % i, tex, p["pos"] as Vector2, float(p["sc"]), false, 0.0, _lyr_bridge_trails, false, bool(p["solid"]))


func _spawn_survey_landmarks() -> void:
	var markers: Array[Dictionary] = [
		{"name": "SurveyMarker_1", "pos": Vector2(372, 836)},  # Landmark 4: Riverside Marker (SW Clearing)
		{"name": "SurveyMarker_2", "pos": Vector2(575, 162)},  # Landmark 5: Forest Trail Marker (NW Clearing)
		{"name": "SurveyMarker_3", "pos": Vector2(1224, 434)}, # Landmark 6: Distant Survey Marker (NE Clearing)
	]
	for m: Dictionary in markers:
		var sp := _add_prop(str(m["name"]), TEX_MARKER_IDLE, m["pos"] as Vector2, Vector2(0, -TEX_MARKER_IDLE.get_height() * 0.46), 0.34, false, 0.0, _lyr_landmarks)
		_survey_markers.append(sp)


func _spawn_rocks_and_formations() -> void:
	var rocks: Array[Dictionary] = [
		# NW Riverbank rocks & boulders
		{"tex": TEX_BOULDER_LG, "pos": Vector2(316, 396),  "sc": 0.62, "solid": true},
		{"tex": TEX_WET_ROCK_1, "pos": Vector2(374, 344),  "sc": 0.56, "solid": false},
		{"tex": TEX_WET_ROCK_2, "pos": Vector2(452, 404),  "sc": 0.54, "solid": false},
		{"tex": TEX_BOULDER_MD, "pos": Vector2(448, 382),  "sc": 0.56, "solid": true},
		{"tex": TEX_WET_ROCK_2, "pos": Vector2(476, 488),  "sc": 0.54, "solid": false},
		{"tex": TEX_BOULDER_SM, "pos": Vector2(526, 540),  "sc": 0.56, "solid": false},
		{"tex": TEX_SUB_ROCK_1, "pos": Vector2(420, 428),  "sc": 0.48, "solid": false},
		{"tex": TEX_WET_ROCK_1, "pos": Vector2(598, 538),  "sc": 0.52, "solid": false},
		# Mid riverbank rocks framing the Wooden Bridge approach
		{"tex": TEX_WET_ROCK_1, "pos": Vector2(544, 666),  "sc": 0.52, "solid": false},
		{"tex": TEX_WET_ROCK_2, "pos": Vector2(728, 668),  "sc": 0.52, "solid": false},
		{"tex": TEX_WET_ROCK_1, "pos": Vector2(618, 742),  "sc": 0.52, "solid": false},
		{"tex": TEX_SUB_ROCK_2, "pos": Vector2(882, 846),  "sc": 0.52, "solid": false},
		{"tex": TEX_BOULDER_MD, "pos": Vector2(512, 728),  "sc": 0.58, "solid": true},
		{"tex": TEX_BOULDER_LG, "pos": Vector2(740, 722),  "sc": 0.62, "solid": true},
		{"tex": TEX_SUB_ROCK_2, "pos": Vector2(674, 756),  "sc": 0.52, "solid": false},
		# SE Waterfall & Rapids mossy rock cliffs
		{"tex": TEX_ROCK_LEDGE, "pos": Vector2(968, 868),  "sc": 0.66, "solid": false},
		{"tex": TEX_BOULDER_XL, "pos": Vector2(1148, 876), "sc": 0.64, "solid": true},
		{"tex": TEX_BOULDER_MD, "pos": Vector2(1012, 898), "sc": 0.56, "solid": false},
		{"tex": TEX_BOULDER_LG, "pos": Vector2(982, 948),  "sc": 0.62, "solid": false},
		{"tex": TEX_BOULDER_MD, "pos": Vector2(1208, 954), "sc": 0.58, "solid": false},
		# Clearing & trailside mossy boulders (tight base colliders)
		{"tex": TEX_BOULDER_MD, "pos": Vector2(198, 692),  "sc": 0.56, "solid": true},
		{"tex": TEX_BOULDER_SM, "pos": Vector2(442, 756),  "sc": 0.56, "solid": true},
		{"tex": TEX_BOULDER_LG, "pos": Vector2(895, 250),  "sc": 0.64, "solid": true},
		{"tex": TEX_BOULDER_MD, "pos": Vector2(1288, 636), "sc": 0.56, "solid": true},
		{"tex": TEX_BOULDER_SM, "pos": Vector2(1092, 650), "sc": 0.54, "solid": true},
		{"tex": TEX_PEBBLE_1,   "pos": Vector2(318, 856),  "sc": 0.64, "solid": false},
		{"tex": TEX_PEBBLE_2,   "pos": Vector2(1182, 464), "sc": 0.64, "solid": false},
	]
	for i in range(rocks.size()):
		var r: Dictionary = rocks[i]
		var tex: Texture2D = r["tex"] as Texture2D
		_add_solid_nature("Rock_%d" % i, tex, r["pos"] as Vector2, float(r["sc"]), false, 0.0, _lyr_rocks, false, bool(r["solid"]))


func _spawn_bamboo_palms_and_trees() -> void:
	# 1. Iconic NW Bamboo Grove + East ridge bamboo (fairly scaled, slim stem-base colliders!)
	var bamboo_items: Array[Dictionary] = [
		{"tex": TEX_BAMBOO_WIDE1,  "pos": Vector2(325, 212), "sc": 0.90, "solid": true},
		{"tex": TEX_BAMBOO_WIDE2,  "pos": Vector2(215, 245), "sc": 0.88, "solid": true},
		{"tex": TEX_BAMBOO_CLUMP,  "pos": Vector2(405, 196), "sc": 0.84, "solid": true},
		{"tex": TEX_BAMBOO_LEAN_R, "pos": Vector2(422, 268), "sc": 0.84, "solid": true},
		{"tex": TEX_BAMBOO_CLUMP,  "pos": Vector2(262, 294), "sc": 0.84, "solid": true},
		{"tex": TEX_BAMBOO_LEAN_L, "pos": Vector2(174, 290), "sc": 0.80, "solid": true},
		{"tex": TEX_BAMBOO_SHOOTS, "pos": Vector2(368, 304), "sc": 0.72, "solid": false},
		{"tex": TEX_BAMBOO_CLUMP,  "pos": Vector2(1388, 365),"sc": 0.78, "solid": true},
	]
	for i in range(bamboo_items.size()):
		var b: Dictionary = bamboo_items[i]
		var tex: Texture2D = b["tex"] as Texture2D
		_add_solid_nature("Bamboo_%d" % i, tex, b["pos"] as Vector2, float(b["sc"]), true, float(i) * 0.5, _lyr_bamboo_trees, false, bool(b["solid"]))

	# 2. Fairly Scaled Coconut Palms (0.70..0.80 = 140..185px tall canopy hierarchy; accurate trunk colliders!)
	var palms: Array[Dictionary] = [
		{"tex": TEX_PALM_COCO_TALL, "pos": Vector2(118, 255),  "sc": 0.78, "solid": true},  # NW Hero Palm
		{"tex": TEX_PALM_HERO,      "pos": Vector2(688, 192),  "sc": 0.72, "solid": true},  # North-center Palm near Marker 2
		{"tex": TEX_PALM_FULL,      "pos": Vector2(722, 392),  "sc": 0.72, "solid": true},  # Mid-island Palm north of bridge
		{"tex": TEX_PALM_SLIM,      "pos": Vector2(855, 295),  "sc": 0.72, "solid": true},  # Central woodland tall palm
		{"tex": TEX_PALM_MED,       "pos": Vector2(1152, 742), "sc": 0.74, "solid": true},  # East riverbank mid palm
		{"tex": TEX_PALM_COCO_TALL, "pos": Vector2(1312, 755), "sc": 0.78, "solid": true},  # SE Riverside hero Coconut Palm
		{"tex": TEX_PALM_CURVE_L,   "pos": Vector2(1384, 512), "sc": 0.74, "solid": true},  # Far east leaning palm
		{"tex": TEX_PALM_YOUNG,     "pos": Vector2(915, 945),  "sc": 0.74, "solid": true},  # South bank young Palm
		{"tex": TEX_PALM_CURVE_R,   "pos": Vector2(560, 912),  "sc": 0.70, "solid": true},  # SW riverbend leaning Palm
	]
	for i in range(palms.size()):
		var pl: Dictionary = palms[i]
		var tex: Texture2D = pl["tex"] as Texture2D
		_add_solid_nature("Palm_%d" % i, tex, pl["pos"] as Vector2, float(pl["sc"]), true, float(i) * 0.72, _lyr_bamboo_trees, false, bool(pl["solid"]))

	# 3. Dense Multi-Species Broadleaf Trees inside walkable forest zones (1 tree = 1 tight trunk-base collider, dry ground ONLY!)
	var interior_trees: Array[Dictionary] = [
		# --- West Bank & NW Trail Side (north of West entrance, framing river headwaters) ---
		{"tex": TEX_TREE_UMBRELLA, "pos": Vector2(215, 442),  "sc": 0.92, "solid": true},
		{"tex": TEX_TREE_LEAN_R,   "pos": Vector2(362, 474),  "sc": 0.88, "solid": true},  # Branches arch toward upper river!
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(142, 376),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_MULTI,    "pos": Vector2(288, 362),  "sc": 0.86, "solid": true},
		{"tex": TEX_TREE_DENSE,    "pos": Vector2(465, 198),  "sc": 0.88, "solid": true},  # Left of Survey Marker 2 clearing

		# --- SW Riverside Clearing Framing (leaving sunlit clearing & path to Marker 1 wide open) ---
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(142, 745),  "sc": 0.92, "solid": true},
		{"tex": TEX_TREE_LEAN_L,   "pos": Vector2(182, 878),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_UMBRELLA, "pos": Vector2(246, 932),  "sc": 0.90, "solid": true},
		{"tex": TEX_TREE_SPREAD,   "pos": Vector2(486, 892),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_WOODLAND, "pos": Vector2(480, 772),  "sc": 0.86, "solid": true},
		{"tex": TEX_TREE_YOUNG,    "pos": Vector2(616, 916),  "sc": 0.86, "solid": true},  # Dry south bank below river curve

		# --- Lush Central Woodland Forest Island (between NW trail & NE public trail — crisp individual trees!) ---
		{"tex": TEX_TREE_UMBRELLA, "pos": Vector2(886, 368),  "sc": 0.92, "solid": true},
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(788, 344),  "sc": 0.90, "solid": true},
		{"tex": TEX_TREE_WOODLAND, "pos": Vector2(768, 226),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_SPREAD,   "pos": Vector2(1018, 224), "sc": 0.92, "solid": true},
		{"tex": TEX_TREE_TIERED,   "pos": Vector2(1112, 166), "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_MULTI,    "pos": Vector2(932, 210),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_DENSE,    "pos": Vector2(792, 476),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_LEAN_L,   "pos": Vector2(945, 456),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_YOUNG,    "pos": Vector2(986, 312),  "sc": 0.86, "solid": true},

		# --- North-East & Far-East Ridge Framing around NE Trail & Marker 3 ---
		{"tex": TEX_TREE_TIERED,   "pos": Vector2(1214, 178), "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_WOODLAND, "pos": Vector2(1378, 256), "sc": 0.90, "solid": true},
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(1364, 438), "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_DENSE,    "pos": Vector2(1114, 488), "sc": 0.86, "solid": true},
		{"tex": TEX_TREE_UMBRELLA, "pos": Vector2(1382, 608), "sc": 0.90, "solid": true},

		# --- East of Bridge & SE Riverbank Dry Ground Forest ---
		{"tex": TEX_TREE_LEAN_R,   "pos": Vector2(842, 692),  "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_SPREAD,   "pos": Vector2(968, 706),  "sc": 0.90, "solid": true},
		{"tex": TEX_TREE_MULTI,    "pos": Vector2(1176, 688), "sc": 0.90, "solid": true},
		{"tex": TEX_TREE_BANYAN,   "pos": Vector2(1254, 835), "sc": 0.90, "solid": true},
		{"tex": TEX_TREE_YOUNG,    "pos": Vector2(1378, 818), "sc": 0.88, "solid": true},
		{"tex": TEX_TREE_DENSE,    "pos": Vector2(786, 932),  "sc": 0.88, "solid": true},  # Dry south bank east of SW palm!

		# --- Tropical Bananas & XL Woodland Bushes (scaled harmoniously with trees) ---
		{"tex": TEX_BANANA_CLUMP,  "pos": Vector2(142, 398),  "sc": 0.56, "solid": true},
		{"tex": TEX_BANANA_FRUIT,  "pos": Vector2(895, 422),  "sc": 0.60, "solid": true},
		{"tex": TEX_BANANA_LG,     "pos": Vector2(1148, 568), "sc": 0.60, "solid": true},
		{"tex": TEX_BANANA_FRUIT,  "pos": Vector2(1248, 548), "sc": 0.58, "solid": true},
		{"tex": TEX_BANANA_YOUNG,  "pos": Vector2(564, 412),  "sc": 0.56, "solid": false},
		{"tex": TEX_BANANA_YOUNG,  "pos": Vector2(986, 616),  "sc": 0.56, "solid": false},
		{"tex": TEX_BUSH_XL,       "pos": Vector2(1042, 742), "sc": 0.64, "solid": true},
		{"tex": TEX_BUSH_XL,       "pos": Vector2(728, 792),  "sc": 0.60, "solid": false},
		{"tex": TEX_UNDERBRUSH,    "pos": Vector2(468, 496),  "sc": 0.62, "solid": false},
	]
	for i in range(interior_trees.size()):
		var it: Dictionary = interior_trees[i]
		var tex: Texture2D = it["tex"] as Texture2D
		_add_solid_nature("InteriorTree_%d" % i, tex, it["pos"] as Vector2, float(it["sc"]), true, float(i) * 0.53, _lyr_bamboo_trees, false, bool(it["solid"]))


func _spawn_wild_undergrowth() -> void:
	# Abundant crisp pixel-art wildflowers, ginger blossoms, ferns, & aquatic riverbank reeds (100% pass-through, ZERO colliders)
	var flora: Array[Dictionary] = [
		# --- Riverbank Aquatic Reeds, Cattails & Flowering Sedges ---
		{"tex": TEX_CATTAILS,   "pos": Vector2(332, 418),  "sc": 0.50},
		{"tex": TEX_PAMPAS,     "pos": Vector2(502, 420),  "sc": 0.48},
		{"tex": TEX_SEDGE_LEAN, "pos": Vector2(616, 498),  "sc": 0.48},
		{"tex": TEX_CATTAILS,   "pos": Vector2(548, 696),  "sc": 0.50},
		{"tex": TEX_SEDGE_LOW,  "pos": Vector2(688, 678),  "sc": 0.50},
		{"tex": TEX_PAMPAS,     "pos": Vector2(738, 746),  "sc": 0.48},
		{"tex": TEX_CATTAILS,   "pos": Vector2(920, 868),  "sc": 0.50},
		{"tex": TEX_SEDGE_LEAN, "pos": Vector2(1078, 862), "sc": 0.48},
		{"tex": TEX_SEDGE_LOW,  "pos": Vector2(1022, 956), "sc": 0.50},
		{"tex": TEX_CATTAILS,   "pos": Vector2(422, 444),  "sc": 0.48},
		{"tex": TEX_SEDGE_LOW,  "pos": Vector2(832, 848),  "sc": 0.48},

		# --- SW Riverside Clearing & Landmark 1 Floral Clusters ---
		{"tex": TEX_WILDFLOWER_WHITE,    "pos": Vector2(316, 864),  "sc": 0.64},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(414, 868),  "sc": 0.64},
		{"tex": TEX_WILDFLOWER_YELLOW,   "pos": Vector2(238, 782),  "sc": 0.64},
		{"tex": TEX_WILDFLOWER_HIBISCUS, "pos": Vector2(465, 816),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_PURPLE,   "pos": Vector2(288, 822),  "sc": 0.60},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(186, 668),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_WHITE,    "pos": Vector2(448, 728),  "sc": 0.60},
		{"tex": TEX_WILD_FERN,           "pos": Vector2(218, 646),  "sc": 0.52},
		{"tex": TEX_HELICONIA,           "pos": Vector2(486, 818),  "sc": 0.50},
		{"tex": TEX_ELEPHANT_EAR,        "pos": Vector2(182, 858),  "sc": 0.54},
		{"tex": TEX_FERN_WIDE,           "pos": Vector2(412, 902),  "sc": 0.56},

		# --- West Village Approach & Upper Bank Wildflowers ---
		{"tex": TEX_WILDFLOWER_HIBISCUS, "pos": Vector2(174, 548),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(126, 642),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_YELLOW,   "pos": Vector2(296, 514),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_WHITE,    "pos": Vector2(422, 522),  "sc": 0.60},
		{"tex": TEX_GINGER_PINK,         "pos": Vector2(262, 488),  "sc": 0.56},
		{"tex": TEX_MONSTERA,            "pos": Vector2(395, 502),  "sc": 0.52},
		{"tex": TEX_FERN_WIDE,           "pos": Vector2(188, 496),  "sc": 0.56},

		# --- NW Bamboo Grove & Survey Landmark 2 Flowers ---
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(540, 174),  "sc": 0.64},
		{"tex": TEX_WILDFLOWER_WHITE,    "pos": Vector2(616, 174),  "sc": 0.64},
		{"tex": TEX_WILDFLOWER_YELLOW,   "pos": Vector2(512, 232),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_PURPLE,   "pos": Vector2(648, 224),  "sc": 0.60},
		{"tex": TEX_CROTON,              "pos": Vector2(512, 198),  "sc": 0.48},
		{"tex": TEX_FIDDLEHEAD,          "pos": Vector2(624, 184),  "sc": 0.52},
		{"tex": TEX_GINGER_PINK,         "pos": Vector2(426, 336),  "sc": 0.54},
		{"tex": TEX_MONSTERA,            "pos": Vector2(178, 314),  "sc": 0.54},

		# --- Riverbank Bridge Approaches & Central Woodland Wildflowers ---
		{"tex": TEX_WILDFLOWER_HIBISCUS, "pos": Vector2(534, 558),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(752, 556),  "sc": 0.64},
		{"tex": TEX_WILDFLOWER_YELLOW,   "pos": Vector2(746, 656),  "sc": 0.64},
		{"tex": TEX_WILDFLOWER_WHITE,    "pos": Vector2(528, 678),  "sc": 0.62},
		{"tex": TEX_FERN_TROP,           "pos": Vector2(692, 464),  "sc": 0.54},
		{"tex": TEX_FLOWER_SHRUB,        "pos": Vector2(782, 542),  "sc": 0.56},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(842, 536),  "sc": 0.62},
		{"tex": TEX_WILDFLOWER_YELLOW,   "pos": Vector2(948, 524),  "sc": 0.62},
		{"tex": TEX_MOSS_MOUND,          "pos": Vector2(852, 522),  "sc": 0.48},
		{"tex": TEX_BERRY_BUSH,          "pos": Vector2(812, 294),  "sc": 0.54},
		{"tex": TEX_WHITE_BUSH,          "pos": Vector2(928, 276),  "sc": 0.54},
		{"tex": TEX_LAVENDER_BUSH,       "pos": Vector2(972, 412),  "sc": 0.52},
		{"tex": TEX_WILDFLOWER_HIBISCUS, "pos": Vector2(758, 398),  "sc": 0.60},

		# --- Survey Landmark 3, Eastern Clearing & NE Forest Trail Wildflowers ---
		{"tex": TEX_WILD_GRASS_1,        "pos": Vector2(1152, 472), "sc": 0.52},
		{"tex": TEX_WILD_GRASS_GOLD,     "pos": Vector2(1278, 468), "sc": 0.52},
		{"tex": TEX_WILDFLOWER_WHITE,    "pos": Vector2(1182, 424), "sc": 0.64},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(1262, 416), "sc": 0.64},
		{"tex": TEX_WILDFLOWER_YELLOW,   "pos": Vector2(1158, 378), "sc": 0.62},
		{"tex": TEX_WILDFLOWER_HIBISCUS, "pos": Vector2(1306, 514), "sc": 0.64},
		{"tex": TEX_WILDFLOWER_PURPLE,   "pos": Vector2(1134, 622), "sc": 0.60},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(1264, 688), "sc": 0.64},
		{"tex": TEX_WILDFLOWER_WHITE,    "pos": Vector2(1018, 762), "sc": 0.62},
		{"tex": TEX_WILDFLOWER_YELLOW,   "pos": Vector2(1222, 872), "sc": 0.62},
		{"tex": TEX_WILDFLOWER_PINK,     "pos": Vector2(1284, 184), "sc": 0.62},
		{"tex": TEX_WILDFLOWER_HIBISCUS, "pos": Vector2(1344, 152), "sc": 0.62},
		{"tex": TEX_ELEPHANT_EAR,        "pos": Vector2(1284, 152), "sc": 0.54},
		{"tex": TEX_WILD_FERN,           "pos": Vector2(1348, 176), "sc": 0.52},
		{"tex": TEX_FERN_WIDE,           "pos": Vector2(1096, 616), "sc": 0.56},
		{"tex": TEX_GINGER_PINK,         "pos": Vector2(1332, 342), "sc": 0.56},
		{"tex": TEX_HELICONIA,           "pos": Vector2(1088, 796), "sc": 0.52},
	]
	for i in range(flora.size()):
		var f: Dictionary = flora[i]
		var tex: Texture2D = f["tex"] as Texture2D
		_add_prop("Undergrowth_%d" % i, tex, f["pos"] as Vector2, Vector2(0, -tex.get_height() * 0.45), float(f["sc"]), true, float(i) * 0.47, _lyr_undergrowth)


func _spawn_exit_canopies() -> void:
	var arches: Array[Dictionary] = [
		{"tex": TEX_CANOPY_HEDGE_1, "pos": Vector2(36, 512),  "sc": 0.68},
		{"tex": TEX_CANOPY_HEDGE_2, "pos": Vector2(40, 676),  "sc": 0.68},
		{"tex": TEX_CANOPY_HEDGE_1, "pos": Vector2(1194, 34), "sc": 0.68},
		{"tex": TEX_CANOPY_HEDGE_2, "pos": Vector2(1338, 34), "sc": 0.68},
	]
	for i in range(arches.size()):
		var a: Dictionary = arches[i]
		var sp := _add_prop("ExitCanopy_%d" % i, a["tex"] as Texture2D, a["pos"] as Vector2, Vector2.ZERO, float(a["sc"]), true, float(i) * 0.6, _lyr_exit_canopy, 20)
		sp.modulate.a = 0.92


func _add_rect_collider(col_name: String, center: Vector2, sz: Vector2) -> void:
	var col := CollisionShape2D.new()
	col.name = col_name
	var r := RectangleShape2D.new()
	r.size = sz
	col.shape = r
	col.position = center
	_collider_body.add_child(col)


func _add_poly_collider(col_name: String, pts: Array[Vector2]) -> void:
	var col := CollisionPolygon2D.new()
	col.name = col_name
	col.polygon = PackedVector2Array(pts)
	_collider_body.add_child(col)


func _spawn_colliders() -> void:
	_collider_body = StaticBody2D.new()
	_collider_body.name = "Map03SolidBodies"
	_lyr_colliders.add_child(_collider_body)

	# 1. Hermetic River Water Bounds (player CANNOT cross river anywhere except over the Wooden Bridge y=580..634!)
	_add_poly_collider("RiverUpperBounds", [
		Vector2(340, 355), Vector2(445, 345), Vector2(545, 395), Vector2(598, 458),
		Vector2(620, 515), Vector2(686, 545), Vector2(692, 574), Vector2(594, 574),
		Vector2(565, 526), Vector2(516, 472), Vector2(436, 428), Vector2(335, 395)
	])
	_add_poly_collider("RiverLowerBounds", [
		Vector2(604, 638), Vector2(694, 638), Vector2(692, 682), Vector2(666, 725),
		Vector2(765, 760), Vector2(960, 800), Vector2(1070, 845), Vector2(1145, 905),
		Vector2(1235, 965), Vector2(1245, 1024), Vector2(1015, 1024), Vector2(965, 895),
		Vector2(820, 855), Vector2(635, 822), Vector2(552, 765), Vector2(516, 705),
		Vector2(558, 662)
	])

	# 2. Wooden Bridge Guardrails (leaving clean walkable 48px corridor y=584..630 over bridge deck)
	_add_rect_collider("BridgeGuardRail_North", Vector2(640, 574), Vector2(168, 14))
	_add_rect_collider("BridgeGuardRail_South", Vector2(640, 640), Vector2(168, 14))

	# 3. Hermetic Perimeter Bounds inside forest frame (openings ONLY at West Exit & NE Exit)
	_add_rect_collider("Perimeter_NorthWest", Vector2(612, 34), Vector2(1224, 68))
	_add_rect_collider("Perimeter_NorthEast", Vector2(1422, 41), Vector2(228, 82))
	_add_rect_collider("Perimeter_South", Vector2(768, 990), Vector2(1536, 68))
	_add_rect_collider("Perimeter_WestTop", Vector2(34, 274), Vector2(68, 548))
	_add_rect_collider("Perimeter_WestBot", Vector2(34, 833), Vector2(68, 382))
	_add_rect_collider("Perimeter_East", Vector2(1498, 512), Vector2(76, 1024))

	# 4. Signage & Survey Markers (matched to rescaled sprites!)
	var landmark_cols: Array[Array] = [
		["Col_SignWest", Vector2(150, 528), Vector2(44, 16)],
		["Col_SignNE",   Vector2(1358, 92), Vector2(44, 16)],
		["Col_Marker1",  Vector2(372, 828), Vector2(34, 18)],
		["Col_Marker2",  Vector2(575, 154), Vector2(34, 18)],
		["Col_Marker3",  Vector2(1224, 426), Vector2(34, 18)],
	]
	for item: Array in landmark_cols:
		_add_rect_collider(str(item[0]), item[1] as Vector2, item[2] as Vector2)

	# 5. Pixel-accurate base colliders auto-registered for EVERY placed tree, palm, grove, bamboo, banana, rock, stump & log!
	for pc: Dictionary in _pending_base_colliders:
		_add_rect_collider(str(pc["name"]), pc["pos"] as Vector2, pc["size"] as Vector2)


func _spawn_ambient_vfx() -> void:
	# Soft drifting sunlit forest pollen/leaves
	var pollen := CPUParticles2D.new()
	pollen.name = "ForestSunlitPollen"
	pollen.position = Vector2(768, 512)
	pollen.z_index = 22
	pollen.amount = 34
	pollen.lifetime = 5.5
	pollen.preprocess = 2.0
	pollen.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	pollen.emission_rect_extents = Vector2(720, 480)
	pollen.direction = Vector2(0.85, 0.35)
	pollen.spread = 35.0
	pollen.gravity = Vector2(2.0, 3.0)
	pollen.initial_velocity_min = 6.0
	pollen.initial_velocity_max = 16.0
	pollen.scale_amount_min = 1.4
	pollen.scale_amount_max = 2.6
	pollen.color = Color(0.98, 0.94, 0.65, 0.50)
	_lyr_vfx.add_child(pollen)

	# Animated ambient wildlife from Category 14
	var specs: Array[Dictionary] = [
		{"kind": "butterfly", "frames": FRAMES_BUTTERFLY, "pos": Vector2(300, 775), "rad": Vector2(46, 22), "sc": 0.42, "fps": 9.0,  "sp": 1.1, "z": 16},
		{"kind": "butterfly", "frames": FRAMES_BUTTERFLY, "pos": Vector2(615, 185), "rad": Vector2(38, 20), "sc": 0.40, "fps": 10.0, "sp": 1.3, "z": 16},
		{"kind": "butterfly", "frames": FRAMES_BUTTERFLY, "pos": Vector2(1195, 448),"rad": Vector2(44, 24), "sc": 0.42, "fps": 9.5,  "sp": 1.2, "z": 16},
		{"kind": "dragonfly", "frames": FRAMES_DRAGONFLY, "pos": Vector2(545, 505), "rad": Vector2(34, 28), "sc": 0.40, "fps": 12.0, "sp": 1.8, "z": 16},
		{"kind": "dragonfly", "frames": FRAMES_DRAGONFLY, "pos": Vector2(755, 792), "rad": Vector2(48, 24), "sc": 0.42, "fps": 13.0, "sp": 1.9, "z": 16},
		{"kind": "bird",      "frames": FRAMES_BIRD,      "pos": Vector2(180, 295), "rad": Vector2(0, 0),   "sc": 0.54, "fps": 9.0,  "sp": 1.0, "z": 21},
	]
	for i in range(specs.size()):
		var s: Dictionary = specs[i]
		var anim := _add_anim_sprite("Wildlife_%d" % i, s["frames"] as Array[Texture2D], s["pos"] as Vector2, float(s["fps"]), float(s["sc"]), _lyr_vfx, int(s["z"]))
		if str(s["kind"]) == "bird":
			anim.flip_h = true
		_wildlife_agents.append({
			"kind": str(s["kind"]),
			"node": anim,
			"origin": s["pos"] as Vector2,
			"radius": s["rad"] as Vector2,
			"speed": float(s["sp"]),
			"y_freq": 1.65,
			"phase": float(i) * 1.15,
			"t": float(i) * 0.8,
		})
