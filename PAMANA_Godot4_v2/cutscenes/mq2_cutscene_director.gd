extends PamanaCutsceneBase
class_name MQ2CutsceneDirector
## PAMANA: Fields of Promise — Main Quest 2 ("Roots of the Barangay") Real-Time Cutscene Director
## Orchestrates verbatim V2.2 Package 04 scenes on live MAP 02 Barangay Village:
##   - CS_MQ02_01: "Welcome to the Barangay" (Market approach with Aling Rosa, Nestor & Nelson)
##   - CS_MQ02_02: "Divided Voices" (Plaza conversation with Mang Tomas, Aling Rosa & Aling Belen's recorded account)
##   - CS_MQ02_03: "Beyond the Barangay" (Riverside approach closing scene -> unlocks MQ3 & Riverside route)

const ANCHOR_MARKET := Vector2(604, 836)
const ANCHOR_PLAZA := Vector2(900, 672)
const ANCHOR_RIVER_APPROACH := Vector2(1540, 1140)


func can_play_scene(scene_id: String) -> bool:
	if is_playing() or GameStateManager.has_played_cutscene(scene_id):
		return false
	match scene_id:
		"CS_MQ02_01": return QuestManager.is_cs_mq02_01_eligible()
		"CS_MQ02_02": return QuestManager.is_cs_mq02_02_eligible()
		"CS_MQ02_03": return QuestManager.is_cs_mq02_03_eligible()
		_: return false


func _get_preload_char_ids(_scene_id: String) -> Array[String]:
	return [
		GameStateManager.get_mc_char_id(),
		"PAM-ALING-ROSA",
		"PAM-NESTOR-MERCADO",
		"PAM-NELSON-MERCADO",
		"PAM-MANG-TOMAS",
		"PAM-ALING-BELEN",
	]


func _get_actor_npc_keys(scene_id: String) -> Dictionary:
	match scene_id:
		"CS_MQ02_01":
			return {"rosa": "aling_rosa", "nestor": "nestor_mercado", "nelson": "nelson_mercado"}
		"CS_MQ02_02":
			return {"rosa": "aling_rosa", "tomas": "mang_tomas"}
		_:
			return {}


func _register_music_cues() -> void:
	_music_streams["roots_barangay"] = _synth_cue(PackedFloat32Array([293.66, 329.63, 392.0, 440.0, 392.0, 329.63, 293.66, 329.63]), 0.50)
	_music_streams["divided_voices"] = _synth_cue(PackedFloat32Array([220.0, 261.63, 293.66, 261.63, 246.94, 220.0, 196.0, 220.0]), 0.64)
	_music_streams["beyond_barangay"] = _synth_cue(PackedFloat32Array([261.63, 293.66, 329.63, 392.0, 440.0, 392.0, 329.63, 261.63]), 0.60)


func _prepare_scene_beats(scene_id: String) -> Dictionary:
	var mc_id := GameStateManager.get_mc_char_id()
	match scene_id:
		"CS_MQ02_01":
			return {
				"tag": "MQ 2  •  WELCOME TO THE BARANGAY",
				"cue": "roots_barangay",
				"beats": _build_cs_mq02_01_beats(mc_id),
			}
		"CS_MQ02_02":
			return {
				"tag": "MQ 2  •  DIVIDED VOICES",
				"cue": "divided_voices",
				"beats": _build_cs_mq02_02_beats(mc_id),
			}
		"CS_MQ02_03":
			return {
				"tag": "MQ 2  •  BEYOND THE BARANGAY",
				"cue": "beyond_barangay",
				"beats": _build_cs_mq02_03_beats(mc_id),
			}
	return {}


func _commit_scene_state(scene_id: String) -> void:
	match scene_id:
		"CS_MQ02_01": QuestManager.commit_cs_mq02_01()
		"CS_MQ02_02": QuestManager.commit_cs_mq02_02()
		"CS_MQ02_03": QuestManager.commit_cs_mq02_03()


func _get_exit_player_pos(scene_id: String) -> Variant:
	match scene_id:
		"CS_MQ02_01": return Vector2(604, 886)
		"CS_MQ02_02": return Vector2(900, 704)
		"CS_MQ02_03": return Vector2(1524, 1136)
	return null


func _build_cs_mq02_01_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var mc_pos := Vector2(604, 888)
	var rosa_pos := Vector2(648, 868)
	var nestor_pos := Vector2(542, 838)
	var nelson_pos := Vector2(664, 838)
	return [
		{
			"stage": {"mc": mc_pos, "rosa": rosa_pos, "nestor": nestor_pos, "nelson": nelson_pos},
			"mc_dir": "up", "mc_anim": "idle",
			"actors": {
				"rosa": {"dir": "left", "anim": "idle"},
				"nestor": {"dir": "down", "anim": "seed_bag_handling"},
				"nelson": {"dir": "down", "anim": "examining_produce"},
			},
			"cam_pos": Vector2(604, 826), "cam_zoom": Vector2(1.14, 1.14), "cam_dur": 1.1,
			"speaker": "",
			"text": "",
			"hold_sec": 1.4,
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {
				"rosa": {"dir": "left", "anim": "conversation"},
				"nestor": {"dir": "down", "anim": "seed_bag_handling"},
				"nelson": {"dir": "down", "anim": "examining_produce"},
			},
			"cam_pos": (mc_pos + rosa_pos) * 0.5 + Vector2(0, 12), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.9,
			"left": {"id": mc_id, "emo": "neutral"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "happy"},
			"focus": "right",
			"speaker": "Aling Rosa",
			"text": "Welcome to our barangay. Your kuya used to bring his harvest here.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"rosa": {"dir": "left", "anim": "idle"}},
			"cam_pos": mc_pos + Vector2(16, 10), "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.7,
			"left": {"id": mc_id, "emo": "surprised"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "happy"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Did he come here often?",
		},
		{
			"mc_dir": "up", "mc_anim": "idle",
			"actors": {
				"rosa": {"dir": "up", "anim": "meeting_gesture"},
				"nestor": {"dir": "down", "anim": "selling_gesture"},
				"nelson": {"dir": "down", "anim": "examining_produce"},
			},
			"cam_pos": Vector2(604, 842), "cam_zoom": Vector2(1.24, 1.24), "cam_dur": 1.0,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "neutral"},
			"focus": "right",
			"speaker": "Aling Rosa",
			"text": "Almost every week. Get to know the people here. You might learn something about your brother.",
		},
		{
			"mc_dir": "right", "mc_anim": "nod_yes",
			"actors": {"rosa": {"dir": "left", "anim": "idle"}},
			"cam_pos": (mc_pos + rosa_pos) * 0.5 + Vector2(0, 12), "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "happy"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "happy"},
			"focus": "left",
			"speaker": mc_name,
			"text": "I'll start at the market, po.",
		},
	]


func _build_cs_mq02_02_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var mc_pos := Vector2(900, 704)
	var rosa_pos := Vector2(858, 676)
	var tomas_pos := Vector2(944, 678)
	var mid := Vector2(900, 694)
	return [
		{
			"stage": {"mc": mc_pos, "rosa": rosa_pos, "tomas": tomas_pos},
			"mc_dir": "up", "mc_anim": "read_document",
			"actors": {
				"rosa": {"dir": "right", "anim": "reading_records"},
				"tomas": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": mid, "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.9,
			"insert": "journal",
			"insert_title": "RECORDED ACCOUNT — ALING BELEN",
			"insert_body": "\"Development could bring more jobs to the barangay.\"\n\nBarangay Meeting Reference: Notes divided village views alongside a survey notice near the riverside.",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": "PAM-ALING-BELEN", "emo": "relieved"},
			"focus": "right",
			"speaker": "Aling Belen (Account)",
			"text": "Development could bring more jobs to the barangay.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {
				"rosa": {"dir": "right", "anim": "idle"},
				"tomas": {"dir": "left", "anim": "conversation"},
			},
			"cam_pos": tomas_pos + Vector2(-18, 18), "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.85,
			"insert": "none",
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-MANG-TOMAS", "emo": "serious"},
			"focus": "right",
			"speaker": "Mang Tomas",
			"text": "And the families who farm here need to know what will happen to their land.",
		},
		{
			"mc_dir": "left", "mc_anim": "idle",
			"actors": {
				"rosa": {"dir": "right", "anim": "conversation"},
				"tomas": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": rosa_pos + Vector2(18, 18), "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.85,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "concerned"},
			"focus": "right",
			"speaker": "Aling Rosa",
			"text": "Elias had concerns of his own.",
		},
		{
			"mc_dir": "left", "mc_anim": "idle",
			"actors": {"rosa": {"dir": "right", "anim": "idle"}},
			"cam_pos": mid + Vector2(-8, 12), "cam_zoom": Vector2(1.32, 1.32), "cam_dur": 0.75,
			"left": {"id": mc_id, "emo": "surprised"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Was Kuya involved in these discussions?",
		},
		{
			"mc_dir": "up", "mc_anim": "read_document",
			"actors": {
				"rosa": {"dir": "right", "anim": "reading_records"},
				"tomas": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": mid, "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.85,
			"insert": "journal",
			"insert_title": "MEETING REFERENCE — RIVERSIDE SURVEY",
			"insert_body": "Barangay council note references boundary stakes placed along the southeast riverside trail.\nNext lead: Investigate the riverside survey.",
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": "PAM-ALING-ROSA", "emo": "serious"},
			"focus": "right",
			"speaker": "Aling Rosa",
			"text": "The riverside survey may tell you more.",
		},
	]


func _build_cs_mq02_03_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var mc_pos := Vector2(1524, 1136)
	return [
		{
			"stage": {"mc": mc_pos},
			"mc_dir": "down", "mc_anim": "read_document",
			"cam_pos": mc_pos + Vector2(0, 8), "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.9,
			"insert": "journal",
			"insert_title": "BARANGAY MEETING REFERENCE",
			"insert_body": "• Mang Tomas: Worried about the farming families' fields.\n• Aling Belen: Hopes development brings steady jobs.\n• Aling Rosa: Points to the riverside survey Elias asked about.",
			"left": {"id": mc_id, "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Everyone seems to know something different.",
		},
		{
			"mc_dir": "right", "mc_anim": "determined",
			"cam_pos": Vector2(1612, 1188), "cam_zoom": Vector2(1.18, 1.18), "cam_dur": 1.25,
			"insert": "none",
			"wash_color": Color(0.95, 0.88, 0.68, 1.0),
			"wash_alpha": 0.08,
			"left": {"id": mc_id, "emo": "determined"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Maybe the river is where I'll find my next answer.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"cam_pos": Vector2(1590, 1170), "cam_zoom": Vector2(1.14, 1.14), "cam_dur": 0.8,
			"wash_alpha": 0.0,
			"chapter_card": {
				"title": "MAIN QUEST 2 COMPLETE — ROOTS OF THE BARANGAY",
				"sub": "Riverside & Forest Route Unlocked  •  Return to Family Farm (SQ 3.1)",
			},
			"speaker": "",
			"text": "",
			"hold_sec": 2.2,
		},
	]
