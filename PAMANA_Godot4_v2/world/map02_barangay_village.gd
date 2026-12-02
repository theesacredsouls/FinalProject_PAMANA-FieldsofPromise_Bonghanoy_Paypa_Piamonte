extends Node2D
## PAMANA MAP 02: Barangay Village Controller (1800x1440)
## Seamless travel between MAP 01A (`map01a_farm`) and Barangay Hall Interior (`map02_barangay_interior`).

const INTERACT_RADIUS := 82.0

@onready var world_modulate: CanvasModulate = $WorldModulate
@onready var player: MapExplorerPlayer = $MapExplorerPlayer
@onready var visual_props: Map02VisualProps = $VisualProps
@onready var ui_layer: CanvasLayer = $UI
@onready var door_area: Area2D = $DoorToBarangayHall
@onready var door_label: Label = $DoorToBarangayHall/DoorLabel
@onready var west_exit: Area2D = $WestExitArea
@onready var west_label: Label = $WestExitArea/WestLabel
@onready var east_exit: Area2D = $EastExitArea
@onready var east_label: Label = $EastExitArea/EastLabel
@onready var se_exit: Area2D = $SoutheastExitArea
@onready var se_label: Label = $SoutheastExitArea/SELabel

var _hud: Map01AHud
var _dialogue: PamanaDialogueBox
var _hall_beacon: AnimatedSprite2D
var _notice_beacon: AnimatedSprite2D
var _overview_zoom: bool = false
var _portal_cooldown: float = 0.55


func _ready() -> void:
	WorldRouter.current_area_id = "map02_barangay"
	_apply_spawn()

	if player and player.cam:
		player.cam.limit_left = -24
		player.cam.limit_top = -24
		player.cam.limit_right = 1824
		player.cam.limit_bottom = 1464

	_hud = Map01AHud.new()
	_hud.setup(_sleep_overnight)
	ui_layer.add_child(_hud)

	_dialogue = PamanaDialogueBox.new()
	ui_layer.add_child(_dialogue)

	_hall_beacon = PamanaVFXSpawner.create_world_beacon("excl", Vector2(903, 396))
	add_child(_hall_beacon)
	var has_poster := InventoryManager.evidence.has("ev_rally_poster")
	if visual_props:
		visual_props.set_noticeboard_inspected(has_poster)
	if not has_poster:
		_notice_beacon = PamanaVFXSpawner.create_world_beacon("inspect", Vector2(1056, 356))
		add_child(_notice_beacon)

	for lbl: Label in [door_label, west_label, east_label, se_label]:
		if lbl:
			lbl.modulate.a = 0.0
	if west_exit:
		west_exit.body_entered.connect(_on_west_exit_entered)
	if east_exit:
		east_exit.body_entered.connect(_on_east_exit_entered)
	if se_exit:
		se_exit.body_entered.connect(_on_se_exit_entered)

	_hud.show_toast("MAP 02 — Barangay Village | [WASD] Roam | [E] Inspect Landmarks & Hall | [Z] Full-Map View")


func _apply_spawn() -> void:
	if not player:
		return
	var tag := WorldRouter.pending_spawn_tag
	if tag == "from_barangay_hall":
		player.global_position = Vector2(903, 470)
		player.facing = "down"
	elif tag == "from_riverside":
		player.global_position = Vector2(1600, 1175)
		player.facing = "up"
	elif tag == "from_newdawn":
		player.global_position = Vector2(1675, 598)
		player.facing = "left"
	else:
		player.global_position = Vector2(115, 748)
		player.facing = "right"
	WorldRouter.pending_spawn_tag = "default"


func _process(delta: float) -> void:
	if _portal_cooldown > 0.0:
		_portal_cooldown -= delta
	if world_modulate:
		world_modulate.color = TimeManager.get_ambient_tint()
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map02_barangay", player, _hud, _dialogue)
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
	if door_label and door_area:
		var target_door := 1.0 if ppos.distance_to(door_area.global_position) <= 108.0 else 0.0
		door_label.modulate.a = move_toward(door_label.modulate.a, target_door, delta * 9.0)
	for pair: Array in [[west_label, west_exit], [east_label, east_exit], [se_label, se_exit]]:
		var lbl := pair[0] as Label
		var area := pair[1] as Area2D
		if lbl and area:
			var target_a := 1.0 if ppos.distance_to(area.global_position) <= 85.0 else 0.0
			lbl.modulate.a = move_toward(lbl.modulate.a, target_a, delta * 9.0)


func _unhandled_input(event: InputEvent) -> void:
	if CinematicCoordinator.is_active() or (_dialogue and _dialogue.is_dialogue_active()) or (_hud and _hud.is_modal_open()):
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var coord := NpcSceneCoordinator.ensure_for_world(self, "map02_barangay", player, _hud, _dialogue)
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
					player.cam.zoom = Vector2(0.28, 0.28) if _overview_zoom else Vector2.ONE
				_hud.show_toast("Overview Zoom: FULL MAP 02" if _overview_zoom else "Camera Zoom: Village Close-Up")
			KEY_E, KEY_SPACE:
				_handle_interact()


func _handle_interact() -> void:
	if not player:
		return
	var ppos := player.global_position

	# 1. Enter Barangay Hall Interior
	if ppos.distance_to(Vector2(903, 434)) <= INTERACT_RADIUS:
		WorldRouter.travel_to("map02_barangay_interior", "from_village")
		return

	# 2. Barangay Noticeboard (Torn Rally Poster Evidence)
	if ppos.distance_to(Vector2(1056, 412)) <= INTERACT_RADIUS:
		_inspect_noticeboard()
		return

	var coord := NpcSceneCoordinator.ensure_for_world(self, "map02_barangay", player, _hud, _dialogue)

	# 3. Mercado Market: Nestor (Seeds & Supplies)
	if ppos.distance_to(Vector2(542, 814)) <= INTERACT_RADIUS:
		if coord:
			coord.notify_external_npc_talk("nestor_mercado")
		if _hud and _hud.has_method("open_mercado"):
			_hud.open_mercado("buy")
		else:
			_interact_nestor()
		return

	# 4. Mercado Market: Nelson (Produce & General Goods)
	if ppos.distance_to(Vector2(664, 814)) <= INTERACT_RADIUS:
		if coord:
			coord.notify_external_npc_talk("nelson_mercado")
		if _hud and _hud.has_method("open_mercado"):
			_hud.open_mercado("sell")
		else:
			_interact_nelson()
		return

	# 4.5 Canonical Villagers & Active Exclusive Guide (Maya or Miko)
	if coord and coord.try_interact_nearest(56.0, ["nestor_mercado", "nelson_mercado"]):
		return

	# 5. Pandayan Blacksmith (Mang Arturo & Junjun)
	if ppos.distance_to(Vector2(1352, 684)) <= 120.0:
		if _hud and _hud.has_method("open_pandayan"):
			_hud.open_pandayan()
		else:
			_dialogue.start_dialogue([
				{"speaker": "Pandayan — Mang Arturo & Junjun", "text": "Sparks dance above the stone forge! Mang Arturo keeps seasoned timber and roofing patches ready for Elias's family toolshed (MQ2.3)."},
			])
		return

	# 6. Five Village Residences & Central Gathering Plaza
	var landmarks: Array[Dictionary] = [
		{"pos": Vector2(285, 646), "r": 110.0, "who": "Aling Rosa's House (Landmark 1)", "text": "Aling Rosa, the retired barangay secretary, tends her flower pots and remembers every original deed filed in the hall."},
		{"pos": Vector2(468, 392), "r": 105.0, "who": "Lola Selya's House (Landmark 2)", "text": "Warm herbs dry beside Lola Selya's kitchen steps overlooking her neatly fenced family garden."},
		{"pos": Vector2(1305, 395), "r": 110.0, "who": "Reyes Family House (Landmark 3)", "text": "Dario and Nico Reyes keep quiet watch over the northeastern ridge near the NewDawn boundary path."},
		{"pos": Vector2(452, 1048), "r": 110.0, "who": "Santos Family House (Landmark 4)", "text": "Ramil and Cora's two fenced vegetable plots supply crisp pechay and kamatis for Nelson's market stall."},
		{"pos": Vector2(1198, 1048), "r": 110.0, "who": "Mang Tomas & Aling Belen's House (Landmark 5)", "text": "Long-time farmers who built the bamboo irrigation channels feeding the barangay's four southern palayan rice paddies."},
		{"pos": Vector2(900, 672), "r": 145.0, "who": "Gathering Space — Barangay Plaza (Landmark 9)", "text": "Neighbors gather beneath the broad narra shade tree at the center of Barangay Masigla to discuss land preservation."},
	]
	for lm: Dictionary in landmarks:
		if ppos.distance_to(lm["pos"] as Vector2) <= float(lm["r"]):
			_dialogue.start_dialogue([{"speaker": str(lm["who"]), "text": str(lm["text"])}])
			return


func _inspect_noticeboard() -> void:
	InventoryManager.log_evidence(
		"ev_rally_poster",
		"Torn Rally Poster",
		"Someone ripped down a \"RALLYA PARA SA LUPA!\" community notice outside Barangay Hall before Elias vanished."
	)
	if visual_props:
		visual_props.set_noticeboard_inspected(true)
	if _notice_beacon:
		_notice_beacon.visible = false
	PamanaVFXSpawner.spawn_floating_text(self, Vector2(1056, 360), "Evidence Logged!", Color("#ffe27a"))
	_dialogue.start_dialogue([
		{"speaker": "Barangay Noticeboard", "text": "Pinned beneath official land circulars hangs half of a torn red banner reading \"RALLYA PARA SA LUPA!\""},
		{"speaker": "Clue", "text": "Someone tore this announcement down in a hurry — check inside Barangay Hall for the public records ledger."},
	])


func _interact_nestor() -> void:
	if InventoryManager.pesos >= 20:
		InventoryManager.add_pesos(-20)
		InventoryManager.add_item("seed_pechay", 2)
		PamanaVFXSpawner.spawn_floating_text(self, Vector2(542, 738), "+2 Pechay Seeds (-₱20)", Color("#9ef08a"))
		_hud.show_toast("Bought 2 Pechay Seeds from Nestor for ₱20!")
	else:
		_dialogue.start_dialogue([
			{"speaker": "Nestor's Seeds & Supplies", "text": "\"Need fresh Pechay seeds for the farm? Bring ₱20 a pair and I'll pack them right up!\""},
		])


func _interact_nelson() -> void:
	var sold := 0
	for prod_id: String in ["produce_pechay", "produce_tomato", "produce_eggplant", "produce_corn", "produce_rice"]:
		var qty := InventoryManager.get_item_count(prod_id)
		if qty > 0:
			InventoryManager.consume_item(prod_id, qty)
			sold += qty * 18
	if sold > 0:
		InventoryManager.add_pesos(sold)
		PamanaVFXSpawner.spawn_floating_text(self, Vector2(664, 738), "+₱%d Harvest Sold!" % sold, Color("#ffe27a"))
		_hud.show_toast("Sold farm produce to Nelson for ₱%d!" % sold)
	else:
		_dialogue.start_dialogue([
			{"speaker": "Nelson's Produce Stall", "text": "\"Bring any harvested Pechay, Kamatis, or Palay here anytime — Barangay Mercado always pays fair prices!\""},
		])


func _sleep_overnight() -> void:
	var grown := WorldRouter.advance_pending_plots_overnight(CropData.create_story_catalog())
	TimeManager.advance_to_morning()
	_hud.refresh()
	_hud.show_toast("Good morning, Day %d! %d watered crop(s) grew overnight back at the farm." % [TimeManager.current_day, grown])


func _on_west_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	WorldRouter.travel_to("map01a_farm", "from_barangay")


func _on_east_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	var gate := WorldRouter.can_access_area("map04_newdawn")
	if not bool(gate.get("allowed", false)):
		player.global_position.x -= 18.0
		WorldRouter.travel_blocked.emit("map04_newdawn", str(gate.get("reason", "I still need to finish helping around the barangay.")))
		return
	WorldRouter.travel_to("map04_newdawn", "from_barangay")


func _on_se_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	var gate := WorldRouter.can_access_area("map03_riverside")
	if not bool(gate.get("allowed", false)):
		player.global_position -= Vector2(14.0, 14.0)
		WorldRouter.travel_blocked.emit("map03_riverside", str(gate.get("reason", "I still need to finish helping around the barangay.")))
		return
	WorldRouter.travel_to("map03_riverside", "from_village")
