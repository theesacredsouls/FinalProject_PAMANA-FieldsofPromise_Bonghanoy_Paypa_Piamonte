extends CharacterBody2D
class_name MapExplorerPlayer
## PAMANA Playable Protagonist Controller
## Supports canonical PAM-MC-MALE (brown backpack ON across all 21 actions) and PAM-MC-FEMALE (12 actions),
## smooth 4-direction movement, carry state, calm natural idle breathing, and contact-frame synchronized tool/repair actions.

signal action_contact(action_name: String)
signal action_completed(action_name: String)
signal protagonist_refreshed(char_id: String)

@export var move_speed: float = 98.0
const WALK_ACCEL: float = 980.0
const WALK_DECEL: float = 1150.0
const STOP_IDLE_SPEED: float = 12.0

@onready var cam: Camera2D = $FarmCamera
@onready var col_shape: CollisionShape2D = $CollisionShape2D

var facing: String = "down"
var is_acting: bool = false
var is_carrying: bool = false
var input_locked: bool = false
var char_id: String = "PAM-MC-MALE"

var _zoom_index: int = 1
const ZOOM_LEVELS: Array[float] = [0.65, 1.15, 1.75]
var _full_map_overview: bool = false
var _saved_cam_state: Dictionary = {}

var _shadow: CharacterShadow
var _sprite: AnimatedSprite2D
var _emote_badge: PanelContainer = null
var _emote_lbl: Label = null
var _emote_tween: Tween = null
var _current_action: String = ""
var _contact_frames: Array[int] = []
var _contact_fired: bool = false
var _contact_cb: Callable = Callable()
var _action_safety_timer: float = 0.0
var _blocked_walk_timer: float = 0.0


func _ready() -> void:
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	collision_layer = 1
	collision_mask = 3
	_ensure_visual_nodes()
	_sync_from_game_state()

	var gsm := get_node_or_null("/root/GameStateManager")
	if gsm and gsm.has_signal("protagonist_changed"):
		if not gsm.protagonist_changed.is_connected(_on_protagonist_changed):
			gsm.protagonist_changed.connect(_on_protagonist_changed)

	if col_shape and col_shape.shape is RectangleShape2D:
		var r := col_shape.shape as RectangleShape2D
		r.size = Vector2(16.0, 9.0)
		col_shape.position = Vector2(0.0, -2.0)

	if cam:
		cam.position_smoothing_enabled = true
		cam.position_smoothing_speed = 9.0
		cam.zoom = Vector2(ZOOM_LEVELS[_zoom_index], ZOOM_LEVELS[_zoom_index])

	_play_locomotion_anim(false)


func _ensure_visual_nodes() -> void:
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
		_sprite.position = Vector2.ZERO
		add_child(_sprite)
		_sprite.frame_changed.connect(_on_sprite_frame_changed)
		_sprite.animation_finished.connect(_on_sprite_animation_finished)


func _sync_from_game_state() -> void:
	var target_id := "PAM-MC-MALE"
	var gsm := get_node_or_null("/root/GameStateManager")
	if gsm and gsm.has_method("get_mc_char_id"):
		target_id = str(gsm.call("get_mc_char_id"))
	set_character_id(target_id)


func set_character_id(new_char_id: String) -> void:
	if not CharacterLibrary.has_character(new_char_id):
		return
	char_id = new_char_id
	if _shadow:
		_shadow.configure_size(CharacterLibrary.get_shadow_rx(char_id))
	if _sprite:
		_sprite.sprite_frames = CharacterLibrary.get_sprite_frames(char_id)
		_play_locomotion_anim(velocity.length_squared() > 4.0)
	protagonist_refreshed.emit(char_id)


func _on_protagonist_changed(_gender: String, _name: String) -> void:
	_sync_from_game_state()


func set_carrying(carrying: bool) -> void:
	is_carrying = carrying
	if not is_acting:
		_play_locomotion_anim(velocity.length_squared() > 4.0)


func set_input_locked(locked: bool) -> void:
	input_locked = locked
	if locked:
		velocity = Vector2.ZERO
		if not is_acting:
			_play_locomotion_anim(false, 1.0)


func cinematic_set_pose(dir: String, anim_state: String = "idle", speed_scale_val: float = 1.0) -> void:
	if not dir.is_empty():
		facing = dir
	if _sprite and _sprite.sprite_frames:
		var resolved := CharacterLibrary.resolve_animation(char_id, anim_state, facing)
		if resolved != &"":
			_play_sprite_anim(resolved, speed_scale_val)


func play_cutscene_anim(anim_state: String, dir: String = "", loop_override: bool = true) -> void:
	if not dir.is_empty():
		facing = dir
	if not _sprite or not _sprite.sprite_frames:
		return
	var resolved := CharacterLibrary.resolve_animation(char_id, anim_state, facing)
	if resolved == &"":
		resolved = CharacterLibrary.resolve_animation(char_id, "idle", facing)
	if resolved != &"":
		_sprite.sprite_frames.set_animation_loop(resolved, loop_override)
		_play_sprite_anim(resolved, 1.0, anim_state == "walk")


func show_reaction_emote(symbol: String = "!", duration: float = 0.95) -> void:
	if _emote_badge == null:
		_emote_badge = PanelContainer.new()
		_emote_badge.name = "ReactionEmote"
		_emote_badge.z_index = 28
		_emote_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#132b1c")
		sb.border_color = Color("#f0c25c")
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(5)
		sb.content_margin_left = 5
		sb.content_margin_right = 5
		sb.content_margin_top = 1
		sb.content_margin_bottom = 1
		_emote_badge.add_theme_stylebox_override("panel", sb)

		_emote_lbl = Label.new()
		_emote_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_emote_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_emote_lbl.add_theme_font_size_override("font_size", 10)
		_emote_lbl.add_theme_color_override("font_color", Color("#ffe68a"))
		_emote_lbl.add_theme_color_override("font_outline_color", Color("#0c1810"))
		_emote_lbl.add_theme_constant_override("outline_size", 2)
		_emote_badge.add_child(_emote_lbl)
		add_child(_emote_badge)

	_emote_lbl.text = symbol
	_emote_badge.size = Vector2(18, 18)
	_emote_badge.position = Vector2(-9, -56)
	_emote_badge.visible = true
	if _emote_tween and _emote_tween.is_valid():
		_emote_tween.kill()
	if PamanaUITheme._is_reduced_motion():
		_emote_badge.modulate.a = 1.0
		_emote_tween = create_tween()
		_emote_tween.tween_interval(duration)
		_emote_tween.tween_callback(func():
			if _emote_badge and is_instance_valid(_emote_badge):
				_emote_badge.visible = false
		)
	else:
		_emote_badge.modulate.a = 0.0
		_emote_badge.position = Vector2(-9, -48)
		_emote_tween = create_tween()
		_emote_tween.set_parallel(true)
		_emote_tween.tween_property(_emote_badge, "modulate:a", 1.0, 0.14)
		_emote_tween.tween_property(_emote_badge, "position:y", -58.0, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_emote_tween.chain().tween_interval(maxf(0.25, duration - 0.35))
		_emote_tween.chain().tween_property(_emote_badge, "modulate:a", 0.0, 0.22)
		_emote_tween.chain().tween_callback(func():
			if _emote_badge and is_instance_valid(_emote_badge):
				_emote_badge.visible = false
		)


func restore_after_cutscene() -> void:
	input_locked = false
	is_acting = false
	velocity = Vector2.ZERO
	if _emote_badge and is_instance_valid(_emote_badge):
		_emote_badge.visible = false
	_play_locomotion_anim(false, 1.0)


func face_toward(target_pos: Vector2) -> void:
	var diff := target_pos - global_position
	if diff.length_squared() < 1.0:
		return
	if absf(diff.x) > absf(diff.y):
		facing = "right" if diff.x > 0.0 else "left"
	else:
		facing = "down" if diff.y > 0.0 else "up"
	if not is_acting:
		_play_locomotion_anim(velocity.length_squared() > 4.0)


func toggle_overview_zoom() -> float:
	_full_map_overview = false
	_zoom_index = (_zoom_index + 1) % ZOOM_LEVELS.size()
	if cam:
		var z := ZOOM_LEVELS[_zoom_index]
		cam.zoom = Vector2(z, z)
	return ZOOM_LEVELS[_zoom_index]


func set_full_map_overview(enabled: bool, map_center: Vector2 = Vector2.ZERO, world_size: Vector2 = Vector2(1024, 900)) -> bool:
	_full_map_overview = enabled
	if not cam:
		return false
	if enabled:
		_saved_cam_state = {
			"pos": cam.position,
			"zoom": cam.zoom,
			"top_level": cam.top_level,
			"ll": cam.limit_left,
			"lt": cam.limit_top,
			"lr": cam.limit_right,
			"lb": cam.limit_bottom,
		}
		var fit := minf(640.0 / maxf(1.0, world_size.x + 120.0), 360.0 / maxf(1.0, world_size.y + 80.0))
		cam.top_level = true
		cam.limit_left = -100000
		cam.limit_top = -100000
		cam.limit_right = 100000
		cam.limit_bottom = 100000
		cam.global_position = map_center
		cam.zoom = Vector2(fit, fit)
	else:
		cam.top_level = bool(_saved_cam_state.get("top_level", false))
		cam.position = _saved_cam_state.get("pos", Vector2.ZERO) as Vector2
		cam.zoom = _saved_cam_state.get("zoom", Vector2(ZOOM_LEVELS[1], ZOOM_LEVELS[1])) as Vector2
		cam.limit_left = int(_saved_cam_state.get("ll", -100000))
		cam.limit_top = int(_saved_cam_state.get("lt", -100000))
		cam.limit_right = int(_saved_cam_state.get("lr", 100000))
		cam.limit_bottom = int(_saved_cam_state.get("lb", 100000))
	return _full_map_overview


func _physics_process(delta: float) -> void:
	if input_locked:
		return
	if _full_map_overview:
		velocity = Vector2.ZERO
		move_and_slide()
		return
	if is_acting:
		_action_safety_timer -= delta
		velocity = Vector2.ZERO
		move_and_slide()
		if _action_safety_timer <= 0.0:
			if not _contact_fired:
				_fire_contact_once()
			_finish_current_action()
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var has_input := input_vec.length_squared() > 0.001
	var target_vel := input_vec.normalized() * move_speed if has_input else Vector2.ZERO
	if has_input:
		_update_facing_from_input(input_vec)
		velocity = velocity.move_toward(target_vel, WALK_ACCEL * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, WALK_DECEL * delta)

	var prev_pos := global_position
	move_and_slide()
	var actual_speed := global_position.distance_to(prev_pos) / maxf(delta, 0.001)

	if has_input:
		if actual_speed < 6.0:
			_blocked_walk_timer += delta
			if _blocked_walk_timer >= 0.10:
				_play_locomotion_anim(false, 1.0)
			else:
				_play_locomotion_anim(true, 0.65)
		else:
			_blocked_walk_timer = 0.0
			var speed_ratio := clampf(actual_speed / maxf(move_speed, 1.0), 0.58, 1.12)
			_play_locomotion_anim(true, speed_ratio)
	else:
		_blocked_walk_timer = 0.0
		if actual_speed > STOP_IDLE_SPEED:
			var coast_ratio := clampf(actual_speed / maxf(move_speed, 1.0), 0.45, 0.95)
			_play_locomotion_anim(true, coast_ratio)
		else:
			velocity = Vector2.ZERO
			_play_locomotion_anim(false, 1.0)


func _update_facing_from_input(input_vec: Vector2) -> void:
	var ax := absf(input_vec.x)
	var ay := absf(input_vec.y)
	# Apply clean directional hysteresis on diagonals so facing never flickers when turning
	var horiz_bias := 1.18 if facing in ["up", "down"] else 0.85
	if ax > ay * horiz_bias:
		facing = "right" if input_vec.x > 0.0 else "left"
	elif ay > 0.001:
		facing = "down" if input_vec.y > 0.0 else "up"


func _play_locomotion_anim(moving: bool, speed_scale_val: float = 1.0) -> void:
	if not _sprite or not _sprite.sprite_frames:
		return
	if is_carrying:
		var carry_state := "carry_walk" if moving else "carry_idle"
		var anim_c := CharacterLibrary.resolve_animation(char_id, carry_state, facing)
		if not moving and String(anim_c).begins_with("carry_walk"):
			# PAM-MC-FEMALE lacks dedicated carry_idle; hold carry_walk frame 0 calmly with crate in hands
			if _sprite.animation != anim_c or _sprite.is_playing():
				_sprite.animation = anim_c
				_sprite.frame = 0
				_sprite.pause()
				_sprite.speed_scale = 1.0
				_apply_sprite_metrics(String(anim_c))
			_update_foot_shadow_stride(false)
			return
		_play_sprite_anim(anim_c, speed_scale_val if moving else 1.0, moving)
		_update_foot_shadow_stride(moving)
		return

	var state_name := "walk" if moving else "idle"
	var target_anim := CharacterLibrary.resolve_animation(char_id, state_name, facing)
	_play_sprite_anim(target_anim, speed_scale_val if moving else 1.0, moving)
	_update_foot_shadow_stride(moving)


func _play_sprite_anim(anim_name: StringName, speed_scale_val: float = 1.0, preserve_walk_phase: bool = false) -> void:
	if anim_name == &"" or not _sprite or not _sprite.sprite_frames:
		return
	var prev_anim := String(_sprite.animation)
	var next_anim := String(anim_name)
	var prev_frame := _sprite.frame
	var prev_prog := _sprite.frame_progress
	_sprite.speed_scale = speed_scale_val
	if _sprite.animation != anim_name or not _sprite.is_playing():
		var same_walk_family := preserve_walk_phase and (
			(prev_anim.begins_with("walk_") and next_anim.begins_with("walk_")) or
			(prev_anim.begins_with("carry_walk_") and next_anim.begins_with("carry_walk_"))
		)
		_sprite.play(anim_name)
		if same_walk_family:
			var fcnt := _sprite.sprite_frames.get_frame_count(anim_name)
			if fcnt > 0:
				_sprite.set_frame_and_progress(prev_frame % fcnt, prev_prog)
		else:
			# Cleanly start fresh idle on calm neutral frame 0 or fresh walk on contact step frame 0
			_sprite.set_frame_and_progress(0, 0.0)
	_apply_sprite_metrics(next_anim)


func _update_foot_shadow_stride(moving: bool) -> void:
	if not _shadow:
		return
	if not moving or not _sprite:
		_shadow.scale = Vector2.ONE
		return
	# Subtle grounded shadow breathing synced with wide-stride (0,4) vs passing (2,6) frames
	var f := _sprite.frame % 4
	var sx := 1.03 if f == 0 else (0.95 if f == 2 else 1.0)
	_shadow.scale = Vector2(sx, 1.0)


func _apply_sprite_metrics(anim_name: String) -> void:
	if not _sprite:
		return
	_sprite.offset = CharacterLibrary.get_foot_offset(char_id, anim_name)
	var sc := CharacterLibrary.get_total_sprite_scale(char_id, anim_name)
	_sprite.scale = Vector2(sc, sc)


func perform_action(action_name: String, target_pos: Variant = null, on_contact: Callable = Callable()) -> void:
	if target_pos is Vector2:
		face_toward(target_pos as Vector2)

	is_acting = true
	_current_action = action_name
	_contact_cb = on_contact
	_contact_fired = false
	_action_safety_timer = 1.4

	var anim_name := CharacterLibrary.resolve_animation(char_id, action_name, facing)
	if anim_name == &"" or not _sprite or not _sprite.sprite_frames or not _sprite.sprite_frames.has_animation(anim_name):
		_fire_contact_once()
		_finish_current_action()
		return

	var base_fn := CharacterLibrary.strip_dir_suffix(String(anim_name))
	_contact_frames = CharacterLibrary.get_contact_event_frames(char_id, base_fn)
	var frame_cnt := _sprite.sprite_frames.get_frame_count(anim_name)
	if _contact_frames.is_empty():
		_contact_frames = [maxi(0, frame_cnt / 2)]

	# Non-looping action playback
	_sprite.speed_scale = 1.0
	_sprite.sprite_frames.set_animation_loop(anim_name, false)
	_apply_sprite_metrics(String(anim_name))
	_sprite.frame = 0
	_sprite.play(anim_name)

	# Handle single-frame or 0-index immediate contact
	if 0 in _contact_frames:
		_fire_contact_once()


func perform_action_pulse(action_name: String = "hoe") -> void:
	perform_action(action_name)


func _on_sprite_frame_changed() -> void:
	if not is_acting or _contact_fired:
		return
	if _sprite.frame in _contact_frames:
		_fire_contact_once()


func _fire_contact_once() -> void:
	if _contact_fired:
		return
	_contact_fired = true
	if _contact_cb.is_valid():
		_contact_cb.call()
	action_contact.emit(_current_action)


func _on_sprite_animation_finished() -> void:
	if is_acting:
		if not _contact_fired:
			_fire_contact_once()
		_finish_current_action()


func _finish_current_action() -> void:
	var finished_act := _current_action
	is_acting = false
	_current_action = ""
	_contact_cb = Callable()
	_contact_frames.clear()
	_play_locomotion_anim(false)
	action_completed.emit(finished_act)
