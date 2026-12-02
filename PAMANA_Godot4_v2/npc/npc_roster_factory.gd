extends RefCounted
class_name NpcRosterFactory
## Central GDD-Faithful NPC Rosters, Staggered Individual Daily Timelines, Obstacle-Free Routes,
## Multi-Stage Occupational Sequences & Contextual Dialogue Builder across all 6 active scenes.

const DOOR_ROSA := Vector2(286, 684)
const DOOR_SELYA := Vector2(466, 424)
const DOOR_REYES := Vector2(1302, 434)
const DOOR_SANTOS := Vector2(452, 1084)
const DOOR_TOMAS := Vector2(1198, 1068)
const EXIT_VILLAGE_SCHOOL := Vector2(886, 886)
const EXIT_NEWDAWN_GATE := Vector2(926, 860)


static func spawn_npcs_for_area(parent_layer: Node2D, area_id: String) -> Array[PamanaNPC]:
	for ch: Node in parent_layer.get_children():
		parent_layer.remove_child(ch)
		ch.queue_free()

	var specs := get_specs_for_area(area_id)
	var out: Array[PamanaNPC] = []
	for cfg: Dictionary in specs:
		var npc := PamanaNPC.new()
		cfg["area_id"] = area_id
		parent_layer.add_child(npc)
		npc.configure(cfg)
		out.append(npc)
	return out


static func get_specs_for_area(area_id: String) -> Array[Dictionary]:
	var gsm: Node = null
	if Engine.get_main_loop() is SceneTree:
		gsm = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("GameStateManager")
	var active_guide_id := str(gsm.call("get_active_guide_id")) if (gsm and gsm.has_method("get_active_guide_id")) else "PAM-MAYA"
	var active_guide_name := "Miko" if active_guide_id == "PAM-MIKO" else "Maya"

	match area_id:
		"map01a_farm":
			return [
				{
					"key": "rosa_farm_visit",
					"char_id": "PAM-ALING-ROSA",
					"display_name": "Aling Rosa",
					"role": "Retired Barangay Secretary",
					"facing": "right",
					"activity": "reading_records",
					"work_cycle": ["reading_records", "idle"],
					"timeline": [
						{"slot_id": "rosa_locked", "start_min": 0.0, "requires_rosa_unlocked": false, "present": false, "exit_door": Vector2(936, 380)},
						{"slot_id": "rosa_dawn", "start_min": 0.0, "requires_rosa_unlocked": true, "present": false, "exit_door": Vector2(936, 380)},
						{"slot_id": "rosa_arrive", "start_min": 375.0, "requires_rosa_unlocked": true, "present": true, "anchor": Vector2(426, 368), "facing": "right", "activity": "reading_records", "work_cycle": ["reading_records", "idle"], "entry_door": Vector2(852, 380), "route": [Vector2(690, 380), Vector2(426, 368)]},
						{"slot_id": "rosa_leave", "start_min": 1000.0, "requires_rosa_unlocked": true, "present": false, "exit_door": Vector2(936, 380), "exit_route": [Vector2(690, 380)]},
					],
				},
				{
					"key": "elias_farm",
					"char_id": "PAM-ELIAS",
					"display_name": "Kuya Elias",
					"role": "Older Brother (Homeowner)",
					"facing": "down",
					"activity": "farming_pose",
					"timeline": [
						{"slot_id": "elias_pre_rescue", "start_min": 0.0, "requires_rescued": false, "present": false},
						{"slot_id": "elias_night_in", "start_min": 0.0, "requires_rescued": true, "present": false, "exit_door": Vector2(598, 326)},
						{"slot_id": "elias_morning_shed", "start_min": 360.0, "requires_rescued": true, "present": true, "anchor": Vector2(806, 274), "facing": "up", "activity": "farming_pose", "work_cycle": ["farming_pose"], "entry_door": Vector2(598, 328), "route": [Vector2(660, 328), Vector2(806, 274)]},
						{"slot_id": "elias_day_plots", "start_min": 450.0, "requires_rescued": true, "present": true, "anchor": Vector2(640, 526), "facing": "down", "activity": "farming_pose", "work_cycle": ["farming_pose"], "patrol": [Vector2(640, 526), Vector2(726, 526)]},
						{"slot_id": "elias_sunset_rest", "start_min": 1070.0, "requires_rescued": true, "present": true, "anchor": Vector2(574, 492), "facing": "down", "activity": "idle", "route": [Vector2(574, 492)]},
						{"slot_id": "elias_evening_home", "start_min": 1150.0, "requires_rescued": true, "present": false, "exit_door": Vector2(598, 326), "exit_route": [Vector2(598, 368)]},
					],
				},
			]

		"map01a_interior":
			return [
				{
					"key": "elias_interior",
					"char_id": "PAM-ELIAS",
					"display_name": "Kuya Elias",
					"role": "Older Brother (Restored Farm)",
					"facing": "left",
					"activity": "reunion_pose",
					"timeline": [
						{"slot_id": "elias_int_pre", "start_min": 0.0, "requires_rescued": false, "present": false},
						{"slot_id": "elias_int_night", "start_min": 0.0, "requires_rescued": true, "present": true, "anchor": Vector2(268, 134), "facing": "down", "activity": "reunion_pose"},
						{"slot_id": "elias_int_day_out", "start_min": 360.0, "requires_rescued": true, "present": false, "exit_door": Vector2(192, 218)},
						{"slot_id": "elias_int_eve_home", "start_min": 1150.0, "requires_rescued": true, "present": true, "anchor": Vector2(268, 134), "facing": "left", "activity": "idle", "entry_door": Vector2(192, 212)},
					],
				},
			]

		"map02_barangay":
			return [
				{
					"key": "aling_rosa",
					"char_id": "PAM-ALING-ROSA",
					"display_name": "Aling Rosa",
					"role": "Retired Barangay Secretary",
					"facing": "down",
					"activity": "reading_records",
					"timeline": [
						{"slot_id": "rosa_night", "start_min": 0.0, "present": false, "exit_door": DOOR_ROSA},
						{"slot_id": "rosa_morning_yard", "start_min": 405.0, "present": true, "anchor": Vector2(286, 686), "facing": "down", "activity": "reading_records", "work_cycle": ["reading_records"], "entry_door": DOOR_ROSA},
						{"slot_id": "rosa_day_hall", "start_min": 490.0, "present": true, "anchor": Vector2(996, 476), "facing": "down", "activity": "meeting_gesture", "work_cycle": ["reading_records", "meeting_gesture"], "route": [Vector2(286, 704), Vector2(650, 704), Vector2(650, 496), Vector2(996, 476)]},
						{"slot_id": "rosa_sunset_walk", "start_min": 1110.0, "present": true, "anchor": Vector2(248, 698), "facing": "right", "activity": "idle", "route": [Vector2(650, 496), Vector2(650, 704), Vector2(248, 698)]},
						{"slot_id": "rosa_evening_in", "start_min": 1195.0, "present": false, "exit_door": DOOR_ROSA, "exit_route": [Vector2(286, 700)]},
					],
				},
				{
					"key": "lola_selya",
					"char_id": "PAM-LOLA-SELYA",
					"display_name": "Lola Selya",
					"role": "Family 1 Elder / Herbalist",
					"facing": "left",
					"activity": "gardening",
					"timeline": [
						{"slot_id": "selya_night", "start_min": 0.0, "present": false, "exit_door": DOOR_SELYA},
						{"slot_id": "selya_dawn_water", "start_min": 360.0, "present": true, "anchor": Vector2(318, 424), "facing": "left", "activity": "watering", "work_cycle": ["watering", "gardening"], "entry_door": DOOR_SELYA},
						{"slot_id": "selya_day_herbs", "start_min": 460.0, "present": true, "anchor": Vector2(320, 444), "facing": "left", "activity": "gardening", "work_cycle": ["gardening", "watering"], "patrol": [Vector2(320, 444), Vector2(362, 412)]},
						{"slot_id": "selya_sunset_rest", "start_min": 1045.0, "present": true, "anchor": Vector2(386, 420), "facing": "down", "activity": "rest"},
						{"slot_id": "selya_eve_in", "start_min": 1130.0, "present": false, "exit_door": DOOR_SELYA},
					],
				},
				{
					"key": "guide_companion",
					"char_id": active_guide_id,
					"display_name": active_guide_name,
					"role": "Village Guide (Lola Selya's Grandchild)",
					"facing": "down",
					"activity": "idle",
					"timeline": [
						{"slot_id": "guide_night", "start_min": 0.0, "present": false, "exit_door": DOOR_SELYA},
						{"slot_id": "guide_morning_home", "start_min": 410.0, "present": true, "anchor": Vector2(516, 452), "facing": "down", "activity": "idle", "entry_door": DOOR_SELYA},
						{"slot_id": "guide_day_river", "start_min": 510.0, "present": true, "anchor": Vector2(1472, 1142), "facing": "left", "activity": "waypoint_guidance", "work_cycle": ["waypoint_guidance", "idle"], "route": [Vector2(650, 464), Vector2(650, 760), Vector2(1152, 820), Vector2(1472, 1142)]},
						{"slot_id": "guide_evening_plaza", "start_min": 1155.0, "present": true, "anchor": Vector2(836, 616), "facing": "right", "activity": "idle", "route": [Vector2(1152, 820), Vector2(1152, 520), Vector2(836, 616)]},
						{"slot_id": "guide_night_home", "start_min": 1235.0, "present": false, "exit_door": DOOR_SELYA, "exit_route": [Vector2(650, 500), Vector2(466, 452)]},
					],
				},
				{
					"key": "ramil_santos",
					"char_id": "PAM-RAMIL-SANTOS",
					"display_name": "Ramil Santos",
					"role": "Farmer / Family 2 Father",
					"facing": "down",
					"activity": "field_tend",
					"timeline": [
						{"slot_id": "ramil_night", "start_min": 0.0, "present": false, "exit_door": DOOR_SANTOS},
						{"slot_id": "ramil_dawn", "start_min": 340.0, "present": true, "anchor": Vector2(358, 1094), "facing": "down", "activity": "field_tend", "work_cycle": ["field_tend", "harvest"], "entry_door": DOOR_SANTOS},
						{"slot_id": "ramil_day_plots", "start_min": 450.0, "present": true, "anchor": Vector2(624, 1096), "facing": "down", "activity": "harvest", "work_cycle": ["field_tend", "harvest"], "patrol": [Vector2(540, 1096), Vector2(648, 1096)]},
						{"slot_id": "ramil_sunset_home", "start_min": 1075.0, "present": true, "anchor": Vector2(404, 1092), "facing": "right", "activity": "idle", "route": [Vector2(540, 1094), Vector2(404, 1092)]},
						{"slot_id": "ramil_eve_in", "start_min": 1175.0, "present": false, "exit_door": DOOR_SANTOS},
					],
				},
				{
					"key": "cora_santos",
					"char_id": "PAM-CORA-SANTOS",
					"display_name": "Cora Santos",
					"role": "Produce Grower / Family 2 Mother",
					"facing": "left",
					"activity": "produce_handling",
					"timeline": [
						{"slot_id": "cora_night", "start_min": 0.0, "present": false, "exit_door": DOOR_SANTOS},
						{"slot_id": "cora_morning_prep", "start_min": 385.0, "present": true, "anchor": Vector2(502, 1090), "facing": "left", "activity": "produce_handling", "work_cycle": ["produce_handling", "carry_idle"], "entry_door": DOOR_SANTOS},
						{"slot_id": "cora_day_market", "start_min": 500.0, "present": true, "anchor": Vector2(692, 888), "facing": "up", "activity": "trade_exchange", "work_cycle": ["carry_idle", "trade_exchange"], "route": [Vector2(620, 1094), Vector2(886, 1094), Vector2(886, 892), Vector2(692, 888)]},
						{"slot_id": "cora_sunset_back", "start_min": 1090.0, "present": true, "anchor": Vector2(496, 1090), "facing": "left", "activity": "idle", "route": [Vector2(886, 892), Vector2(886, 1094), Vector2(496, 1090)]},
						{"slot_id": "cora_eve_in", "start_min": 1190.0, "present": false, "exit_door": DOOR_SANTOS},
					],
				},
				{
					"key": "lea_santos",
					"char_id": "PAM-LEA-SANTOS",
					"display_name": "Lea Santos",
					"role": "Student / Family 2 Daughter",
					"move_speed": 68.0,
					"facing": "up",
					"activity": "school_ready",
					"timeline": [
						{"slot_id": "lea_night", "start_min": 0.0, "present": false, "exit_door": DOOR_SANTOS},
						{"slot_id": "lea_morning_ready", "start_min": 380.0, "present": true, "anchor": Vector2(536, 1092), "facing": "up", "activity": "school_ready", "work_cycle": ["school_ready", "look_around"], "entry_door": DOOR_SANTOS},
						{"slot_id": "lea_school_absent", "start_min": 440.0, "present": false, "exit_door": EXIT_VILLAGE_SCHOOL, "exit_route": [Vector2(760, 1086), Vector2(886, 1086)]},
						{"slot_id": "lea_after_school", "start_min": 935.0, "present": true, "anchor": Vector2(956, 756), "facing": "left", "activity": "look_around", "work_cycle": ["look_around", "idle"], "entry_door": EXIT_VILLAGE_SCHOOL, "route": [Vector2(898, 860), Vector2(956, 756)]},
						{"slot_id": "lea_eve_walk_home", "start_min": 1155.0, "present": true, "anchor": Vector2(520, 1092), "facing": "up", "activity": "idle", "route": [Vector2(886, 886), Vector2(886, 1094), Vector2(520, 1092)]},
						{"slot_id": "lea_night_in", "start_min": 1205.0, "present": false, "exit_door": DOOR_SANTOS},
					],
				},
				{
					"key": "ben_santos",
					"char_id": "PAM-BEN-SANTOS",
					"display_name": "Ben Santos",
					"role": "Student / Family 2 Son",
					"move_speed": 68.0,
					"facing": "up",
					"activity": "light_farming_activity",
					"timeline": [
						{"slot_id": "ben_night", "start_min": 0.0, "present": false, "exit_door": DOOR_SANTOS},
						{"slot_id": "ben_morning_chores", "start_min": 385.0, "present": true, "anchor": Vector2(416, 1086), "facing": "up", "activity": "light_farming_activity", "work_cycle": ["light_farming_activity"], "entry_door": DOOR_SANTOS},
						{"slot_id": "ben_school_absent", "start_min": 455.0, "present": false, "exit_door": EXIT_VILLAGE_SCHOOL, "exit_route": [Vector2(760, 1086), Vector2(886, 1086)]},
						{"slot_id": "ben_after_school", "start_min": 955.0, "present": true, "anchor": Vector2(396, 1092), "facing": "up", "activity": "light_farming_activity", "work_cycle": ["light_farming_activity", "idle"], "entry_door": DOOR_SANTOS},
						{"slot_id": "ben_eve_in", "start_min": 1125.0, "present": false, "exit_door": DOOR_SANTOS},
					],
				},
				{
					"key": "dario_reyes",
					"char_id": "PAM-DARIO-REYES",
					"display_name": "Dario Reyes",
					"role": "Father / Family 3",
					"facing": "down",
					"activity": "concern",
					"timeline": [
						{"slot_id": "dario_night", "start_min": 0.0, "present": false, "exit_door": DOOR_REYES},
						{"slot_id": "dario_morning_porch", "start_min": 415.0, "present": true, "anchor": Vector2(1278, 444), "facing": "down", "activity": "idle", "entry_door": DOOR_REYES},
						{"slot_id": "dario_day_watch", "start_min": 500.0, "present": true, "anchor": Vector2(1284, 456), "facing": "down", "activity": "concern", "work_cycle": ["concern", "idle"], "patrol": [Vector2(1272, 456), Vector2(1344, 456)]},
						{"slot_id": "dario_eve_rosa_talk", "start_min": 1110.0, "present": true, "anchor": Vector2(424, 858), "facing": "right", "activity": "concern", "route": [Vector2(1152, 496), Vector2(1152, 820), Vector2(650, 820), Vector2(424, 858)]},
						{"slot_id": "dario_night_home", "start_min": 1245.0, "present": false, "exit_door": DOOR_REYES, "exit_route": [Vector2(650, 820), Vector2(1152, 820), Vector2(1152, 496), Vector2(1302, 448)]},
					],
				},
				{
					"key": "nico_reyes",
					"char_id": "PAM-NICO",
					"display_name": "Nico Reyes",
					"role": "Eyewitness / Family 3 Son",
					"facing": "down",
					"activity": "idle",
					"timeline": [
						{"slot_id": "nico_night", "start_min": 0.0, "present": false, "exit_door": DOOR_REYES},
						{"slot_id": "nico_morning_porch", "start_min": 425.0, "present": true, "anchor": Vector2(1342, 448), "facing": "down", "activity": "idle", "entry_door": DOOR_REYES},
						{"slot_id": "nico_day_hideout", "start_min": 525.0, "present": true, "anchor": Vector2(342, 694), "facing": "down", "activity": "hesitant", "work_cycle": ["hesitant", "idle"], "route": [Vector2(1152, 496), Vector2(650, 496), Vector2(650, 704), Vector2(342, 694)]},
						{"slot_id": "nico_eve_return", "start_min": 1140.0, "present": true, "anchor": Vector2(1328, 450), "facing": "up", "activity": "idle", "route": [Vector2(650, 704), Vector2(650, 496), Vector2(1152, 496), Vector2(1328, 450)]},
						{"slot_id": "nico_night_in", "start_min": 1255.0, "present": false, "exit_door": DOOR_REYES},
					],
				},
				{
					"key": "mang_tomas",
					"char_id": "PAM-MANG-TOMAS",
					"display_name": "Mang Tomas",
					"role": "Irrigation Elder / Family 4",
					"facing": "down",
					"activity": "irrigation_work",
					"timeline": [
						{"slot_id": "tomas_night", "start_min": 0.0, "present": false, "exit_door": DOOR_TOMAS},
						{"slot_id": "tomas_dawn_inspect", "start_min": 350.0, "present": true, "anchor": Vector2(1148, 1090), "facing": "down", "activity": "crop_inspect", "work_cycle": ["crop_inspect", "irrigation_work"], "entry_door": DOOR_TOMAS},
						{"slot_id": "tomas_day_canals", "start_min": 465.0, "present": true, "anchor": Vector2(1088, 1094), "facing": "down", "activity": "irrigation_work", "work_cycle": ["irrigation_work", "crop_inspect"], "patrol": [Vector2(1088, 1094), Vector2(1268, 1094)]},
						{"slot_id": "tomas_eve_porch", "start_min": 1145.0, "present": true, "anchor": Vector2(1180, 1086), "facing": "right", "activity": "idle"},
						{"slot_id": "tomas_night_in", "start_min": 1215.0, "present": false, "exit_door": DOOR_TOMAS},
					],
				},
				{
					"key": "aling_belen",
					"char_id": "PAM-ALING-BELEN",
					"display_name": "Aling Belen",
					"role": "Homemaker / Family 4 Spouse",
					"facing": "left",
					"activity": "fold_cloth",
					"timeline": [
						{"slot_id": "belen_night", "start_min": 0.0, "present": false, "exit_door": DOOR_TOMAS},
						{"slot_id": "belen_morning", "start_min": 390.0, "present": true, "anchor": Vector2(1218, 1088), "facing": "left", "activity": "fold_cloth", "work_cycle": ["fold_cloth", "reflective_explain"], "entry_door": DOOR_TOMAS},
						{"slot_id": "belen_day", "start_min": 510.0, "present": true, "anchor": Vector2(1248, 1090), "facing": "down", "activity": "fold_cloth", "work_cycle": ["fold_cloth"]},
						{"slot_id": "belen_evening_chat", "start_min": 1160.0, "present": true, "anchor": Vector2(1232, 1088), "facing": "left", "activity": "reflective_explain"},
						{"slot_id": "belen_night_in", "start_min": 1225.0, "present": false, "exit_door": DOOR_TOMAS},
					],
				},
				{
					"key": "mang_arturo",
					"char_id": "PAM-MANG-ARTURO",
					"display_name": "Mang Arturo Dalisay",
					"role": "Master Blacksmith (Pandayan)",
					"facing": "up",
					"activity": "blacksmith_hammering",
					"timeline": [
						{"slot_id": "arturo_night", "start_min": 0.0, "present": false, "exit_door": Vector2(1352, 696)},
						{"slot_id": "arturo_morning_prep", "start_min": 410.0, "present": true, "anchor": Vector2(1312, 764), "facing": "up", "activity": "tool_inspect", "work_cycle": ["tool_inspect", "blacksmith_hammering"], "entry_door": Vector2(1352, 720)},
						{"slot_id": "arturo_day_forge", "start_min": 470.0, "present": true, "anchor": Vector2(1312, 764), "facing": "up", "activity": "blacksmith_hammering", "work_cycle": ["blacksmith_hammering", "tool_inspect"]},
						{"slot_id": "arturo_sunset_pack", "start_min": 1085.0, "present": true, "anchor": Vector2(1340, 766), "facing": "down", "activity": "idle"},
						{"slot_id": "arturo_eve_close", "start_min": 1165.0, "present": false, "exit_door": Vector2(1352, 700)},
					],
				},
				{
					"key": "junjun_dalisay",
					"char_id": "PAM-JUNJUN-DALISAY",
					"display_name": "Junjun Dalisay",
					"role": "Blacksmith Apprentice",
					"facing": "up",
					"activity": "assisting_blacksmith",
					"timeline": [
						{"slot_id": "junjun_night", "start_min": 0.0, "present": false, "exit_door": Vector2(1352, 696)},
						{"slot_id": "junjun_morning_sort", "start_min": 425.0, "present": true, "anchor": Vector2(1392, 746), "facing": "up", "activity": "sorting_supplies", "work_cycle": ["sorting_supplies", "assisting_blacksmith"], "entry_door": Vector2(1352, 720)},
						{"slot_id": "junjun_day_assist", "start_min": 485.0, "present": true, "anchor": Vector2(1392, 746), "facing": "up", "activity": "assisting_blacksmith", "work_cycle": ["assisting_blacksmith", "sorting_supplies"]},
						{"slot_id": "junjun_sunset_clean", "start_min": 1100.0, "present": true, "anchor": Vector2(1368, 756), "facing": "left", "activity": "material_handoff"},
						{"slot_id": "junjun_eve_close", "start_min": 1180.0, "present": false, "exit_door": Vector2(1352, 700)},
					],
				},
				{
					"key": "nestor_mercado",
					"char_id": "PAM-NESTOR-MERCADO",
					"display_name": "Nestor Mercado",
					"role": "Seed & Farm Supply Merchant",
					"facing": "down",
					"activity": "seed_bag_handling",
					"timeline": [
						{"slot_id": "nestor_night", "start_min": 0.0, "present": false, "exit_door": Vector2(440, 822)},
						{"slot_id": "nestor_open", "start_min": 370.0, "present": true, "anchor": Vector2(542, 838), "facing": "down", "activity": "stock_arrange", "work_cycle": ["stock_arrange", "seed_bag_handling"], "entry_door": Vector2(440, 830)},
						{"slot_id": "nestor_day_trade", "start_min": 465.0, "present": true, "anchor": Vector2(542, 838), "facing": "down", "activity": "seed_bag_handling", "work_cycle": ["seed_bag_handling", "selling_gesture"]},
						{"slot_id": "nestor_sunset_pack", "start_min": 1055.0, "present": true, "anchor": Vector2(542, 850), "facing": "down", "activity": "idle"},
						{"slot_id": "nestor_close", "start_min": 1105.0, "present": false, "exit_door": Vector2(440, 830)},
					],
				},
				{
					"key": "nelson_mercado",
					"char_id": "PAM-NELSON-MERCADO",
					"display_name": "Nelson Mercado",
					"role": "Produce Buyer & Merchant",
					"facing": "down",
					"activity": "examining_produce",
					"timeline": [
						{"slot_id": "nelson_night", "start_min": 0.0, "present": false, "exit_door": Vector2(440, 822)},
						{"slot_id": "nelson_open", "start_min": 380.0, "present": true, "anchor": Vector2(664, 838), "facing": "down", "activity": "crate_lift", "work_cycle": ["crate_lift", "examining_produce"], "entry_door": Vector2(440, 830)},
						{"slot_id": "nelson_day_buy", "start_min": 475.0, "present": true, "anchor": Vector2(664, 838), "facing": "down", "activity": "examining_produce", "work_cycle": ["examining_produce", "purchasing_gesture"]},
						{"slot_id": "nelson_sunset_pack", "start_min": 1065.0, "present": true, "anchor": Vector2(664, 850), "facing": "down", "activity": "idle"},
						{"slot_id": "nelson_close", "start_min": 1120.0, "present": false, "exit_door": Vector2(440, 830)},
					],
				},
			]

		"map02_barangay_interior":
			return [
				{
					"key": "kapitana_teresa",
					"char_id": "PAM-KAPITANA-TERESA",
					"display_name": "Kapitana Teresa Ramos",
					"role": "Barangay Captain",
					"facing": "down",
					"activity": "document_review",
					"timeline": [
						{"slot_id": "teresa_night", "start_min": 0.0, "present": false, "exit_door": Vector2(288, 344)},
						{"slot_id": "teresa_morning_prep", "start_min": 390.0, "present": true, "anchor": Vector2(248, 286), "facing": "right", "activity": "idle", "entry_door": Vector2(288, 336)},
						{"slot_id": "teresa_day_desk", "start_min": 480.0, "present": true, "anchor": Vector2(400, 206), "facing": "down", "activity": "document_review", "work_cycle": ["document_review", "official_communication"], "route": [Vector2(300, 232), Vector2(400, 206)]},
						{"slot_id": "teresa_sunset_brief", "start_min": 1050.0, "present": true, "anchor": Vector2(322, 232), "facing": "left", "activity": "official_communication", "route": [Vector2(322, 232)]},
						{"slot_id": "teresa_eve_leave", "start_min": 1230.0, "present": false, "exit_door": Vector2(288, 344)},
					],
				},
			]

		"map03_riverside":
			return [
				{
					"key": "riverside_guide",
					"char_id": active_guide_id,
					"display_name": active_guide_name,
					"role": "Riverside & Forest Guide (MQ3)",
					"facing": "right",
					"activity": "waypoint_guidance",
					"timeline": [
						{"slot_id": "riv_night", "start_min": 0.0, "present": false, "exit_door": Vector2(108, 594)},
						{"slot_id": "riv_morning", "start_min": 390.0, "present": true, "anchor": Vector2(248, 596), "facing": "right", "activity": "idle", "entry_door": Vector2(108, 594)},
						{"slot_id": "riv_day_guide", "start_min": 480.0, "present": true, "anchor": Vector2(398, 636), "facing": "right", "activity": "waypoint_guidance", "work_cycle": ["waypoint_guidance", "idle"]},
						{"slot_id": "riv_sunset_return", "start_min": 1065.0, "present": false, "exit_door": Vector2(108, 594), "exit_route": [Vector2(248, 596)]},
					],
				},
			]

		"map04_newdawn":
			return [
				{
					"key": "guard_gate_l",
					"char_id": "PAM-GUARD-BASE",
					"display_name": "NewDawn Gate Guard",
					"role": "Perimeter Security (Gate West)",
					"facing": "down",
					"activity": "idle_standing",
					"timeline": [
						{"slot_id": "g_gl_night", "start_min": 0.0, "present": true, "anchor": Vector2(844, 792), "facing": "down", "activity": "blocking"},
						{"slot_id": "g_gl_dawn", "start_min": 360.0, "present": true, "anchor": Vector2(844, 792), "facing": "down", "activity": "idle_standing"},
						{"slot_id": "g_gl_day", "start_min": 480.0, "present": true, "anchor": Vector2(844, 792), "facing": "down", "activity": "blocking"},
						{"slot_id": "g_gl_eve", "start_min": 1080.0, "present": true, "anchor": Vector2(844, 792), "facing": "down", "activity": "alert"},
					],
				},
				{
					"key": "guard_gate_r",
					"char_id": "PAM-GUARD-BASE",
					"display_name": "NewDawn Gate Guard",
					"role": "Perimeter Security (Gate Booth)",
					"facing": "down",
					"activity": "idle_standing",
					"timeline": [
						{"slot_id": "g_gr_night", "start_min": 0.0, "present": true, "anchor": Vector2(1062, 792), "facing": "down", "activity": "blocking"},
						{"slot_id": "g_gr_day", "start_min": 360.0, "present": true, "anchor": Vector2(1062, 792), "facing": "down", "activity": "idle_standing"},
						{"slot_id": "g_gr_eve", "start_min": 1095.0, "present": true, "anchor": Vector2(1062, 792), "facing": "down", "activity": "alert"},
					],
				},
				{
					"key": "guard_yard_1",
					"char_id": "PAM-GUARD-BASE",
					"display_name": "NewDawn Yard Guard",
					"role": "Compound Yard Security",
					"facing": "right",
					"activity": "idle_standing",
					"schedule": {
						"day": {"present": true, "anchor": Vector2(408, 560), "facing": "right", "activity": "idle_standing"},
					},
				},
				{
					"key": "guard_yard_2",
					"char_id": "PAM-GUARD-BASE",
					"display_name": "NewDawn Yard Guard",
					"role": "Compound Yard Patrol",
					"facing": "right",
					"activity": "idle_standing",
					"schedule": {
						"day": {"present": true, "anchor": Vector2(806, 626), "facing": "right", "activity": "idle_standing", "patrol": [Vector2(806, 626), Vector2(860, 626)]},
					},
				},
				{
					"key": "guard_corridor_1",
					"char_id": "PAM-GUARD-BASE",
					"display_name": "NewDawn Hall Guard",
					"role": "Main Building Security",
					"facing": "down",
					"activity": "idle_standing",
					"schedule": {
						"day": {"present": true, "anchor": Vector2(936, 452), "facing": "down", "activity": "idle_standing"},
					},
				},
				{
					"key": "guard_corridor_2",
					"char_id": "PAM-GUARD-BASE",
					"display_name": "NewDawn Hall Guard",
					"role": "Main Building Security",
					"facing": "down",
					"activity": "idle_standing",
					"schedule": {
						"day": {"present": true, "anchor": Vector2(1036, 452), "facing": "down", "activity": "idle_standing"},
					},
				},
				{
					"key": "guard_annex",
					"char_id": "PAM-GUARD-BASE",
					"display_name": "Annex Post Guard",
					"role": "Restricted Annex Security",
					"facing": "down",
					"activity": "blocking",
					"schedule": {
						"day": {"present": true, "anchor": Vector2(1516, 420), "facing": "down", "activity": "blocking"},
					},
				},
				{
					"key": "rogelio_vargas",
					"char_id": "PAM-ROGELIO-VARGAS",
					"display_name": "Rogelio Vargas",
					"role": "Local Operations Supervisor",
					"facing": "down",
					"activity": "supervisory_gesture",
					"timeline": [
						{"slot_id": "rog_night", "start_min": 0.0, "present": true, "anchor": Vector2(552, 688), "facing": "down", "activity": "guarded_denial"},
						{"slot_id": "rog_dawn", "start_min": 360.0, "present": true, "anchor": Vector2(552, 688), "facing": "down", "activity": "idle"},
						{"slot_id": "rog_day", "start_min": 450.0, "present": true, "anchor": Vector2(552, 688), "facing": "down", "activity": "supervisory_gesture", "work_cycle": ["supervisory_gesture", "idle"]},
						{"slot_id": "rog_eve", "start_min": 1060.0, "present": true, "anchor": Vector2(798, 648), "facing": "left", "activity": "guarded_denial", "patrol": [Vector2(798, 648), Vector2(552, 688)]},
					],
				},
				{
					"key": "ramon_villareal",
					"char_id": "PAM-RAMON-VILLAREAL",
					"display_name": "Ramon Villareal",
					"role": "Legitimate Site Foreman",
					"facing": "down",
					"activity": "inspecting_plans",
					"timeline": [
						{"slot_id": "ramon_night", "start_min": 0.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "ramon_day", "start_min": 360.0, "present": true, "anchor": Vector2(985, 558), "facing": "down", "activity": "inspecting_plans", "work_cycle": ["inspecting_plans", "site_supervision"], "entry_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "ramon_sunset_wrap", "start_min": 1050.0, "present": true, "anchor": Vector2(960, 560), "facing": "up", "activity": "site_supervision"},
						{"slot_id": "ramon_eve_off", "start_min": 1120.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE, "exit_route": [Vector2(926, 720)]},
					],
				},
				{
					"key": "benjie_navarro",
					"char_id": "PAM-BENJIE-NAVARRO",
					"display_name": "Benjie Navarro",
					"role": "Construction Worker (SQ3)",
					"facing": "down",
					"activity": "material_handling",
					"timeline": [
						{"slot_id": "benjie_night", "start_min": 0.0, "present": false, "exit_door": Vector2(140, 772)},
						{"slot_id": "benjie_day", "start_min": 380.0, "present": true, "anchor": Vector2(488, 432), "facing": "down", "activity": "material_handling", "work_cycle": ["material_handling", "worker_activity"], "entry_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "benjie_eve_gate", "start_min": 1040.0, "present": true, "anchor": Vector2(822, 820), "facing": "left", "activity": "delivery", "route": [Vector2(926, 620), Vector2(926, 790), Vector2(822, 820)]},
						{"slot_id": "benjie_off", "start_min": 1100.0, "present": false, "exit_door": Vector2(140, 772)},
					],
				},
				{
					"key": "worker_01",
					"char_id": "PAM-WORKER-01",
					"display_name": "NewDawn Worker",
					"role": "Excavation Crew",
					"facing": "up",
					"activity": "construction_work_loop",
					"timeline": [
						{"slot_id": "w1_night", "start_min": 0.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "w1_day", "start_min": 420.0, "present": true, "anchor": Vector2(800, 542), "facing": "up", "activity": "construction_work_loop", "work_cycle": ["construction_work_loop", "carrying_materials"], "entry_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "w1_shift_end", "start_min": 1055.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE, "exit_route": [Vector2(926, 700)]},
					],
				},
				{
					"key": "worker_02",
					"char_id": "PAM-WORKER-02",
					"display_name": "NewDawn Worker",
					"role": "Masonry Crew",
					"facing": "down",
					"activity": "construction_work_loop",
					"timeline": [
						{"slot_id": "w2_night", "start_min": 0.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "w2_day", "start_min": 430.0, "present": true, "anchor": Vector2(866, 544), "facing": "down", "activity": "construction_work_loop", "work_cycle": ["construction_work_loop", "carrying_materials"], "entry_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "w2_shift_end", "start_min": 1070.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE, "exit_route": [Vector2(926, 700)]},
					],
				},
				{
					"key": "worker_03",
					"char_id": "PAM-WORKER-03",
					"display_name": "NewDawn Worker",
					"role": "Framing Crew",
					"facing": "left",
					"activity": "construction_work_loop",
					"timeline": [
						{"slot_id": "w3_night", "start_min": 0.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "w3_day", "start_min": 440.0, "present": true, "anchor": Vector2(1148, 470), "facing": "left", "activity": "construction_work_loop", "work_cycle": ["construction_work_loop", "carrying_materials"], "entry_door": EXIT_NEWDAWN_GATE},
						{"slot_id": "w3_shift_end", "start_min": 1085.0, "present": false, "exit_door": EXIT_NEWDAWN_GATE, "exit_route": [Vector2(926, 700)]},
					],
				},
			]

	return []


static func build_dialogue_lines(npc_key: String, char_id: String, phase: String) -> Array[Dictionary]:
	match npc_key:
		"rosa_farm_visit", "aling_rosa":
			if npc_key == "rosa_farm_visit":
				if not QuestManager.completed_subquests.has("1.2"):
					return [
						{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "happy", "text": "Take it step by step, anak. Clear out the fallen branches and weeds around the yard, gather wood, and patch that broken north fence first."},
						{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "concerned", "text": "I'll stay right here by the yard while you settle in. Once the starter beds are tended too, come sit and talk with me properly."},
					]
				if not QuestManager.completed_subquests.has("1.3"):
					return [
						{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "happy", "text": "That north fence already looks steadier—Elias would be glad to see it! Now till three soil tiles in the starter bed, plant pechay seeds, and water all three."},
						{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "neutral", "text": "Come talk to me once those first seedlings are watered—there is something about your brother I want to tell you carefully."},
					]
				if not QuestManager.completed_subquests.has("1.4"):
					return [
						{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "concerned", "text": "You've brought life back to Elias's yard already. Let's talk properly about what was troubling him before he disappeared."},
					]
				if not QuestManager.is_mq1_complete():
					return [
						{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "happy", "text": "Take a quiet moment by the farmhouse porch when you're ready, anak. Then head east into Barangay Masigla—the neighbors will want to meet you."},
					]
			return [
				{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "concerned", "text": "Anak, I keep thinking about how quiet your Kuya Elias grew during his last week here."},
				{"speaker": "Aling Rosa", "char_id": "PAM-ALING-ROSA", "emotion": "serious", "text": "Speak with the families in Barangay Masigla—listening carefully to everyone will help you piece together what happened."},
			]
		"lola_selya":
			return [
				{"speaker": "Lola Selya", "char_id": "PAM-LOLA-SELYA", "emotion": "happy", "text": "Ah, look at you tending Elias's soil! Keep these heirloom herbal garden seeds (SQ2) and look after my grandchild when you cross to the river."},
			]
		"guide_companion", "riverside_guide":
			var gname := "Miko" if char_id == "PAM-MIKO" else "Maya"
			return [
				{"speaker": gname, "char_id": char_id, "emotion": "happy", "text": "Hey there! Glad to finally catch you—follow me along the riverside trail waypoints whenever you're ready to inspect NewDawn's three survey stakes!"},
			]
		"ramil_santos":
			return [
				{"speaker": "Ramil Santos", "char_id": "PAM-RAMIL-SANTOS", "emotion": "concerned", "text": "That concrete wall east of NewDawn cut straight across our seasonal feeder creek. Elias promised he'd bring the original map before the barangay signed anything."},
			]
		"cora_santos":
			return [
				{"speaker": "Cora Santos", "char_id": "PAM-CORA-SANTOS", "emotion": "happy", "text": "Fresh pechay and kamatis sell best at Nelson's stall before dusk! Keep planting every day—the whole barangay counts on good harvests."},
			]
		"lea_santos":
			return [
				{"speaker": "Lea Santos", "char_id": "PAM-LEA-SANTOS", "emotion": "happy", "text": "Classes let out early today! Did you see the torn poster on the Barangay noticeboard near Kapitana Teresa's hall?"},
			]
		"ben_santos":
			return [
				{"speaker": "Ben Santos", "char_id": "PAM-BEN-SANTOS", "emotion": "neutral", "text": "I mostly help Papa pull weeds around our plots. If you heard trucks late at night, Nico over by the Reyes fence stays up looking out that way."},
			]
		"dario_reyes":
			return [
				{"speaker": "Dario Reyes", "char_id": "PAM-DARIO-REYES", "emotion": "concerned", "text": "Stay careful poking around NewDawn's fence... Nico is all I have left, and those supervisors don't like questions."},
			]
		"nico_reyes":
			return [
				{"speaker": "Nico Reyes", "char_id": "PAM-NICO", "emotion": "concerned", "text": "...Promise you won't let those guards hear me? I saw them near the gravel road forcing Kuya Elias into one of NewDawn's white service pickups."},
			]
		"mang_tomas":
			return [
				{"speaker": "Mang Tomas", "char_id": "PAM-MANG-TOMAS", "emotion": "serious", "text": "Water flows where neighbors cooperate—Bayanihan built these bamboo sluices. Clear those clogged drainage rocks with me (SQ1) when you've got a minute."},
			]
		"aling_belen":
			return [
				{"speaker": "Aling Belen", "char_id": "PAM-ALING-BELEN", "emotion": "relieved", "text": "Some young folk hope NewDawn's construction brings steady wages, even if the noise worries Tomas. Listening to both sides helps the whole valley heal."},
			]
		"mang_arturo":
			if not QuestManager.completed_subquests.has("2.3") and InventoryManager.get_item_count("wood") >= 2:
				InventoryManager.consume_item("wood", 2)
				QuestManager.complete_subquest("2.3")
				return [
					{"speaker": "Mang Arturo Dalisay", "char_id": "PAM-MANG-ARTURO", "emotion": "happy", "text": "Good seasoned wood! Junjun and I just reinforced your brackets—head home and you'll find Elias's toolshed sturdy and dry again!"},
				]
			return [
				{"speaker": "Mang Arturo Dalisay", "char_id": "PAM-MANG-ARTURO", "emotion": "determined", "text": "Bring two bundles of cleared farm wood whenever you're ready, and we'll square up Elias's broken toolshed roof right away (MQ2.3)."},
			]
		"junjun_dalisay":
			return [
				{"speaker": "Junjun Dalisay", "char_id": "PAM-JUNJUN-DALISAY", "emotion": "happy", "text": "Careful of the forge embers! Tatay Arturo says I'll upgrade irrigation brass once I stop burning the handles."},
			]
		"kapitana_teresa":
			return [
				{"speaker": "Kapitana Teresa Ramos", "char_id": "PAM-KAPITANA-TERESA", "emotion": "serious", "text": "Every boundary ledger is open on my desk. Bring verified evidence from NewDawn's annex and Nico's statement—only a lawful coordinated response brings Elias home safely."},
			]
		"rogelio_vargas":
			return [
				{"speaker": "Rogelio Vargas", "char_id": "PAM-ROGELIO-VARGAS", "emotion": "guarded", "text": "This compound operates under municipal permit NDD-04. Stay outside the restricted annex fence, or security will escort you to the road."},
			]
		"ramon_villareal":
			return [
				{"speaker": "Ramon Villareal", "char_id": "PAM-RAMON-VILLAREAL", "emotion": "concerned", "text": "Look at the steelwork—we're nowhere near finished, whatever Mr. Chavez's PR board claims. Delivery ledger NDD-SVR-021 belongs in the northeast annex."},
			]
		"benjie_navarro":
			return [
				{"speaker": "Benjie Navarro", "char_id": "PAM-BENJIE-NAVARRO", "emotion": "happy", "text": "I only haul hollow blocks to feed my kids—say, if you ever grow fresh vegetables on that farm (SQ3), my family would happily buy a crate off you!"},
			]
		"elias_farm", "elias_interior":
			return [
				{"speaker": "Kuya Elias", "char_id": "PAM-ELIAS", "emotion": "relieved", "text": "Good morning! Look how green the beds turned out—we didn't break our childhood promise after all. Then let's grow this place together!"},
			]
		_:
			if npc_key.begins_with("guard_"):
				var em := "concerned" if phase in ["evening", "night", "nighttime"] else "neutral"
				return [{"speaker": "NewDawn Security Guard", "char_id": "PAM-GUARD-BASE", "emotion": em, "text": "Move along. Authorized construction and logistics personnel only past the steel posts."}]
			if npc_key.begins_with("worker_"):
				return [{"speaker": "NewDawn Worker", "char_id": char_id, "emotion": "neutral", "text": "Morning! Concrete mix waits for no one—just keeping our heads down until shift ends."}]
	return [{"speaker": char_id, "char_id": char_id, "emotion": "neutral", "text": "Good day around the valley."}]
