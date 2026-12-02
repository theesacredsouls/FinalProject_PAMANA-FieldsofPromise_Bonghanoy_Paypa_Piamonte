extends CharacterBody2D
class_name PamanaNPC
## Canonical PAMANA NPC Actor Controller
## Features:
## - Collision-aware multi-ray steering & deterministic NPC-to-NPC / Player avoidance
## - Walking animation strictly synchronized to actual physical displacement (no moonwalking/walk-in-place)
## - Zero visible teleportation; smooth doorway/trailhead arrivals & departures
## - Mid-dialogue schedule protection (never walks away or vanishes while conversing)
## - Structured occupational sequences (Prepare -> Work cycles -> Rest -> Next activity)
## - Staggered minute-of-day timeline evaluation + legacy phase compatibility

signal interaction_requested(npc: PamanaNPC)
signal waypoint_tour_step_reached(npc: PamanaNPC, step_index: int)
signal schedule_arrived(npc: PamanaNPC, phase: String)

enum BehaviorMode {
	ACTIVITY_LOOP,
	MOVING_TO_SCHEDULE,
	PATROL_WAYPOINTS,
	GUIDED_TOUR,
	TALKING,
	EXITING_SCENE,
}

enum WorkStage {
	PREPARE,
	WORK,
	REST,
}

@export var char_id: String = "PAM-ALING-ROSA"
@export var npc_key: String = "aling_rosa"
@export var display_name: String = "Aling Rosa"
@export var role_subtitle: String = ""
@export var area_id: String = "map02_barangay"
@export var move_speed: float = 54.0
@export var interact_radius: float = 48.0
@export var solid_collision: bool = true

var facing: String = "down"
var default_facing: String = "down"
var default_activity: String = "idle"
var default_work_cycle: Array[String] = []
var schedule_table: Dictionary = {}
var timeline_entries: Array[Dictionary] = []
var current_phase: String = "day"
var current_slot_id: String = ""
var mode: BehaviorMode = BehaviorMode.ACTIVITY_LOOP
var is_present: bool = true
var social_partner_pos: Variant = null
var last_actual_speed: float = 0.0

var _shadow: CharacterShadow
var _sprite: AnimatedSprite2D
var _col: CollisionShape2D
var _prompt_lbl: Label
var _badge_lbl: Label
var _coordinator: Node = null

var _route_queue: Array[Vector2] = []
var _route_final_facing: String = "down"
var _route_final_activity: String = "idle"
var _route_final_work_cycle: Array[String] = []
var _patrol_points: Array[Vector2] = []
var _patrol_idx: int = 0
var _patrol_pause: float = 0.0
var _tour_index: int = 0

# Structured occupational sequence (Prepare -> Work cycles -> Calm Rest)
var _work_stage: WorkStage = WorkStage.PREPARE
var _work_timer: float = 1.4
var _work_cycles_left: int = 2
var _work_step_idx: int = 0
var _is_ambient_stationary: bool = true

# Avoidance, yielding & stuck recovery (ZERO visible teleportation!)
var _talk_restore_mode: BehaviorMode = BehaviorMode.ACTIVITY_LOOP
var _talk_restore_facing: String = "down"
var _pending_slot: Dictionary = {}
var _pending_slot_key: String = ""
var _yield_timer: float = 0.0
var _deadlock_timer: float = 0.0
var _polite_pass_timer: float = 0.0
var _wait_retry_timer: float = 0.0
var _stuck_timer: float = 0.0
var _stationary_anim_timer: float = 0.0
var _last_dist_to_target: float = 999999.0
var _detour_sign: float = 1.0
var _cutscene_suspended: bool = false
var _cutscene_restore_mode: BehaviorMode = BehaviorMode.ACTIVITY_LOOP


func _ready() -> void:
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	collision_layer = 2
	collision_mask = 3
	_detour_sign = 1.0 if (absi(npc_key.hash()) % 2 == 0) else -1.0
	_ensure_nodes()
	_refresh_sprite_frames()

	if Engine.is_editor_hint():
		return

	# Stagger initial occupational timer cleanly so villagers don't act in robotic lockstep
	_work_timer = 1.2 + float(absi(npc_key.hash()) % 9) * 0.42
	if _sprite and _sprite.sprite_frames:
		var idle_a := CharacterLibrary.resolve_animation(char_id, "idle", facing)
		if idle_a != &"" and _sprite.sprite_frames.get_frame_count(idle_a) > 0:
			_sprite.frame = absi(npc_key.hash()) % _sprite.sprite_frames.get_frame_count(idle_a)


func _ensure_nodes() -> void:
	_shadow = get_node_or_null("FootShadow") as CharacterShadow
	if _shadow == null:
		_shadow = CharacterShadow.new()
		_shadow.name = "FootShadow"
		add_child(_shadow)

	_sprite = get_node_or_null("AnimatedSprite") as AnimatedSprite2D
	if _sprite == null:
		_sprite = AnimatedSprite2D.new()
		_sprite.name = "AnimatedSprite"
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_sprite.centered = true
		add_child(_sprite)
	if not _sprite.animation_finished.is_connected(_on_sprite_anim_finished):
		_sprite.animation_finished.connect(_on_sprite_anim_finished)

	_col = get_node_or_null("FootCollider") as CollisionShape2D
	if _col == null:
		_col = CollisionShape2D.new()
		_col.name = "FootCollider"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(13.0, 7.5)
		_col.shape = rect
		_col.position = Vector2(0.0, -1.5)
		add_child(_col)
	_col.disabled = (not solid_collision) or (not is_present)

	_prompt_lbl = get_node_or_null("InteractPrompt") as Label
	if _prompt_lbl == null:
		_prompt_lbl = Label.new()
		_prompt_lbl.name = "InteractPrompt"
		_prompt_lbl.text = display_name
		_prompt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_prompt_lbl.position = Vector2(-36, -54)
		_prompt_lbl.size = Vector2(72, 16)
		_prompt_lbl.z_index = 25
		_prompt_lbl.add_theme_font_size_override("font_size", 8)
		_prompt_lbl.add_theme_color_override("font_color", Color("#FFF6DC"))
		_prompt_lbl.add_theme_color_override("font_outline_color", Color("#0F1E14"))
		_prompt_lbl.add_theme_constant_override("outline_size", 1)
		_prompt_lbl.modulate.a = 0.0
		add_child(_prompt_lbl)
	PamanaUITheme.attach_prompt_decor_to_label(_prompt_lbl)
	PamanaUITheme.fit_prompt_label(_prompt_lbl, display_name, true)

	_badge_lbl = get_node_or_null("QuestBadge") as Label
	if _badge_lbl == null:
		_badge_lbl = Label.new()
		_badge_lbl.name = "QuestBadge"
		_badge_lbl.text = ""
		_badge_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_badge_lbl.position = Vector2(-12, -52)
		_badge_lbl.size = Vector2(24, 14)
		_badge_lbl.z_index = 24
		_badge_lbl.add_theme_font_size_override("font_size", 10)
		_badge_lbl.add_theme_color_override("font_color", Color("#FFE27A"))
		_badge_lbl.add_theme_color_override("font_outline_color", Color("#3A200E"))
		_badge_lbl.add_theme_constant_override("outline_size", 3)
		_badge_lbl.visible = false
		add_child(_badge_lbl)


func _refresh_sprite_frames() -> void:
	if _shadow and not char_id.is_empty():
		_shadow.configure_size(CharacterLibrary.get_shadow_rx(char_id))
	if _sprite == null or char_id.is_empty():
		return
	_sprite.sprite_frames = CharacterLibrary.get_sprite_frames(char_id)
	_play_resolved_state(default_activity, facing)


func _to_string_array(raw: Variant, fallback: String) -> Array[String]:
	var out: Array[String] = []
	if raw is Array:
		for v: Variant in raw as Array:
			var s := str(v).strip_edges()
			if not s.is_empty():
				out.append(s)
	if out.is_empty() and not fallback.is_empty():
		out.append(fallback)
	return out


func configure(cfg: Dictionary) -> void:
	npc_key = str(cfg.get("key", cfg.get("char_id", "npc")))
	char_id = str(cfg.get("char_id", "PAM-ALING-ROSA"))
	display_name = str(cfg.get("display_name", char_id))
	role_subtitle = str(cfg.get("role", ""))
	area_id = str(cfg.get("area_id", area_id))
	move_speed = float(cfg.get("move_speed", 54.0))
	solid_collision = bool(cfg.get("solid", true))
	schedule_table = (cfg.get("schedule", {}) as Dictionary).duplicate(true)
	timeline_entries.clear()
	if cfg.has("timeline") and cfg["timeline"] is Array:
		for item: Variant in cfg["timeline"] as Array:
			if item is Dictionary:
				timeline_entries.append((item as Dictionary).duplicate(true))
		timeline_entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return float(a.get("start_min", 0.0)) < float(b.get("start_min", 0.0))
		)
	default_facing = str(cfg.get("facing", "down"))
	default_activity = str(cfg.get("activity", "idle"))
	default_work_cycle = _to_string_array(cfg.get("work_cycle", []), default_activity)
	facing = default_facing
	name = "NPC_" + npc_key
	_detour_sign = 1.0 if (absi(npc_key.hash()) % 2 == 0) else -1.0

	_ensure_nodes()
	if _prompt_lbl:
		PamanaUITheme.fit_prompt_label(_prompt_lbl, display_name, true)
	_refresh_sprite_frames()

	var tm := _get_autoload("TimeManager")
	if not timeline_entries.is_empty() and tm != null:
		evaluate_timeline_at(float(tm.get("current_minutes")), true)
	else:
		var phase_now := str(tm.call("get_phase_name")) if tm else "day"
		apply_schedule_immediate(phase_now)


func _get_autoload(node_name: String) -> Node:
	var ml := Engine.get_main_loop() as SceneTree
	return ml.root.get_node_or_null(node_name) if ml else null


func set_coordinator(coord: Node) -> void:
	_coordinator = coord


func set_quest_badge(badge_text: String, badge_color: Color = Color("#FFE27A")) -> void:
	if _badge_lbl == null:
		return
	_badge_lbl.text = badge_text
	_badge_lbl.add_theme_color_override("font_color", badge_color)
	_badge_lbl.visible = (not badge_text.is_empty()) and is_present


func apply_schedule_immediate(phase: String) -> void:
	current_phase = phase
	current_slot_id = "legacy:" + phase
	var entry := _resolve_phase_entry(phase)
	_apply_slot_immediate(entry)


func evaluate_timeline_at(minutes_of_day: float, immediate: bool = false) -> void:
	if _cutscene_suspended:
		return
	var tm := _get_autoload("TimeManager")
	var legacy_phase := str(tm.call("get_phase_name")) if tm else current_phase
	current_phase = legacy_phase

	if timeline_entries.is_empty():
		var slot_k := "legacy:" + legacy_phase
		if not immediate and slot_k == current_slot_id:
			return
		var entry := _resolve_phase_entry(legacy_phase)
		if immediate:
			current_slot_id = slot_k
			_apply_slot_immediate(entry)
		else:
			_transition_to_entry(entry, slot_k)
		return

	var picked := _resolve_timeline_entry(minutes_of_day)
	if picked.is_empty():
		return
	var slot_id := str(picked.get("slot_id", "t_" + str(int(picked.get("start_min", 0)))))
	if not immediate and slot_id == current_slot_id:
		return

	if immediate:
		current_slot_id = slot_id
		_apply_slot_immediate(picked)
	else:
		_transition_to_entry(picked, slot_id)


func _resolve_timeline_entry(minutes_of_day: float) -> Dictionary:
	var m := fposmod(minutes_of_day, 1440.0)
	var gsm := _get_autoload("GameStateManager")
	var rescued := bool(gsm.call("is_elias_rescued")) if (gsm and gsm.has_method("is_elias_rescued")) else false
	var qm := _get_autoload("QuestManager")
	var rosa_unlocked := bool(qm.call("is_rosa_farm_unlocked")) if (qm and qm.has_method("is_rosa_farm_unlocked")) else false

	# Filter eligible timeline entries matching story flags (rescue/normal/rosa_intro)
	var pool: Array[Dictionary] = []
	for item: Dictionary in timeline_entries:
		if item.has("requires_rescued"):
			if bool(item["requires_rescued"]) != rescued:
				continue
		if item.has("requires_rosa_unlocked"):
			if bool(item["requires_rosa_unlocked"]) != rosa_unlocked:
				continue
		pool.append(item)
	if pool.is_empty():
		return {}

	var chosen: Dictionary = pool[-1]
	for item: Dictionary in pool:
		if float(item.get("start_min", 0.0)) <= m:
			chosen = item
	return chosen


func _apply_slot_immediate(entry: Dictionary) -> void:
	is_present = bool(entry.get("present", true))
	visible = is_present
	_pending_slot.clear()
	_pending_slot_key = ""
	if _col:
		_col.disabled = (not solid_collision) or (not is_present)
	if not is_present:
		mode = BehaviorMode.ACTIVITY_LOOP
		return

	var gsm := _get_autoload("GameStateManager")
	var saved: Dictionary = {}
	if gsm and gsm.has_method("get_npc_saved_state"):
		saved = gsm.call("get_npc_saved_state", npc_key, area_id, current_slot_id) as Dictionary
		if saved.is_empty():
			saved = gsm.call("get_npc_saved_state", npc_key, area_id, current_phase) as Dictionary

	var target_pos := entry.get("anchor", global_position) as Vector2
	if not saved.is_empty() and saved.has("x") and saved.has("y"):
		target_pos = Vector2(float(saved["x"]), float(saved["y"]))

	global_position = target_pos
	default_facing = str(entry.get("facing", default_facing))
	facing = str(saved.get("facing", default_facing))
	default_activity = str(entry.get("activity", default_activity))
	default_work_cycle = _to_string_array(entry.get("work_cycle", []), default_activity)
	_patrol_points.clear()
	for wp: Variant in entry.get("patrol", []) as Array:
		if wp is Vector2:
			_patrol_points.append(wp as Vector2)

	_reset_work_sequence()
	if not _patrol_points.is_empty():
		mode = BehaviorMode.PATROL_WAYPOINTS
		_patrol_idx = 0
		_patrol_pause = 2.6 + float(absi(npc_key.hash()) % 5) * 0.65
		_play_resolved_state("idle", facing)
	else:
		mode = BehaviorMode.ACTIVITY_LOOP
		_play_resolved_state("idle" if _work_stage == WorkStage.PREPARE else default_activity, facing)


func transition_to_phase(phase: String) -> void:
	current_phase = phase
	var tm := _get_autoload("TimeManager")
	if not timeline_entries.is_empty() and tm != null:
		evaluate_timeline_at(float(tm.get("current_minutes")), false)
		return
	var entry := _resolve_phase_entry(phase)
	_transition_to_entry(entry, "legacy:" + phase)


func _transition_to_entry(entry: Dictionary, slot_id: String) -> void:
	if mode == BehaviorMode.TALKING:
		_pending_slot = entry.duplicate(true)
		_pending_slot_key = slot_id
		return

	if slot_id == current_slot_id and mode != BehaviorMode.EXITING_SCENE:
		return
	current_slot_id = slot_id
	var should_be_present := bool(entry.get("present", true))

	if not is_present and not should_be_present:
		return

	if not is_present and should_be_present:
		# Spawn ONLY at building door or off-edge entry portal, then walk naturally in!
		var spawn_door := entry.get("entry_door", entry.get("anchor", global_position)) as Vector2
		global_position = spawn_door
		is_present = true
		visible = true
		if _col:
			_col.disabled = not solid_collision
		_start_route_to(entry, false)
		return

	if is_present and not should_be_present:
		# Never vanish outdoors! Walk smoothly along route waypoints to house door / map exit first.
		var exit_door := entry.get("exit_door", global_position) as Vector2
		if global_position.distance_to(exit_door) <= 10.0:
			is_present = false
			visible = false
			if _col:
				_col.disabled = true
			mode = BehaviorMode.ACTIVITY_LOOP
			return
		_route_queue.clear()
		for pt: Variant in entry.get("exit_route", []) as Array:
			if pt is Vector2:
				_route_queue.append(pt as Vector2)
		_route_queue.append(exit_door)
		mode = BehaviorMode.EXITING_SCENE
		_reset_nav_timers()
		return

	_start_route_to(entry, true)


func start_guided_tour(waypoints: Array[Vector2], speed_override: float = 76.0) -> void:
	_route_queue = waypoints.duplicate()
	move_speed = speed_override
	_tour_index = 0
	is_present = true
	visible = true
	if _col:
		_col.disabled = not solid_collision
	mode = BehaviorMode.GUIDED_TOUR
	_reset_nav_timers()


func _start_route_to(entry: Dictionary, include_anchor: bool = true) -> void:
	_route_queue.clear()
	for pt: Variant in entry.get("route", []) as Array:
		if pt is Vector2:
			_route_queue.append(pt as Vector2)
	var target_anchor := entry.get("anchor", global_position) as Vector2
	if include_anchor or _route_queue.is_empty():
		_route_queue.append(target_anchor)
	_route_final_facing = str(entry.get("facing", default_facing))
	_route_final_activity = str(entry.get("activity", default_activity))
	_route_final_work_cycle = _to_string_array(entry.get("work_cycle", []), _route_final_activity)
	default_facing = _route_final_facing
	default_activity = _route_final_activity
	default_work_cycle = _route_final_work_cycle
	_patrol_points.clear()
	for wp: Variant in entry.get("patrol", []) as Array:
		if wp is Vector2:
			_patrol_points.append(wp as Vector2)
	if global_position.distance_to(_route_queue[-1]) <= 6.0 and _route_queue.size() == 1:
		_finish_schedule_arrival()
		return
	mode = BehaviorMode.MOVING_TO_SCHEDULE
	_reset_nav_timers()


func _reset_nav_timers() -> void:
	_stuck_timer = 0.0
	_deadlock_timer = 0.0
	_yield_timer = 0.0
	_wait_retry_timer = 0.0
	_stationary_anim_timer = 0.0
	_last_dist_to_target = 999999.0


func _resolve_phase_entry(phase: String) -> Dictionary:
	var gsm := _get_autoload("GameStateManager")
	if gsm and gsm.has_method("is_elias_rescued") and bool(gsm.call("is_elias_rescued")):
		var pr_key := "post_rescue_" + phase
		if schedule_table.has(pr_key):
			return schedule_table[pr_key] as Dictionary
		if schedule_table.has("post_rescue"):
			return schedule_table["post_rescue"] as Dictionary
	if schedule_table.has(phase):
		return schedule_table[phase] as Dictionary
	if schedule_table.has("day"):
		return schedule_table["day"] as Dictionary
	if not schedule_table.is_empty():
		for k: String in schedule_table.keys():
			return schedule_table[k] as Dictionary
	return {
		"present": true,
		"anchor": global_position,
		"facing": default_facing,
		"activity": default_activity,
	}


func begin_conversation(player_pos: Vector2) -> void:
	if mode != BehaviorMode.TALKING:
		_talk_restore_mode = mode
		_talk_restore_facing = facing
	mode = BehaviorMode.TALKING
	velocity = Vector2.ZERO
	face_toward(player_pos)
	_play_resolved_state("conversation", facing)


func end_conversation() -> void:
	facing = _talk_restore_facing
	if _talk_restore_mode == BehaviorMode.TALKING:
		_talk_restore_mode = BehaviorMode.ACTIVITY_LOOP
	mode = _talk_restore_mode
	if not _pending_slot.is_empty():
		var pending := _pending_slot.duplicate(true)
		var pk := _pending_slot_key
		_pending_slot.clear()
		_pending_slot_key = ""
		_transition_to_entry(pending, pk)
		return
	if mode == BehaviorMode.ACTIVITY_LOOP or mode == BehaviorMode.PATROL_WAYPOINTS:
		_play_resolved_state(default_activity if _work_stage == WorkStage.WORK else "idle", facing)


func face_toward(target_pos: Vector2) -> void:
	var diff := target_pos - global_position
	if diff.length_squared() < 1.0:
		return
	if absf(diff.x) > absf(diff.y):
		facing = "right" if diff.x > 0.0 else "left"
	else:
		facing = "down" if diff.y > 0.0 else "up"


func update_proximity_prompt(player_pos: Vector2, dialogue_open: bool, delta: float) -> void:
	if not _prompt_lbl:
		return
	var show := is_present and (not dialogue_open) and (global_position.distance_to(player_pos) <= interact_radius + 10.0)
	_prompt_lbl.modulate.a = move_toward(_prompt_lbl.modulate.a, 1.0 if show else 0.0, delta * 10.0)


func suspend_for_cutscene() -> void:
	if not _cutscene_suspended:
		_cutscene_restore_mode = mode
	_cutscene_suspended = true
	is_present = true
	visible = true
	velocity = Vector2.ZERO
	last_actual_speed = 0.0
	if _col:
		_col.disabled = true
	if _prompt_lbl:
		_prompt_lbl.modulate.a = 0.0


func play_cutscene_pose(anim_state: String, dir: String = "", loop_override: bool = true) -> void:
	if not dir.is_empty():
		facing = dir
	if not _sprite or not _sprite.sprite_frames:
		return
	var anim_name := CharacterLibrary.resolve_animation(char_id, anim_state, facing)
	if anim_name == &"":
		anim_name = CharacterLibrary.resolve_animation(char_id, "idle", facing)
	if anim_name != &"":
		_sprite.sprite_frames.set_animation_loop(anim_name, loop_override)
		_play_resolved_state(anim_state, facing, 1.0)


func restore_from_cutscene() -> void:
	_cutscene_suspended = false
	velocity = Vector2.ZERO
	last_actual_speed = 0.0
	if _col:
		_col.disabled = (not solid_collision) or (not is_present)
	mode = _cutscene_restore_mode if _cutscene_restore_mode != BehaviorMode.TALKING else BehaviorMode.ACTIVITY_LOOP
	_play_resolved_state("idle", facing)


func walk_cutscene_return_to(waypoints: Array[Vector2], final_facing: String = "right", final_activity: String = "reading_records") -> void:
	_cutscene_suspended = false
	is_present = true
	visible = true
	if _col:
		_col.disabled = not solid_collision
	_route_queue = waypoints.duplicate()
	_route_final_facing = final_facing
	_route_final_activity = final_activity
	default_facing = final_facing
	default_activity = final_activity
	default_work_cycle = [final_activity, "idle"]
	current_slot_id = "rosa_arrive"
	mode = BehaviorMode.MOVING_TO_SCHEDULE
	_reset_nav_timers()


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or not is_present or _cutscene_suspended:
		return
	var tm := _get_autoload("TimeManager")
	if tm and bool(tm.call("is_paused")):
		velocity = Vector2.ZERO
		last_actual_speed = 0.0
		return

	if _polite_pass_timer > 0.0:
		_polite_pass_timer -= delta
		if _polite_pass_timer <= 0.0:
			collision_mask = 3
	elif collision_mask != 3:
		collision_mask = 3

	match mode:
		BehaviorMode.TALKING:
			velocity = Vector2.ZERO
			last_actual_speed = 0.0
			return
		BehaviorMode.MOVING_TO_SCHEDULE, BehaviorMode.EXITING_SCENE, BehaviorMode.GUIDED_TOUR:
			_step_route_movement(delta)
		BehaviorMode.PATROL_WAYPOINTS:
			_step_patrol_behavior(delta)
		BehaviorMode.ACTIVITY_LOOP:
			velocity = Vector2.ZERO
			last_actual_speed = 0.0
			_step_occupational_cycle(delta)


func _step_route_movement(delta: float) -> void:
	if _route_queue.is_empty():
		if mode == BehaviorMode.EXITING_SCENE:
			is_present = false
			visible = false
			if _col:
				_col.disabled = true
			velocity = Vector2.ZERO
			last_actual_speed = 0.0
			mode = BehaviorMode.ACTIVITY_LOOP
			return
		_finish_schedule_arrival()
		return

	var target: Vector2 = _route_queue[0]
	var diff := target - global_position
	var dist := diff.length()
	var snap_thresh := 10.0 if (mode == BehaviorMode.EXITING_SCENE and _route_queue.size() == 1) else 7.0
	if dist <= snap_thresh:
		if mode != BehaviorMode.EXITING_SCENE or _route_queue.size() > 1:
			global_position = target
		_route_queue.remove_at(0)
		_last_dist_to_target = 999999.0
		_stuck_timer = 0.0
		_deadlock_timer = 0.0
		if mode == BehaviorMode.GUIDED_TOUR:
			waypoint_tour_step_reached.emit(self, _tour_index)
			_tour_index += 1
		return

	_drive_steered_motion(target, move_speed, delta, false)


func _drive_steered_motion(target: Vector2, speed_val: float, delta: float, is_patrol: bool) -> void:
	if _wait_retry_timer > 0.0:
		_wait_retry_timer -= delta
		velocity = Vector2.ZERO
		last_actual_speed = 0.0
		_play_resolved_state("idle", facing)
		return

	var diff := target - global_position
	var dist := diff.length()
	if dist < _last_dist_to_target - 0.25:
		_stuck_timer = 0.0
	else:
		_stuck_timer += delta
	_last_dist_to_target = dist

	var raw_dir := diff / maxf(dist, 0.001)
	var steer_dir := _compute_steered_direction(raw_dir, delta)
	if steer_dir == Vector2.ZERO:
		# Yielding calmly to Player or higher-priority NPC
		velocity = Vector2.ZERO
		last_actual_speed = 0.0
		_stationary_anim_timer = 0.0
		_play_resolved_state("idle", facing)
		return

	velocity = steer_dir * speed_val
	var prev_pos := global_position
	move_and_slide()
	var moved := global_position.distance_to(prev_pos)
	last_actual_speed = moved / maxf(delta, 0.001)

	if last_actual_speed >= 8.0:
		_stationary_anim_timer = 0.0
		_face_velocity(global_position - prev_pos if moved > 0.05 else velocity)
		_play_resolved_state("walk", facing, clampf(last_actual_speed / maxf(speed_val, 1.0), 0.72, 1.15))
		_persist_runtime_state()
	else:
		_stationary_anim_timer += delta
		if _stationary_anim_timer >= 0.14:
			# Stationary against obstacle -> transition cleanly into idle, never moonwalk!
			_play_resolved_state("idle", facing)

	if _stuck_timer > 4.2:
		_detour_sign *= -1.0
		_stuck_timer = 0.0
		_last_dist_to_target = 999999.0
		if is_patrol and _patrol_points.size() > 1:
			_patrol_idx = (_patrol_idx + 1) % _patrol_points.size()
			_patrol_pause = 2.0
			_play_resolved_state("idle", facing)
		else:
			# Wait calmly briefly & try alternate detour side (ZERO teleport!)
			_wait_retry_timer = 1.6


func _compute_steered_direction(raw_dir: Vector2, delta: float) -> Vector2:
	# 1. Respect Player right-of-way: slow/yield calmly or sidestep around without pushing
	if _coordinator and _coordinator.get("player") != null:
		var pl := _coordinator.get("player") as Node2D
		if is_instance_valid(pl):
			var to_p := pl.global_position - global_position
			var dp := to_p.length()
			if dp < 28.0 and dp > 0.1:
				var dot_p := raw_dir.dot(to_p / dp)
				if dot_p > 0.35:
					_yield_timer += delta
					if _yield_timer < 1.15:
						return Vector2.ZERO
					var side_p := Vector2(-raw_dir.y, raw_dir.x) * _detour_sign
					var blend_p := (raw_dir * 0.35 + side_p * 0.90).normalized()
					if not test_move(global_transform, blend_p * 12.0):
						return blend_p
					return -side_p if not test_move(global_transform, -side_p * 12.0) else Vector2.ZERO
	_yield_timer = maxf(0.0, _yield_timer - delta * 2.0)

	# 2. Deterministic NPC-to-NPC collision avoidance & deadlock resolution
	var blocked_by_npc: PamanaNPC = null
	var min_npc_dist := 999.0
	if _coordinator and _coordinator.has_method("get_nearby_npcs"):
		var nearby: Array = _coordinator.call("get_nearby_npcs", self, 30.0) as Array
		for other_v: Variant in nearby:
			var other := other_v as PamanaNPC
			if other == null or not other.is_present:
				continue
			var to_o := other.global_position - global_position
			var dist_o := to_o.length()
			if dist_o < 26.0 and dist_o > 0.1 and raw_dir.dot(to_o / dist_o) > 0.25:
				if dist_o < min_npc_dist:
					min_npc_dist = dist_o
					blocked_by_npc = other

	if blocked_by_npc != null:
		var i_yield := npc_key < blocked_by_npc.npc_key
		_deadlock_timer += delta
		if _deadlock_timer > 1.3:
			# Deadlock breaker: lower-key NPC enables polite temporary pass-through & sidesteps cleanly
			if i_yield:
				_polite_pass_timer = 1.15
				collision_mask = 1  # Keep solid walls/fences (Layer 1) active; only pass sibling NPC!
			var pass_side := Vector2(-raw_dir.y, raw_dir.x) * (1.0 if i_yield else -1.0)
			var pass_vec := (raw_dir * 0.55 + pass_side * 0.85).normalized()
			if not test_move(global_transform, pass_vec * 12.0):
				return pass_vec
		if i_yield:
			return Vector2.ZERO
		# Higher-priority NPC steers laterally (right-hand rule) around waiting peer
		var right_side := Vector2(-raw_dir.y, raw_dir.x)
		for cand_s: Vector2 in [(raw_dir * 0.45 + right_side * 0.88).normalized(), (raw_dir * 0.45 - right_side * 0.88).normalized()]:
			if not test_move(global_transform, cand_s * 13.0):
				return cand_s
		return Vector2.ZERO
	else:
		_deadlock_timer = maxf(0.0, _deadlock_timer - delta * 2.0)

	# 3. 7-Ray Static Obstacle Avoidance via PhysicsBody2D.test_move
	if not test_move(global_transform, raw_dir * 13.0):
		return raw_dir

	var angles_deg: Array[float] = [
		30.0 * _detour_sign, -30.0 * _detour_sign,
		58.0 * _detour_sign, -58.0 * _detour_sign,
		88.0 * _detour_sign, -88.0 * _detour_sign,
		118.0 * _detour_sign,
	]
	for deg: float in angles_deg:
		var cand := raw_dir.rotated(deg_to_rad(deg))
		if not test_move(global_transform, cand * 14.0):
			return cand
	return Vector2.ZERO


func _finish_schedule_arrival() -> void:
	velocity = Vector2.ZERO
	last_actual_speed = 0.0
	facing = _route_final_facing
	mode = BehaviorMode.PATROL_WAYPOINTS if not _patrol_points.is_empty() else BehaviorMode.ACTIVITY_LOOP
	_reset_work_sequence()
	_play_resolved_state("idle", facing)
	_persist_runtime_state()
	schedule_arrived.emit(self, current_phase)


func _reset_work_sequence() -> void:
	_is_ambient_stationary = default_activity in ["idle", "idle_standing", "rest"]
	_work_stage = WorkStage.REST if _is_ambient_stationary else WorkStage.PREPARE
	_work_timer = 1.0 + float(absi(npc_key.hash()) % 4) * 0.35
	_work_cycles_left = 1 + (absi(npc_key.hash()) % 3)
	_work_step_idx = 0


func _step_patrol_behavior(delta: float) -> void:
	if _patrol_points.is_empty():
		mode = BehaviorMode.ACTIVITY_LOOP
		return
	if _patrol_pause > 0.0:
		velocity = Vector2.ZERO
		last_actual_speed = 0.0
		_patrol_pause -= delta
		_step_occupational_cycle(delta)
		return

	var target := _patrol_points[_patrol_idx]
	var diff := target - global_position
	if diff.length() <= 6.5:
		global_position = target
		_patrol_idx = (_patrol_idx + 1) % _patrol_points.size()
		_patrol_pause = 4.5 + float((absi(npc_key.hash()) + _patrol_idx) % 5) * 1.1
		_reset_work_sequence()
		facing = default_facing
		_play_resolved_state("idle", facing)
		_persist_runtime_state()
		return

	_drive_steered_motion(target, move_speed * 0.80, delta, true)


func _step_occupational_cycle(delta: float) -> void:
	if _is_ambient_stationary:
		_play_resolved_state(default_activity, facing)
		return
	_work_timer -= delta
	match _work_stage:
		WorkStage.PREPARE:
			_play_resolved_state("idle", facing)
			if _work_timer <= 0.0:
				_work_stage = WorkStage.WORK
				_work_cycles_left = 1 + (absi(npc_key.hash() + _work_step_idx) % 2)
				_work_timer = 2.6
				var act := default_work_cycle[_work_step_idx % default_work_cycle.size()] if not default_work_cycle.is_empty() else default_activity
				_play_resolved_state(act, facing)
		WorkStage.WORK:
			var act := default_work_cycle[_work_step_idx % default_work_cycle.size()] if not default_work_cycle.is_empty() else default_activity
			_play_resolved_state(act, facing)
			if _work_timer <= 0.0:
				_work_cycles_left -= 1
				if _work_cycles_left > 0 and default_work_cycle.size() > 1:
					_work_step_idx = (_work_step_idx + 1) % default_work_cycle.size()
					_work_timer = 2.2
				else:
					_work_stage = WorkStage.REST
					_work_timer = 4.2 + float(absi(npc_key.hash() + _work_step_idx) % 5) * 0.85
					_play_resolved_state("rest" if CharacterLibrary.resolve_animation(char_id, "rest", facing) != &"" else "idle", facing)
		WorkStage.REST:
			_play_resolved_state("rest" if default_activity == "gardening" else "idle", facing)
			if _work_timer <= 0.0:
				_work_step_idx = (_work_step_idx + 1) % maxi(1, default_work_cycle.size())
				_work_stage = WorkStage.PREPARE
				_work_timer = 1.2


func _on_sprite_anim_finished() -> void:
	if mode == BehaviorMode.TALKING:
		_play_resolved_state("conversation", facing)
	elif not _is_ambient_stationary and _work_stage == WorkStage.WORK:
		_work_cycles_left -= 1
		if _work_cycles_left > 0:
			_work_step_idx = (_work_step_idx + 1) % maxi(1, default_work_cycle.size())
			_work_timer = 2.4
			var next_act := default_work_cycle[_work_step_idx] if not default_work_cycle.is_empty() else default_activity
			_play_resolved_state(next_act, facing)
		else:
			_work_stage = WorkStage.REST
			_work_timer = 4.5 + float(absi(npc_key.hash()) % 5) * 0.9
			_play_resolved_state("idle", facing)


func _face_velocity(vel: Vector2) -> void:
	if vel.length_squared() < 0.04:
		return
	if absf(vel.x) > absf(vel.y) * 1.1:
		facing = "right" if vel.x > 0.0 else "left"
	else:
		facing = "down" if vel.y > 0.0 else "up"


func _play_resolved_state(state_name: String, dir_name: String, speed_scale_val: float = 1.0) -> void:
	if not _sprite or not _sprite.sprite_frames:
		return
	var anim_name := CharacterLibrary.resolve_animation(char_id, state_name, dir_name)
	if anim_name == &"":
		return
	_sprite.speed_scale = speed_scale_val
	_sprite.offset = CharacterLibrary.get_foot_offset(char_id, String(anim_name))
	var sc := CharacterLibrary.get_total_sprite_scale(char_id, String(anim_name))
	_sprite.scale = Vector2(sc, sc)
	if _sprite.animation != anim_name or not _sprite.is_playing():
		_sprite.play(anim_name)


func _persist_runtime_state() -> void:
	var gsm := _get_autoload("GameStateManager")
	if gsm and gsm.has_method("record_npc_state"):
		gsm.call("record_npc_state", npc_key, area_id, global_position, facing, default_activity, current_slot_id if not current_slot_id.is_empty() else current_phase)


func interact(player_pos: Vector2) -> Array[Dictionary]:
	begin_conversation(player_pos)
	interaction_requested.emit(self)
	return NpcRosterFactory.build_dialogue_lines(npc_key, char_id, current_phase)
