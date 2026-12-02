extends Node2D
## PAMANA MAP 03: Riverside & Forest Controller (1536x1024)
## Main Quest 3 ("Whispers Along the River") Survey Investigation & MAP 02 <-> MAP 03 seamless travel.

const INTERACT_RADIUS := 78.0

@onready var world_modulate: CanvasModulate = $WorldModulate
@onready var player: MapExplorerPlayer = $MapExplorerPlayer
@onready var visual_props: Map03VisualProps = $VisualProps
@onready var ui_layer: CanvasLayer = $UI
@onready var west_exit: Area2D = $WestExitArea
@onready var west_label: Label = $WestExitArea/WestLabel
@onready var ne_exit: Area2D = $NortheastExitArea
@onready var ne_label: Label = $NortheastExitArea/NELabel

var _hud: Map01AHud
var _dialogue: PamanaDialogueBox
var _marker_beacons: Array[AnimatedSprite2D] = []
var _overview_zoom: bool = false
var _portal_cooldown: float = 0.55

const SURVEY_POINTS: Array[Dictionary] = [
	{
		"num": 1,
		"ev_id": "ev_survey_marker_1",
		"ev_title": "Riverside Survey Marker (Δ-01)",
		"ev_summary": "A concrete NewDawn geodesic monument driven into the southwestern riverside clearing overlooking the village creek.",
		"pos": Vector2(372, 836),
		"speaker": "Survey Landmark 1 — Riverside Marker (MQ3)",
		"lines": [
			"A fresh concrete boundary monument bears a crimson Δ survey stamp beside a red-and-white sighting pole.",
			"Its compass bearing points straight northeast across the Wooden Bridge — cutting right into ancestral river farmland."
		]
	},
	{
		"num": 2,
		"ev_id": "ev_survey_marker_2",
		"ev_title": "Forest Trail Survey Marker (Δ-02)",
		"ev_summary": "Second concrete marker hidden past the northwestern bamboo grove along the upper river bend.",
		"pos": Vector2(575, 162),
		"speaker": "Survey Landmark 2 — Forest Trail Marker (MQ3)",
		"lines": [
			"Crushed ferns surround this second stone plinth tucked beside the bamboo grove along the upper trail.",
			"Someone logged elevations along the riverbank watershed here before villagers even knew land re-zoning was filed."
		]
	},
	{
		"num": 3,
		"ev_id": "ev_survey_marker_3",
		"ev_title": "Distant Survey Marker (Δ-03)",
		"ev_summary": "Third eastern survey stake marking the NewDawn Development Site perimeter approach toward MAP 04.",
		"pos": Vector2(1224, 434),
		"speaker": "Survey Landmark 3 — Distant Survey Marker (MQ3)",
		"lines": [
			"Deep in the eastern clearing stands the third survey stake facing the public forest trail toward NewDawn's clearing.",
			"All three Δ markers form a single corridor enclosing the river crossing and Barangay Masigla's irrigation headwaters."
		]
	},
]


func _ready() -> void:
	WorldRouter.current_area_id = "map03_riverside"
	_apply_spawn()

	if player and player.cam:
		player.cam.limit_left = 12
		player.cam.limit_top = 12
		player.cam.limit_right = 1524
		player.cam.limit_bottom = 1012

	_hud = Map01AHud.new()
	_hud.setup(_sleep_overnight)
	ui_layer.add_child(_hud)

	_dialogue = PamanaDialogueBox.new()
	ui_layer.add_child(_dialogue)

	for sp_info: Dictionary in SURVEY_POINTS:
		var num := int(sp_info["num"])
		var ev_id := str(sp_info["ev_id"])
		var pos := sp_info["pos"] as Vector2
		var already := InventoryManager.evidence.has(ev_id)
		if visual_props:
			visual_props.set_marker_inspected(num, already)
		var beacon := PamanaVFXSpawner.create_world_beacon("inspect", pos + Vector2(0, -48))
		beacon.visible = not already
		add_child(beacon)
		_marker_beacons.append(beacon)

	for lbl: Label in [west_label, ne_label]:
		if lbl:
			lbl.modulate.a = 0.0
	if west_exit:
		west_exit.body_entered.connect(_on_west_exit_entered)
	if ne_exit:
		ne_exit.body_entered.connect(_on_ne_exit_entered)

	_hud.show_toast("MAP 03 — Riverside & Forest | [WASD] Explore | [E] Inspect Survey Markers | [Z] Full-Map View")


func _apply_spawn() -> void:
	if not player:
		return
	var tag := WorldRouter.pending_spawn_tag
	if tag == "from_newdawn":
		player.global_position = Vector2(1266, 108)
		player.facing = "down"
	else:
		player.global_position = Vector2(105, 594)
		player.facing = "right"
	WorldRouter.pending_spawn_tag = "default"


func _process(delta: float) -> void:
	if _portal_cooldown > 0.0:
		_portal_cooldown -= delta
	if world_modulate:
		world_modulate.color = TimeManager.get_ambient_tint()
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map03_riverside", player, _hud, _dialogue)
	var blocked := (_dialogue != null and _dialogue.is_dialogue_active()) or (_hud != null and _hud.is_modal_open()) or TimeManager.is_paused()
	if player:
		player.set_physics_process(not blocked)
		if blocked:
			player.velocity = Vector2.ZERO
		if coord:
			coord.step_frame(delta, blocked)
		_update_proximity_prompts(delta)


func _update_proximity_prompts(delta: float) -> void:
	var ppos := player.global_position
	for pair: Array in [[west_label, west_exit], [ne_label, ne_exit]]:
		var lbl := pair[0] as Label
		var area := pair[1] as Area2D
		if lbl and area:
			var target_a := 1.0 if ppos.distance_to(area.global_position) <= 95.0 else 0.0
			lbl.modulate.a = move_toward(lbl.modulate.a, target_a, delta * 9.0)


func _unhandled_input(event: InputEvent) -> void:
	if CinematicCoordinator.is_active() or (_dialogue and _dialogue.is_dialogue_active()) or (_hud and _hud.is_modal_open()):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var coord := NpcSceneCoordinator.ensure_for_world(self, "map03_riverside", player, _hud, _dialogue)
		if coord and coord.handle_shortcut_key(event):
			return
		match event.keycode:
			KEY_1: InventoryManager.select_slot(0)
			KEY_2: InventoryManager.select_slot(1)
			KEY_3: InventoryManager.select_slot(2)
			KEY_4: InventoryManager.select_slot(3)
			KEY_5: InventoryManager.select_slot(4)
			KEY_6: InventoryManager.select_slot(5)
			KEY_N: _hud.open_sleep_modal()
			KEY_Z:
				_overview_zoom = not _overview_zoom
				if player and player.cam:
					player.cam.zoom = Vector2(0.42, 0.42) if _overview_zoom else Vector2.ONE
				_hud.show_toast("Overview Zoom: FULL MAP 03" if _overview_zoom else "Camera Zoom: Forest Close-Up")
			KEY_E, KEY_SPACE:
				_handle_interact()


func _handle_interact() -> void:
	if not player:
		return
	var ppos := player.global_position

	# 1. Inspect the 3 MQ3 Survey Landmarks
	for i in range(SURVEY_POINTS.size()):
		var pt: Dictionary = SURVEY_POINTS[i]
		var target := pt["pos"] as Vector2
		if ppos.distance_to(target) <= INTERACT_RADIUS:
			_inspect_survey_marker(i, pt)
			return

	# 1.5 Active Exclusive Guide (Maya or Miko MQ3 Waypoint Tour)
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map03_riverside", player, _hud, _dialogue)
	if coord and coord.try_interact_nearest(62.0):
		return

	# 2. Environmental Landmarks (Wooden Bridge & Riverside Clearing)
	if ppos.distance_to(Vector2(640, 608)) <= 92.0:
		_dialogue.start_dialogue([
			{"speaker": "Wooden Bridge (Landmark 2)", "text": "Sturdy timber planks cross the cool turquoise rapids connecting Barangay Masigla to the eastern forest trails."},
		])
		return
	if ppos.distance_to(Vector2(305, 725)) <= 105.0:
		_dialogue.start_dialogue([
			{"speaker": "Riverside Clearing (Landmark 3)", "text": "Sunlight filters into this quiet grassy clearing beside the water — villagers once paused here on market mornings."},
		])
		return


func _inspect_survey_marker(idx: int, pt: Dictionary) -> void:
	var num := int(pt["num"])
	var ev_id := str(pt["ev_id"])
	var pos := pt["pos"] as Vector2
	var was_new := not InventoryManager.evidence.has(ev_id)
	InventoryManager.log_evidence(ev_id, str(pt["ev_title"]), str(pt["ev_summary"]))
	if visual_props:
		visual_props.set_marker_inspected(num, true)
	if idx >= 0 and idx < _marker_beacons.size() and _marker_beacons[idx]:
		_marker_beacons[idx].visible = false
	if was_new:
		PamanaVFXSpawner.spawn_floating_text(self, pos + Vector2(0, -44), "Survey Marker %d Logged!" % num, Color("#ffe27a"))

	var lines: Array[Dictionary] = []
	for line_txt: String in pt["lines"]:
		lines.append({"speaker": str(pt["speaker"]), "text": line_txt})
	if _count_logged_markers() == 3:
		lines.append({
			"speaker": "MQ3 Summary — Whispers Along the River",
			"text": "All 3 NewDawn survey markers documented! Together they prove NewDawn's boundary line cuts directly across the barangay watershed toward the northeast forest trail.",
		})
	_dialogue.start_dialogue(lines)


func _count_logged_markers() -> int:
	var n := 0
	for pt: Dictionary in SURVEY_POINTS:
		if InventoryManager.evidence.has(str(pt["ev_id"])):
			n += 1
	return n


func _sleep_overnight() -> void:
	var grown := WorldRouter.advance_pending_plots_overnight(CropData.create_story_catalog())
	TimeManager.advance_to_morning()
	_hud.refresh()
	_hud.show_toast("Good morning, Day %d! %d watered crop(s) grew back at the farm." % [TimeManager.current_day, grown])


func _on_west_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	WorldRouter.travel_to("map02_barangay", "from_riverside")


func _on_ne_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	var gate := WorldRouter.can_access_area("map04_newdawn")
	if not bool(gate.get("allowed", false)):
		player.global_position.y += 18.0
		WorldRouter.travel_blocked.emit("map04_newdawn", str(gate.get("reason", "Let's finish the survey before heading farther.")))
		return
	WorldRouter.travel_to("map04_newdawn", "from_riverside")
