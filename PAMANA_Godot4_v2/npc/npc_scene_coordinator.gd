extends Node2D
class_name NpcSceneCoordinator
## Shared Runtime Actor Coordinator for all 6 PAMANA scenes.
## Features:
## - Preloads all area SpriteFrames upfront (eliminating mid-gameplay stutter)
## - Staggered round-robin NPC timeline evaluation (1 NPC per frame -> ZERO sunset/nighttime lag spikes!)
## - Neighbor spatial lookup for deterministic NPC-to-NPC collision avoidance
## - Smooth evening/nighttime environmental warm lantern halos synced with TimeManager.get_lamp_intensity()

var area_id: String = ""
var player: MapExplorerPlayer
var hud: Map01AHud
var dialogue: PamanaDialogueBox
var npcs: Array[PamanaNPC] = []

var _active_talk_npc: PamanaNPC = null
var _guide_tour_started: bool = false
var _signals_bound: bool = false
var _schedule_cursor: int = 0
var _lantern_sprites: Array[Sprite2D] = []
var _lantern_root: Node2D = null
var _last_lamp_alpha: float = -1.0


static func _get_gsm() -> Node:
	var ml := Engine.get_main_loop() as SceneTree
	return ml.root.get_node_or_null("GameStateManager") if ml else null


static func _get_tm() -> Node:
	var ml := Engine.get_main_loop() as SceneTree
	return ml.root.get_node_or_null("TimeManager") if ml else null


static func ensure_for_world(world: Node, p_area_id: String, p_player: Variant, p_hud: Variant, p_dialogue: Variant) -> NpcSceneCoordinator:
	if not is_instance_valid(world) or not is_instance_valid(p_player) or not is_instance_valid(p_hud) or not is_instance_valid(p_dialogue):
		return null
	var existing := world.get_node_or_null("NPCLayer") as NpcSceneCoordinator
	if existing != null:
		existing.player = p_player as MapExplorerPlayer
		existing.hud = p_hud as Map01AHud
		existing.dialogue = p_dialogue as PamanaDialogueBox
		if existing._lantern_sprites.is_empty():
			existing._ensure_environmental_lanterns(world)
		existing._bind_signals()
		return existing

	if world is Node2D:
		(world as Node2D).y_sort_enabled = true

	var coord := NpcSceneCoordinator.new()
	coord.name = "NPCLayer"
	coord.y_sort_enabled = true
	coord.area_id = p_area_id
	coord.player = p_player as MapExplorerPlayer
	coord.hud = p_hud as Map01AHud
	coord.dialogue = p_dialogue as PamanaDialogueBox
	world.add_child(coord)
	coord.rebuild_npcs()
	coord._ensure_environmental_lanterns(world)
	coord.apply_saved_player_restore()
	coord._bind_signals()
	return coord


func _bind_signals() -> void:
	if _signals_bound:
		return
	_signals_bound = true
	if dialogue and dialogue.has_signal("dialogue_finished"):
		if not dialogue.dialogue_finished.is_connected(_on_dialogue_finished):
			dialogue.dialogue_finished.connect(_on_dialogue_finished)

	var gsm := _get_gsm()
	if gsm and gsm.has_signal("guide_changed"):
		if not gsm.guide_changed.is_connected(_on_guide_changed):
			gsm.guide_changed.connect(_on_guide_changed)
	if gsm and gsm.has_signal("state_loaded"):
		if not gsm.state_loaded.is_connected(_on_story_or_load_changed):
			gsm.state_loaded.connect(_on_story_or_load_changed)

	if QuestManager and QuestManager.has_signal("quest_updated"):
		if not QuestManager.quest_updated.is_connected(_on_quest_updated):
			QuestManager.quest_updated.connect(_on_quest_updated)


func rebuild_npcs() -> void:
	_active_talk_npc = null
	_schedule_cursor = 0
	var specs := NpcRosterFactory.get_specs_for_area(area_id)
	var char_ids: Array[String] = []
	for s: Dictionary in specs:
		var cid := str(s.get("char_id", ""))
		if not cid.is_empty() and not (cid in char_ids):
			char_ids.append(cid)
	CharacterLibrary.preload_characters(char_ids)

	npcs = NpcRosterFactory.spawn_npcs_for_area(self, area_id)
	for npc: PamanaNPC in npcs:
		if is_instance_valid(npc):
			npc.set_coordinator(self)


func apply_saved_player_restore() -> void:
	if player == null:
		return
	var gsm := _get_gsm()
	if gsm and gsm.has_method("consume_deferred_player_restore"):
		var rec: Dictionary = gsm.call("consume_deferred_player_restore") as Dictionary
		if not rec.is_empty() and str(rec.get("area_id", "")) == area_id:
			player.global_position = Vector2(float(rec.get("x", player.global_position.x)), float(rec.get("y", player.global_position.y)))
			player.facing = str(rec.get("facing", player.facing))
			if player.has_method("_play_locomotion_anim"):
				player.call("_play_locomotion_anim", false)
			if player.cam:
				player.cam.reset_smoothing()


func step_frame(delta: float, blocked: bool) -> void:
	if player == null:
		return
	var ppos := player.global_position
	var tm := _get_tm()
	var clock_paused := bool(tm.call("is_paused")) if tm else false
	var mins := float(tm.get("current_minutes")) if tm else 600.0

	for npc: PamanaNPC in npcs:
		if is_instance_valid(npc):
			npc.update_proximity_prompt(ppos, blocked, delta)

	# Stagger schedule evaluation: ONLY 1 NPC per frame round-robin -> zero simultaneous sunset/night hitch!
	if not clock_paused and not npcs.is_empty():
		_schedule_cursor = _schedule_cursor % npcs.size()
		var checked_npc := npcs[_schedule_cursor]
		_schedule_cursor = (_schedule_cursor + 1) % npcs.size()
		if is_instance_valid(checked_npc):
			checked_npc.evaluate_timeline_at(mins, false)

	_update_environmental_lanterns()


func get_nearby_npcs(requester: PamanaNPC, radius: float = 32.0) -> Array[PamanaNPC]:
	var out: Array[PamanaNPC] = []
	if not is_instance_valid(requester):
		return out
	var r_sq := radius * radius
	var pos := requester.global_position
	for npc: PamanaNPC in npcs:
		if npc == requester or not is_instance_valid(npc) or not npc.is_present:
			continue
		if npc.global_position.distance_squared_to(pos) <= r_sq:
			out.append(npc)
	return out


func handle_shortcut_key(event: InputEvent) -> bool:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_C and hud and hud.has_method("open_character_setup"):
			hud.call("open_character_setup")
			get_viewport().set_input_as_handled()
			return true
	return false


func find_nearest_interactable(max_dist: float = 54.0, exclude_keys: Array[String] = []) -> PamanaNPC:
	if player == null:
		return null
	var ppos := player.global_position
	var best: PamanaNPC = null
	var best_d := 999999.0
	for npc: PamanaNPC in npcs:
		if not is_instance_valid(npc) or not npc.is_present or not npc.visible:
			continue
		if npc.npc_key in exclude_keys:
			continue
		var limit := minf(max_dist, npc.interact_radius + 8.0)
		var d := ppos.distance_to(npc.global_position)
		if d <= limit and d < best_d:
			best_d = d
			best = npc
	return best


func try_interact_nearest(max_dist: float = 54.0, exclude_keys: Array[String] = []) -> bool:
	var npc := find_nearest_interactable(max_dist, exclude_keys)
	if npc == null:
		return false
	interact_with_npc(npc)
	return true


func interact_with_npc(npc: PamanaNPC) -> void:
	if npc == null or not is_instance_valid(npc) or player == null:
		return
	player.face_toward(npc.global_position)
	_active_talk_npc = npc
	var lines := npc.interact(player.global_position)
	if dialogue and not lines.is_empty():
		dialogue.start_dialogue(lines)


func notify_external_npc_talk(npc_key: String) -> void:
	var npc := get_npc(npc_key)
	if npc == null or not npc.is_present or player == null:
		return
	player.face_toward(npc.global_position)
	_active_talk_npc = npc
	npc.begin_conversation(player.global_position)


func get_npc(key: String) -> PamanaNPC:
	for npc: PamanaNPC in npcs:
		if is_instance_valid(npc) and npc.npc_key == key:
			return npc
	return null


func _on_dialogue_finished() -> void:
	if _active_talk_npc != null and is_instance_valid(_active_talk_npc):
		var finished_npc := _active_talk_npc
		_active_talk_npc = null
		finished_npc.end_conversation()
		if area_id == "map03_riverside" and finished_npc.npc_key == "riverside_guide" and not _guide_tour_started:
			_guide_tour_started = true
			var wp: Array[Vector2] = [
				Vector2(510, 608),
				Vector2(770, 608),
				Vector2(406, 818),
				Vector2(575, 212),
				Vector2(1190, 444),
			]
			finished_npc.start_guided_tour(wp, 76.0)
			if hud:
				hud.show_toast("Follow %s toward the riverside bridge and survey stakes!" % finished_npc.display_name)


func _on_guide_changed(_new_guide_id: String) -> void:
	if area_id in ["map02_barangay", "map03_riverside"]:
		_guide_tour_started = false
		rebuild_npcs()
		if hud:
			var gsm := _get_gsm()
			var gname := str(gsm.call("get_active_guide_name")) if gsm else "Maya"
			hud.show_toast("Active Guide Updated: %s" % gname)


func _on_quest_updated(_id: String) -> void:
	refresh_schedule_states()


func _on_story_or_load_changed() -> void:
	refresh_schedule_states()


func refresh_schedule_states() -> void:
	var tm := _get_tm()
	var mins := float(tm.get("current_minutes")) if tm else 600.0
	for npc: PamanaNPC in npcs:
		if is_instance_valid(npc):
			npc.evaluate_timeline_at(mins, false)


func _ensure_environmental_lanterns(world: Node) -> void:
	var lantern_pts: Array[Vector2] = []
	match area_id:
		"map01a_farm":
			lantern_pts = [Vector2(548, 250), Vector2(636, 250), Vector2(490, 290)]
		"map02_barangay":
			lantern_pts = [
				Vector2(750, 502), Vector2(1050, 502),
				Vector2(746, 718), Vector2(1054, 718),
				Vector2(692, 616), Vector2(1112, 616),
				Vector2(542, 796), Vector2(664, 796),
				Vector2(1348, 650),
				Vector2(868, 400), Vector2(980, 400),
				Vector2(252, 612), Vector2(496, 361),
				Vector2(1338, 365), Vector2(486, 1015),
				Vector2(1234, 1016), Vector2(1284, 651),
			]
		"map04_newdawn":
			lantern_pts = [Vector2(575, 628), Vector2(842, 734), Vector2(1010, 734), Vector2(1108, 728)]
		_:
			return

	_lantern_root = world.get_node_or_null("NightLanternHalos") as Node2D
	if _lantern_root != null:
		_lantern_sprites.clear()
		for ch in _lantern_root.get_children():
			if ch is Sprite2D:
				_lantern_sprites.append(ch as Sprite2D)
		if not _lantern_sprites.is_empty():
			_last_lamp_alpha = -1.0
			_update_environmental_lanterns()
			return
	else:
		_lantern_root = Node2D.new()
		_lantern_root.name = "NightLanternHalos"
		_lantern_root.z_index = 18
		world.add_child(_lantern_root)

	var glow_tex := _make_radial_glow_tex()
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED

	_lantern_sprites.clear()
	for pos: Vector2 in lantern_pts:
		var sp := Sprite2D.new()
		sp.texture = glow_tex
		sp.material = add_mat
		sp.position = pos
		sp.scale = Vector2(2.1, 2.1)
		sp.modulate = Color(1.0, 0.80, 0.42, 0.0)
		sp.visible = false
		_lantern_root.add_child(sp)
		_lantern_sprites.append(sp)
	_last_lamp_alpha = -1.0
	_update_environmental_lanterns()


func _make_radial_glow_tex() -> ImageTexture:
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var d := Vector2(float(x) + 0.5 - half, float(y) + 0.5 - half).length() / half
			var a := clampf(1.0 - d, 0.0, 1.0)
			a = a * a * 0.65
			img.set_pixel(x, y, Color(1.0, 0.86, 0.52, a))
	return ImageTexture.create_from_image(img)


func _update_environmental_lanterns() -> void:
	if _lantern_sprites.is_empty():
		return
	var tm := _get_tm()
	var intensity := float(tm.call("get_lamp_intensity")) if (tm and tm.has_method("get_lamp_intensity")) else 0.0
	var target_a := intensity * 0.68
	if absf(target_a - _last_lamp_alpha) < 0.015:
		return
	_last_lamp_alpha = target_a
	var show := target_a > 0.01
	for sp: Sprite2D in _lantern_sprites:
		if is_instance_valid(sp):
			sp.visible = show
			sp.modulate.a = target_a
