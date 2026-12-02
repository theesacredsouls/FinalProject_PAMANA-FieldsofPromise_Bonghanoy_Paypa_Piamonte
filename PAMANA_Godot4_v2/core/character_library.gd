extends RefCounted
class_name CharacterLibrary
## Canonical 33-Character SpriteFrames, Portrait, Animation Metadata & QA Resolver
## Source: res://art/characters/ (copied cleanly from PAMANA_Game_Asset_Library)

const CATALOG_PATH := "res://art/characters/character_catalog.json"

static var _catalog: Dictionary = {}
static var _frames_cache: Dictionary = {}
static var _portrait_cache: Dictionary = {}
static var _loaded: bool = false
static var _prewarm_queue: Array[Dictionary] = []
static var _prewarm_active_sf: Dictionary = {}


static func begin_incremental_prewarm(char_ids: Array[String]) -> void:
	## Queues per-function SpriteFrames work so LoadingTransition can warm characters incrementally
	## (1 animation function per frame) without freezing the loading screen or blocking map _ready().
	ensure_loaded()
	_prewarm_queue.clear()
	_prewarm_active_sf.clear()
	for cid: String in char_ids:
		if cid.is_empty() or _frames_cache.has(cid):
			continue
		var meta := get_character_meta(cid)
		if meta.is_empty():
			continue
		var funcs: Dictionary = meta.get("functions", {}) as Dictionary
		var fn_keys := funcs.keys()
		if fn_keys.is_empty():
			continue
		var sf := SpriteFrames.new()
		if sf.has_animation(&"default"):
			sf.remove_animation(&"default")
		_prewarm_active_sf[cid] = sf
		for idx in range(fn_keys.size()):
			_prewarm_queue.append({
				"cid": cid,
				"fn": str(fn_keys[idx]),
				"final": (idx == fn_keys.size() - 1),
			})


static func step_incremental_prewarm() -> bool:
	## Executes one lightweight animation-function build step; returns true if more steps remain.
	if _prewarm_queue.is_empty():
		return false
	var job: Dictionary = _prewarm_queue.pop_front()
	var cid := str(job.get("cid", ""))
	var fn_name := str(job.get("fn", ""))
	var is_final := bool(job.get("final", false))
	if _frames_cache.has(cid):
		return not _prewarm_queue.is_empty()
	var sf := _prewarm_active_sf.get(cid, null) as SpriteFrames
	if sf == null:
		return not _prewarm_queue.is_empty()
	var meta := get_character_meta(cid)
	var funcs: Dictionary = meta.get("functions", {}) as Dictionary
	if funcs.has(fn_name):
		var fn_meta: Dictionary = funcs[fn_name] as Dictionary
		var fps := float(fn_meta.get("fps", 6.0))
		var loop_flag := bool(fn_meta.get("loop", true))
		var dirs: Dictionary = fn_meta.get("dirs", {}) as Dictionary
		var is_protagonist := cid.begins_with("PAM-MC-")
		for dir_name: String in dirs.keys():
			var anim_key := "%s_%s" % [fn_name, dir_name]
			var paths: Array = dirs[dir_name] as Array
			_build_anim_into(sf, anim_key, paths, fps, loop_flag, fn_name, is_protagonist)
	if is_final:
		_apply_canonical_aliases(sf, meta)
		_frames_cache[cid] = sf
		_prewarm_active_sf.erase(cid)
	return not _prewarm_queue.is_empty()

# Occupational / loopable ambient behaviors that should play as work cycles or loop cleanly
const AMBIENT_WORK_FUNCS := [
	"blacksmith_hammering", "assisting_blacksmith", "sorting_supplies",
	"gardening", "watering", "seed_bag_handling", "stock_arrange",
	"examining_produce", "fold_cloth", "field_tend", "irrigation_work",
	"inspecting_plans", "document_review", "reading_records",
	"construction_work_loop", "light_farming_activity", "material_handling",
	"worker_activity", "site_supervision",
]

const IDLE_CALM_FUNCS := ["idle", "idle_standing", "rest", "carry_idle"]
const WALK_FUNCS := ["walk", "walk_patrol", "walk_if_needed", "carry_walk"]
const TALK_FUNCS := ["conversation", "talk", "formal_dialogue"]
const HERO_ACTION_FUNCS := ["hoe", "water", "harvest", "clear_weeds", "plant", "hammer_repair", "pickup"]


static func preload_characters(char_ids: Array[String]) -> void:
	for cid: String in char_ids:
		if not cid.is_empty():
			get_sprite_frames(cid)


static func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	if not FileAccess.file_exists(CATALOG_PATH):
		push_warning("[CharacterLibrary] Missing catalog at %s" % CATALOG_PATH)
		return
	var txt := FileAccess.get_file_as_string(CATALOG_PATH)
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary:
		_catalog = parsed as Dictionary
	else:
		push_warning("[CharacterLibrary] Failed to parse catalog JSON at %s" % CATALOG_PATH)


static func get_all_character_ids() -> Array[String]:
	ensure_loaded()
	var ids: Array[String] = []
	for k: Variant in _catalog.keys():
		ids.append(str(k))
	ids.sort()
	return ids


static func has_character(char_id: String) -> bool:
	ensure_loaded()
	return _catalog.has(char_id)


static func get_character_meta(char_id: String) -> Dictionary:
	ensure_loaded()
	return _catalog.get(char_id, {}) as Dictionary


static func get_sprite_frames(char_id: String) -> SpriteFrames:
	ensure_loaded()
	if _frames_cache.has(char_id):
		return _frames_cache[char_id] as SpriteFrames

	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")

	var meta := get_character_meta(char_id)
	if meta.is_empty():
		_frames_cache[char_id] = sf
		return sf

	var funcs: Dictionary = meta.get("functions", {}) as Dictionary
	var is_protagonist := char_id.begins_with("PAM-MC-")
	for fn_name: String in funcs.keys():
		var fn_meta: Dictionary = funcs[fn_name] as Dictionary
		var fps := float(fn_meta.get("fps", 6.0))
		var loop_flag := bool(fn_meta.get("loop", true))
		var dirs: Dictionary = fn_meta.get("dirs", {}) as Dictionary
		for dir_name: String in dirs.keys():
			var anim_key := "%s_%s" % [fn_name, dir_name]
			var paths: Array = dirs[dir_name] as Array
			_build_anim_into(sf, anim_key, paths, fps, loop_flag, fn_name, is_protagonist)

	_apply_canonical_aliases(sf, meta)
	_frames_cache[char_id] = sf
	return sf


static func _apply_canonical_aliases(sf: SpriteFrames, meta: Dictionary) -> void:
	# Build canonical aliases (e.g., idle_standing -> idle, walk_patrol/walk_if_needed -> walk,
	# formal_dialogue/material_handoff -> conversation/talk so broken assets are safely replaced)
	var aliases: Dictionary = meta.get("aliases", {}) as Dictionary
	for dir_name: String in ["down", "up", "left", "right"]:
		for alias_key: String in aliases.keys():
			var target_fn := str(aliases[alias_key])
			var dst_anim := "%s_%s" % [alias_key, dir_name]
			var src_anim := "%s_%s" % [target_fn, dir_name]
			if not sf.has_animation(dst_anim) and sf.has_animation(src_anim):
				_clone_anim(sf, src_anim, dst_anim, true)

		if not sf.has_animation("idle_" + dir_name):
			for fb_idle: String in ["idle_standing", "rest", "carry_idle"]:
				var src_i := "%s_%s" % [fb_idle, dir_name]
				if sf.has_animation(src_i):
					_clone_anim(sf, src_i, "idle_" + dir_name, true)
					break
		if not sf.has_animation("walk_" + dir_name):
			for fb_walk: String in ["walk_patrol", "walk_if_needed", "carry_walk"]:
				var src_w := "%s_%s" % [fb_walk, dir_name]
				if sf.has_animation(src_w):
					_clone_anim(sf, src_w, "walk_" + dir_name, true)
					break
		if not sf.has_animation("conversation_" + dir_name):
			for fb_talk: String in ["talk", "formal_dialogue", "material_handoff", "idle"]:
				var src_t := "%s_%s" % [fb_talk, dir_name]
				if sf.has_animation(src_t):
					_clone_anim(sf, src_t, "conversation_" + dir_name, true)
					break
		if not sf.has_animation("talk_" + dir_name) and sf.has_animation("conversation_" + dir_name):
			_clone_anim(sf, "conversation_" + dir_name, "talk_" + dir_name, true)


static func _build_anim_into(sf: SpriteFrames, anim_key: String, paths: Array, fps: float, loop_flag: bool, fn_name: String, is_protagonist: bool = false) -> void:
	if paths.is_empty():
		return
	var aname := StringName(anim_key)
	sf.add_animation(aname)
	var is_calm_idle := fn_name in IDLE_CALM_FUNCS
	var tuned_fps := maxf(1.0, fps)
	if fn_name == "rest":
		tuned_fps = clampf(fps, 1.6, 2.0)
	elif is_calm_idle:
		tuned_fps = clampf(fps, 2.0, 2.3)
	elif fn_name in WALK_FUNCS:
		if is_protagonist and fn_name == "walk":
			# Sync 8-frame protagonist walk cadence (~10.8 FPS) with player ground speed (98 px/s) to eliminate sliding
			tuned_fps = clampf(fps, 10.5, 11.2)
		elif is_protagonist and fn_name == "carry_walk":
			tuned_fps = clampf(fps, 9.0, 9.6)
		else:
			tuned_fps = clampf(fps, 8.0, 9.5)
	elif fn_name in TALK_FUNCS:
		tuned_fps = clampf(fps, 3.5, 4.2)
	elif fn_name in HERO_ACTION_FUNCS:
		tuned_fps = clampf(fps, 7.5, 8.5)
	elif fn_name in AMBIENT_WORK_FUNCS:
		tuned_fps = clampf(fps, 5.5, 7.2)

	sf.set_animation_speed(aname, tuned_fps)
	sf.set_animation_loop(aname, loop_flag)
	for i in range(paths.size()):
		var rpath := str(paths[i])
		if ResourceLoader.exists(rpath):
			var tex := load(rpath) as Texture2D
			if tex:
				var dur := 1.0
				if is_calm_idle and paths.size() == 4:
					# Long calm neutral hold (~3.5s) before gentle breath + subtle blink
					if i == 0:
						dur = 7.5
					elif i == 1:
						dur = 1.6
					elif i == 2:
						dur = 0.65
					else:
						dur = 1.5
				elif is_protagonist and fn_name == "walk" and paths.size() == 8:
					# Subtle natural gait cadence: grounded contact/recoil (0,1,4,5) slightly firmer, passing (2,3,6,7) brisker
					dur = 1.06 if (i == 0 or i == 1 or i == 4 or i == 5) else 0.94
				elif fn_name in TALK_FUNCS and paths.size() == 4:
					dur = 1.3 if (i == 0 or i == 2) else 0.85
				sf.add_frame(aname, tex, dur)


static func _clone_anim(sf: SpriteFrames, src_name: String, dst_name: String, force_loop: bool = false) -> void:
	var src := StringName(src_name)
	var dst := StringName(dst_name)
	if not sf.has_animation(src) or sf.has_animation(dst):
		return
	sf.add_animation(dst)
	sf.set_animation_speed(dst, sf.get_animation_speed(src))
	sf.set_animation_loop(dst, force_loop or sf.get_animation_loop(src))
	var cnt := sf.get_frame_count(src)
	for i in range(cnt):
		sf.add_frame(dst, sf.get_frame_texture(src, i), sf.get_frame_duration(src, i))


static func resolve_animation(char_id: String, state: String, facing: String) -> StringName:
	var sf := get_sprite_frames(char_id)
	var clean_dir := facing if facing in ["down", "up", "left", "right"] else "down"
	var candidates: Array[String] = [
		"%s_%s" % [state, clean_dir],
		"%s_down" % state,
	]
	if state in ["talk", "conversation"]:
		candidates.append("conversation_" + clean_dir)
		candidates.append("talk_" + clean_dir)
		candidates.append("formal_dialogue_" + clean_dir)
	elif state == "carry_idle":
		candidates.append("carry_walk_" + clean_dir)
	elif state == "rest":
		candidates.append("idle_" + clean_dir)
	candidates.append("idle_" + clean_dir)
	candidates.append("idle_standing_" + clean_dir)
	candidates.append("idle_down")
	for c: String in candidates:
		var sn := StringName(c)
		if sf.has_animation(sn) and sf.get_frame_count(sn) > 0:
			return sn
	var all_anims := sf.get_animation_names()
	if all_anims.size() > 0:
		return StringName(all_anims[0])
	return &""


static func get_function_meta(char_id: String, func_name: String) -> Dictionary:
	var meta := get_character_meta(char_id)
	var funcs: Dictionary = meta.get("functions", {}) as Dictionary
	if funcs.has(func_name):
		return funcs[func_name] as Dictionary
	var aliases: Dictionary = meta.get("aliases", {}) as Dictionary
	if aliases.has(func_name):
		var mapped := str(aliases[func_name])
		if funcs.has(mapped):
			return funcs[mapped] as Dictionary
	return {}


static func get_body_scale(char_id: String) -> float:
	var meta := get_character_meta(char_id)
	return float(meta.get("body_scale", 0.90))


static func get_shadow_rx(char_id: String) -> float:
	var meta := get_character_meta(char_id)
	return float(meta.get("shadow_rx", 7.5)) * get_body_scale(char_id)


static func get_total_sprite_scale(char_id: String, anim_name: String) -> float:
	return get_body_scale(char_id) * get_scale_compensation(char_id, anim_name)


static func get_scale_compensation(char_id: String, anim_name: String) -> float:
	var base_fn := strip_dir_suffix(anim_name)
	var fm := get_function_meta(char_id, base_fn)
	return float(fm.get("scale_comp", 1.0))


static func get_foot_offset(char_id: String, anim_name: String) -> Vector2:
	var base_fn := strip_dir_suffix(anim_name)
	var fm := get_function_meta(char_id, base_fn)
	var anc: Array = fm.get("foot_anchor", [16, 46]) as Array
	var ax := float(anc[0]) if anc.size() >= 1 else 16.0
	var ay := float(anc[1]) if anc.size() >= 2 else 46.0
	# Frame textures are 32x48 centered at (16, 24); offset shifts anchor cleanly to local (0, 0)
	return Vector2(16.0 - ax, 24.0 - ay)


static func get_contact_event_frames(char_id: String, func_name: String) -> Array[int]:
	var fm := get_function_meta(char_id, func_name)
	var raw: Array = fm.get("contact_event_frames", []) as Array
	var out: Array[int] = []
	for v: Variant in raw:
		out.append(int(v))
	return out


static func strip_dir_suffix(anim_name: String) -> String:
	for suf: String in ["_down", "_up", "_left", "_right"]:
		if anim_name.ends_with(suf):
			return anim_name.substr(0, anim_name.length() - suf.length())
	return anim_name


static func get_portrait(char_id: String, emotion: String = "neutral") -> Texture2D:
	ensure_loaded()
	if char_id.is_empty():
		return null
	var emo := emotion.to_lower() if not emotion.is_empty() else "neutral"
	var cache_key := "%s:%s" % [char_id, emo]
	if _portrait_cache.has(cache_key):
		return _portrait_cache[cache_key] as Texture2D

	var meta := get_character_meta(char_id)
	var ports: Dictionary = meta.get("portraits", {}) as Dictionary
	var rpath := str(ports.get(emo, ""))
	if rpath.is_empty() or not ResourceLoader.exists(rpath):
		rpath = str(ports.get("neutral", ""))
	if rpath.is_empty() and not ports.is_empty():
		for k: String in ports.keys():
			rpath = str(ports[k])
			break
	var tex: Texture2D = load(rpath) as Texture2D if (not rpath.is_empty() and ResourceLoader.exists(rpath)) else null
	_portrait_cache[cache_key] = tex
	return tex


static func resolve_speaker_char_id(speaker: String, explicit_char_id: String = "") -> String:
	if not explicit_char_id.is_empty() and has_character(explicit_char_id):
		return explicit_char_id
	var s := speaker.strip_edges().to_lower()
	if s.contains("rosa"): return "PAM-ALING-ROSA"
	if s.contains("selya"): return "PAM-LOLA-SELYA"
	if s.contains("maya"): return "PAM-MAYA"
	if s.contains("miko"): return "PAM-MIKO"
	if s.contains("nestor"): return "PAM-NESTOR-MERCADO"
	if s.contains("nelson"): return "PAM-NELSON-MERCADO"
	if s.contains("arturo"): return "PAM-MANG-ARTURO"
	if s.contains("junjun"): return "PAM-JUNJUN-DALISAY"
	if s.contains("tomas"): return "PAM-MANG-TOMAS"
	if s.contains("belen"): return "PAM-ALING-BELEN"
	if s.contains("ramil"): return "PAM-RAMIL-SANTOS"
	if s.contains("cora"): return "PAM-CORA-SANTOS"
	if s.contains("lea"): return "PAM-LEA-SANTOS"
	if s.contains("benjie"): return "PAM-BENJIE-NAVARRO"
	if s.contains("ben"): return "PAM-BEN-SANTOS"
	if s.contains("dario"): return "PAM-DARIO-REYES"
	if s.contains("nico"): return "PAM-NICO"
	if s.contains("kapitana") or s.contains("teresa"): return "PAM-KAPITANA-TERESA"
	if s.contains("chavez"): return "PAM-CHAVEZ"
	if s.contains("rogelio") or s.contains("vargas"): return "PAM-ROGELIO-VARGAS"
	if s.contains("ramon") or s.contains("villareal") or s.contains("site engineer"): return "PAM-RAMON-VILLAREAL"
	if s.contains("guard") or s.contains("security"): return "PAM-GUARD-BASE"
	if s.contains("worker 1") or s.contains("worker_01"): return "PAM-WORKER-01"
	if s.contains("worker 2") or s.contains("worker_02"): return "PAM-WORKER-02"
	if s.contains("worker 3") or s.contains("worker_03"): return "PAM-WORKER-03"
	if s.contains("young elias"): return "PAM-CUT-YOUNG-ELIAS"
	if s.contains("elias") and not s.contains("house") and not s.contains("desk") and not s.contains("journal") and not s.contains("farmland"):
		return "PAM-ELIAS"
	if s.contains("adoptive father"): return "PAM-CUT-ADOPTIVE-FATHER"
	if s.contains("adoptive mother"): return "PAM-CUT-ADOPTIVE-MOTHER"
	return ""
