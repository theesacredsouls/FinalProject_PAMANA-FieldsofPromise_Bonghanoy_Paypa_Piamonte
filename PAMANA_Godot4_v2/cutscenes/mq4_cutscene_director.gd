extends PamanaCutsceneBase
class_name MQ4CutsceneDirector
## PAMANA: Fields of Promise — Main Quest 4 ("Shadows Behind NewDawn") Real-Time Cutscene Director
## Orchestrates verbatim V2.2 Package 06 scenes:
##   - CS_MQ04_01: "A Community Under Pressure" (Dario Reyes mid-SQ4.1 encounter on MAP 02)
##   - CS_MQ04_02: "Nico's Unspoken Story" (Safe familiar setting testimony on MAP 02 — no flashback/location)
##   - CS_MQ04_03: "The Missing Connection" (3-source corroboration review on MAP 02 or MAP 04)
##   - CS_MQ04_04: "The Truth Behind the Silence" (Single scene ID on MAP 02 including 4 stylized non-graphic
##                 memory panels A–D, witness corroboration, Childhood Promise Letter -> unlocks MQ5; NO location!)

const ANCHOR_DARIO := Vector2(1284, 466)
const ANCHOR_NICO_SAFE := Vector2(1328, 468)
const ANCHOR_FINAL_MEETING := Vector2(900, 692)


func can_play_scene(scene_id: String) -> bool:
	if is_playing() or GameStateManager.has_played_cutscene(scene_id):
		return false
	match scene_id:
		"CS_MQ04_01": return QuestManager.is_cs_mq04_01_eligible()
		"CS_MQ04_02": return QuestManager.is_cs_mq04_02_eligible()
		"CS_MQ04_03": return QuestManager.is_cs_mq04_03_eligible()
		"CS_MQ04_04": return QuestManager.is_cs_mq04_04_eligible()
		_: return false


func _get_preload_char_ids(_scene_id: String) -> Array[String]:
	return [
		GameStateManager.get_mc_char_id(),
		GameStateManager.get_active_guide_id(),
		"PAM-DARIO-REYES",
		"PAM-NICO",
		"PAM-ELIAS",
		"PAM-RAMON-VILLAREAL",
	]


func _get_actor_npc_keys(scene_id: String) -> Dictionary:
	match scene_id:
		"CS_MQ04_01":
			return {"dario": "dario_reyes"}
		"CS_MQ04_02":
			return {"nico": "nico_reyes", "dario": "dario_reyes"}
		"CS_MQ04_03":
			if WorldRouter.current_area_id == "map04_newdawn":
				return {"ramon": "ramon_villareal"}
			return {"guide": "guide_companion"}
		"CS_MQ04_04":
			return {"nico": "nico_reyes", "guide": "guide_companion", "dario": "dario_reyes"}
		_:
			return {}


func _register_music_cues() -> void:
	_music_streams["fields_pressure"] = _synth_cue(PackedFloat32Array([220.0, 261.63, 293.66, 261.63, 220.0, 196.0, 220.0, 246.94]), 0.62)
	_music_streams["unspoken_memory"] = _synth_cue(PackedFloat32Array([261.63, 246.94, 220.0, 196.0, 220.0, 246.94, 220.0, 196.0]), 0.74)
	_music_streams["fragments_truth"] = _synth_cue(PackedFloat32Array([196.0, 220.0, 261.63, 246.94, 220.0, 196.0, 174.61, 196.0]), 0.66)
	_music_streams["truth_silence_mem"] = _synth_cue(PackedFloat32Array([174.61, 196.0, 220.0, 196.0, 174.61, 164.81, 174.61, 196.0]), 0.80)
	_music_streams["promise_motif"] = _synth_cue(PackedFloat32Array([261.63, 329.63, 392.0, 440.0, 392.0, 329.63, 293.66, 261.63]), 0.58)


func _prepare_scene_beats(scene_id: String) -> Dictionary:
	var mc_id := GameStateManager.get_mc_char_id()
	var guide_id := GameStateManager.get_active_guide_id()
	match scene_id:
		"CS_MQ04_01":
			return {
				"tag": "MQ 4  •  A COMMUNITY UNDER PRESSURE",
				"cue": "fields_pressure",
				"beats": _build_cs_mq04_01_beats(mc_id),
			}
		"CS_MQ04_02":
			return {
				"tag": "MQ 4  •  NICO'S UNSPOKEN STORY",
				"cue": "unspoken_memory",
				"beats": _build_cs_mq04_02_beats(mc_id),
			}
		"CS_MQ04_03":
			return {
				"tag": "MQ 4  •  THE MISSING CONNECTION",
				"cue": "fragments_truth",
				"beats": _build_cs_mq04_03_beats(mc_id, guide_id),
			}
		"CS_MQ04_04":
			return {
				"tag": "MQ 4  •  THE TRUTH BEHIND THE SILENCE",
				"cue": "unspoken_memory",
				"beats": _build_cs_mq04_04_beats(mc_id, guide_id),
			}
	return {}


func _commit_scene_state(scene_id: String) -> void:
	match scene_id:
		"CS_MQ04_01": QuestManager.commit_cs_mq04_01()
		"CS_MQ04_02": QuestManager.commit_cs_mq04_02()
		"CS_MQ04_03": QuestManager.commit_cs_mq04_03()
		"CS_MQ04_04": QuestManager.commit_cs_mq04_04()


func _get_exit_player_pos(scene_id: String) -> Variant:
	match scene_id:
		"CS_MQ04_01": return Vector2(1248, 468)
		"CS_MQ04_02": return Vector2(1296, 476)
		"CS_MQ04_04": return Vector2(900, 712)
	return null


func _build_cs_mq04_01_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var mc_pos := Vector2(1248, 468)
	var dario_pos := Vector2(1296, 464)
	var mid := (mc_pos + dario_pos) * 0.5 + Vector2(0, 10)
	return [
		{
			"stage": {"mc": mc_pos, "dario": dario_pos},
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"dario": {"dir": "left", "anim": "concern"}},
			"cam_pos": mid, "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.9,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-DARIO-REYES", "emo": "concerned"},
			"focus": "right",
			"speaker": "Dario Reyes",
			"text": "Some families are worried about what will happen to their farms.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"dario": {"dir": "left", "anim": "idle"}},
			"cam_pos": mc_pos + Vector2(14, 10), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": "PAM-DARIO-REYES", "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Did Kuya Elias know about these concerns?",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"dario": {"dir": "left", "anim": "conversation"}},
			"cam_pos": dario_pos + Vector2(-14, 10), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-DARIO-REYES", "emo": "serious"},
			"focus": "right",
			"speaker": "Dario Reyes",
			"text": "He was trying to understand what was happening. Not everyone sees the project the same way.",
		},
		{
			"mc_dir": "right", "mc_anim": "nod_yes",
			"actors": {"dario": {"dir": "down", "anim": "idle"}},
			"cam_pos": Vector2(1240, 560), "cam_zoom": Vector2(1.16, 1.16), "cam_dur": 1.1,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": "PAM-DARIO-REYES", "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Thank you. I'll keep looking for information.",
		},
	]


func _build_cs_mq04_02_beats(mc_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var mc_pos := Vector2(1292, 478)
	var nico_pos := Vector2(1346, 472)
	var dario_pos := Vector2(1272, 444)
	var mid := (mc_pos + nico_pos) * 0.5 + Vector2(0, 10)
	return [
		{
			"stage": {"mc": mc_pos, "nico": nico_pos, "dario": dario_pos},
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {
				"nico": {"dir": "down", "anim": "hesitant"},
				"dario": {"dir": "down", "anim": "idle"},
			},
			"cam_pos": mid, "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 1.0,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-NICO", "emo": "concerned"},
			"focus": "right",
			"speaker": "Nico Reyes",
			"text": "I remember something about your kuya. I was scared to tell anyone.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"nico": {"dir": "left", "anim": "hesitant"}},
			"cam_pos": mc_pos + Vector2(16, 10), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "relieved"},
			"right": {"id": "PAM-NICO", "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "It's okay, Nico. Just tell me what you remember.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"nico": {"dir": "left", "anim": "hesitant"}},
			"cam_pos": nico_pos + Vector2(-14, 10), "cam_zoom": Vector2(1.32, 1.32), "cam_dur": 0.9,
			"left": {"id": mc_id, "emo": "surprised"},
			"right": {"id": "PAM-NICO", "emo": "sad"},
			"focus": "right",
			"speaker": "Nico Reyes",
			"text": "I saw someone taking him away. I remember a company vehicle, but I don't know where they went.",
		},
		{
			"cue": "silence",
			"mc_dir": "right", "mc_anim": "concern",
			"actors": {"nico": {"dir": "down", "anim": "idle"}},
			"cam_pos": mid, "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.7,
			"speaker": "",
			"text": "",
			"hold_sec": 1.1,
		},
		{
			"cue": "unspoken_memory",
			"mc_dir": "right", "mc_anim": "nod_yes",
			"actors": {"nico": {"dir": "left", "anim": "idle"}},
			"cam_pos": mid, "cam_zoom": Vector2(1.24, 1.24), "cam_dur": 0.85,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": "PAM-NICO", "emo": "relieved"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Thank you for telling me. I'll let the adults help with this.",
		},
	]


func _build_cs_mq04_03_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var base_pos := _player.global_position if _player else ANCHOR_FINAL_MEETING
	var ramon_recorded := bool(GameStateManager.mq4_state.get("witness_ramon_recorded", false))
	var insert_lines := "• Nico Reyes Testimony: Saw Elias taken in a company vehicle.\n• Elias's Journal: Documented pressure prior to vanishing.\n• Independent Vehicle Log (NDD-SVR-021): Late-night service pickups."
	if ramon_recorded:
		insert_lines += "\n• Ramon Villareal (limited note): Recalls company vehicle presence only."

	var beats: Array[Dictionary] = [
		{
			"mc_dir": "down", "mc_anim": "read_document",
			"cam_pos": base_pos + Vector2(0, 10), "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.9,
			"insert": "journal",
			"insert_title": "THREE-SOURCE EVIDENCE COMPARISON",
			"insert_body": insert_lines,
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": guide_id, "emo": "serious"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Nico's account matches what we've discovered.",
		},
	]
	if ramon_recorded:
		beats.append({
			"mc_dir": "down", "mc_anim": "idle",
			"cam_pos": base_pos + Vector2(12, 10), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.8,
			"insert": "none",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": "PAM-RAMON-VILLAREAL", "emo": "concerned"},
			"focus": "right",
			"speaker": "Ramon Villareal (Recorded Note)",
			"text": "I remember the vehicle, but I don't know where Elias was taken.",
		})
	beats.append({
		"mc_dir": "right", "mc_anim": "idle",
		"cam_pos": base_pos + Vector2(8, 10), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.8,
		"insert": "none",
		"left": {"id": mc_id, "emo": "concerned"},
		"right": {"id": guide_id, "emo": "concerned"},
		"focus": "right",
		"speaker": guide_name,
		"text": "Then his disappearance may not have been voluntary.",
	})
	beats.append({
		"mc_dir": "down", "mc_anim": "determined",
		"cam_pos": base_pos + Vector2(0, 10), "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.8,
		"left": {"id": mc_id, "emo": "serious"},
		"right": {"id": guide_id, "emo": "serious"},
		"focus": "left",
		"speaker": mc_name,
		"text": "I need to make sense of this.",
	})
	return beats


func _build_cs_mq04_04_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var mc_pos := Vector2(900, 712)
	var nico_pos := Vector2(856, 686)
	var guide_pos := Vector2(944, 688)
	var dario_pos := Vector2(832, 668)
	var mid := Vector2(900, 696)
	return [
		# Present-day opening
		{
			"stage": {"mc": mc_pos, "nico": nico_pos, "guide": guide_pos, "dario": dario_pos},
			"mc_dir": "left", "mc_anim": "idle",
			"actors": {
				"nico": {"dir": "right", "anim": "hesitant"},
				"guide": {"dir": "left", "anim": "idle"},
				"dario": {"dir": "right", "anim": "concern"},
			},
			"cam_pos": mid, "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.9,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": "PAM-NICO", "emo": "sad"},
			"focus": "right",
			"speaker": "Nico Reyes",
			"text": "I still remember that day. I knew something wasn't right.",
		},
		# Panel A — Memory begins (stylized, impressionistic, non-graphic)
		{
			"cue": "truth_silence_mem",
			"mc_dir": "left", "mc_anim": "idle",
			"cam_pos": mid, "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.9,
			"wash_color": Color(0.10, 0.16, 0.24, 1.0),
			"wash_alpha": 0.42,
			"memory_panel": {
				"badge": "NICO'S RECOLLECTION  •  PANEL A — MEMORY BEGINS",
				"title": "A Quiet Road at Dusk",
				"caption": "Through softened edges, the familiar ridge road grows unusually still. A child's eyes watch from a safe distance.",
				"left_id": "PAM-NICO",
				"left_emo": "concerned",
				"tint": Color("#16232e", 0.94),
			},
			"left": {"id": "PAM-NICO", "emo": "concerned"},
			"focus": "left",
			"speaker": "Memory — Nico's Viewpoint",
			"text": "The road near the ridge was quiet that evening… until headlights stopped by the bend.",
		},
		# Panel B — Recognition (distant Elias & company marking, event kept off-screen/non-graphic)
		{
			"mc_dir": "left", "mc_anim": "idle",
			"cam_pos": mid, "cam_zoom": Vector2(1.32, 1.32), "cam_dur": 0.9,
			"wash_alpha": 0.50,
			"memory_panel": {
				"badge": "NICO'S RECOLLECTION  •  PANEL B — RECOGNITION",
				"title": "A Familiar Face and a Company Marking",
				"caption": "In the distance stands Kuya Elias beside a white vehicle bearing a recognizable company emblem. Alarm crosses Nico's face.",
				"left_id": "PAM-NICO",
				"left_emo": "surprised",
				"right_id": "PAM-ELIAS",
				"right_emo": "concerned",
				"tint": Color("#1c2430", 0.94),
			},
			"left": {"id": "PAM-NICO", "emo": "surprised"},
			"focus": "left",
			"speaker": "Memory — Nico's Viewpoint",
			"text": "I recognized Kuya Elias… and the company marking on the side of the vehicle.",
		},
		# Panel C — Absence (quiet stillness, no invented route/time/culprits)
		{
			"mc_dir": "left", "mc_anim": "idle",
			"cam_pos": mid, "cam_zoom": Vector2(1.32, 1.32), "cam_dur": 0.9,
			"wash_alpha": 0.55,
			"memory_panel": {
				"badge": "NICO'S RECOLLECTION  •  PANEL C — ABSENCE",
				"title": "Silence on the Empty Road",
				"caption": "The engine fades into the dusk. Kuya Elias is gone, leaving only quiet grass and a frightened child who did not know where they went.",
				"left_id": "PAM-NICO",
				"left_emo": "sad",
				"tint": Color("#141b24", 0.95),
			},
			"left": {"id": "PAM-NICO", "emo": "sad"},
			"focus": "left",
			"speaker": "Memory — Nico's Viewpoint",
			"text": "They took him away… and then the road was empty again.",
		},
		# Panel D — Back to present
		{
			"cue": "unspoken_memory",
			"mc_dir": "left", "mc_anim": "idle",
			"actors": {
				"nico": {"dir": "right", "anim": "idle"},
				"guide": {"dir": "left", "anim": "idle"},
			},
			"cam_pos": mid, "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 1.0,
			"wash_color": Color(0.95, 0.86, 0.64, 1.0),
			"wash_alpha": 0.0,
			"left": {"id": mc_id, "emo": "relieved"},
			"right": {"id": "PAM-NICO", "emo": "relieved"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Thank you for telling me, Nico.",
		},
		# Corroboration review
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"guide": {"dir": "left", "anim": "conversation"}},
			"cam_pos": guide_pos + Vector2(-16, 12), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.85,
			"insert": "journal",
			"insert_title": "CORROBORATED RECORD (LOCATION UNKNOWN)",
			"insert_body": "• Nico Reyes Testimony + Elias's Journal + Independent Vehicle Log (NDD-SVR-021).\nConclusion: Elias's Disappearance — Abduction Corroborated.\nHolding Location: Still Unknown.",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": guide_id, "emo": "serious"},
			"focus": "right",
			"speaker": guide_name,
			"text": "The information we have supports what you saw.",
		},
		# Silent emotional beat before revelation
		{
			"cue": "silence",
			"mc_dir": "down", "mc_anim": "concern",
			"cam_pos": mc_pos + Vector2(0, 8), "cam_zoom": Vector2(1.34, 1.34), "cam_dur": 0.8,
			"insert": "none",
			"speaker": "",
			"text": "",
			"hold_sec": 1.1,
		},
		{
			"mc_dir": "down", "mc_anim": "concern",
			"cam_pos": mc_pos + Vector2(0, 8), "cam_zoom": Vector2(1.34, 1.34), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "sad"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "All this time, I thought you had simply disappeared.",
		},
		{
			"mc_dir": "down", "mc_anim": "idle",
			"cam_pos": mc_pos + Vector2(0, 8), "cam_zoom": Vector2(1.32, 1.32), "cam_dur": 0.7,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "But we still don't know where they brought him.",
		},
		# Childhood Promise Letter unfold + Promise motif
		{
			"cue": "promise_motif",
			"mc_dir": "down", "mc_anim": "read_document",
			"cam_pos": mc_pos + Vector2(0, 12), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.9,
			"wash_color": Color(0.96, 0.86, 0.60, 1.0),
			"wash_alpha": 0.10,
			"insert": "letter",
			"insert_title": "OUR CHILDHOOD PROMISE LETTER",
			"insert_body": "\"No matter how far apart we are, we will come back to these fields and build our home together.\"\n\n— Kuya Elias",
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": guide_id, "emo": "determined"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Hold on, Kuya. I'm not giving up on you.",
		},
		{
			"mc_dir": "down", "mc_anim": "idle",
			"cam_pos": mid, "cam_zoom": Vector2(1.14, 1.14), "cam_dur": 0.8,
			"insert": "none",
			"wash_alpha": 0.0,
			"chapter_card": {
				"title": "MAIN QUEST 4 COMPLETE — SHADOWS BEHIND NEWDAWN",
				"sub": "Abduction Corroborated (Location Unknown)  •  Report to Barangay Hall (MQ5)",
			},
			"speaker": "",
			"text": "",
			"hold_sec": 2.4,
		},
	]
