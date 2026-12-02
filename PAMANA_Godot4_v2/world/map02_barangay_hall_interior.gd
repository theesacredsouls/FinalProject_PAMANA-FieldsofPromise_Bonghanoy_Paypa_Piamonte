@tool
extends Node2D
## PAMANA MAP 02: Barangay Hall Interior (576x384 px, Category 14 Full Layout)
## Connects cleanly back to MAP 02 Barangay Village (`map02_barangay`, spawn `"from_barangay_hall"`).

const TEX_HALL_FULL := preload("res://art/map02/14_barangay_interior/barangay_hall_interior_full.png")

@export_tool_button("Rebuild / Reset Layout from Code", "Reload") var _refresh_preview_action: Callable = _rebuild_from_editor

@onready var world_modulate: CanvasModulate = $WorldModulate
@onready var exit_area: Area2D = $ExitDoorArea
@onready var exit_hint: Label = $ExitDoorArea/ExitHint
@onready var player: MapExplorerPlayer = $MapExplorerPlayer
@onready var ui_layer: CanvasLayer = $UI

var _hud: Map01AHud
var _dialogue: PamanaDialogueBox
var _desk_beacon: AnimatedSprite2D
var _portal_cooldown: float = 0.50
var _hall_sunbeams: Array[Polygon2D] = []
var _hall_lamps: Array[Sprite2D] = []
var _last_lamp_alpha: float = -1.0


func _ready() -> void:
	if not has_node("InteriorDepthProps"):
		_build_y_sorted_depth_occluders()
	elif not has_node("InteriorLightingAtmosphere"):
		_build_lighting_atmosphere()
	else:
		_bind_lighting_atmosphere()
	if Engine.is_editor_hint():
		return
	WorldRouter.current_area_id = "map02_barangay_interior"

	if player and player.cam:
		player.cam.limit_left = -60
		player.cam.limit_top = -40
		player.cam.limit_right = 636
		player.cam.limit_bottom = 424
		player.global_position = Vector2(288, 314)
		player.facing = "up"

	_hud = Map01AHud.new()
	_hud.setup(_sleep_disabled_notice)
	ui_layer.add_child(_hud)

	_dialogue = PamanaDialogueBox.new()
	ui_layer.add_child(_dialogue)

	if not InventoryManager.evidence.has("ev_barangay_land_records"):
		_desk_beacon = PamanaVFXSpawner.create_world_beacon("inspect", Vector2(400, 96))
		add_child(_desk_beacon)

	if exit_area:
		exit_area.body_entered.connect(_on_exit_entered)
	if exit_hint:
		exit_hint.modulate.a = 0.0

	_hud.show_toast("Barangay Hall Interior | [E] Inspect Captain's Desk, Archives, Council Table or Exit")


func _rebuild_from_editor() -> void:
	_build_y_sorted_depth_occluders()
	if Engine.is_editor_hint() and get_tree() and get_tree().edited_scene_root:
		var root_owner := get_tree().edited_scene_root
		for folder_name: String in ["InteriorDepthProps", "InteriorLightingAtmosphere"]:
			var folder := get_node_or_null(folder_name)
			if folder:
				folder.owner = root_owner
				for ch: Node in folder.get_children():
					ch.owner = root_owner


func _build_y_sorted_depth_occluders() -> void:
	## Creates pixel-aligned 2.5D Y-sorted foreground slabs from InteriorBase so the
	## player cleanly passes behind table tops, reception counters, and bench rails.
	for ch: Node in get_children():
		if ch.name == "InteriorDepthProps":
			remove_child(ch)
			ch.queue_free()
	var depth_root := Node2D.new()
	depth_root.name = "InteriorDepthProps"
	depth_root.y_sort_enabled = true
	add_child(depth_root)

	var slabs: Array[Dictionary] = [
		{"name": "CaptainDeskSlab",      "rect": Rect2(352, 132, 96, 38),  "baseline_y": 170.0},
		{"name": "MeetingTableSlab",     "rect": Rect2(115, 190, 118, 22), "baseline_y": 212.0},
		{"name": "ReceptionCounterSlab", "rect": Rect2(84, 272, 134, 34),  "baseline_y": 306.0},
		{"name": "Bench1SeatSlab",       "rect": Rect2(354, 232, 98, 28),  "baseline_y": 260.0},
		{"name": "Bench2SeatSlab",       "rect": Rect2(354, 284, 96, 24),  "baseline_y": 308.0},
	]
	for spec: Dictionary in slabs:
		var r: Rect2 = spec["rect"] as Rect2
		var baseline_y := float(spec["baseline_y"])
		var sp := Sprite2D.new()
		sp.name = str(spec["name"])
		sp.texture = TEX_HALL_FULL
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.region_enabled = true
		sp.region_rect = r
		sp.position = Vector2(r.position.x + r.size.x * 0.5, baseline_y)
		sp.offset = Vector2(0.0, -(baseline_y - (r.position.y + r.size.y * 0.5)))
		depth_root.add_child(sp)
	_build_lighting_atmosphere()


func _make_hall_lamp_tex() -> ImageTexture:
	var sz := 64
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz) * 0.5
	for y in range(sz):
		for x in range(sz):
			var d := Vector2(float(x) + 0.5 - half, float(y) + 0.5 - half).length() / half
			var a := clampf(1.0 - d, 0.0, 1.0)
			a = a * a * 0.65
			img.set_pixel(x, y, Color(1.0, 0.87, 0.54, a))
	return ImageTexture.create_from_image(img)


func _build_lighting_atmosphere() -> void:
	for ch: Node in get_children():
		if ch.name == "InteriorLightingAtmosphere":
			remove_child(ch)
			ch.queue_free()
	_hall_sunbeams.clear()
	_hall_lamps.clear()
	_last_lamp_alpha = -1.0

	var root_atmo := Node2D.new()
	root_atmo.name = "InteriorLightingAtmosphere"
	add_child(root_atmo)

	var sun_mat := CanvasItemMaterial.new()
	sun_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var win_x_starts: Array[float] = [152.0, 218.0, 266.0]
	for i in range(win_x_starts.size()):
		var wx := win_x_starts[i]
		var poly := Polygon2D.new()
		poly.name = "HallSunbeam_%d" % i
		poly.z_index = 15
		poly.material = sun_mat
		poly.polygon = PackedVector2Array([
			Vector2(wx, 56.0), Vector2(wx + 24.0, 56.0),
			Vector2(wx + 52.0, 146.0), Vector2(wx + 12.0, 146.0),
		])
		poly.color = Color(1.0, 0.94, 0.72, 0.11)
		root_atmo.add_child(poly)
		_hall_sunbeams.append(poly)

	var lamp_mat := CanvasItemMaterial.new()
	lamp_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	lamp_mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var lamp_tex := _make_hall_lamp_tex()
	var lamp_pts: Array[Vector2] = [Vector2(400, 138), Vector2(176, 178), Vector2(150, 266)]
	for j in range(lamp_pts.size()):
		var sp := Sprite2D.new()
		sp.name = "HallLampPool_%d" % j
		sp.z_index = 16
		sp.material = lamp_mat
		sp.texture = lamp_tex
		sp.position = lamp_pts[j]
		sp.scale = Vector2(2.0, 2.0)
		sp.modulate = Color(1.0, 0.85, 0.50, 0.0)
		sp.visible = false
		root_atmo.add_child(sp)
		_hall_lamps.append(sp)
	_update_hall_atmosphere()


func _bind_lighting_atmosphere() -> void:
	_hall_sunbeams.clear()
	_hall_lamps.clear()
	_last_lamp_alpha = -1.0
	var root_atmo := get_node_or_null("InteriorLightingAtmosphere")
	if root_atmo == null:
		return
	for ch: Node in root_atmo.get_children():
		if ch is Polygon2D:
			_hall_sunbeams.append(ch as Polygon2D)
		elif ch is Sprite2D:
			_hall_lamps.append(ch as Sprite2D)
	_update_hall_atmosphere()


func _update_hall_atmosphere() -> void:
	var lamp_int := TimeManager.get_lamp_intensity() if TimeManager else 0.0
	var target_lamp_a := 0.14 + lamp_int * 0.42
	if absf(target_lamp_a - _last_lamp_alpha) < 0.015:
		return
	_last_lamp_alpha = target_lamp_a
	var beam_a := clampf(1.0 - lamp_int * 1.1, 0.0, 1.0) * 0.11
	for b: Polygon2D in _hall_sunbeams:
		if is_instance_valid(b):
			b.color.a = beam_a
			b.visible = beam_a > 0.008
	for l: Sprite2D in _hall_lamps:
		if is_instance_valid(l):
			l.modulate.a = target_lamp_a
			l.visible = target_lamp_a > 0.02


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if _portal_cooldown > 0.0:
		_portal_cooldown -= delta
	if world_modulate:
		world_modulate.color = TimeManager.get_ambient_tint()
	_update_hall_atmosphere()
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map02_barangay_interior", player, _hud, _dialogue)
	var blocked := (_dialogue != null and _dialogue.is_dialogue_active()) or (_hud != null and _hud.is_modal_open()) or TimeManager.is_paused()
	if player:
		player.set_physics_process(not blocked)
		if blocked:
			player.velocity = Vector2.ZERO
		if coord:
			coord.step_frame(delta, blocked)
		if exit_hint and exit_area:
			var target_a := 1.0 if player.global_position.distance_to(exit_area.global_position) <= 32.0 else 0.0
			exit_hint.modulate.a = move_toward(exit_hint.modulate.a, target_a, delta * 9.0)


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if (_dialogue and _dialogue.is_dialogue_active()) or (_hud and _hud.is_modal_open()):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var coord := NpcSceneCoordinator.ensure_for_world(self, "map02_barangay_interior", player, _hud, _dialogue)
		if coord and coord.handle_shortcut_key(event):
			return
		if event.keycode in [KEY_E, KEY_SPACE]:
			_handle_interact()


func _handle_interact() -> void:
	if not player:
		return
	var ppos := player.global_position
	# 1. Exit Door -> Back to MAP 02 Village
	if ppos.distance_to(Vector2(288, 352)) <= 52.0:
		WorldRouter.travel_to("map02_barangay", "from_barangay_hall")
		return
	# 2. Barangay Captain's Desk (Land Survey Records)
	if ppos.distance_to(Vector2(400, 186)) <= 68.0:
		_inspect_captain_desk()
		return
	# 2.5 Kapitana Teresa Ramos
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map02_barangay_interior", player, _hud, _dialogue)
	if coord and coord.try_interact_nearest(56.0):
		return
	# 3. Public Records Archives
	if ppos.distance_to(Vector2(210, 146)) <= 96.0:
		_dialogue.start_dialogue([
			{"speaker": "Barangay Public Archives", "text": "Bound land ledgers from 1968 onward sit beside stamped deed folders — Elias checked out the river-boundary plat map three nights ago."},
		])
		return
	# 4. Meeting Table
	if ppos.distance_to(Vector2(196, 224)) <= 76.0:
		_dialogue.start_dialogue([
			{"speaker": "Barangay Council Table", "text": "Council meeting minutes show residents split over NewDawn's proposed perimeter survey near the riverside rice paddies."},
		])
		return
	# 5. Reception Counter
	if ppos.distance_to(Vector2(186, 286)) <= 68.0:
		_dialogue.start_dialogue([
			{"speaker": "Barangay Reception", "text": "Village Directory: Aling Rosa's house stands just inside the western gate, Mercado Market is south of the plaza, and Pandayan is east."},
		])


func _inspect_captain_desk() -> void:
	InventoryManager.log_evidence(
		"ev_barangay_land_records",
		"Barangay Boundary Blueprint",
		"Captain's desk holds a stamped barangay plat showing NewDawn's stake markers shifted west into ancestral farmland."
	)
	if _desk_beacon:
		_desk_beacon.visible = false
	PamanaVFXSpawner.spawn_floating_text(self, Vector2(400, 118), "Evidence Logged!", Color("#ffe27a"))
	_dialogue.start_dialogue([
		{"speaker": "Barangay Captain's Desk", "text": "Under the seal sits a blue-inked boundary blueprint beside Elias's handwritten margin note."},
		{"speaker": "Land Survey Note", "text": "\"The riverside bamboo marker was moved forty meters west on NewDawn's revised filing — the original barangay deed proves it.\""},
	])


func _sleep_disabled_notice() -> void:
	_hud.show_toast("Return to Elias's Farmhouse on MAP 01A to sleep until morning.")


func _on_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	WorldRouter.travel_to("map02_barangay", "from_barangay_hall")
