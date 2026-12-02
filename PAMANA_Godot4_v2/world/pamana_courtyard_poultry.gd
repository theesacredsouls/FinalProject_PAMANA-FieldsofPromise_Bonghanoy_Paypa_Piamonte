@tool
extends Node2D
class_name PamanaCourtyardPoultry
## PAMANA MAP 01A: Animated Courtyard Chickens & Rooster (Category 12)
## Wanders gently across Landmark 4 Main Courtyard (`x: 310..550, y: 375..470`).

const BASE := "res://art/map01a/12_animals/"

@export_tool_button("Rebuild / Reset Poultry from Code", "Reload") var _refresh_preview_action: Callable = _rebuild_from_editor

var _actors: Array[Dictionary] = []


func _ready() -> void:
	if has_node("Bird_Hen"):
		_bind_existing_poultry()
		return
	_rebuild_poultry()


func _rebuild_from_editor() -> void:
	_rebuild_poultry()
	if Engine.is_editor_hint() and get_tree() and get_tree().edited_scene_root:
		var root_owner := get_tree().edited_scene_root
		for ch: Node in get_children():
			ch.owner = root_owner
			for sub: Node in ch.get_children():
				sub.owner = root_owner


func _bind_existing_poultry() -> void:
	_actors.clear()
	for i in range(get_child_count()):
		var holder := get_child(i) as Node2D
		if not holder or not holder.name.begins_with("Bird_"):
			continue
		var anim: AnimatedSprite2D = null
		for sub: Node in holder.get_children():
			if sub is AnimatedSprite2D:
				anim = sub as AnimatedSprite2D
				break
		if anim:
			if not anim.is_playing():
				anim.play("idle")
			_actors.append({
				"node": holder,
				"anim": anim,
				"label": holder.name.trim_prefix("Bird_"),
				"home": holder.position,
				"target": holder.position,
				"state": "idle",
				"timer": 1.2 + float(i) * 0.7,
			})


func _rebuild_poultry() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_actors.clear()
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var specs: Array[Dictionary] = [
		{"id": "chicken_white", "name": "Hen",     "pos": Vector2(368, 422), "home": Vector2(380, 426), "scale": 0.50, "y_off": -7.0, "shad": 5.5},
		{"id": "chicken_brown", "name": "Inahin",  "pos": Vector2(416, 444), "home": Vector2(420, 440), "scale": 0.48, "y_off": -6.5, "shad": 5.5},
		{"id": "rooster",       "name": "Tandang", "pos": Vector2(494, 412), "home": Vector2(490, 416), "scale": 0.54, "y_off": -7.5, "shad": 6.0},
		{"id": "chick",         "name": "Sisiw",   "pos": Vector2(394, 434), "home": Vector2(400, 434), "scale": 0.34, "y_off": -5.0, "shad": 4.0},
	]
	for i in range(specs.size()):
		var sp_spec: Dictionary = specs[i]
		var bird_id: String = str(sp_spec["id"])
		var holder := Node2D.new()
		holder.name = "Bird_" + str(sp_spec["name"])
		holder.position = sp_spec["pos"] as Vector2
		add_child(holder)

		var sr: float = float(sp_spec["shad"])
		var shadow := Polygon2D.new()
		shadow.name = "Shadow"
		shadow.color = Color(0.06, 0.08, 0.04, 0.30)
		shadow.polygon = PackedVector2Array([-sr, 1.0, 0.0, -1.5, sr, 1.0, 0.0, 2.5])
		holder.add_child(shadow)

		var sc: float = float(sp_spec["scale"])
		var anim := AnimatedSprite2D.new()
		anim.name = "Sprite"
		anim.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		anim.sprite_frames = _build_frames(bird_id)
		anim.position = Vector2(0.0, float(sp_spec["y_off"]))
		anim.scale = Vector2(sc, sc)
		anim.play("idle")
		holder.add_child(anim)

		_actors.append({
			"node": holder,
			"anim": anim,
			"label": str(sp_spec["name"]),
			"home": sp_spec["home"] as Vector2,
			"target": sp_spec["pos"] as Vector2,
			"state": "idle",
			"timer": 1.2 + float(i) * 0.7,
		})


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for actor: Dictionary in _actors:
		var holder := actor["node"] as Node2D
		var anim := actor["anim"] as AnimatedSprite2D
		var timer := float(actor["timer"]) - delta
		actor["timer"] = timer
		var state: String = str(actor["state"])

		if state == "walk":
			var target: Vector2 = actor["target"] as Vector2
			var diff := target - holder.position
			if diff.length() <= 3.0 or timer <= 0.0:
				actor["state"] = "peck" if randi() % 2 == 0 else "idle"
				actor["timer"] = randf_range(1.4, 3.0)
				anim.play(str(actor["state"]))
			else:
				var dir := diff.normalized()
				holder.position += dir * 24.0 * delta
				if absf(dir.x) > 0.1:
					anim.flip_h = dir.x > 0.0
				if anim.animation != "walk":
					anim.play("walk")
		elif timer <= 0.0:
			var roll := randf()
			if roll < 0.45:
				var home: Vector2 = actor["home"] as Vector2
				actor["target"] = Vector2(
					clampf(home.x + randf_range(-44.0, 44.0), 316.0, 560.0),
					clampf(home.y + randf_range(-24.0, 24.0), 372.0, 474.0)
				)
				actor["state"] = "walk"
				actor["timer"] = randf_range(1.6, 3.2)
				anim.play("walk")
			elif roll < 0.80:
				actor["state"] = "peck"
				actor["timer"] = randf_range(1.2, 2.2)
				anim.play("peck")
			else:
				actor["state"] = "rest"
				actor["timer"] = randf_range(2.0, 3.5)
				anim.play("rest")


func pet_nearest(player_pos: Vector2, radius: float = 42.0) -> String:
	for actor: Dictionary in _actors:
		var holder := actor["node"] as Node2D
		if holder.global_position.distance_to(player_pos) <= radius:
			var anim := actor["anim"] as AnimatedSprite2D
			anim.play("peck")
			actor["state"] = "peck"
			actor["timer"] = 1.6
			PamanaVFXSpawner.spawn_floating_text(get_parent(), holder.global_position + Vector2(0, -14), "*Cluck!*", Color("#ffe27a"))
			return str(actor["label"])
	return ""


func _build_frames(bird_id: String) -> SpriteFrames:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	_add_anim(sf, "idle", bird_id, "idle", 3, 2.5, true)
	_add_anim(sf, "walk", bird_id, "walk", 4, 8.0, true)
	_add_anim(sf, "peck", bird_id, "peck", 3, 6.0, true)
	_add_anim(sf, "rest", bird_id, "rest", 3, 2.0, true)
	return sf


func _add_anim(sf: SpriteFrames, anim_name: String, bird_id: String, prefix: String, count: int, fps: float, loop: bool) -> void:
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, loop)
	for i in range(count):
		var path := "%s%s_%s_%d.png" % [BASE, bird_id, prefix, i]
		if ResourceLoader.exists(path):
			var tex := load(path) as Texture2D
			if tex:
				sf.add_frame(anim_name, tex)
