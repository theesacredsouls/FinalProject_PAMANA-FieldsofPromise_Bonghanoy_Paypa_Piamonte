@tool
extends Node2D
class_name Map02VisualProps
## PAMANA MAP 02: Barangay Village Composition over Enhanced Terrain Foundation (1800x1440)
## Matches `02_Barangay_Village.png` (Landmarks 1-9) & `map02_terrain_foundation.png`.
## Large landmarks/buildings/trees/fences block movement; small ground-level props are pass-through.

const WIND_SHADER := preload("res://art/shaders/pamana_foliage_wind.gdshader")
const TEX_OUTER_CANOPY := preload("res://art/map02/01_terrain/grass_tile_dark.png")
const TEX_TERRAIN_FOUNDATION := preload("res://art/map02/01_terrain/map02_terrain_foundation.png")

# Category 01 & 02 Terrain Scatter, Embankments & Cobble
const TEX_PLAZA_COBBLE := preload("res://art/map02/02_roads_plaza/plaza_cobble_circle.png")
const TEX_STEP_1 := preload("res://art/map02/02_roads_plaza/stepping_stone_1.png")
const TEX_STEP_2 := preload("res://art/map02/02_roads_plaza/stepping_stone_2.png")
const TEX_STEP_2A := preload("res://art/map02/02_roads_plaza/stepping_stone_2a.png")
const TEX_STEP_GROUP := preload("res://art/map02/02_roads_plaza/stepping_stone_group.png")
const TEX_STAIRS_STONE := preload("res://art/map02/02_roads_plaza/stairs_grass_stone.png")
const TEX_EMB_1 := preload("res://art/map02/01_terrain/stone_embankment_1.png")
const TEX_EMB_2 := preload("res://art/map02/01_terrain/stone_embankment_2.png")
const TEX_SCATTER_ROCK1 := preload("res://art/map02/01_terrain/scatter_rock_1.png")
const TEX_SCATTER_ROCK2 := preload("res://art/map02/01_terrain/scatter_rock_2.png")
const TEX_SCATTER_ROCK3 := preload("res://art/map02/01_terrain/scatter_rock_3.png")
const TEX_SCATTER_FLW1 := preload("res://art/map02/01_terrain/scatter_flowers_1.png")
const TEX_SCATTER_FLW2 := preload("res://art/map02/01_terrain/scatter_flowers_2.png")
const TEX_SCATTER_FLW3 := preload("res://art/map02/01_terrain/scatter_flowers_3.png")
const TEX_SCATTER_FLW4 := preload("res://art/map02/01_terrain/scatter_flowers_4.png")

# Category 03 Buildings & Stalls
const TEX_HOUSE_ROSA := preload("res://art/map02/03_buildings/aling_rosa_house.png")
const TEX_HOUSE_SELYA := preload("res://art/map02/03_buildings/lola_selya_house.png")
const TEX_HOUSE_REYES := preload("res://art/map02/03_buildings/reyes_house.png")
const TEX_HOUSE_SANTOS := preload("res://art/map02/03_buildings/santos_house.png")
const TEX_HOUSE_TOMAS := preload("res://art/map02/03_buildings/tomas_belen_house.png")
const TEX_BARANGAY_HALL := preload("res://art/map02/03_buildings/barangay_hall.png")
const TEX_BARREL_SHED := preload("res://art/map02/03_buildings/mercado_barrel_shed.png")
const TEX_STALL_NESTOR := preload("res://art/map02/03_buildings/mercado_stall_nestor.png")
const TEX_STALL_NELSON := preload("res://art/map02/03_buildings/mercado_stall_nelson.png")
const TEX_PANDAYAN := preload("res://art/map02/03_buildings/pandayan_blacksmith.png")

# Category 04 Mercado Props
const TEX_CRATE_STACK := preload("res://art/map02/04_mercado_props/crate_stack_3.png")
const TEX_BILAO_PECHAY := preload("res://art/map02/04_mercado_props/bilao_pechay.png")
const TEX_BILAO_TOMATO := preload("res://art/map02/04_mercado_props/bilao_tomato.png")
const TEX_BILAO_EGGPLANT := preload("res://art/map02/04_mercado_props/bilao_eggplant.png")
const TEX_BILAO_BANANA := preload("res://art/map02/04_mercado_props/bilao_banana.png")
const TEX_BASKET_WOVEN := preload("res://art/map02/04_mercado_props/basket_woven.png")
const TEX_BAYONG_PINK := preload("res://art/map02/04_mercado_props/bayong_pink.png")
const TEX_SACK_PALAY := preload("res://art/map02/04_mercado_props/sack_palay.png")
const TEX_CLAY_JAR_LG := preload("res://art/map02/04_mercado_props/clay_jar_lg.png")
const TEX_CRATE_OPEN := preload("res://art/map02/04_mercado_props/crate_open.png")
const TEX_BILAO_KAMOTE := preload("res://art/map02/04_mercado_props/bilao_kamote_gabi.png")
const TEX_BILAO_MANGO := preload("res://art/map02/04_mercado_props/bilao_mango_calamansi.png")
const TEX_BILAO_CORN := preload("res://art/map02/04_mercado_props/bilao_corn_carrots.png")
const TEX_CRATE_MANGO := preload("res://art/map02/04_mercado_props/crate_mango.png")
const TEX_CLAY_POT_1 := preload("res://art/map02/04_mercado_props/clay_rice_pot_1.png")
const TEX_CLAY_POT_2 := preload("res://art/map02/04_mercado_props/clay_rice_pot_2.png")

# Category 05 Pandayan Props
const TEX_ANVIL := preload("res://art/map02/05_pandayan_props/anvil_stump.png")
const TEX_GRINDSTONE := preload("res://art/map02/05_pandayan_props/grindstone.png")
const TEX_LUMBER := preload("res://art/map02/05_pandayan_props/lumber_stack.png")
const TEX_LOGS := preload("res://art/map02/05_pandayan_props/logs_stack.png")
const TEX_QUENCH_BUCKET := preload("res://art/map02/05_pandayan_props/quench_bucket.png")
const TEX_QUENCH_TROUGH := preload("res://art/map02/05_pandayan_props/quench_trough.png")
const TEX_RACK_HAMMERS := preload("res://art/map02/05_pandayan_props/tool_rack_hammers.png")
const TEX_RACK_BOLOS := preload("res://art/map02/05_pandayan_props/tool_rack_bolos.png")
const TEX_COAL := preload("res://art/map02/05_pandayan_props/coal_pile.png")
const TEX_INGOTS := preload("res://art/map02/05_pandayan_props/iron_ingots.png")
const TEX_FORGE_FIRE_GLOW := preload("res://art/map02/05_pandayan_props/forge_fire_glow.png")
const TEX_COAL_BASKET := preload("res://art/map02/05_pandayan_props/coal_basket.png")
const TEX_METAL_COIL := preload("res://art/map02/05_pandayan_props/metal_coil.png")
const TEX_BLACKSMITH_CHEST := preload("res://art/map02/05_pandayan_props/blacksmith_chest.png")
const TEX_BAMBOO_BUNDLE_STACK := preload("res://art/map02/05_pandayan_props/bamboo_bundle_stack.png")
const TEX_POSTER_TORN := preload("res://art/map02/13_story_interactive/poster_rallya_torn.png")
const TEX_NOTICE_PAUNAWA := preload("res://art/map02/13_story_interactive/notice_paunawa.png")

# Category 06 & 07 Plaza & Barangay Hall Props
const TEX_POT_PALM := preload("res://art/map02/06_barangay_hall_props/pot_palm.png")
const TEX_POT_PINK := preload("res://art/map02/06_barangay_hall_props/pot_pink_flowers.png")
const TEX_PLAZA_PLANTER := preload("res://art/map02/07_plaza/plaza_planter_flowers.png")
const TEX_PLAZA_TREE := preload("res://art/map02/07_plaza/plaza_tree_center.png")
const TEX_BENCH_FRONT := preload("res://art/map02/07_plaza/bench_front.png")
const TEX_BENCH_BACK := preload("res://art/map02/07_plaza/bench_back.png")
const TEX_BENCH_LEFT := preload("res://art/map02/07_plaza/bench_left.png")
const TEX_BENCH_RIGHT := preload("res://art/map02/07_plaza/bench_right.png")
const TEX_LAMP_2 := preload("res://art/map02/07_plaza/lamp_banners_2.png")
const TEX_LAMP_3 := preload("res://art/map02/07_plaza/lamp_banners_3.png")
const TEX_LAMP_DOUBLE := preload("res://art/map02/07_plaza/lamp_double.png")
const TEX_LAMP_L := preload("res://art/map02/07_plaza/lamp_single_left.png")
const TEX_LAMP_R := preload("res://art/map02/07_plaza/lamp_single_right.png")

# Category 08 Tropical Vegetation
const TEX_PALM_TALL := preload("res://art/map02/08_vegetation/palm_tall.png")
const TEX_PALM_CURVE_L := preload("res://art/map02/08_vegetation/palm_curve_l.png")
const TEX_PALM_CURVE_R := preload("res://art/map02/08_vegetation/palm_curve_r.png")
const TEX_PALM_COCO := preload("res://art/map02/08_vegetation/palm_coconuts.png")
const TEX_BANANA_LG := preload("res://art/map02/08_vegetation/banana_large.png")
const TEX_BANANA_CLUMP := preload("res://art/map02/08_vegetation/banana_clump.png")
const TEX_BANANA_FRUIT := preload("res://art/map02/08_vegetation/banana_fruiting.png")
const TEX_BANANA_YOUNG := preload("res://art/map02/08_vegetation/banana_young.png")
const TEX_TREE_XL := preload("res://art/map02/08_vegetation/tree_shade_xl.png")
const TEX_TREE_MED := preload("res://art/map02/08_vegetation/tree_shade_med.png")
const TEX_TREE_TALL := preload("res://art/map02/08_vegetation/tree_tall.png")
const TEX_TREE_LUSH := preload("res://art/map02/08_vegetation/tree_lush.png")
const TEX_TREE_GROVE := preload("res://art/map02/08_vegetation/tree_grove.png")
const TEX_TREE_SAPLING := preload("res://art/map02/08_vegetation/tree_sapling.png")
const TEX_BOUGAINVILLEA := preload("res://art/map02/08_vegetation/bougainvillea_bush.png")
const TEX_HIBISCUS := preload("res://art/map02/08_vegetation/hibiscus_bush.png")
const TEX_HIBISCUS_LOW := preload("res://art/map02/08_vegetation/hibiscus_low.png")
const TEX_YEL_BUSH := preload("res://art/map02/08_vegetation/yellow_flower_bush.png")
const TEX_WHT_BUSH := preload("res://art/map02/08_vegetation/bush_white_flowers.png")
const TEX_BUSH_SM := preload("res://art/map02/08_vegetation/bush_small.png")
const TEX_BUSH_ROUND_LG := preload("res://art/map02/08_vegetation/bush_round_lg.png")
const TEX_FLOWER_BED := preload("res://art/map02/08_vegetation/tropical_flower_bed.png")
const TEX_BOULDER_LG := preload("res://art/map02/08_vegetation/boulder_large.png")
const TEX_BOULDER_MOSS := preload("res://art/map02/08_vegetation/boulder_mossy.png")
const TEX_BOULDER_CLUSTER := preload("res://art/map02/08_vegetation/boulder_cluster.png")
const TEX_ROCK_OUTCROP := preload("res://art/map02/08_vegetation/rock_outcrop.png")
const TEX_ROCK_FERN := preload("res://art/map02/08_vegetation/rock_fern.png")
const TEX_FALLEN_LOG := preload("res://art/map02/08_vegetation/fallen_log.png")
const TEX_STUMP_MUSH := preload("res://art/map02/08_vegetation/stump_mushroom.png")
const TEX_FERN := preload("res://art/map02/08_vegetation/fern_cluster.png")
const TEX_TALL_GRASS := preload("res://art/map02/08_vegetation/tall_grass.png")
const TEX_FLOWER_ARCH := preload("res://art/map02/08_vegetation/flower_arch.png")
const TEX_FLOWER_HEDGE := preload("res://art/map02/08_vegetation/flower_hedge.png")
const TEX_HEDGE_PINK := preload("res://art/map02/08_vegetation/hedge_pink_flowers.png")
const TEX_PALM_SHORT := preload("res://art/map02/08_vegetation/palm_short.png")
const TEX_TREE_CURVED := preload("res://art/map02/08_vegetation/tree_curved.png")
const TEX_TREE_SM := preload("res://art/map02/08_vegetation/tree_shade_sm.png")
const TEX_STUMP_ROOTS := preload("res://art/map02/08_vegetation/stump_roots.png")
const TEX_ELEPHANT_EAR := preload("res://art/map02/08_vegetation/elephant_ear_plant.png")
const TEX_PAMPAS_GRASS := preload("res://art/map02/08_vegetation/pampas_grass_plume.png")
const TEX_VARIEGATED := preload("res://art/map02/08_vegetation/variegated_plant.png")
const TEX_CROTON := preload("res://art/map02/08_vegetation/croton_flower_clump.png")
const TEX_CREEPING_VINE := preload("res://art/map02/08_vegetation/creeping_vine_bush.png")
const TEX_TROPICAL_BED := preload("res://art/map02/08_vegetation/tropical_bed_lush.png")
const TEX_STONE_PLANTER_1 := preload("res://art/map02/06_barangay_hall_props/stone_planter_1.png")
const TEX_STONE_PLANTER_2 := preload("res://art/map02/06_barangay_hall_props/stone_planter_2.png")
const TEX_BENCH_SIMPLE := preload("res://art/map02/07_plaza/bench_simple.png")
const TEX_STOOL_ROUND := preload("res://art/map02/07_plaza/stool_round.png")
const TEX_BARREL_CLOSED := preload("res://art/map02/04_mercado_props/barrel_closed.png")
const TEX_BARREL_OPEN := preload("res://art/map02/04_mercado_props/barrel_open.png")
const TEX_BILAO_EMPTY := preload("res://art/map02/04_mercado_props/bilao_empty.png")
const TEX_CRATE_BANANA := preload("res://art/map02/04_mercado_props/crate_banana.png")
const TEX_CRATE_CLOSED := preload("res://art/map02/04_mercado_props/crate_closed.png")
const TEX_CRATE_EGGPLANT := preload("res://art/map02/04_mercado_props/crate_eggplant.png")
const TEX_CRATE_PECHAY := preload("res://art/map02/04_mercado_props/crate_pechay.png")
const TEX_CRATE_TOMATO := preload("res://art/map02/04_mercado_props/crate_tomato.png")
const TEX_BELLOWS := preload("res://art/map02/05_pandayan_props/bellows.png")
const TEX_WORKBENCH_VISE := preload("res://art/map02/05_pandayan_props/workbench_vise.png")
const TEX_CLOTHESLINE_EMPTY := preload("res://art/map02/10_household_props/clothesline_empty.png")
const TEX_TRELLIS_GOURD := preload("res://art/map02/10_household_props/trellis_gourd.png")

# Category 09, 10, 11 & 12
const TEX_FENCE_1 := preload("res://art/map02/09_fences_gates/fence_bamboo_1.png")
const TEX_FENCE_2 := preload("res://art/map02/09_fences_gates/fence_bamboo_2.png")
const TEX_FENCE_3 := preload("res://art/map02/09_fences_gates/fence_bamboo_3.png")
const TEX_FENCE_4 := preload("res://art/map02/09_fences_gates/fence_bamboo_4.png")
const TEX_FENCE_VERT := preload("res://art/map02/09_fences_gates/fence_vert.png")
const TEX_FENCE_TL := preload("res://art/map02/09_fences_gates/fence_corner_tl.png")
const TEX_FENCE_TR := preload("res://art/map02/09_fences_gates/fence_corner_tr.png")
const TEX_FENCE_BL := preload("res://art/map02/09_fences_gates/fence_corner_bl.png")
const TEX_FENCE_BR := preload("res://art/map02/09_fences_gates/fence_corner_br.png")
const TEX_FENCE_FLW := preload("res://art/map02/09_fences_gates/fence_flower_pink.png")
const TEX_FENCE_WHT := preload("res://art/map02/09_fences_gates/fence_flower_white.png")
const TEX_FENCE_MIX := preload("res://art/map02/09_fences_gates/fence_flower_mixed.png")
const TEX_CLOTHESLINE := preload("res://art/map02/10_household_props/clothesline_full.png")
const TEX_LAUNDRY_BASKET := preload("res://art/map02/10_household_props/laundry_basket_full.png")
const TEX_WASH_BASIN := preload("res://art/map02/10_household_props/wash_basin_water.png")
const TEX_WATERING_CAN := preload("res://art/map02/10_household_props/watering_can_metal.png")
const TEX_BUCKET_WOOD := preload("res://art/map02/10_household_props/bucket_wood.png")
const TEX_DRYING_FISH := preload("res://art/map02/10_household_props/drying_fish_rack.png")
const TEX_DRYING_MAT := preload("res://art/map02/10_household_props/drying_mat_rack.png")
const TEX_BAMBOO_SHELF := preload("res://art/map02/10_household_props/bamboo_shelf.png")
const TEX_BAMBOO_LADDER := preload("res://art/map02/10_household_props/bamboo_ladder.png")
const TEX_FLOWER_BOX_PINK := preload("res://art/map02/10_household_props/flower_box_pink.png")
const TEX_FLOWER_BOX_YELLOW := preload("res://art/map02/10_household_props/flower_box_yellow.png")
const TEX_POTTED_TERRA := preload("res://art/map02/10_household_props/potted_cluster_terracotta.png")
const TEX_POTTED_BANGA := preload("res://art/map02/10_household_props/potted_banga_group.png")
const TEX_POTTED_BENCH := preload("res://art/map02/10_household_props/potted_bench_cluster.png")
const TEX_PORCELAIN_POT := preload("res://art/map02/10_household_props/porcelain_heliconia_pot.png")
const TEX_GOURD_ARBOR := preload("res://art/map02/10_household_props/gourd_arbor_trellis.png")
const TEX_KAING := preload("res://art/map02/10_household_props/kaing_produce_basket.png")
const TEX_WALIS_TAMBO := preload("res://art/map02/10_household_props/walis_tambo_broom.png")
const TEX_BANIG_MAT := preload("res://art/map02/10_household_props/woven_banig_mat.png")
const TEX_ROLLED_BANIG := preload("res://art/map02/10_household_props/rolled_banig.png")
const TEX_BAMBOO_POLES := preload("res://art/map02/10_household_props/bamboo_poles_bundle.png")

const TEX_CANAL_H_LG := preload("res://art/map02/11_paddies_gardens/canal_h_lg.png")
const TEX_CANAL_H_MED := preload("res://art/map02/11_paddies_gardens/canal_h_med.png")
const TEX_CANAL_T_SOUTH := preload("res://art/map02/11_paddies_gardens/canal_t_south.png")
const TEX_CANAL_V_MED := preload("res://art/map02/11_paddies_gardens/canal_v_med.png")
const TEX_CANAL_CORNER_TL := preload("res://art/map02/11_paddies_gardens/canal_corner_tl.png")
const TEX_CANAL_CORNER_TR := preload("res://art/map02/11_paddies_gardens/canal_corner_tr.png")
const TEX_PADDY_GREEN := preload("res://art/map02/11_paddies_gardens/paddy_wide_green.png")
const TEX_PADDY_GOLD := preload("res://art/map02/11_paddies_gardens/paddy_wide_gold.png")
const TEX_PADDY_DUAL := preload("res://art/map02/11_paddies_gardens/paddy_dual_large.png")
const TEX_GARDEN_PECHAY := preload("res://art/map02/11_paddies_gardens/garden_pechay_fenced.png")
const TEX_GARDEN_TOMATO := preload("res://art/map02/11_paddies_gardens/garden_tomato_fenced.png")
const TEX_GARDEN_EGGPLANT := preload("res://art/map02/11_paddies_gardens/garden_eggplant_fenced.png")
const TEX_GARDEN_TRELLIS := preload("res://art/map02/11_paddies_gardens/garden_trellis_lg.png")
const TEX_GARDEN_MIXED := preload("res://art/map02/11_paddies_gardens/garden_mixed_fenced_lg.png")
const TEX_GARDEN_FLOWER_XL := preload("res://art/map02/11_paddies_gardens/garden_flower_trellis_xl.png")

const TEX_SIGN_WELCOME := preload("res://art/map02/12_signage/sign_welcome_village.png")
const TEX_GATE_WEST := preload("res://art/map02/12_signage/gate_west_farm.png")
const TEX_GATE_EAST := preload("res://art/map02/12_signage/gate_east_newdawn.png")
const TEX_ARCH_SE := preload("res://art/map02/12_signage/arch_se_riverside.png")
const TEX_SIGN_ROSA := preload("res://art/map02/12_signage/sign_aling_rosa.png")
const TEX_SIGN_SELYA := preload("res://art/map02/12_signage/sign_lola_selya.png")
const TEX_SIGN_REYES := preload("res://art/map02/12_signage/sign_reyes.png")
const TEX_SIGN_SANTOS := preload("res://art/map02/12_signage/sign_santos.png")
const TEX_SIGN_TOMAS := preload("res://art/map02/12_signage/sign_tomas_belen.png")
const TEX_SIGN_MERCADO := preload("res://art/map02/12_signage/sign_mercado.png")
const TEX_SIGN_PANDAYAN := preload("res://art/map02/12_signage/sign_pandayan.png")
const TEX_SIGN_GARDEN_HERB := preload("res://art/map02/12_signage/garden_sign_herb.png")
const TEX_SIGN_GARDEN_VEG := preload("res://art/map02/12_signage/garden_sign_vegetable.png")
const TEX_SIGN_GARDEN_PRODUCE := preload("res://art/map02/12_signage/garden_sign_produce.png")

# Additive Ambient Enhancement Assets (Map 03 Bamboo/Aquatic/Flora, Map 01A Trees/Porch/Scatter & Map 03 Wildlife Frames)
const TEX_BAMBOO_WIDE_1 := preload("res://art/map03/07_bamboo_plants/bamboo_grove_wide1.png")
const TEX_BAMBOO_WIDE_2 := preload("res://art/map03/07_bamboo_plants/bamboo_grove_wide2.png")
const TEX_BAMBOO_SHOOTS := preload("res://art/map03/07_bamboo_plants/bamboo_shoots.png")
const TEX_MONSTERA := preload("res://art/map03/07_bamboo_plants/monstera_clump.png")
const TEX_HELICONIA := preload("res://art/map03/07_bamboo_plants/heliconia_red.png")
const TEX_GINGER_PINK := preload("res://art/map03/07_bamboo_plants/ginger_pink_flower.png")
const TEX_WILD_LAVENDER := preload("res://art/map03/08_undergrowth/wild_lavender_bush.png")
const TEX_WILD_BERRY := preload("res://art/map03/08_undergrowth/wild_berry_bush.png")
const TEX_WILD_HIBISCUS := preload("res://art/map03/08_undergrowth/wildflower_hibiscus.png")
const TEX_WILD_PURPLE := preload("res://art/map03/08_undergrowth/wildflower_purple.png")
const TEX_LOG_MOSSY := preload("res://art/map03/11_props/fallen_log_mossy.png")
const TEX_MUSHROOMS := preload("res://art/map03/11_props/mushrooms_cluster.png")
const TEX_COCONUT := preload("res://art/map03/11_props/fallen_coconut.png")
const TEX_PALM_FROND := preload("res://art/map03/11_props/palm_frond_fallen.png")
const TEX_CATTAILS := preload("res://art/map03/09_aquatic/cattails_tall.png")
const TEX_SEDGE_LOW := preload("res://art/map03/09_aquatic/river_sedge_low.png")
const TEX_HYACINTH := preload("res://art/map03/09_aquatic/water_hyacinth.png")
const TEX_LOTUS_PINK := preload("res://art/map03/09_aquatic/lotus_pink.png")
const TEX_LOTUS_WHITE := preload("res://art/map03/09_aquatic/lotus_white.png")
const TEX_PEBBLES_CL_1 := preload("res://art/map03/10_rocks/pebble_cluster_1.png")
const TEX_PEBBLES_CL_2 := preload("res://art/map03/10_rocks/pebble_cluster_2.png")
const TEX_TREE_BLOSSOM := preload("res://art/map01a/07_vegetation/tree_pink_blossom_1.png")
const TEX_TREE_MANGO := preload("res://art/map01a/07_vegetation/tree_mango.png")
const TEX_TREE_CITRUS := preload("res://art/map01a/07_vegetation/tree_citrus.png")
const TEX_BED_PINK_LG := preload("res://art/map01a/07_vegetation/flower_bed_pink_lg.png")
const TEX_BED_WHITE_LG := preload("res://art/map01a/07_vegetation/flower_bed_white_lg.png")
const TEX_ROAD_FLW_PINK := preload("res://art/map01a/02_roads/roadside_flowers_pink.png")
const TEX_ROAD_FLW_WHITE := preload("res://art/map01a/02_roads/roadside_flowers_white.png")
const TEX_ROAD_FLW_YEL := preload("res://art/map01a/02_roads/roadside_flowers_yellow.png")
const TEX_LEAVES_SCATTER := preload("res://art/map01a/01_terrain/scatter/leaves_scattered.png")
const TEX_PEBBLES_SCATTER := preload("res://art/map01a/01_terrain/scatter/pebbles_1.png")
const TEX_MOSS_TUFT := preload("res://art/map01a/01_terrain/scatter/moss_tuft_1.png")
const TEX_PORCH_LANTERN := preload("res://art/map01a/03_structures/porch_lantern_hanging.png")
const TEX_CHOPPING_BLOCK := preload("res://art/map01a/03_structures/chopping_block.png")
const TEX_LEAF_GREEN := preload("res://art/map03/14_animations_story/leaf_green_0.png")

const FRAMES_CANAL_RIPPLE: Array[Texture2D] = [
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_0.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_1.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_2.png"),
	preload("res://art/map03/04_rapids_waterfalls/current_ripple_3.png"),
]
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

const WILDLIFE_SPECS: Array[Dictionary] = [
	{"kind": "butterfly", "pos": Vector2(235, 360),  "rad": Vector2(36, 20), "sc": 0.36, "fps": 9.5,  "sp": 1.15, "y_freq": 1.65, "z": 16, "dir": 1.0},
	{"kind": "butterfly", "pos": Vector2(295, 668),  "rad": Vector2(32, 16), "sc": 0.35, "fps": 10.0, "sp": 1.25, "y_freq": 1.55, "z": 16, "dir": 1.0},
	{"kind": "butterfly", "pos": Vector2(902, 692),  "rad": Vector2(44, 20), "sc": 0.36, "fps": 9.0,  "sp": 1.10, "y_freq": 1.70, "z": 16, "dir": 1.0},
	{"kind": "butterfly", "pos": Vector2(716, 1005), "rad": Vector2(40, 22), "sc": 0.35, "fps": 10.0, "sp": 1.20, "y_freq": 1.60, "z": 16, "dir": 1.0},
	{"kind": "dragonfly", "pos": Vector2(485, 1142), "rad": Vector2(95, 18), "sc": 0.34, "fps": 13.0, "sp": 1.75, "y_freq": 1.40, "z": 16, "dir": 1.0},
	{"kind": "dragonfly", "pos": Vector2(1085, 1142),"rad": Vector2(95, 18), "sc": 0.34, "fps": 13.5, "sp": 1.85, "y_freq": 1.45, "z": 16, "dir": 1.0},
	{"kind": "bird",      "pos": Vector2(220, 235),  "rad": Vector2(0, 0),   "sc": 0.46, "fps": 9.0,  "sp": 1.0,  "y_freq": 1.35, "z": 22, "dir": 1.0},
	{"kind": "bird",      "pos": Vector2(1520, 1095),"rad": Vector2(0, 0),   "sc": 0.45, "fps": 9.5,  "sp": 0.92, "y_freq": 1.25, "z": 22, "dir": -1.0},
]

@export_tool_button("Rebuild / Reset Layout from Code", "Reload") var _refresh_preview_action: Callable = _rebuild_from_editor

var _prop_colliders: StaticBody2D
var _noticeboard_poster: Sprite2D
var _lyr_gardens: Node2D
var _lyr_landmarks: Node2D
var _lyr_fences: Node2D
var _lyr_props: Node2D
var _lyr_vegetation: Node2D
var _wind_pool: Array[ShaderMaterial] = []
var _wildlife_agents: Array[Dictionary] = []
var _fireflies: CPUParticles2D = null
var _last_firefly_alpha: float = -1.0
var _tm_ref: Node = null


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
	_lyr_gardens = get_node_or_null("04_PaddiesAndGardens") as Node2D
	_lyr_landmarks = get_node_or_null("05_Landmarks") as Node2D
	_lyr_fences = get_node_or_null("06_ResidentialFences") as Node2D
	_lyr_props = get_node_or_null("07_PlazaAndYardProps") as Node2D
	_lyr_vegetation = get_node_or_null("08_Vegetation") as Node2D
	_noticeboard_poster = find_child("NoticeboardStateSprite", true, false) as Sprite2D
	_prop_colliders = find_child("PropColliders", true, false) as StaticBody2D
	_fireflies = find_child("VillageNightFireflies", true, false) as CPUParticles2D
	if _lyr_gardens:
		var canals := _lyr_gardens.get_node_or_null("IrrigationCanals")
		if canals:
			for ch: Node in canals.get_children():
				if ch is AnimatedSprite2D:
					(ch as AnimatedSprite2D).play("loop")
	_wildlife_agents.clear()
	for i in range(WILDLIFE_SPECS.size()):
		var anim := find_child("Map02Wildlife_%d" % i, true, false) as AnimatedSprite2D
		if anim:
			anim.play("loop")
			_register_wildlife_agent(anim, WILDLIFE_SPECS[i], i)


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
	_wildlife_agents.clear()
	_fireflies = null
	_last_firefly_alpha = -1.0
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var lyr_terrain := _make_layer("01_Terrain", false)
	var lyr_outer := _make_layer("02_OuterForest", false)
	var lyr_scatter := _make_layer("03_GroundScatter", false)
	_lyr_gardens = _make_layer("04_PaddiesAndGardens", true)
	_lyr_landmarks = _make_layer("05_Landmarks", true)
	_lyr_fences = _make_layer("06_ResidentialFences", true)
	_lyr_props = _make_layer("07_PlazaAndYardProps", true)
	_lyr_vegetation = _make_layer("08_Vegetation", true)
	var lyr_overhead := _make_layer("09_ExitCanopyOverhead", false)
	var lyr_colliders := _make_layer("10_Colliders", false)
	_prop_colliders = StaticBody2D.new()
	_prop_colliders.name = "PropColliders"
	lyr_colliders.add_child(_prop_colliders)
	_spawn_terrain_layers(lyr_terrain)
	_spawn_island_shoreline_bounds(lyr_colliders)
	_spawn_outer_canopy_frame(lyr_outer)
	_spawn_scatter_decals(lyr_scatter)
	_spawn_paddies_and_gardens()
	_spawn_landmarks()
	_spawn_house_perimeter_fences()
	_spawn_plaza_and_yard_props()
	_spawn_tropical_vegetation()
	_spawn_exit_canopy_overhangs(lyr_overhead)
	move_child(lyr_colliders, get_child_count() - 1)
	var lyr_vfx := _make_layer("11_AmbientVFX", false)
	_spawn_ambient_particles(lyr_vfx)


func _add_shoreline_chain(body: StaticBody2D, pts: Array[Vector2], outward_thickness: float = 110.0) -> void:
	var prev_n := Vector2.ZERO
	for i in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var d: Vector2 = b - a
		if d.length_squared() < 1.0:
			continue
		var n: Vector2 = Vector2(d.y, -d.x).normalized()
		if prev_n != Vector2.ZERO and prev_n.cross(n) > 0.04:
			var wedge := CollisionShape2D.new()
			wedge.name = "ShoreWedge_%d_%d" % [body.get_child_count(), i]
			var wpoly := ConvexPolygonShape2D.new()
			wpoly.points = PackedVector2Array([a, a + prev_n * outward_thickness, a + n * outward_thickness])
			wedge.shape = wpoly
			body.add_child(wedge)
		var cs := CollisionShape2D.new()
		cs.name = "ShoreSeg_%d_%d" % [body.get_child_count(), i]
		var poly := ConvexPolygonShape2D.new()
		poly.points = PackedVector2Array([a, b, b + n * outward_thickness, a + n * outward_thickness])
		cs.shape = poly
		body.add_child(cs)
		prev_n = n


func _spawn_island_shoreline_bounds(parent_node: Node = self) -> void:
	## Hermetically seals the MAP 02 island perimeter so the player cannot wander onto outer canopy void.
	var body := StaticBody2D.new()
	body.name = "IslandShorelineBounds"
	parent_node.add_child(body)

	var north_chain: Array[Vector2] = [
		Vector2(0, 706), Vector2(96, 706), Vector2(64, 580), Vector2(60, 440),
		Vector2(84, 320), Vector2(114, 182), Vector2(250, 152), Vector2(480, 144),
		Vector2(610, 92), Vector2(740, 68), Vector2(855, 68), Vector2(955, 162),
		Vector2(1150, 156), Vector2(1440, 150), Vector2(1560, 144), Vector2(1622, 224),
		Vector2(1652, 360), Vector2(1666, 480), Vector2(1666, 560), Vector2(1785, 560), Vector2(1785, 642),
	]
	var east_se_chain: Array[Vector2] = [
		Vector2(1785, 642), Vector2(1714, 642), Vector2(1710, 740), Vector2(1716, 920),
		Vector2(1706, 1045), Vector2(1678, 1145), Vector2(1676, 1244), Vector2(1612, 1308),
		Vector2(1418, 1308),
	]
	var sw_chain: Array[Vector2] = [
		Vector2(102, 1140), Vector2(78, 1060), Vector2(48, 960), Vector2(64, 880),
		Vector2(96, 788), Vector2(0, 788),
	]
	_add_shoreline_chain(body, north_chain, 140.0)
	_add_shoreline_chain(body, east_se_chain, 140.0)
	_add_shoreline_chain(body, sw_chain, 140.0)


func _make_wind_material(speed: float, strength: float, phase: float, anchor_uv_y: float = 0.86, vbreath: float = 0.25) -> ShaderMaterial:
	if _wind_pool.is_empty():
		for i in range(6):
			var mat := ShaderMaterial.new()
			mat.shader = WIND_SHADER
			mat.set_shader_parameter("wind_speed", 1.2 + float(i % 3) * 0.14)
			mat.set_shader_parameter("wind_strength_px", 1.15)
			mat.set_shader_parameter("phase_offset", float(i) * 1.05)
			mat.set_shader_parameter("root_anchor_uv_y", anchor_uv_y)
			mat.set_shader_parameter("vertical_breath_px", vbreath)
			_wind_pool.append(mat)
	return _wind_pool[int(absf(phase * 2.0)) % _wind_pool.size()]


func _spawn_outer_canopy_frame(parent_node: Node = self) -> void:
	## Creates a dense, multi-layered tropical forest beyond camera bounds while keeping N/W/E/SE trail entrances open.
	var frame := Node2D.new()
	frame.name = "OuterCanopyFrame"
	frame.z_index = -9
	frame.y_sort_enabled = true
	parent_node.add_child(frame)

	var north_pool: Array[Texture2D] = [TEX_TREE_XL, TEX_TREE_GROVE, TEX_TREE_LUSH, TEX_TREE_MED, TEX_PALM_TALL, TEX_PALM_COCO, TEX_TREE_TALL, TEX_TREE_CURVED]
	var side_pool: Array[Texture2D] = [TEX_TREE_GROVE, TEX_TREE_LUSH, TEX_TREE_XL, TEX_PALM_CURVE_L, TEX_PALM_CURVE_R, TEX_TREE_MED, TEX_BANANA_FRUIT, TEX_BANANA_LG, TEX_TREE_SM, TEX_PALM_SHORT]
	var bush_pool: Array[Texture2D] = [TEX_BUSH_ROUND_LG, TEX_FERN, TEX_HIBISCUS_LOW, TEX_YEL_BUSH, TEX_TALL_GRASS]
	var idx := 0

	# North Forest Band (3 staggered depth tiers spanning x=-180..1980)
	for band: Array in [[-132.0, 128.0, 0.78], [-48.0, 114.0, 0.86], [42.0, 118.0, 0.92]]:
		var base_y := float(band[0])
		var step_x := float(band[1])
		var tint := float(band[2])
		var x := -160.0 + fmod(absf(base_y) * 0.7, 55.0)
		while x <= 1960.0:
			# Leave the northern dirt trail head clear of tree trunks
			if not (base_y > 10.0 and x > 745.0 and x < 865.0):
				var tex: Texture2D = north_pool[(idx * 3 + int(absf(base_y))) % north_pool.size()]
				var sp := Sprite2D.new()
				sp.texture = tex
				sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				sp.position = Vector2(x, base_y + float((idx * 29) % 34) - 17.0)
				sp.offset = Vector2(0, -tex.get_height() * 0.45)
				var sc := 0.94 + float((idx * 17) % 24) * 0.01
				sp.scale = Vector2(sc, sc)
				sp.flip_h = (idx % 2 == 1)
				sp.modulate = Color(tint, minf(1.0, tint + 0.08), tint + 0.02, 1.0)
				sp.material = _make_wind_material(1.15 + float(idx % 5) * 0.08, 1.05, float(idx) * 0.65, 0.88, 0.22)
				frame.add_child(sp)
			idx += 1
			x += step_x

	# West & East Forest Belts (x=-210..56 and x=1724..1990)
	for side_cfg: Array in [[-188.0, -96.0, -18.0], [1748.0, 1844.0, 1940.0]]:
		for col_idx in range(side_cfg.size()):
			var cx := float(side_cfg[col_idx])
			var y := 70.0 + float(col_idx * 36)
			while y <= 1490.0:
				var skip_west := (cx > -40.0 and y > 680.0 and y < 815.0)
				var skip_east := (cx < 1790.0 and y > 535.0 and y < 660.0)
				var skip_se := (cx < 1765.0 and y > 1170.0 and y < 1315.0)
				if not (skip_west or skip_east or skip_se):
					var tex2: Texture2D = side_pool[(idx * 5 + col_idx) % side_pool.size()]
					var sp2 := Sprite2D.new()
					sp2.texture = tex2
					sp2.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
					sp2.position = Vector2(cx + float((idx * 19) % 30) - 15.0, y)
					sp2.offset = Vector2(0, -tex2.get_height() * 0.45)
					var sc2 := 0.92 + float((idx * 13) % 24) * 0.01
					sp2.scale = Vector2(sc2, sc2)
					sp2.flip_h = ((idx + col_idx) % 2 == 1)
					var dt := 0.82 + float((idx + col_idx) % 3) * 0.06
					sp2.modulate = Color(dt, minf(1.0, dt + 0.08), dt + 0.02, 1.0)
					sp2.material = _make_wind_material(1.10 + float(idx % 4) * 0.1, 1.0, float(idx) * 0.55, 0.86, 0.20)
					frame.add_child(sp2)
				idx += 1
				y += 116.0

	# South Forest Belt beyond paddies (y=1375..1585)
	for s_band: Array in [[1388.0, 122.0, 0.90], [1482.0, 114.0, 0.82], [1565.0, 128.0, 0.76]]:
		var sy := float(s_band[0])
		var sstep := float(s_band[1])
		var stint := float(s_band[2])
		var sx := -150.0 + fmod(sy, 60.0)
		while sx <= 1950.0:
			var tex3: Texture2D = north_pool[(idx * 7 + int(sy)) % north_pool.size()]
			var sp3 := Sprite2D.new()
			sp3.texture = tex3
			sp3.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sp3.position = Vector2(sx, sy + float((idx * 23) % 28) - 14.0)
			sp3.offset = Vector2(0, -tex3.get_height() * 0.45)
			var sc3 := 0.95 + float((idx * 11) % 22) * 0.01
			sp3.scale = Vector2(sc3, sc3)
			sp3.flip_h = (idx % 2 == 0)
			sp3.modulate = Color(stint, minf(1.0, stint + 0.08), stint + 0.02, 1.0)
			sp3.material = _make_wind_material(1.20 + float(idx % 4) * 0.09, 1.05, float(idx) * 0.7, 0.88, 0.22)
			frame.add_child(sp3)
			idx += 1
			sx += sstep

	# Forest underbrush & ferns tucked beneath outer canopy edges
	var shrub_spots: Array[Vector2] = [
		Vector2(65, 110), Vector2(185, 86), Vector2(495, 76), Vector2(960, 72), Vector2(1240, 82),
		Vector2(1490, 92), Vector2(1690, 145), Vector2(44, 340), Vector2(36, 620), Vector2(42, 875),
		Vector2(1725, 290), Vector2(1735, 470), Vector2(1720, 710), Vector2(1732, 1085),
		Vector2(180, 1385), Vector2(420, 1392), Vector2(760, 1396), Vector2(1140, 1390), Vector2(1520, 1378),
	]
	for si in range(shrub_spots.size()):
		var btex: Texture2D = bush_pool[si % bush_pool.size()]
		var bsp := Sprite2D.new()
		bsp.texture = btex
		bsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bsp.position = shrub_spots[si]
		bsp.offset = Vector2(0, -btex.get_height() * 0.45)
		bsp.modulate = Color(0.84, 0.93, 0.84, 1.0)
		bsp.material = _make_wind_material(1.45, 0.9, float(si) * 0.8, 0.86, 0.15)
		frame.add_child(bsp)

	# Additive bamboo groves, blossoming accent trees & shoots softening outer canopy border seams (non-blocking)
	var border_blends: Array[Dictionary] = [
		{"tex": TEX_BAMBOO_WIDE_1, "pos": Vector2(340, 122),   "sc": 0.82, "flip": false},
		{"tex": TEX_BAMBOO_WIDE_2, "pos": Vector2(640, 108),   "sc": 0.80, "flip": true},
		{"tex": TEX_BAMBOO_WIDE_1, "pos": Vector2(1040, 124),  "sc": 0.82, "flip": true},
		{"tex": TEX_BAMBOO_WIDE_2, "pos": Vector2(1360, 126),  "sc": 0.82, "flip": false},
		{"tex": TEX_BAMBOO_WIDE_1, "pos": Vector2(1692, 420),  "sc": 0.84, "flip": false},
		{"tex": TEX_BAMBOO_WIDE_2, "pos": Vector2(1688, 756),  "sc": 0.84, "flip": true},
		{"tex": TEX_BAMBOO_WIDE_1, "pos": Vector2(1668, 1020), "sc": 0.82, "flip": false},
		{"tex": TEX_BAMBOO_WIDE_2, "pos": Vector2(78, 495),    "sc": 0.82, "flip": true},
		{"tex": TEX_BAMBOO_WIDE_1, "pos": Vector2(1470, 1356), "sc": 0.82, "flip": false},
		{"tex": TEX_TREE_BLOSSOM,  "pos": Vector2(204, 126),   "sc": 1.02, "flip": false},
		{"tex": TEX_TREE_BLOSSOM,  "pos": Vector2(976, 126),   "sc": 0.98, "flip": true},
		{"tex": TEX_TREE_BLOSSOM,  "pos": Vector2(1682, 910),  "sc": 1.00, "flip": false},
		{"tex": TEX_TREE_BLOSSOM,  "pos": Vector2(84, 920),    "sc": 0.98, "flip": true},
		{"tex": TEX_TREE_MANGO,    "pos": Vector2(530, 116),   "sc": 0.96, "flip": false},
		{"tex": TEX_TREE_CITRUS,   "pos": Vector2(1200, 118),  "sc": 0.94, "flip": true},
		{"tex": TEX_TREE_CITRUS,   "pos": Vector2(1676, 825),  "sc": 0.96, "flip": false},
		{"tex": TEX_TREE_MANGO,    "pos": Vector2(1635, 1365), "sc": 0.98, "flip": true},
		{"tex": TEX_TREE_CITRUS,   "pos": Vector2(90, 290),    "sc": 0.94, "flip": false},
		{"tex": TEX_BAMBOO_SHOOTS, "pos": Vector2(1658, 520),  "sc": 0.62, "flip": false},
		{"tex": TEX_BAMBOO_SHOOTS, "pos": Vector2(1656, 672),  "sc": 0.62, "flip": true},
		{"tex": TEX_BAMBOO_SHOOTS, "pos": Vector2(1708, 1190), "sc": 0.60, "flip": false},
	]
	for bi in range(border_blends.size()):
		var bb: Dictionary = border_blends[bi]
		var t_bb := bb["tex"] as Texture2D
		var b_sp := Sprite2D.new()
		b_sp.name = "BorderBlend_%d" % bi
		b_sp.texture = t_bb
		b_sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b_sp.position = bb["pos"] as Vector2
		b_sp.offset = Vector2(0, -t_bb.get_height() * 0.45)
		var sc_bb := float(bb["sc"])
		b_sp.scale = Vector2(sc_bb, sc_bb)
		b_sp.flip_h = bool(bb["flip"])
		b_sp.modulate = Color(0.92, 0.98, 0.92, 1.0)
		b_sp.material = _make_wind_material(1.22, 1.05, float(bi) * 0.62, 0.87, 0.22)
		frame.add_child(b_sp)


func _spawn_exit_canopy_overhangs(parent_node: Node = self) -> void:
	## Overhead leaf canopies framing West, East, and SE exits so trails blend naturally into forest shade (z=20, pass-through).
	var overhead := Node2D.new()
	overhead.name = "ExitCanopyOverhead"
	overhead.z_index = 20
	parent_node.add_child(overhead)

	var overhangs: Array[Dictionary] = [
		# West Farm Trail entrance shade tunnel
		{"tex": TEX_TREE_LUSH,    "pos": Vector2(-2, 704),   "sc": 1.08, "flip": false},
		{"tex": TEX_PALM_CURVE_R, "pos": Vector2(-8, 762),   "sc": 1.04, "flip": false},
		{"tex": TEX_TREE_MED,     "pos": Vector2(0, 818),    "sc": 1.02, "flip": true},
		# East NewDawn Trail forest overhang
		{"tex": TEX_TREE_GROVE,   "pos": Vector2(1788, 548), "sc": 1.06, "flip": false},
		{"tex": TEX_TREE_XL,      "pos": Vector2(1796, 608), "sc": 1.08, "flip": true},
		{"tex": TEX_PALM_CURVE_L, "pos": Vector2(1788, 668), "sc": 1.02, "flip": false},
		# SE Riverside & Forest Trail overhang
		{"tex": TEX_TREE_LUSH,    "pos": Vector2(1668, 1278), "sc": 1.06, "flip": false},
		{"tex": TEX_PALM_CURVE_L, "pos": Vector2(1624, 1340), "sc": 1.04, "flip": false},
		{"tex": TEX_TREE_GROVE,   "pos": Vector2(1706, 1322), "sc": 1.08, "flip": true},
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
	## Subtle drifting warm countryside sunlit pollen motes to make the village feel alive.
	var motes := CPUParticles2D.new()
	motes.name = "AmbientCountrysideBreeze"
	motes.z_index = 25
	motes.position = Vector2(900, 720)
	motes.amount = 42
	motes.lifetime = 6.5
	motes.preprocess = 3.0
	motes.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	motes.emission_rect_extents = Vector2(880, 680)
	motes.direction = Vector2(1.0, 0.35)
	motes.spread = 28.0
	motes.gravity = Vector2.ZERO
	motes.initial_velocity_min = 9.0
	motes.initial_velocity_max = 19.0
	motes.scale_amount_min = 1.5
	motes.scale_amount_max = 3.0
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(1.0, 0.96, 0.76, 0.0),
		Color(1.0, 0.95, 0.72, 0.42),
		Color(1.0, 0.95, 0.72, 0.0),
	])
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	motes.color_ramp = grad
	parent_node.add_child(motes)

	# Soft green canopy leaves drifting lazily beneath the Central Plaza shade tree
	var leaves := CPUParticles2D.new()
	leaves.name = "PlazaDriftingLeaves"
	leaves.z_index = 19
	leaves.position = Vector2(902, 636)
	leaves.texture = TEX_LEAF_GREEN
	leaves.amount = 10
	leaves.lifetime = 5.5
	leaves.preprocess = 2.0
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(56, 26)
	leaves.direction = Vector2(0.75, 0.65)
	leaves.spread = 40.0
	leaves.gravity = Vector2(3.0, 9.0)
	leaves.initial_velocity_min = 6.0
	leaves.initial_velocity_max = 14.0
	leaves.angular_velocity_min = -45.0
	leaves.angular_velocity_max = 45.0
	leaves.scale_amount_min = 0.24
	leaves.scale_amount_max = 0.34
	var l_grad := Gradient.new()
	l_grad.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0)])
	l_grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	leaves.color_ramp = l_grad
	parent_node.add_child(leaves)

	# Evening & nighttime fireflies gently rising above the southern paddies & meadows
	_fireflies = CPUParticles2D.new()
	_fireflies.name = "VillageNightFireflies"
	_fireflies.z_index = 24
	_fireflies.position = Vector2(860, 1175)
	var ff_mat := CanvasItemMaterial.new()
	ff_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	ff_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_fireflies.material = ff_mat
	_fireflies.amount = 28
	_fireflies.lifetime = 4.2
	_fireflies.preprocess = 2.0
	_fireflies.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_fireflies.emission_rect_extents = Vector2(680, 175)
	_fireflies.direction = Vector2(0.0, -1.0)
	_fireflies.spread = 70.0
	_fireflies.gravity = Vector2(0.0, -2.5)
	_fireflies.initial_velocity_min = 4.0
	_fireflies.initial_velocity_max = 11.0
	_fireflies.scale_amount_min = 1.8
	_fireflies.scale_amount_max = 3.2
	var ff_grad := Gradient.new()
	ff_grad.colors = PackedColorArray([Color(0.85, 1.0, 0.48, 0.0), Color(0.88, 1.0, 0.50, 0.90), Color(0.85, 1.0, 0.48, 0.0)])
	ff_grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	_fireflies.color_ramp = ff_grad
	_fireflies.visible = false
	parent_node.add_child(_fireflies)

	# Living village wildlife (butterflies, canal dragonflies, overhead songbirds — zero colliders)
	for wi in range(WILDLIFE_SPECS.size()):
		var w: Dictionary = WILDLIFE_SPECS[wi]
		var w_frames: Array[Texture2D] = FRAMES_BUTTERFLY
		var w_kind := str(w["kind"])
		if w_kind == "dragonfly":
			w_frames = FRAMES_DRAGONFLY
		elif w_kind == "bird":
			w_frames = FRAMES_BIRD
		var anim := _add_anim_sprite("Map02Wildlife_%d" % wi, w_frames, w["pos"] as Vector2, float(w["fps"]), float(w["sc"]), parent_node, int(w["z"]))
		if w_kind == "bird":
			anim.flip_h = float(w["dir"]) > 0.0
		_register_wildlife_agent(anim, w, wi)


func _register_wildlife_agent(anim: AnimatedSprite2D, spec: Dictionary, idx: int) -> void:
	_wildlife_agents.append({
		"kind": str(spec["kind"]),
		"node": anim,
		"origin": spec["pos"] as Vector2,
		"radius": spec["rad"] as Vector2,
		"speed": float(spec["sp"]),
		"y_freq": float(spec["y_freq"]),
		"phase": float(idx) * 1.15,
		"t": float(idx) * 0.85,
		"dir": float(spec["dir"]),
		"prev_pos": anim.position,
	})


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _tm_ref == null:
		_tm_ref = get_node_or_null("/root/TimeManager")
	var lamp_int := 0.0
	if _tm_ref and _tm_ref.has_method("get_lamp_intensity"):
		lamp_int = clampf(float(_tm_ref.call("get_lamp_intensity")), 0.0, 1.0)
	if _fireflies and is_instance_valid(_fireflies):
		var target_ff_a := lamp_int * 0.85
		if absf(target_ff_a - _last_firefly_alpha) >= 0.015:
			_last_firefly_alpha = target_ff_a
			_fireflies.visible = lamp_int > 0.08
			_fireflies.modulate.a = target_ff_a

	var day_wildlife_a := clampf(1.0 - lamp_int * 1.15, 0.0, 1.0)
	var step_delta := clampf(delta, 0.0, 0.1)
	for item: Dictionary in _wildlife_agents:
		var sp := item["node"] as AnimatedSprite2D
		if not sp or not is_instance_valid(sp):
			continue
		sp.visible = day_wildlife_a > 0.04
		if not sp.visible:
			continue
		sp.modulate.a = day_wildlife_a
		var t: float = float(item["t"]) + step_delta * float(item["speed"])
		item["t"] = t
		var origin := item["origin"] as Vector2
		var radius := item["radius"] as Vector2
		var kind := str(item["kind"])
		var prev_pos := sp.position
		var next_pos := prev_pos
		if kind == "bird":
			var dir_sign := float(item["dir"])
			var span := 1960.0
			var travel := fposmod(origin.x * dir_sign + t * 52.0, span)
			var gx := (-80.0 + travel) if dir_sign > 0.0 else (1880.0 - travel)
			next_pos = Vector2(gx, origin.y + sin(t * float(item["y_freq"])) * 16.0)
			# Base bird frames face LEFT: +X flight sets flip_h = true, -X flight sets flip_h = false.
			sp.flip_h = dir_sign > 0.0
		else:
			var dx := sin(t) * radius.x
			var dy := sin(t * float(item["y_freq"]) + float(item["phase"])) * radius.y
			next_pos = origin + Vector2(dx, dy)
			var vel := next_pos - prev_pos
			if kind == "dragonfly":
				if vel.length_squared() > 0.0004:
					sp.rotation = lerp_angle(sp.rotation, vel.angle() + PI * 0.5, minf(1.0, step_delta * 10.0))
			else:
				if absf(vel.x) > 0.005:
					sp.flip_h = vel.x < 0.0
				sp.rotation = lerp_angle(sp.rotation, clampf(vel.x * 0.25, -0.28, 0.28), minf(1.0, step_delta * 8.0))
		sp.position = next_pos
		item["prev_pos"] = prev_pos


func set_noticeboard_inspected(inspected: bool) -> void:
	if not _noticeboard_poster:
		return
	_noticeboard_poster.texture = TEX_NOTICE_PAUNAWA if inspected else TEX_POSTER_TORN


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
	# 1. Seamless outer grass canopy extending past 1800x1440 camera edges
	var backdrop := Sprite2D.new()
	backdrop.name = "OuterCanopyBackdrop"
	backdrop.z_index = -15
	backdrop.texture = TEX_OUTER_CANOPY
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	backdrop.region_enabled = true
	backdrop.region_rect = Rect2(0, 0, 2600, 2240)
	backdrop.centered = false
	backdrop.position = Vector2(-400, -400)
	parent_node.add_child(backdrop)

	# 2. Flood-keyed 2x Image-Gen Enhanced MAP 02 Terrain Foundation (3600x2880 -> 1800x1440 world)
	var base := Sprite2D.new()
	base.name = "TerrainFoundation"
	base.z_index = -10
	base.texture = TEX_TERRAIN_FOUNDATION
	base.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	base.centered = false
	base.position = Vector2.ZERO
	base.scale = Vector2(0.5, 0.5)
	parent_node.add_child(base)


func _spawn_scatter_decals(parent_node: Node = self) -> void:
	var scatter := Node2D.new()
	scatter.name = "GroundScatter"
	scatter.z_index = -8
	parent_node.add_child(scatter)

	var decals: Array[Dictionary] = [
		# Crisp porch stepping stones, Barangay Hall steps & Lola garden trail stones over clean grass
		{"tex": TEX_STAIRS_STONE, "pos": Vector2(902, 466), "scale": 0.78},
		{"tex": TEX_STEP_GROUP,   "pos": Vector2(286, 694), "scale": 0.68},
		{"tex": TEX_STEP_GROUP,   "pos": Vector2(466, 434), "scale": 0.66},
		{"tex": TEX_STEP_2A,      "pos": Vector2(1302, 434), "scale": 0.72},
		{"tex": TEX_STEP_2A,      "pos": Vector2(454, 1084), "scale": 0.72},
		{"tex": TEX_STEP_2A,      "pos": Vector2(1198, 1084), "scale": 0.72},
		{"tex": TEX_STEP_1,       "pos": Vector2(204, 728), "scale": 0.65},
		{"tex": TEX_STEP_2,       "pos": Vector2(238, 720), "scale": 0.65},
		{"tex": TEX_STEP_1,       "pos": Vector2(328, 252), "scale": 0.65},
		{"tex": TEX_STEP_2,       "pos": Vector2(328, 290), "scale": 0.65},
		{"tex": TEX_STEP_1,       "pos": Vector2(328, 328), "scale": 0.65},
		{"tex": TEX_STEP_2,       "pos": Vector2(328, 366), "scale": 0.65},
		{"tex": TEX_STEP_1,       "pos": Vector2(328, 404), "scale": 0.65},
		{"tex": TEX_STEP_2,       "pos": Vector2(368, 418), "scale": 0.65},
		# Subtle natural canal-corner wildflowers & pebbles (zero segmented stone walls)
		{"tex": TEX_SCATTER_ROCK1, "pos": Vector2(192, 1110), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW2,  "pos": Vector2(488, 1108), "scale": 0.68},
		{"tex": TEX_SCATTER_ROCK2, "pos": Vector2(780, 1110), "scale": 0.70},
		{"tex": TEX_SCATTER_FLW3,  "pos": Vector2(1080, 1108), "scale": 0.68},
		# Wildflowers & pebbles across open grass margins
		{"tex": TEX_SCATTER_FLW1,  "pos": Vector2(160, 680), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW2,  "pos": Vector2(560, 470), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW3,  "pos": Vector2(1140, 440), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW4,  "pos": Vector2(720, 880), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW1,  "pos": Vector2(1460, 820), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW2,  "pos": Vector2(390, 1092), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW3,  "pos": Vector2(250, 495), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW4,  "pos": Vector2(615, 295), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW1,  "pos": Vector2(1185, 505), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW2,  "pos": Vector2(1530, 560), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW3,  "pos": Vector2(330, 865), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW4,  "pos": Vector2(1075, 875), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW1,  "pos": Vector2(1515, 995), "scale": 0.72},
		{"tex": TEX_SCATTER_FLW2,  "pos": Vector2(580, 1365), "scale": 0.72},
		{"tex": TEX_SCATTER_ROCK1, "pos": Vector2(610, 560), "scale": 0.72},
		{"tex": TEX_SCATTER_ROCK2, "pos": Vector2(1150, 740), "scale": 0.72},
		{"tex": TEX_SCATTER_ROCK3, "pos": Vector2(1490, 1080), "scale": 0.72},
		{"tex": TEX_SCATTER_ROCK1, "pos": Vector2(840, 865), "scale": 0.72},
		{"tex": TEX_SCATTER_ROCK2, "pos": Vector2(1355, 845), "scale": 0.72},
		{"tex": TEX_SCATTER_ROCK3, "pos": Vector2(1100, 1355), "scale": 0.72},
		# Pass-through roadside wildflower clusters, fallen leaves & pebbles framing dirt bends cleanly
		{"tex": TEX_ROAD_FLW_PINK,  "pos": Vector2(198, 704),  "scale": 0.66},
		{"tex": TEX_ROAD_FLW_WHITE, "pos": Vector2(362, 706),  "scale": 0.66},
		{"tex": TEX_ROAD_FLW_YEL,   "pos": Vector2(686, 464),  "scale": 0.66},
		{"tex": TEX_ROAD_FLW_PINK,  "pos": Vector2(1136, 468), "scale": 0.66},
		{"tex": TEX_ROAD_FLW_WHITE, "pos": Vector2(1164, 836), "scale": 0.66},
		{"tex": TEX_ROAD_FLW_YEL,   "pos": Vector2(1548, 868), "scale": 0.66},
		{"tex": TEX_ROAD_FLW_PINK,  "pos": Vector2(1426, 1192),"scale": 0.66},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(662, 344),  "scale": 0.68},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(1126, 540), "scale": 0.68},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(1588, 636), "scale": 0.68},
		{"tex": TEX_LEAVES_SCATTER, "pos": Vector2(1516, 1084),"scale": 0.68},
		{"tex": TEX_PEBBLES_SCATTER,"pos": Vector2(328, 774),  "scale": 0.70},
		{"tex": TEX_PEBBLES_SCATTER,"pos": Vector2(738, 858),  "scale": 0.70},
		{"tex": TEX_PEBBLES_SCATTER,"pos": Vector2(1178, 762), "scale": 0.70},
		{"tex": TEX_MOSS_TUFT,      "pos": Vector2(148, 1118), "scale": 0.68},
		{"tex": TEX_MOSS_TUFT,      "pos": Vector2(1408, 1118),"scale": 0.68},
	]
	for d: Dictionary in decals:
		var sp := Sprite2D.new()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.texture = d["tex"] as Texture2D
		sp.position = d["pos"] as Vector2
		var sc: float = float(d.get("scale", 1.0))
		sp.scale = Vector2(sc, sc)
		scatter.add_child(sp)


func _add_canal_seg(parent_node: Node2D, tex: Texture2D, pos: Vector2, sc: Vector2 = Vector2.ONE) -> void:
	var sp := Sprite2D.new()
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.texture = tex
	sp.position = pos
	sp.scale = sc
	parent_node.add_child(sp)


func _spawn_paddies_and_gardens() -> void:
	# Crisp Pixel-Art Irrigation Canals framing the 4 Southern Rice Paddies (z = -8, underneath paddies z = -7)
	var canals := Node2D.new()
	canals.name = "IrrigationCanals"
	canals.z_index = -8
	_lyr_gardens.add_child(canals)

	# Draw vertical feeder channels first so they join solidly underneath every corner and T-junction
	for vx: float in [192.0, 488.0, 788.0, 1088.0, 1380.0]:
		_add_canal_seg(canals, TEX_CANAL_V_MED, Vector2(vx, 1184.0), Vector2(1.0, 1.06))
		_add_canal_seg(canals, TEX_CANAL_V_MED, Vector2(vx, 1268.0), Vector2(1.0, 1.06))

	var canal_specs: Array[Dictionary] = [
		# Main east-west header canal first, then corners & T-junctions on top so water channels sit flush
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(288, 1126),  "sc": Vector2(1.08, 1.0)},
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(400, 1126),  "sc": Vector2(0.85, 1.0)},
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(586, 1126),  "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(686, 1126),  "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(886, 1126),  "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(986, 1126),  "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(1186, 1126), "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_H_LG,      "pos": Vector2(1290, 1126), "sc": Vector2(1.05, 1.0)},
		{"tex": TEX_CANAL_CORNER_TL, "pos": Vector2(192, 1130),  "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_T_SOUTH,   "pos": Vector2(488, 1128),  "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_T_SOUTH,   "pos": Vector2(788, 1128),  "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_T_SOUTH,   "pos": Vector2(1088, 1128), "sc": Vector2(1.0, 1.0)},
		{"tex": TEX_CANAL_CORNER_TR, "pos": Vector2(1380, 1130), "sc": Vector2(1.0, 1.0)},
	]
	for cs: Dictionary in canal_specs:
		_add_canal_seg(canals, cs["tex"] as Texture2D, cs["pos"] as Vector2, cs["sc"] as Vector2)

	# Subtle animated water flow ripples inside irrigation canal channels (pure visual, zero collider)
	var ripple_specs: Array[Dictionary] = [
		{"pos": Vector2(265, 1126),  "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(395, 1126),  "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(585, 1126),  "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(695, 1126),  "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(885, 1126),  "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(995, 1126),  "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(1185, 1126), "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(1295, 1126), "sc": Vector2(0.24, 0.16), "rot": 0.0},
		{"pos": Vector2(488, 1222),  "sc": Vector2(0.22, 0.14), "rot": PI * 0.5},
		{"pos": Vector2(1088, 1222), "sc": Vector2(0.22, 0.14), "rot": PI * 0.5},
	]
	for ri in range(ripple_specs.size()):
		var rs: Dictionary = ripple_specs[ri]
		var anim := _add_anim_sprite("CanalRipple_%d" % ri, FRAMES_CANAL_RIPPLE, rs["pos"] as Vector2, 5.2 + float(ri % 3) * 0.4, 1.0, canals, -7)
		anim.scale = rs["sc"] as Vector2
		anim.rotation = float(rs["rot"])
		anim.modulate = Color(0.90, 0.98, 1.0, 0.54)
		anim.frame = ri % FRAMES_CANAL_RIPPLE.size()

	# Delicate aquatic reeds, hyacinths, lotus blooms & bank pebbles hugging canal corners/banks
	var bank_flora: Array[Dictionary] = [
		{"tex": TEX_LOTUS_PINK,     "pos": Vector2(488, 1184),  "sc": 0.24, "sway": true,  "z": -7},
		{"tex": TEX_LOTUS_WHITE,    "pos": Vector2(788, 1265),  "sc": 0.24, "sway": true,  "z": -7},
		{"tex": TEX_LOTUS_PINK,     "pos": Vector2(1380, 1192), "sc": 0.24, "sway": true,  "z": -7},
		{"tex": TEX_SEDGE_LOW,      "pos": Vector2(340, 1122),  "sc": 0.34, "sway": true,  "z": -6},
		{"tex": TEX_SEDGE_LOW,      "pos": Vector2(638, 1122),  "sc": 0.34, "sway": true,  "z": -6},
		{"tex": TEX_SEDGE_LOW,      "pos": Vector2(938, 1122),  "sc": 0.34, "sway": true,  "z": -6},
		{"tex": TEX_SEDGE_LOW,      "pos": Vector2(1234, 1122), "sc": 0.34, "sway": true,  "z": -6},
		{"tex": TEX_CATTAILS,       "pos": Vector2(178, 1144),  "sc": 0.36, "sway": true,  "z": -6},
		{"tex": TEX_CATTAILS,       "pos": Vector2(488, 1326),  "sc": 0.36, "sway": true,  "z": -6},
		{"tex": TEX_CATTAILS,       "pos": Vector2(788, 1328),  "sc": 0.36, "sway": true,  "z": -6},
		{"tex": TEX_CATTAILS,       "pos": Vector2(1088, 1326), "sc": 0.36, "sway": true,  "z": -6},
		{"tex": TEX_CATTAILS,       "pos": Vector2(1394, 1144), "sc": 0.36, "sway": true,  "z": -6},
		{"tex": TEX_HYACINTH,       "pos": Vector2(204, 1152),  "sc": 0.30, "sway": true,  "z": -6},
		{"tex": TEX_HYACINTH,       "pos": Vector2(774, 1242),  "sc": 0.30, "sway": true,  "z": -6},
		{"tex": TEX_HYACINTH,       "pos": Vector2(1072, 1184), "sc": 0.30, "sway": true,  "z": -6},
		{"tex": TEX_PEBBLES_CL_1,   "pos": Vector2(228, 1116),  "sc": 0.38, "sway": false, "z": -6},
		{"tex": TEX_PEBBLES_CL_2,   "pos": Vector2(544, 1116),  "sc": 0.38, "sway": false, "z": -6},
		{"tex": TEX_PEBBLES_CL_1,   "pos": Vector2(844, 1116),  "sc": 0.38, "sway": false, "z": -6},
		{"tex": TEX_PEBBLES_CL_2,   "pos": Vector2(1156, 1116), "sc": 0.38, "sway": false, "z": -6},
	]
	for bfi in range(bank_flora.size()):
		var bf: Dictionary = bank_flora[bfi]
		var bf_tex := bf["tex"] as Texture2D
		var bf_sp := _add_prop("CanalBankFlora_%d" % bfi, bf_tex, bf["pos"] as Vector2, Vector2(0, -bf_tex.get_height() * 0.42), float(bf["sc"]), bool(bf["sway"]), float(bfi) * 0.55, canals)
		bf_sp.z_index = int(bf["z"])

	# 4 Southern Irrigated Rice Paddy Crops tucked cleanly inside green berm banks (z = -7)
	var paddies := Node2D.new()
	paddies.name = "RicePaddies"
	paddies.z_index = -7
	_lyr_gardens.add_child(paddies)

	var paddy_specs: Array[Dictionary] = [
		{"tex": TEX_PADDY_DUAL,  "pos": Vector2(340, 1228),  "scale": Vector2(0.90, 0.72)},
		{"tex": TEX_PADDY_GOLD,  "pos": Vector2(638, 1196),  "scale": Vector2(1.03, 0.64)},
		{"tex": TEX_PADDY_GOLD,  "pos": Vector2(638, 1262),  "scale": Vector2(1.03, 0.64)},
		{"tex": TEX_PADDY_DUAL,  "pos": Vector2(938, 1228),  "scale": Vector2(0.90, 0.72)},
		{"tex": TEX_PADDY_GOLD,  "pos": Vector2(1234, 1196), "scale": Vector2(1.03, 0.63)},
		{"tex": TEX_PADDY_GOLD,  "pos": Vector2(1234, 1260), "scale": Vector2(1.03, 0.63)},
	]
	for pidx in range(paddy_specs.size()):
		var p: Dictionary = paddy_specs[pidx]
		var sp := Sprite2D.new()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.texture = p["tex"] as Texture2D
		sp.position = p["pos"] as Vector2
		sp.scale = p["scale"] as Vector2
		sp.material = _make_wind_material(1.22, 0.70, float(pidx) * 0.85, 0.96, 0.14)
		paddies.add_child(sp)

	# 3 Full 2-Tier Fenced Village Gardens (crisp 2x PNGs @ 0.50x centered on brown soil beds)
	var garden_sprites: Array[Dictionary] = [
		{"name": "LolaSelyaGardenTop", "tex": TEX_GARDEN_FLOWER_XL, "pos": Vector2(215, 318),  "scale": 0.50},
		{"name": "LolaSelyaGardenBot", "tex": TEX_GARDEN_MIXED,     "pos": Vector2(215, 410),  "scale": 0.50},
		{"name": "SantosGardenLTop",   "tex": TEX_GARDEN_PECHAY,    "pos": Vector2(222, 974),  "scale": 0.50},
		{"name": "SantosGardenLBot",   "tex": TEX_GARDEN_EGGPLANT,  "pos": Vector2(222, 1054), "scale": 0.50},
		{"name": "SantosGardenRTop",   "tex": TEX_GARDEN_TRELLIS,   "pos": Vector2(716, 956),  "scale": 0.50},
		{"name": "SantosGardenRBot",   "tex": TEX_GARDEN_TOMATO,    "pos": Vector2(716, 1054), "scale": 0.50},
	]
	for g: Dictionary in garden_sprites:
		var tex: Texture2D = g["tex"] as Texture2D
		_add_prop(str(g["name"]), tex, g["pos"] as Vector2, Vector2(0, -tex.get_height() * 0.45), float(g["scale"]), false, 0.0, _lyr_gardens)

	var garden_cols: Array[Dictionary] = [
		{"center": Vector2(215, 323), "size": Vector2(168, 164)},
		{"center": Vector2(222, 977), "size": Vector2(166, 152)},
		{"center": Vector2(716, 966), "size": Vector2(186, 166)},
	]
	for i in range(garden_cols.size()):
		var gc: Dictionary = garden_cols[i]
		_add_rect_collider("GardenCol_%d" % i, gc["center"] as Vector2, gc["size"] as Vector2)


func _spawn_landmarks() -> void:
	# 5 Residences matching exact terrain pads on 1800x1440 foundation
	_add_prop("AlingRosaHouse", TEX_HOUSE_ROSA, Vector2(285, 646), Vector2(0, -TEX_HOUSE_ROSA.get_height() * 0.44), 1.0, false, 0.0, _lyr_landmarks)
	_add_prop("LolaSelyaHouse", TEX_HOUSE_SELYA, Vector2(468, 392), Vector2(0, -TEX_HOUSE_SELYA.get_height() * 0.44), 0.94, false, 0.0, _lyr_landmarks)
	_add_prop("ReyesHouse", TEX_HOUSE_REYES, Vector2(1305, 395), Vector2(0, -TEX_HOUSE_REYES.get_height() * 0.44), 0.96, false, 0.0, _lyr_landmarks)
	_add_prop("SantosHouse", TEX_HOUSE_SANTOS, Vector2(452, 1048), Vector2(0, -TEX_HOUSE_SANTOS.get_height() * 0.44), 0.95, false, 0.0, _lyr_landmarks)
	_add_prop("TomasBelenHouse", TEX_HOUSE_TOMAS, Vector2(1198, 1048), Vector2(0, -TEX_HOUSE_TOMAS.get_height() * 0.44), 0.98, false, 0.0, _lyr_landmarks)

	# Landmark 6: Mercado Market (Barrel Shed + Nestor's Blue + Nelson's Red)
	_add_prop("MercadoBarrelShed", TEX_BARREL_SHED, Vector2(440, 812), Vector2(0, -TEX_BARREL_SHED.get_height() * 0.45), 1.0, false, 0.0, _lyr_landmarks)
	_add_prop("MercadoNestor", TEX_STALL_NESTOR, Vector2(542, 814), Vector2(0, -TEX_STALL_NESTOR.get_height() * 0.45), 1.0, false, 0.0, _lyr_landmarks)
	_add_prop("MercadoNelson", TEX_STALL_NELSON, Vector2(664, 814), Vector2(0, -TEX_STALL_NELSON.get_height() * 0.45), 1.0, false, 0.0, _lyr_landmarks)

	# Landmark 7: Pandayan Blacksmith + Active Hearth Fire Glow & Rising Embers
	_add_prop("PandayanBlacksmith", TEX_PANDAYAN, Vector2(1352, 684), Vector2(0, -TEX_PANDAYAN.get_height() * 0.44), 1.0, false, 0.0, _lyr_landmarks)
	var forge_fire := _add_prop("PandayanForgeFire", TEX_FORGE_FIRE_GLOW, Vector2(1373, 685), Vector2(0, -45), 0.88, false, 0.0, _lyr_landmarks)
	var embers := CPUParticles2D.new()
	embers.name = "PandayanForgeEmbers"
	embers.position = Vector2(0, -46)
	embers.amount = 14
	embers.lifetime = 1.15
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	embers.emission_rect_extents = Vector2(11, 3)
	embers.direction = Vector2(0, -1)
	embers.spread = 22.0
	embers.gravity = Vector2(0, -14)
	embers.initial_velocity_min = 8.0
	embers.initial_velocity_max = 18.0
	embers.scale_amount_min = 1.2
	embers.scale_amount_max = 2.4
	embers.color = Color(1.0, 0.58, 0.14, 0.88)
	forge_fire.add_child(embers)

	# Landmark 8: Barangay Hall + Flagpole + Noticeboard (Y-sort anchor 430 keeps walking player always in front of steps)
	_add_prop("BarangayHall", TEX_BARANGAY_HALL, Vector2(924, 430), Vector2(0, -TEX_BARANGAY_HALL.get_height() * 0.433871), 1.0, false, 0.0, _lyr_landmarks)

	# Landmark 9: Central Plaza Lush Flower Planter + Towering Shade Tree (2x sprites @ 0.68x centered cleanly)
	_add_prop("PlazaFlowerPlanter", TEX_PLAZA_PLANTER, Vector2(902, 704), Vector2(0, -TEX_PLAZA_PLANTER.get_height() * 0.46), 0.68, false, 0.0, _lyr_landmarks)
	_add_prop("PlazaCenterTree", TEX_PLAZA_TREE, Vector2(902, 678), Vector2(0, -TEX_PLAZA_TREE.get_height() * 0.46), 0.68, true, 0.2, _lyr_landmarks)


func _build_yard_fence(tag: String, lx: float, rx: float, ty: float, by: float, gate_x0: float, gate_x1: float, left_side: bool, right_side: bool, front_side: bool, flw_tex: Texture2D) -> void:
	var idx := 0
	if left_side:
		_add_prop("Fence_%s_TL" % tag, TEX_FENCE_TL, Vector2(lx + 14.0, ty + 6.0), Vector2(0, -TEX_FENCE_TL.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
	if right_side:
		_add_prop("Fence_%s_TR" % tag, TEX_FENCE_TR, Vector2(rx - 14.0, ty + 6.0), Vector2(0, -TEX_FENCE_TR.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
	var x_start := lx + (42.0 if left_side else 34.0)
	var x_end := rx - (42.0 if right_side else 34.0)
	var cx := x_start
	while true:
		var px := minf(cx, x_end)
		var is_last := px >= x_end - 1.0
		var seg_tex: Texture2D = TEX_FENCE_3 if is_last else (flw_tex if (idx % 2 == 1 and x_end - cx > 36.0) else TEX_FENCE_3)
		_add_prop("Fence_%s_Top_%d" % [tag, idx], seg_tex, Vector2(px, ty), Vector2(0, -seg_tex.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
		if is_last:
			break
		var next_tex: Texture2D = flw_tex if ((idx + 1) % 2 == 1 and x_end - (cx + 52.0) > 36.0) else TEX_FENCE_3
		cx += seg_tex.get_width() * 0.5 + next_tex.get_width() * 0.5 - 10.0
		idx += 1
	_add_rect_collider("FenceCol_%s_Top" % tag, Vector2((lx + rx) * 0.5, ty - 4.0), Vector2(rx - lx, 14.0))

	if left_side:
		var vy := ty + 28.0
		var v_i := 0
		while vy <= by - 10.0:
			_add_prop("Fence_%s_L_%d" % [tag, v_i], TEX_FENCE_VERT, Vector2(lx, vy), Vector2(0, -TEX_FENCE_VERT.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
			vy += 30.0
			v_i += 1
		_add_rect_collider("FenceCol_%s_L" % tag, Vector2(lx, (ty + by) * 0.5), Vector2(14.0, maxf(24.0, by - ty - 10.0)))
	if right_side:
		var vy2 := ty + 28.0
		var v_i2 := 0
		while vy2 <= by - 10.0:
			_add_prop("Fence_%s_R_%d" % [tag, v_i2], TEX_FENCE_VERT, Vector2(rx, vy2), Vector2(0, -TEX_FENCE_VERT.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
			vy2 += 30.0
			v_i2 += 1
		_add_rect_collider("FenceCol_%s_R" % tag, Vector2(rx, (ty + by) * 0.5), Vector2(14.0, maxf(24.0, by - ty - 10.0)))

	if front_side:
		if left_side and gate_x0 > lx + 28.0:
			_add_prop("Fence_%s_BL" % tag, TEX_FENCE_BL, Vector2(lx + 14.0, by), Vector2(0, -TEX_FENCE_BL.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
			var wl_x := lx + 42.0
			var wl_i := 0
			while wl_x <= gate_x0 - 16.0:
				var stex := flw_tex if (wl_i % 2 == 0) else TEX_FENCE_2
				_add_prop("Fence_%s_FL_%d" % [tag, wl_i], stex, Vector2(wl_x, by), Vector2(0, -stex.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
				wl_x += 42.0
				wl_i += 1
			_add_rect_collider("FenceCol_%s_FL" % tag, Vector2((lx + gate_x0) * 0.5, by - 4.0), Vector2(gate_x0 - lx, 12.0))
		if right_side and rx - gate_x1 > 28.0:
			_add_prop("Fence_%s_BR" % tag, TEX_FENCE_BR, Vector2(rx - 14.0, by), Vector2(0, -TEX_FENCE_BR.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
			var wr_x := gate_x1 + 18.0
			var wr_i := 0
			while wr_x <= rx - 36.0:
				var rtex := flw_tex if (wr_i % 2 == 0) else TEX_FENCE_2
				_add_prop("Fence_%s_FR_%d" % [tag, wr_i], rtex, Vector2(wr_x, by), Vector2(0, -rtex.get_height() * 0.5), 1.0, false, 0.0, _lyr_fences)
				wr_x += 42.0
				wr_i += 1
			_add_rect_collider("FenceCol_%s_FR" % tag, Vector2((gate_x1 + rx) * 0.5, by - 4.0), Vector2(rx - gate_x1, 12.0))


func _spawn_house_perimeter_fences() -> void:
	## Reference-faithful bamboo perimeter fences around every residence with flower accents & clean front gates.
	_build_yard_fence("Rosa",   136.0,  434.0, 486.0,  676.0,  246.0,  328.0, true,  true,  true,  TEX_FENCE_FLW)
	_build_yard_fence("Selya",  342.0,  598.0, 202.0,  422.0,  342.0,  528.0, false, true,  true,  TEX_FENCE_FLW)
	_build_yard_fence("Reyes", 1152.0, 1464.0, 208.0,  430.0, 1264.0, 1344.0, true,  true,  true,  TEX_FENCE_WHT)
	_build_yard_fence("Santos", 312.0,  598.0, 878.0, 1064.0,  340.0,  560.0, false, false, false, TEX_FENCE_MIX)
	_add_prop("Fence_Santos_AccentL", TEX_FENCE_MIX, Vector2(326.0, 1066.0), Vector2(0, -TEX_FENCE_MIX.get_height() * 0.45), 0.85, false, 0.0, _lyr_fences)
	_add_prop("Fence_Santos_AccentR", TEX_FENCE_MIX, Vector2(584.0, 1066.0), Vector2(0, -TEX_FENCE_MIX.get_height() * 0.45), 0.85, false, 0.0, _lyr_fences)
	_build_yard_fence("Tomas", 1044.0, 1396.0, 882.0, 1066.0, 1156.0, 1242.0, true,  true,  true,  TEX_FENCE_MIX)


func _spawn_plaza_and_yard_props() -> void:
	# Solid furniture, lamps & standing monuments (small ground clutter below has NO collider)
	var solid_props: Array[Dictionary] = [
		# 4 Plaza Benches + Side Plaza Benches
		{"tex": TEX_BENCH_FRONT, "pos": Vector2(768, 576),  "scale": 1.0,  "col_off": Vector2(0, -8), "col_sz": Vector2(54, 18)},
		{"tex": TEX_BENCH_FRONT, "pos": Vector2(1032, 576), "scale": 1.0,  "col_off": Vector2(0, -8), "col_sz": Vector2(54, 18)},
		{"tex": TEX_BENCH_BACK,  "pos": Vector2(805, 792),  "scale": 1.0,  "col_off": Vector2(0, -8), "col_sz": Vector2(54, 18)},
		{"tex": TEX_BENCH_BACK,  "pos": Vector2(995, 792),  "scale": 1.0,  "col_off": Vector2(0, -8), "col_sz": Vector2(54, 18)},
		{"tex": TEX_BENCH_RIGHT, "pos": Vector2(738, 686),  "scale": 0.94, "col_off": Vector2(0, -6), "col_sz": Vector2(22, 42)},
		{"tex": TEX_BENCH_LEFT,  "pos": Vector2(1066, 686), "scale": 0.94, "col_off": Vector2(0, -6), "col_sz": Vector2(22, 42)},
		# 4 Bannered Lamp Posts + Relocated Hall Approach Lamps + Double Plaza Rim Lamps
		{"tex": TEX_LAMP_2,      "pos": Vector2(750, 535),  "scale": 0.95, "col_off": Vector2(0, -6), "col_sz": Vector2(22, 16)},
		{"tex": TEX_LAMP_2,      "pos": Vector2(1050, 535), "scale": 0.95, "col_off": Vector2(0, -6), "col_sz": Vector2(22, 16)},
		{"tex": TEX_LAMP_3,      "pos": Vector2(746, 770),  "scale": 0.95, "col_off": Vector2(0, -6), "col_sz": Vector2(22, 16)},
		{"tex": TEX_LAMP_3,      "pos": Vector2(1054, 770), "scale": 0.95, "col_off": Vector2(0, -6), "col_sz": Vector2(22, 16)},
		{"tex": TEX_LAMP_R,      "pos": Vector2(706, 514),  "scale": 0.88, "col_off": Vector2(0, -5), "col_sz": Vector2(18, 14)},
		{"tex": TEX_LAMP_L,      "pos": Vector2(1098, 514), "scale": 0.88, "col_off": Vector2(0, -5), "col_sz": Vector2(18, 14)},
		{"tex": TEX_LAMP_DOUBLE, "pos": Vector2(692, 650),  "scale": 0.85, "col_off": Vector2(0, -6), "col_sz": Vector2(20, 14)},
		{"tex": TEX_LAMP_DOUBLE, "pos": Vector2(1112, 650), "scale": 0.85, "col_off": Vector2(0, -6), "col_sz": Vector2(20, 14)},
		{"tex": TEX_LAMP_R,      "pos": Vector2(1135, 768), "scale": 0.88, "col_off": Vector2(0, -5), "col_sz": Vector2(18, 14)},
		# Pandayan Blacksmith & Mercado equipment (cleanly spaced, no ladder/lamp overlap)
		{"tex": TEX_GRINDSTONE,    "pos": Vector2(1206, 698), "scale": 0.95, "col_off": Vector2(0, -6), "col_sz": Vector2(36, 18)},
		{"tex": TEX_ANVIL,         "pos": Vector2(1268, 708), "scale": 0.95, "col_off": Vector2(0, -6), "col_sz": Vector2(36, 18)},
		{"tex": TEX_QUENCH_TROUGH, "pos": Vector2(1442, 694), "scale": 0.92, "col_off": Vector2(0, -5), "col_sz": Vector2(36, 16)},
		{"tex": TEX_LUMBER,        "pos": Vector2(1446, 732), "scale": 0.96, "col_off": Vector2(0, -6), "col_sz": Vector2(40, 18)},
		{"tex": TEX_CRATE_STACK,   "pos": Vector2(386, 798),  "scale": 1.0,  "col_off": Vector2(0, -6), "col_sz": Vector2(44, 18)},
		{"tex": TEX_BAMBOO_SHELF,  "pos": Vector2(886, 1022), "scale": 0.88, "col_off": Vector2(0, -5), "col_sz": Vector2(32, 14)},
		{"tex": TEX_CLOTHESLINE,   "pos": Vector2(968, 1020), "scale": 1.0,  "col_off": Vector2(0, -8), "col_sz": Vector2(72, 16), "sway": true},
		{"tex": TEX_DRYING_FISH,   "pos": Vector2(1352, 982), "scale": 0.95, "col_off": Vector2(0, -6), "col_sz": Vector2(48, 16)},
		{"tex": TEX_DRYING_MAT,    "pos": Vector2(1338, 1028), "scale": 0.85, "col_off": Vector2(0, -6), "col_sz": Vector2(42, 14)},
		# Barangay Hall civic stone planters flanking plaza walkway
		{"tex": TEX_STONE_PLANTER_1, "pos": Vector2(764, 456),  "scale": 0.88, "col_off": Vector2(0, -5), "col_sz": Vector2(48, 14)},
		{"tex": TEX_STONE_PLANTER_2, "pos": Vector2(1042, 456), "scale": 0.88, "col_off": Vector2(0, -5), "col_sz": Vector2(48, 14)},
		# Reyes backyard homestead seating & clothesline
		{"tex": TEX_BENCH_SIMPLE,    "pos": Vector2(1236, 256), "scale": 0.84, "col_off": Vector2(0, -4), "col_sz": Vector2(42, 14)},
		{"tex": TEX_CLOTHESLINE_EMPTY, "pos": Vector2(1346, 252), "scale": 0.90, "col_off": Vector2(0, -6), "col_sz": Vector2(64, 14), "sway": true},
		# Single Extravagant Exit Monuments & Village Welcome (2x crisp @ ~0.46-0.48x)
		{"tex": TEX_GATE_WEST,      "pos": Vector2(116, 826),  "scale": 0.48, "col_off": Vector2(0, -6), "col_sz": Vector2(68, 16)},
		{"tex": TEX_SIGN_WELCOME,   "pos": Vector2(280, 822),  "scale": 0.48, "col_off": Vector2(0, -6), "col_sz": Vector2(64, 16)},
		{"tex": TEX_GATE_EAST,      "pos": Vector2(1612, 548), "scale": 0.48, "col_off": Vector2(0, -6), "col_sz": Vector2(68, 16)},
		{"tex": TEX_ARCH_SE,        "pos": Vector2(1506, 1188), "scale": 0.48, "col_off": Vector2(0, -6), "col_sz": Vector2(72, 16)},
		# House & Business Nameplate Signs positioned cleanly outside fence gates
		{"tex": TEX_SIGN_ROSA,      "pos": Vector2(218, 696),  "scale": 0.46, "col_off": Vector2(0, -6), "col_sz": Vector2(62, 14)},
		{"tex": TEX_SIGN_SELYA,     "pos": Vector2(400, 434),  "scale": 0.46, "col_off": Vector2(0, -6), "col_sz": Vector2(62, 14)},
		{"tex": TEX_SIGN_REYES,     "pos": Vector2(1248, 434), "scale": 0.46, "col_off": Vector2(0, -6), "col_sz": Vector2(62, 14)},
		{"tex": TEX_SIGN_SANTOS,    "pos": Vector2(364, 1060), "scale": 0.46, "col_off": Vector2(0, -6), "col_sz": Vector2(62, 14)},
		{"tex": TEX_SIGN_TOMAS,     "pos": Vector2(1108, 1080), "scale": 0.46, "col_off": Vector2(0, -6), "col_sz": Vector2(62, 14)},
		{"tex": TEX_SIGN_MERCADO,   "pos": Vector2(598, 838),  "scale": 0.46, "col_off": Vector2(0, -6), "col_sz": Vector2(64, 14)},
		{"tex": TEX_SIGN_PANDAYAN,  "pos": Vector2(1294, 742), "scale": 0.46, "col_off": Vector2(0, -6), "col_sz": Vector2(64, 14)},
	]
	for i in range(solid_props.size()):
		var p: Dictionary = solid_props[i]
		var tex: Texture2D = p["tex"] as Texture2D
		var pos: Vector2 = p["pos"] as Vector2
		_add_prop("SolidProp_%d" % i, tex, pos, Vector2(0, -tex.get_height() * 0.45), float(p["scale"]), bool(p.get("sway", false)), float(i) * 0.4, _lyr_props)
		_add_rect_collider("SolidPropCol_%d" % i, pos + (p["col_off"] as Vector2), p["col_sz"] as Vector2)

	# Pass-through small ground props, backyard harvest crates, archways & garden plaques
	var pass_props: Array[Dictionary] = [
		# #6 Mercado Market: rich produce bilao bowls, mango crates, kaing & palayok pots
		{"tex": TEX_BILAO_PECHAY,      "pos": Vector2(492, 822), "scale": 0.85},
		{"tex": TEX_BILAO_KAMOTE,      "pos": Vector2(514, 826), "scale": 0.82},
		{"tex": TEX_BILAO_TOMATO,      "pos": Vector2(538, 824), "scale": 0.85},
		{"tex": TEX_BILAO_MANGO,       "pos": Vector2(560, 826), "scale": 0.82},
		{"tex": TEX_BAYONG_PINK,       "pos": Vector2(582, 820), "scale": 0.85},
		{"tex": TEX_BILAO_EGGPLANT,    "pos": Vector2(620, 824), "scale": 0.85},
		{"tex": TEX_BILAO_CORN,        "pos": Vector2(644, 826), "scale": 0.82},
		{"tex": TEX_BILAO_BANANA,      "pos": Vector2(668, 824), "scale": 0.85},
		{"tex": TEX_CRATE_MANGO,       "pos": Vector2(696, 822), "scale": 0.84},
		{"tex": TEX_SACK_PALAY,        "pos": Vector2(476, 816), "scale": 0.90},
		{"tex": TEX_KAING,             "pos": Vector2(454, 830), "scale": 0.82},
		{"tex": TEX_CLAY_JAR_LG,       "pos": Vector2(720, 812), "scale": 0.90},
		{"tex": TEX_CLAY_POT_1,        "pos": Vector2(716, 832), "scale": 0.86},
		{"tex": TEX_CLAY_POT_2,        "pos": Vector2(736, 824), "scale": 0.86},
		{"tex": TEX_CRATE_BANANA,      "pos": Vector2(396, 822), "scale": 0.82},
		{"tex": TEX_BARREL_OPEN,       "pos": Vector2(418, 822), "scale": 0.80},
		{"tex": TEX_CRATE_OPEN,        "pos": Vector2(432, 834), "scale": 0.80},
		# #7 Pandayan Blacksmith: unclipped bellows/workbench + coal basket, metal coil, chest & bamboo
		{"tex": TEX_COAL,              "pos": Vector2(1312, 704), "scale": 0.95},
		{"tex": TEX_COAL_BASKET,       "pos": Vector2(1292, 718), "scale": 0.86},
		{"tex": TEX_INGOTS,            "pos": Vector2(1352, 706), "scale": 0.95},
		{"tex": TEX_METAL_COIL,        "pos": Vector2(1376, 720), "scale": 0.86},
		{"tex": TEX_QUENCH_BUCKET,     "pos": Vector2(1396, 700), "scale": 0.95},
		{"tex": TEX_BLACKSMITH_CHEST,  "pos": Vector2(1234, 726), "scale": 0.86},
		{"tex": TEX_RACK_HAMMERS,      "pos": Vector2(1198, 668), "scale": 0.86},
		{"tex": TEX_RACK_BOLOS,        "pos": Vector2(1492, 690), "scale": 0.86},
		{"tex": TEX_LOGS,              "pos": Vector2(1492, 732), "scale": 0.92},
		{"tex": TEX_BAMBOO_BUNDLE_STACK, "pos": Vector2(1474, 756), "scale": 0.88},
		{"tex": TEX_BELLOWS,           "pos": Vector2(1224, 672), "scale": 0.80},
		{"tex": TEX_WORKBENCH_VISE,    "pos": Vector2(1414, 728), "scale": 0.82},
		# #8 Barangay Hall planters & window flower boxes
		{"tex": TEX_POT_PALM,          "pos": Vector2(746, 434), "scale": 0.95, "sway": true},
		{"tex": TEX_POT_PINK,          "pos": Vector2(1078, 434), "scale": 0.95},
		{"tex": TEX_FLOWER_BOX_PINK,   "pos": Vector2(856, 444), "scale": 0.78},
		{"tex": TEX_FLOWER_BOX_YELLOW, "pos": Vector2(992, 444), "scale": 0.78},
		{"tex": TEX_LAUNDRY_BASKET,    "pos": Vector2(912, 1026), "scale": 0.90},
		{"tex": TEX_WASH_BASIN,        "pos": Vector2(1022, 1024), "scale": 0.90},
		{"tex": TEX_WATERING_CAN,      "pos": Vector2(314, 386), "scale": 0.90},
		{"tex": TEX_BUCKET_WOOD,       "pos": Vector2(512, 1044), "scale": 0.90},
		# #1 Aling Rosa organized residential garden & gate arch (bench fixed onto front-left yard)
		{"tex": TEX_FLOWER_ARCH,       "pos": Vector2(287, 688), "scale": 0.86, "sway": true},
		{"tex": TEX_BENCH_SIMPLE,      "pos": Vector2(194, 646), "scale": 0.76},
		{"tex": TEX_FLOWER_BOX_PINK,   "pos": Vector2(210, 622), "scale": 0.76},
		{"tex": TEX_WALIS_TAMBO,       "pos": Vector2(248, 632), "scale": 0.74},
		{"tex": TEX_POT_PINK,          "pos": Vector2(416, 636), "scale": 0.85},
		{"tex": TEX_POTTED_BANGA,      "pos": Vector2(358, 636), "scale": 0.82},
		{"tex": TEX_KAING,             "pos": Vector2(390, 648), "scale": 0.80},
		{"tex": TEX_POT_PALM,          "pos": Vector2(162, 636), "scale": 0.85, "sway": true},
		{"tex": TEX_HEDGE_PINK,        "pos": Vector2(188, 504), "scale": 0.88, "sway": true},
		{"tex": TEX_HEDGE_PINK,        "pos": Vector2(388, 504), "scale": 0.88, "sway": true},
		{"tex": TEX_WATERING_CAN,      "pos": Vector2(412, 580), "scale": 0.82},
		# #2 Lola Selya backyard herb trellises, gourd arbor & craft porch
		{"tex": TEX_GOURD_ARBOR,       "pos": Vector2(468, 250), "scale": 0.88, "sway": true},
		{"tex": TEX_TRELLIS_GOURD,     "pos": Vector2(400, 240), "scale": 0.86, "sway": true},
		{"tex": TEX_TRELLIS_GOURD,     "pos": Vector2(534, 240), "scale": 0.86, "sway": true},
		{"tex": TEX_FLOWER_HEDGE,      "pos": Vector2(466, 222), "scale": 0.90, "sway": true},
		{"tex": TEX_STOOL_ROUND,       "pos": Vector2(358, 376), "scale": 0.85},
		{"tex": TEX_BASKET_WOVEN,      "pos": Vector2(348, 396), "scale": 0.82},
		{"tex": TEX_CLAY_JAR_LG,       "pos": Vector2(374, 398), "scale": 0.82},
		{"tex": TEX_ROLLED_BANIG,      "pos": Vector2(396, 404), "scale": 0.80},
		{"tex": TEX_PORCELAIN_POT,     "pos": Vector2(426, 404), "scale": 0.80},
		{"tex": TEX_POTTED_TERRA,      "pos": Vector2(558, 386), "scale": 0.82},
		{"tex": TEX_POT_PINK,          "pos": Vector2(556, 408), "scale": 0.85},
		# #3 Reyes Family homestead hedges, woven banig mat, ladder & woodshed poles
		{"tex": TEX_STOOL_ROUND,       "pos": Vector2(1278, 258), "scale": 0.82},
		{"tex": TEX_BANIG_MAT,         "pos": Vector2(1236, 274), "scale": 0.84},
		{"tex": TEX_FLOWER_HEDGE,      "pos": Vector2(1210, 224), "scale": 0.92, "sway": true},
		{"tex": TEX_HEDGE_PINK,        "pos": Vector2(1390, 224), "scale": 0.88, "sway": true},
		{"tex": TEX_WALIS_TAMBO,       "pos": Vector2(1280, 380), "scale": 0.74},
		{"tex": TEX_BAMBOO_LADDER,     "pos": Vector2(1372, 294), "scale": 0.80},
		{"tex": TEX_BAMBOO_POLES,      "pos": Vector2(1396, 310), "scale": 0.78},
		{"tex": TEX_POTTED_BENCH,      "pos": Vector2(1356, 408), "scale": 0.82},
		{"tex": TEX_BARREL_CLOSED,     "pos": Vector2(1436, 386), "scale": 0.84},
		{"tex": TEX_CRATE_CLOSED,      "pos": Vector2(1444, 412), "scale": 0.82},
		{"tex": TEX_POT_PALM,          "pos": Vector2(1184, 404), "scale": 0.86, "sway": true},
		# #4 Santos Family active harvest backyard crates, kaing, ladder & flower box
		{"tex": TEX_CRATE_PECHAY,      "pos": Vector2(362, 918), "scale": 0.84},
		{"tex": TEX_CRATE_TOMATO,      "pos": Vector2(402, 920), "scale": 0.84},
		{"tex": TEX_BILAO_EMPTY,       "pos": Vector2(456, 916), "scale": 0.84},
		{"tex": TEX_CRATE_EGGPLANT,    "pos": Vector2(518, 920), "scale": 0.84},
		{"tex": TEX_BARREL_OPEN,       "pos": Vector2(564, 916), "scale": 0.82},
		{"tex": TEX_HEDGE_PINK,        "pos": Vector2(366, 892), "scale": 0.86, "sway": true},
		{"tex": TEX_HEDGE_PINK,        "pos": Vector2(536, 892), "scale": 0.86, "sway": true},
		{"tex": TEX_BASKET_WOVEN,      "pos": Vector2(342, 1044), "scale": 0.82},
		{"tex": TEX_KAING,             "pos": Vector2(368, 1044), "scale": 0.80},
		{"tex": TEX_POTTED_TERRA,      "pos": Vector2(396, 1044), "scale": 0.80},
		{"tex": TEX_FLOWER_BOX_YELLOW, "pos": Vector2(494, 1046), "scale": 0.78},
		{"tex": TEX_BAMBOO_LADDER,     "pos": Vector2(546, 1020), "scale": 0.82},
		{"tex": TEX_SACK_PALAY,        "pos": Vector2(578, 1044), "scale": 0.84},
		# #5 Mang Tomas & Aling Belen traditional yard, banig mat, gourd arbor & broom
		{"tex": TEX_TRELLIS_GOURD,     "pos": Vector2(1122, 916), "scale": 0.88, "sway": true},
		{"tex": TEX_GOURD_ARBOR,       "pos": Vector2(1262, 916), "scale": 0.88, "sway": true},
		{"tex": TEX_FLOWER_HEDGE,      "pos": Vector2(1204, 902), "scale": 0.86, "sway": true},
		{"tex": TEX_STOOL_ROUND,       "pos": Vector2(1092, 1042), "scale": 0.84},
		{"tex": TEX_ROLLED_BANIG,      "pos": Vector2(1114, 1044), "scale": 0.78},
		{"tex": TEX_BANIG_MAT,         "pos": Vector2(1144, 1044), "scale": 0.82},
		{"tex": TEX_WALIS_TAMBO,       "pos": Vector2(1248, 1036), "scale": 0.74},
		{"tex": TEX_POTTED_BANGA,      "pos": Vector2(1276, 1042), "scale": 0.80},
		{"tex": TEX_CLAY_JAR_LG,       "pos": Vector2(1296, 1044), "scale": 0.84},
		{"tex": TEX_BASKET_WOVEN,      "pos": Vector2(1308, 1004), "scale": 0.82},
		{"tex": TEX_BAMBOO_POLES,      "pos": Vector2(1358, 944), "scale": 0.80},
		{"tex": TEX_HEDGE_PINK,        "pos": Vector2(968, 964), "scale": 0.88, "sway": true},
		# Razor-sharp 2x Garden Plaques (@ ~0.40x)
		{"tex": TEX_SIGN_GARDEN_HERB,    "pos": Vector2(176, 426),  "scale": 0.40},
		{"tex": TEX_SIGN_GARDEN_VEG,     "pos": Vector2(186, 1072), "scale": 0.40},
		{"tex": TEX_SIGN_GARDEN_PRODUCE, "pos": Vector2(748, 1072), "scale": 0.40},
		# Yard flower beds & woodshed micro-details (zero colliders)
		{"tex": TEX_BED_PINK_LG,         "pos": Vector2(394, 412),  "scale": 0.80, "sway": true},
		{"tex": TEX_BED_WHITE_LG,        "pos": Vector2(188, 672),  "scale": 0.80, "sway": true},
		{"tex": TEX_BED_PINK_LG,         "pos": Vector2(1018, 434), "scale": 0.78, "sway": true},
		{"tex": TEX_CHOPPING_BLOCK,      "pos": Vector2(1418, 398), "scale": 0.70},
		{"tex": TEX_CHOPPING_BLOCK,      "pos": Vector2(1334, 962), "scale": 0.70},
		# Hanging Porch Lanterns (pos.y > building Y-sort baseline, offset upward onto eaves)
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(868, 434),  "scale": 0.50, "off": Vector2(0, -68), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(980, 434),  "scale": 0.50, "off": Vector2(0, -68), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(252, 650),  "scale": 0.50, "off": Vector2(0, -76), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(496, 396),  "scale": 0.50, "off": Vector2(0, -70), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(1338, 399), "scale": 0.50, "off": Vector2(0, -68), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(486, 1052), "scale": 0.50, "off": Vector2(0, -74), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(1234, 1052),"scale": 0.50, "off": Vector2(0, -72), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(506, 818),  "scale": 0.48, "off": Vector2(0, -76), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(702, 818),  "scale": 0.48, "off": Vector2(0, -76), "sway": true},
		{"tex": TEX_PORCH_LANTERN,       "pos": Vector2(1284, 688), "scale": 0.50, "off": Vector2(0, -74), "sway": true},
	]
	for i in range(pass_props.size()):
		var p: Dictionary = pass_props[i]
		var tex: Texture2D = p["tex"] as Texture2D
		var custom_off: Vector2 = p.get("off", Vector2(0, -tex.get_height() * 0.45)) as Vector2
		_add_prop("PassProp_%d" % i, tex, p["pos"] as Vector2, custom_off, float(p["scale"]), bool(p.get("sway", false)), float(i) * 0.37, _lyr_props)

	# Dynamic Noticeboard pinned poster (2x 112x142 @ 0.18x) rendered in front of BarangayHall (y=435 > 434)
	_noticeboard_poster = _add_prop("NoticeboardStateSprite", TEX_POSTER_TORN, Vector2(1056, 435), Vector2(0, -217), 0.18, false, 0.0, _lyr_props)


func _spawn_tropical_vegetation() -> void:
	# Solid trees, palms & boulders framing outer rim and yards; small bushes/ferns stay pass-through!
	var plants: Array[Dictionary] = [
		# Northwest & North border canopy
		{"tex": TEX_PALM_CURVE_L,  "pos": Vector2(125, 225), "sway": true, "solid": true},
		{"tex": TEX_TREE_MED,      "pos": Vector2(260, 155), "sway": true, "solid": true},
		{"tex": TEX_PALM_TALL,     "pos": Vector2(595, 180), "sway": true, "solid": true},
		{"tex": TEX_TREE_XL,       "pos": Vector2(720, 145), "sway": true, "solid": true},
		{"tex": TEX_TREE_LUSH,     "pos": Vector2(960, 165), "sway": true, "solid": true},
		{"tex": TEX_PALM_COCO,     "pos": Vector2(1110, 185), "sway": true, "solid": true},
		{"tex": TEX_TREE_GROVE,    "pos": Vector2(1475, 215), "sway": true, "solid": true},
		{"tex": TEX_PALM_CURVE_R,  "pos": Vector2(1590, 315), "sway": true, "solid": true},
		# West & East perimeter trees
		{"tex": TEX_TREE_MED,      "pos": Vector2(92, 425), "sway": true, "solid": true},
		{"tex": TEX_BANANA_LG,     "pos": Vector2(96, 590), "sway": true, "solid": true},
		{"tex": TEX_TREE_TALL,     "pos": Vector2(86, 995), "sway": true, "solid": true},
		{"tex": TEX_TREE_MED,      "pos": Vector2(1570, 440), "sway": true, "solid": true},
		{"tex": TEX_BANANA_FRUIT,  "pos": Vector2(1615, 745), "sway": true, "solid": true},
		{"tex": TEX_TREE_LUSH,     "pos": Vector2(1465, 920), "sway": true, "solid": true},
		# Interior accent trees (clear of North dirt road fork!)
		{"tex": TEX_BOUGAINVILLEA, "pos": Vector2(582, 345), "sway": true, "solid": true},
		{"tex": TEX_TREE_MED,      "pos": Vector2(1135, 385), "sway": true, "solid": true},
		{"tex": TEX_BANANA_CLUMP,  "pos": Vector2(1465, 650), "sway": true, "solid": true},
		{"tex": TEX_TREE_MED,      "pos": Vector2(820, 1020), "sway": true, "solid": true},
		# South paddy border palms & boulders
		{"tex": TEX_PALM_TALL,     "pos": Vector2(125, 1280), "sway": true, "solid": true},
		{"tex": TEX_PALM_CURVE_L,  "pos": Vector2(486, 1344), "sway": true, "solid": true},
		{"tex": TEX_PALM_CURVE_R,  "pos": Vector2(1395, 1275), "sway": true, "solid": true},
		{"tex": TEX_BOULDER_LG,    "pos": Vector2(150, 1110), "sway": false, "solid": true},
		{"tex": TEX_BOULDER_MOSS,  "pos": Vector2(1415, 1105), "sway": false, "solid": true},
		{"tex": TEX_ROCK_OUTCROP,  "pos": Vector2(1345, 1315), "sway": false, "solid": true},
		# Organized Pass-Through Yard Flowers, Ferns, Logs & Bushes Surrounding Every House
		{"tex": TEX_HIBISCUS,        "pos": Vector2(705, 425), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(152, 688), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(420, 686), "sway": true, "solid": false},
		{"tex": TEX_FLOWER_BED,      "pos": Vector2(450, 588), "sway": true, "solid": false},
		{"tex": TEX_WHT_BUSH,        "pos": Vector2(146, 488), "sway": true, "solid": false},
		{"tex": TEX_YEL_BUSH,        "pos": Vector2(596, 232), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(602, 420), "sway": true, "solid": false},
		{"tex": TEX_WHT_BUSH,        "pos": Vector2(356, 212), "sway": true, "solid": false},
		{"tex": TEX_WHT_BUSH,        "pos": Vector2(1160, 442), "sway": true, "solid": false},
		{"tex": TEX_YEL_BUSH,        "pos": Vector2(1456, 440), "sway": true, "solid": false},
		{"tex": TEX_FLOWER_BED,      "pos": Vector2(1474, 326), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(1156, 224), "sway": true, "solid": false},
		{"tex": TEX_FERN,            "pos": Vector2(1460, 224), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(735, 440), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(1070, 440), "sway": true, "solid": false},
		{"tex": TEX_YEL_BUSH,        "pos": Vector2(1435, 530), "sway": true, "solid": false},
		{"tex": TEX_FERN,            "pos": Vector2(885, 895), "sway": true, "solid": false},
		{"tex": TEX_TALL_GRASS,      "pos": Vector2(945, 925), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(312, 882), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(596, 882), "sway": true, "solid": false},
		{"tex": TEX_FLOWER_BED,      "pos": Vector2(540, 1082), "sway": true, "solid": false},
		{"tex": TEX_BUSH_SM,         "pos": Vector2(275, 1085), "sway": true, "solid": false},
		{"tex": TEX_TREE_SAPLING,    "pos": Vector2(1026, 922), "sway": true, "solid": false},
		{"tex": TEX_FLOWER_BED,      "pos": Vector2(1052, 888), "sway": true, "solid": false},
		{"tex": TEX_FLOWER_BED,      "pos": Vector2(1388, 888), "sway": true, "solid": false},
		{"tex": TEX_HIBISCUS_LOW,    "pos": Vector2(1388, 1074), "sway": true, "solid": false},
		{"tex": TEX_BANANA_YOUNG,    "pos": Vector2(172, 540), "sway": true, "solid": false},
		{"tex": TEX_FLOWER_BED,      "pos": Vector2(970, 1010), "sway": true, "solid": false},
		{"tex": TEX_BUSH_ROUND_LG,   "pos": Vector2(1195, 232), "sway": true, "solid": false},
		{"tex": TEX_BOULDER_CLUSTER, "pos": Vector2(1522, 902), "sway": false, "solid": false},
		{"tex": TEX_ROCK_FERN,       "pos": Vector2(335, 1348), "sway": false, "solid": false},
		{"tex": TEX_STUMP_MUSH,      "pos": Vector2(1205, 1344), "sway": false, "solid": false},
		{"tex": TEX_FALLEN_LOG,      "pos": Vector2(666, 178), "sway": false, "solid": false},
		# Additional natural countryside diversity (palms, shaded trees, wild grass, ferns & flowers)
		{"tex": TEX_PALM_SHORT,      "pos": Vector2(1420, 260), "sway": true, "solid": true},
		{"tex": TEX_PALM_SHORT,      "pos": Vector2(74, 1090), "sway": true, "solid": true},
		{"tex": TEX_TREE_SM,         "pos": Vector2(182, 530), "sway": true, "solid": true},
		{"tex": TEX_TREE_SM,         "pos": Vector2(1446, 512), "sway": true, "solid": true},
		{"tex": TEX_TREE_CURVED,     "pos": Vector2(786, 130), "sway": true, "solid": true},
		{"tex": TEX_TREE_CURVED,     "pos": Vector2(1536, 830), "sway": true, "solid": true},
		{"tex": TEX_STUMP_ROOTS,     "pos": Vector2(1012, 954), "sway": false, "solid": false},
		{"tex": TEX_STUMP_ROOTS,     "pos": Vector2(650, 178), "sway": false, "solid": false},
		{"tex": TEX_TALL_GRASS,      "pos": Vector2(168, 610), "sway": true, "solid": false},
		{"tex": TEX_FERN,            "pos": Vector2(406, 512), "sway": true, "solid": false},
		{"tex": TEX_WHT_BUSH,        "pos": Vector2(710, 496), "sway": true, "solid": false},
		{"tex": TEX_YEL_BUSH,        "pos": Vector2(1110, 492), "sway": true, "solid": false},
		{"tex": TEX_TALL_GRASS,      "pos": Vector2(1428, 796), "sway": true, "solid": false},
		{"tex": TEX_ROCK_FERN,       "pos": Vector2(822, 1084), "sway": false, "solid": false},
		{"tex": TEX_BUSH_SM,         "pos": Vector2(1056, 1096), "sway": true, "solid": false},
		{"tex": TEX_FERN,            "pos": Vector2(1372, 1110), "sway": true, "solid": false},
		{"tex": TEX_TALL_GRASS,      "pos": Vector2(280, 1106), "sway": true, "solid": false},
		{"tex": TEX_YEL_BUSH,        "pos": Vector2(1434, 1144), "sway": true, "solid": false},
		{"tex": TEX_WHT_BUSH,        "pos": Vector2(1514, 498), "sway": true, "solid": false},
		# Newly integrated tropical landscaping varieties (elephant ears, pampas grass, croton, vines, lush beds)
		{"tex": TEX_TROPICAL_BED,    "pos": Vector2(712, 542), "sway": true, "solid": false},
		{"tex": TEX_TROPICAL_BED,    "pos": Vector2(1088, 542), "sway": true, "solid": false},
		{"tex": TEX_ELEPHANT_EAR,    "pos": Vector2(132, 344), "sway": true, "solid": false},
		{"tex": TEX_ELEPHANT_EAR,    "pos": Vector2(1494, 386), "sway": true, "solid": false},
		{"tex": TEX_PAMPAS_GRASS,    "pos": Vector2(656, 1088), "sway": true, "solid": false},
		{"tex": TEX_PAMPAS_GRASS,    "pos": Vector2(1290, 1086), "sway": true, "solid": false},
		{"tex": TEX_CROTON,          "pos": Vector2(342, 434), "sway": true, "solid": false},
		{"tex": TEX_CROTON,          "pos": Vector2(1432, 466), "sway": true, "solid": false},
		{"tex": TEX_VARIEGATED,      "pos": Vector2(842, 916), "sway": true, "solid": false},
		{"tex": TEX_VARIEGATED,      "pos": Vector2(1224, 594), "sway": true, "solid": false},
		{"tex": TEX_CREEPING_VINE,   "pos": Vector2(368, 1108), "sway": true, "solid": false},
		{"tex": TEX_CREEPING_VINE,   "pos": Vector2(968, 1106), "sway": true, "solid": false},
		# Pass-through tropical ferns, ginger blossoms, heliconia & mossy logs along margins
		{"tex": TEX_MONSTERA,        "pos": Vector2(240, 178),  "sc": 0.44, "sway": true,  "solid": false},
		{"tex": TEX_MONSTERA,        "pos": Vector2(1118, 224), "sc": 0.44, "sway": true,  "solid": false},
		{"tex": TEX_MONSTERA,        "pos": Vector2(1432, 956), "sc": 0.44, "sway": true,  "solid": false},
		{"tex": TEX_GINGER_PINK,     "pos": Vector2(562, 184),  "sc": 0.44, "sway": true,  "solid": false},
		{"tex": TEX_GINGER_PINK,     "pos": Vector2(1476, 792), "sc": 0.44, "sway": true,  "solid": false},
		{"tex": TEX_HELICONIA,       "pos": Vector2(146, 560),  "sc": 0.42, "sway": true,  "solid": false},
		{"tex": TEX_HELICONIA,       "pos": Vector2(1542, 412), "sc": 0.42, "sway": true,  "solid": false},
		{"tex": TEX_WILD_LAVENDER,   "pos": Vector2(582, 272),  "sc": 0.48, "sway": true,  "solid": false},
		{"tex": TEX_WILD_LAVENDER,   "pos": Vector2(1168, 520), "sc": 0.46, "sway": true,  "solid": false},
		{"tex": TEX_WILD_BERRY,      "pos": Vector2(132, 964),  "sc": 0.46, "sway": true,  "solid": false},
		{"tex": TEX_WILD_HIBISCUS,   "pos": Vector2(1560, 720), "sc": 0.46, "sway": true,  "solid": false},
		{"tex": TEX_WILD_PURPLE,     "pos": Vector2(1436, 1214),"sc": 0.46, "sway": true,  "solid": false},
		{"tex": TEX_LOG_MOSSY,       "pos": Vector2(1248, 174), "sc": 0.36, "sway": false, "solid": false},
		{"tex": TEX_MUSHROOMS,       "pos": Vector2(1268, 182), "sc": 0.34, "sway": false, "solid": false},
		{"tex": TEX_COCONUT,         "pos": Vector2(1122, 198), "sc": 0.34, "sway": false, "solid": false},
		{"tex": TEX_PALM_FROND,      "pos": Vector2(138, 1272), "sc": 0.38, "sway": false, "solid": false},
	]
	for i in range(plants.size()):
		var pl: Dictionary = plants[i]
		var tex: Texture2D = pl["tex"] as Texture2D
		var pos: Vector2 = pl["pos"] as Vector2
		var p_sc := float(pl.get("sc", 1.0))
		_add_prop("Veg_%d" % i, tex, pos, Vector2(0, -tex.get_height() * 0.45), p_sc, bool(pl["sway"]), float(i) * 0.55, _lyr_vegetation)
		if bool(pl["solid"]):
			var sz := Vector2(34, 20)
			if tex == TEX_BOULDER_LG or tex == TEX_BOULDER_MOSS:
				sz = Vector2(46, 22)
			elif tex == TEX_ROCK_OUTCROP:
				sz = Vector2(62, 26)
			elif tex == TEX_BOUGAINVILLEA:
				sz = Vector2(56, 22)
			elif tex == TEX_PALM_TALL or tex == TEX_PALM_CURVE_L or tex == TEX_PALM_CURVE_R or tex == TEX_PALM_COCO or tex == TEX_PALM_SHORT:
				sz = Vector2(26, 18)
			_add_rect_collider("VegCol_%d" % i, pos + Vector2(0, -8), sz)


func _add_prop(node_name: String, tex: Texture2D, pos: Vector2, offset: Vector2, sc: float, sway: bool, phase: float = 0.0, parent_node: Node = null) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = node_name
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.position = pos
	sp.offset = offset
	sp.scale = Vector2(sc, sc)
	if sway:
		sp.material = _make_wind_material(1.55, 1.25, phase, 0.86, 0.25)
	var target: Node = parent_node if parent_node != null else self
	target.add_child(sp)
	return sp


func _add_anim_sprite(node_name: String, frames: Array[Texture2D], pos: Vector2, fps: float, sc: float, parent_node: Node, z_ord: int = 0) -> AnimatedSprite2D:
	var sf := SpriteFrames.new()
	sf.add_animation("loop")
	sf.set_animation_speed("loop", fps)
	sf.set_animation_loop("loop", true)
	for tex: Texture2D in frames:
		sf.add_frame("loop", tex)
	var anim := AnimatedSprite2D.new()
	anim.name = node_name
	anim.sprite_frames = sf
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.position = pos
	anim.scale = Vector2(sc, sc)
	anim.z_index = z_ord
	anim.play("loop")
	var target: Node = parent_node if parent_node != null else self
	target.add_child(anim)
	return anim
