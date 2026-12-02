extends Node2D
class_name PamanaVFXSpawner
## PAMANA Map 01A: Animated Category 14 VFX & World Beacon Spawner

const VFX_BASE := "res://art/map01a/14_vfx/"


static func spawn_till_burst(parent: Node, world_pos: Vector2) -> void:
	_play_seq(parent, world_pos, "till", 6, 14.0, 0.85)


static func spawn_water_drops(parent: Node, world_pos: Vector2) -> void:
	_play_seq(parent, world_pos + Vector2(0, -6), "water_drop", 6, 14.0, 0.85)
	_play_seq(parent, world_pos + Vector2(0, 2), "water_splash", 6, 14.0, 0.72)


static func spawn_water_splash(parent: Node, world_pos: Vector2) -> void:
	_play_seq(parent, world_pos, "water_splash", 6, 13.0, 1.05)


static func spawn_seed_pop(parent: Node, world_pos: Vector2) -> void:
	_play_seq(parent, world_pos, "seed_pop", 6, 13.0, 0.80)


static func spawn_harvest_sparkle(parent: Node, world_pos: Vector2) -> void:
	_play_seq(parent, world_pos, "harvest_leaves", 6, 13.0, 0.90)
	_play_seq(parent, world_pos + Vector2(0, -6), "sparkle_burst", 6, 14.0, 0.80)


static func spawn_repair_sparks(parent: Node, world_pos: Vector2) -> void:
	_play_seq(parent, world_pos, "repair_hammer", 6, 12.0, 0.95)
	_play_seq(parent, world_pos, "sparkle_ring", 6, 14.0, 0.85)


static func spawn_quest_complete(parent: Node, world_pos: Vector2) -> void:
	_play_seq(parent, world_pos + Vector2(0, -18), "quest_complete", 6, 10.0, 1.15)


static func create_world_beacon(kind: String, pos: Vector2) -> AnimatedSprite2D:
	var count := 5 if (kind == "inspect" or kind == "talk") else 6
	var sf := _build_frames(kind, count, 7.0, true)
	var anim := AnimatedSprite2D.new()
	anim.name = "Beacon_" + kind
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.sprite_frames = sf
	anim.position = pos
	anim.scale = Vector2(0.55, 0.55)
	anim.z_index = 20
	anim.play("play")
	return anim


static func spawn_floating_text(parent: Node, world_pos: Vector2, text: String, color: Color = Color("#F5EBD0")) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.global_position = world_pos + Vector2(-32, -16)
	lbl.z_index = 50
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color("#1D3B2F"))
	lbl.add_theme_constant_override("outline_size", 3)
	parent.add_child(lbl)

	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 20.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.85).set_delay(0.25)
	tw.chain().tween_callback(lbl.queue_free)


static func _play_seq(parent: Node, world_pos: Vector2, seq_name: String, count: int, fps: float, scale_f: float) -> void:
	var sf := _build_frames(seq_name, count, fps, false)
	if not sf:
		return
	var anim := AnimatedSprite2D.new()
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	anim.global_position = world_pos
	anim.scale = Vector2(scale_f, scale_f)
	anim.z_index = 30
	anim.sprite_frames = sf
	parent.add_child(anim)
	anim.play("play")
	anim.animation_finished.connect(anim.queue_free)


static func _build_frames(seq_name: String, count: int, fps: float, loop: bool) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	sf.add_animation(&"play")
	sf.set_animation_speed(&"play", fps)
	sf.set_animation_loop(&"play", loop)
	var added := 0
	for i in range(count):
		var path := "%s%s_%d.png" % [VFX_BASE, seq_name, i]
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex:
				sf.add_frame(&"play", tex)
				added += 1
	return sf if added > 0 else null
