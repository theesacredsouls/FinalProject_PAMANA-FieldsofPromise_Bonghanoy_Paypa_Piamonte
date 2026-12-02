extends PamanaCutsceneBase
class_name MQ3CutsceneDirector
## PAMANA: Fields of Promise — Main Quest 3 ("Whispers Along the River") Real-Time Cutscene Director
## Orchestrates verbatim V2.2 Package 05 scenes on live MAP 03 Riverside & Forest:
##   - CS_MQ03_01: "A Familiar Path" (Guide Maya/Miko intro & bridge pan -> activates SQ 3.2 route)
##   - CS_MQ03_02: "Connecting the Marks" (3 survey marks + meeting ref -> records survey anomaly ONLY)
##   - CS_MQ03_03: "Beyond the River" (Riverside completion marker -> unlocks public NewDawn approach & SQ 4.1)

const ANCHOR_GUIDE_MEET := Vector2(248, 596)
const ANCHOR_BRIDGE := Vector2(640, 608)
const ANCHOR_INVESTIGATION := Vector2(880, 560)
const ANCHOR_RIVER_CLOSING := Vector2(1180, 210)


func can_play_scene(scene_id: String) -> bool:
	if is_playing() or GameStateManager.has_played_cutscene(scene_id):
		return false
	match scene_id:
		"CS_MQ03_01": return QuestManager.is_cs_mq03_01_eligible()
		"CS_MQ03_02": return QuestManager.is_cs_mq03_02_eligible()
		"CS_MQ03_03": return QuestManager.is_cs_mq03_03_eligible()
		_: return false


func _get_preload_char_ids(_scene_id: String) -> Array[String]:
	return [
		GameStateManager.get_mc_char_id(),
		GameStateManager.get_active_guide_id(),
	]


func _get_actor_npc_keys(_scene_id: String) -> Dictionary:
	return {"guide": "riverside_guide"}


func _register_music_cues() -> void:
	_music_streams["familiar_path"] = _synth_cue(PackedFloat32Array([329.63, 392.0, 440.0, 493.88, 440.0, 392.0, 329.63, 293.66]), 0.52)
	_music_streams["beneath_surface"] = _synth_cue(PackedFloat32Array([220.0, 246.94, 261.63, 220.0, 196.0, 220.0, 246.94, 196.0]), 0.68)
	_music_streams["beyond_river"] = _synth_cue(PackedFloat32Array([261.63, 329.63, 392.0, 440.0, 392.0, 349.23, 329.63, 293.66]), 0.60)


func _prepare_scene_beats(scene_id: String) -> Dictionary:
	var mc_id := GameStateManager.get_mc_char_id()
	var guide_id := GameStateManager.get_active_guide_id()
	match scene_id:
		"CS_MQ03_01":
			return {
				"tag": "MQ 3  •  A FAMILIAR PATH",
				"cue": "familiar_path",
				"beats": _build_cs_mq03_01_beats(mc_id, guide_id),
			}
		"CS_MQ03_02":
			return {
				"tag": "MQ 3  •  CONNECTING THE MARKS",
				"cue": "beneath_surface",
				"beats": _build_cs_mq03_02_beats(mc_id, guide_id),
			}
		"CS_MQ03_03":
			return {
				"tag": "MQ 3  •  BEYOND THE RIVER",
				"cue": "beyond_river",
				"beats": _build_cs_mq03_03_beats(mc_id, guide_id),
			}
	return {}


func _commit_scene_state(scene_id: String) -> void:
	match scene_id:
		"CS_MQ03_01": QuestManager.commit_cs_mq03_01()
		"CS_MQ03_02": QuestManager.commit_cs_mq03_02()
		"CS_MQ03_03": QuestManager.commit_cs_mq03_03()


func _get_exit_player_pos(scene_id: String) -> Variant:
	match scene_id:
		"CS_MQ03_01": return Vector2(214, 598)
		"CS_MQ03_02": return Vector2(856, 562)
		"CS_MQ03_03": return Vector2(1170, 224)
	return null


func _build_cs_mq03_01_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var mc_pos := Vector2(214, 598)
	var guide_pos := Vector2(262, 594)
	var mid := (mc_pos + guide_pos) * 0.5 + Vector2(0, 10)
	return [
		{
			"stage": {"mc": mc_pos, "guide": guide_pos},
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"guide": {"dir": "left", "anim": "waypoint_guidance"}},
			"cam_pos": mid, "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.9,
			"left": {"id": mc_id, "emo": "neutral"},
			"right": {"id": guide_id, "emo": "happy"},
			"focus": "right",
			"speaker": guide_name,
			"text": "Hi, I'm %s. There are a few places along the river you might want to see." % guide_name,
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"guide": {"dir": "left", "anim": "idle"}},
			"cam_pos": mc_pos + Vector2(18, 10), "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": guide_id, "emo": "neutral"},
			"focus": "left",
			"speaker": mc_name,
			"text": "I found a reference to the survey in the barangay. Could you show me where to look?",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"guide": {"dir": "right", "anim": "waypoint_guidance"}},
			"cam_pos": ANCHOR_BRIDGE, "cam_zoom": Vector2(1.14, 1.14), "cam_dur": 1.3,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": guide_id, "emo": "happy"},
			"focus": "right",
			"speaker": guide_name,
			"text": "Of course. Stay with me. I'll show you the way.",
		},
	]


func _build_cs_mq03_02_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var mc_pos := Vector2(856, 562)
	var guide_pos := Vector2(906, 558)
	var mid := (mc_pos + guide_pos) * 0.5 + Vector2(0, 12)
	return [
		{
			"stage": {"mc": mc_pos, "guide": guide_pos},
			"mc_dir": "right", "mc_anim": "read_document",
			"actors": {"guide": {"dir": "left", "anim": "idle"}},
			"cam_pos": mid, "cam_zoom": Vector2(1.28, 1.28), "cam_dur": 0.9,
			"insert": "journal",
			"insert_title": "RIVERSIDE SURVEY COMPARISON",
			"insert_body": "• Δ-01 Riverside Marker • Δ-02 Upper Forest Trail • Δ-03 Eastern Clearing\n• Barangay Meeting Reference: Notes disputed boundary survey.\nFinding: Survey anomaly across ancestral watershed (proof still incomplete).",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "These markings seem connected to the meeting notice.",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"guide": {"dir": "left", "anim": "conversation"}},
			"cam_pos": guide_pos + Vector2(-14, 12), "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.8,
			"insert": "none",
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "right",
			"speaker": guide_name,
			"text": "Could they be part of the same survey?",
		},
		{
			"mc_dir": "right", "mc_anim": "idle",
			"actors": {"guide": {"dir": "left", "anim": "idle"}},
			"cam_pos": mc_pos + Vector2(14, 12), "cam_zoom": Vector2(1.30, 1.30), "cam_dur": 0.8,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": guide_id, "emo": "serious"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Maybe. But I need more information before I can be certain.",
		},
		{
			"mc_dir": "right", "mc_anim": "nod_yes",
			"actors": {"guide": {"dir": "left", "anim": "idle"}},
			"cam_pos": mid, "cam_zoom": Vector2(1.26, 1.26), "cam_dur": 0.8,
			"insert": "journal",
			"insert_title": "EVIDENCE LOGGED — SURVEY ANOMALY",
			"insert_body": "Recorded: Riverside Survey Anomaly.\nAll three Δ stakes align with the barangay meeting notice without public explanation. Follow the trail north when ready.",
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": guide_id, "emo": "determined"},
			"focus": "right",
			"speaker": guide_name,
			"text": "Then we should keep the record of what we actually found.",
		},
	]


func _build_cs_mq03_03_beats(mc_id: String, guide_id: String) -> Array[Dictionary]:
	var mc_name := GameStateManager.mc_name
	var guide_name := GameStateManager.get_active_guide_name()
	var mc_pos := Vector2(1170, 224)
	var guide_pos := Vector2(1126, 232)
	return [
		{
			"stage": {"mc": mc_pos, "guide": guide_pos},
			"mc_dir": "up", "mc_anim": "idle",
			"actors": {"guide": {"dir": "up", "anim": "waypoint_guidance"}},
			"cam_pos": Vector2(1180, 210), "cam_zoom": Vector2(1.24, 1.24), "cam_dur": 1.0,
			"left": {"id": mc_id, "emo": "serious"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "right",
			"speaker": guide_name,
			"text": "That trail eventually leads toward the development site.",
		},
		{
			"mc_dir": "up", "mc_anim": "read_document",
			"actors": {"guide": {"dir": "right", "anim": "idle"}},
			"cam_pos": Vector2(1240, 175), "cam_zoom": Vector2(1.16, 1.16), "cam_dur": 1.1,
			"left": {"id": mc_id, "emo": "concerned"},
			"right": {"id": guide_id, "emo": "concerned"},
			"focus": "left",
			"speaker": mc_name,
			"text": "Maybe someone there can explain what we've found.",
		},
		{
			"mc_dir": "up", "mc_anim": "determined",
			"actors": {"guide": {"dir": "up", "anim": "idle"}},
			"cam_pos": Vector2(1210, 195), "cam_zoom": Vector2(1.22, 1.22), "cam_dur": 0.9,
			"wash_color": Color(0.95, 0.88, 0.68, 1.0),
			"wash_alpha": 0.08,
			"left": {"id": mc_id, "emo": "determined"},
			"right": {"id": guide_id, "emo": "serious"},
			"focus": "left",
			"speaker": mc_name,
			"text": "I have to keep looking, Kuya.",
		},
		{
			"mc_dir": "up", "mc_anim": "idle",
			"cam_pos": Vector2(1180, 210), "cam_zoom": Vector2(1.14, 1.14), "cam_dur": 0.8,
			"wash_alpha": 0.0,
			"chapter_card": {
				"title": "MAIN QUEST 3 COMPLETE — WHISPERS ALONG THE RIVER",
				"sub": "NewDawn Public Approach Unlocked  •  Return to Family Farm (SQ 4.1)",
			},
			"speaker": "",
			"text": "",
			"hold_sec": 2.2,
		},
	]
