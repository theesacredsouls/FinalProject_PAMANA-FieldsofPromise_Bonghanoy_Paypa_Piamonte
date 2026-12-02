extends Node2D
## PAMANA MAP 04: NewDawn Development Site Controller (1920x1440)
## Complete interactive site controller with MQ4/MQ5 evidence logging, NPCs, proximity prompts, and world portals.

@onready var world_modulate: CanvasModulate = $WorldModulate
@onready var player: MapExplorerPlayer = $MapExplorerPlayer
@onready var visual_props: Map04VisualProps = $VisualProps
@onready var ui_layer: CanvasLayer = $UI
@onready var west_exit: Area2D = $WestExitArea
@onready var west_label: Label = $WestExitArea/WestLabel
@onready var south_exit: Area2D = $SouthExitArea
@onready var south_label: Label = $SouthExitArea/SouthLabel
@onready var east_exit: Area2D = $EastExitArea
@onready var east_label: Label = $EastExitArea/EastLabel

var _hud: Map01AHud
var _dialogue: PamanaDialogueBox
var _prompt_label: Label
var _overview_zoom: bool = false
var _portal_cooldown: float = 0.55

const HOTSPOTS: Array[Dictionary] = [
	{"id": "noticeboard", "pos": Vector2(1208, 838), "r": 96.0,  "hint": "[E] Inspect Public Development Noticeboard"},
	{"id": "info_board",  "pos": Vector2(768, 798),  "r": 94.0,  "hint": "[E] Inspect Construction Information Board"},
	{"id": "annex",       "pos": Vector2(1438, 412), "r": 124.0, "hint": "[E] Inspect Restricted Annex & Ledger"},
	{"id": "office",      "pos": Vector2(575, 706),  "r": 84.0,  "hint": "[E] Speak with NewDawn Site Manager"},
	{"id": "guard",       "pos": Vector2(1078, 774), "r": 98.0,  "hint": "[E] Check Main Gate & Guard Booth"},
	{"id": "engineer",    "pos": Vector2(985, 560),  "r": 112.0, "hint": "[E] Talk to Site Engineer & Inspect Frame"},
	{"id": "storage",     "pos": Vector2(490, 444),  "r": 114.0, "hint": "[E] Inspect Materials Storage Shed"},
	{"id": "parking",     "pos": Vector2(1290, 714), "r": 130.0, "hint": "[E] Inspect Delivery Vehicles & Utility Lot"},
	{"id": "signpost",    "pos": Vector2(842, 922),  "r": 80.0,  "hint": "[E] Read Directional Signpost"},
]


func _ready() -> void:
	WorldRouter.current_area_id = "map04_newdawn"
	_apply_spawn()

	if player and player.cam:
		player.cam.limit_left = 12
		player.cam.limit_top = 12
		player.cam.limit_right = 1908
		player.cam.limit_bottom = 1428

	_hud = Map01AHud.new()
	_hud.setup(_sleep_overnight)
	ui_layer.add_child(_hud)

	_dialogue = PamanaDialogueBox.new()
	ui_layer.add_child(_dialogue)

	_prompt_label = Label.new()
	_prompt_label.name = "InteractPrompt"
	_prompt_label.z_index = 90
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 11)
	_prompt_label.add_theme_color_override("font_color", Color("#fff2b2"))
	_prompt_label.add_theme_color_override("font_outline_color", Color("#122016"))
	_prompt_label.add_theme_constant_override("outline_size", 3)
	_prompt_label.modulate.a = 0.0
	add_child(_prompt_label)
	PamanaUITheme.attach_prompt_decor_to_label(_prompt_label)

	for lbl: Label in [west_label, south_label, east_label]:
		if lbl:
			lbl.modulate.a = 0.0
	if west_exit:
		west_exit.body_entered.connect(_on_west_exit_entered)
	if south_exit:
		south_exit.body_entered.connect(_on_south_exit_entered)
	if east_exit:
		east_exit.body_entered.connect(_on_east_exit_entered)

	_hud.show_toast("MAP 04 — NewDawn Development Site | [WASD] Explore | [E] Investigate Clues | [Z] Full-Map View")


func _apply_spawn() -> void:
	if not player:
		return
	var tag := WorldRouter.pending_spawn_tag
	if tag == "from_riverside":
		player.global_position = Vector2(812, 1316)
		player.facing = "up"
	elif tag == "from_east":
		player.global_position = Vector2(1795, 712)
		player.facing = "left"
	else:
		player.global_position = Vector2(140, 772)
		player.facing = "right"
	WorldRouter.pending_spawn_tag = "default"


func _process(delta: float) -> void:
	if _portal_cooldown > 0.0:
		_portal_cooldown -= delta
	if world_modulate:
		world_modulate.color = TimeManager.get_ambient_tint()
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map04_newdawn", player, _hud, _dialogue)
	var blocked := (_dialogue != null and _dialogue.is_dialogue_active()) or (_hud != null and _hud.is_modal_open()) or TimeManager.is_paused()
	if player:
		player.set_physics_process(not blocked)
		if blocked:
			player.velocity = Vector2.ZERO
		if coord:
			coord.step_frame(delta, blocked)
		_update_proximity_prompts(delta)


func _find_nearest_hotspot() -> Dictionary:
	if not player:
		return {}
	var ppos := player.global_position
	var best: Dictionary = {}
	var best_d := 99999.0
	for hs: Dictionary in HOTSPOTS:
		var d := ppos.distance_to(hs["pos"] as Vector2)
		if d <= float(hs["r"]) and d < best_d:
			best = hs
			best_d = d
	return best


func _update_proximity_prompts(delta: float) -> void:
	var ppos := player.global_position
	for pair: Array in [[west_label, west_exit], [south_label, south_exit], [east_label, east_exit]]:
		var lbl := pair[0] as Label
		var area := pair[1] as Area2D
		if lbl and area:
			var target_a := 1.0 if ppos.distance_to(area.global_position) <= 96.0 else 0.0
			lbl.modulate.a = move_toward(lbl.modulate.a, target_a, delta * 9.0)

	if _prompt_label:
		var hs := _find_nearest_hotspot()
		if not hs.is_empty():
			_prompt_label.text = str(hs["hint"])
			_prompt_label.position = ppos + Vector2(-130.0, -48.0)
			_prompt_label.size = Vector2(260.0, 20.0)
			_prompt_label.modulate.a = move_toward(_prompt_label.modulate.a, 1.0, delta * 10.0)
		else:
			_prompt_label.modulate.a = move_toward(_prompt_label.modulate.a, 0.0, delta * 10.0)


func _unhandled_input(event: InputEvent) -> void:
	if CinematicCoordinator.is_active() or (_dialogue and _dialogue.is_dialogue_active()) or (_hud and _hud.is_modal_open()):
		return
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map04_newdawn", player, _hud, _dialogue)
	if event is InputEventKey and event.pressed and not event.echo:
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
					player.cam.zoom = Vector2(0.32, 0.245) if _overview_zoom else Vector2.ONE
				_hud.show_toast("Overview Zoom: FULL MAP 04" if _overview_zoom else "Camera Zoom: Site Close-Up")
			KEY_E, KEY_SPACE:
				_handle_interact()


func _handle_interact() -> void:
	var hs := _find_nearest_hotspot()
	var coord := NpcSceneCoordinator.ensure_for_world(self, "map04_newdawn", player, _hud, _dialogue)
	if hs.is_empty() or str(hs.get("id", "")) in ["office", "guard", "engineer"]:
		if coord and coord.try_interact_nearest(58.0):
			return
	if hs.is_empty():
		return
	match str(hs["id"]):
		"noticeboard":
			InventoryManager.log_evidence(
				"ev_newdawn_permit_notice",
				"NewDawn Public Development Notice",
				"Notice lists construction Mar–Dec 2025 under MPDO — yet on-site building is still at raw concrete frame stage."
			)
			PamanaVFXSpawner.spawn_floating_text(self, Vector2(1208, 796), "Evidence Logged!", Color("#ffe27a"))
			_dialogue.start_dialogue([
				{"speaker": "Public Development Noticeboard", "text": "Official permit posted: NewDawn Multi-Purpose Community Facility (v0.3), construction period March–December 2025, stamped by the Municipal Planning Office."},
				{"speaker": "Comparison Clue", "text": "Strange — the posted notice shows a finished facade timeline, while the concrete structure inside the compound is still an exposed skeleton frame."},
			])
		"info_board":
			InventoryManager.log_evidence(
				"ev_newdawn_project_board",
				"NewDawn Site Information Record",
				"Project NDD-04 covers 3.80 hectares; planned completion conflicts with current v0.3 skeleton frame."
			)
			PamanaVFXSpawner.spawn_floating_text(self, Vector2(768, 756), "Evidence Logged!", Color("#ffe27a"))
			_dialogue.start_dialogue([
				{"speaker": "Construction Information Board", "text": "Site ID: NDD-04 | Total Area: 3.80 hectares | Phase: Site Development | Target: Q4 2026."},
				{"speaker": "Observation", "text": "3.80 hectares reaches far past the perimeter wall — right into the riverside trail and barangay rice terraces."},
			])
		"annex":
			var annex_gate := WorldRouter.can_access_restricted_annex()
			if not bool(annex_gate.get("allowed", false)):
				_hud.show_toast(str(annex_gate.get("reason", "I should keep to the areas I'm allowed to visit.")))
				_dialogue.start_dialogue([
					{"speaker": "Restricted Annex", "text": "Authorized personnel only. I should keep to the areas I'm allowed to visit until proper authorities coordinate an official response."},
				])
				return
			InventoryManager.log_evidence(
				"ev_restricted_annex_log",
				"Restricted Annex Supplier Ledger",
				"Supplier and vehicle records (NDD-SVR-021) tie Highland Aggregates and Riverside Supply deliveries to restricted annex storage."
			)
			PamanaVFXSpawner.spawn_floating_text(self, Vector2(1438, 366), "Evidence Logged!", Color("#ffe27a"))
			_dialogue.start_dialogue([
				{"speaker": "Restricted Annex (Authorized Personnel Only)", "text": "Through the slat window sits Document File NDD-SVR-021: Highland Aggregates Co. (Dump Truck NDD-4821) and Riverside Construction Supply (Cargo Truck NDD-7390)."},
				{"speaker": "Investigation Note", "text": "Late-night gravel and concrete deliveries were logged right after Kuya Elias came here asking about the shifted survey stakes."},
			])
		"office":
			_dialogue.start_dialogue([
				{"speaker": "NewDawn Site Manager", "text": "Visitors must stay along the graded paths and away from the Restricted Annex. Every permit we filed with the municipality is posted on the noticeboard outside."},
				{"speaker": "NewDawn Site Manager", "text": "Your brother Elias? He dropped by asking for our boundary survey map last week, then headed down the south forest trail toward the river."},
			])
		"guard":
			_dialogue.start_dialogue([
				{"speaker": "Main Gate Security Booth", "text": "The heavy green compound gates are swung open for daytime aggregate trucks. Keep clear of the excavator and loader inside the main yard."},
			])
		"engineer":
			_dialogue.start_dialogue([
				{"speaker": "Site Engineer", "text": "We're still pouring the second-floor columns and tying rebar on the main concrete frame. Don't ask me why the public permit board claims we're ahead of schedule."},
			])
		"storage":
			_dialogue.start_dialogue([
				{"speaker": "Materials Storage Shed", "text": "Stacked lumber, I-beams, hollow blocks, cement pallets, and drainage pipes fill the northwestern covered shed — stamped 'Riverside Construction Supply'."},
			])
		"parking":
			_dialogue.start_dialogue([
				{"speaker": "Graded Service Parking Lot", "text": "Cargo Truck NDD-7390 and two white NewDawn service pickups sit beside the blue electrical utility shed on freshly rolled grey crushed gravel."},
			])
		"signpost":
			_dialogue.start_dialogue([
				{"speaker": "Junction Signpost", "text": "West: Barangay Village (MAP 02) | South: Riverside & Forest Trail (MAP 03) | North: NewDawn Development Compound."},
			])


func _sleep_overnight() -> void:
	var grown := WorldRouter.advance_pending_plots_overnight(CropData.create_story_catalog())
	TimeManager.advance_to_morning()
	_hud.refresh()
	_hud.show_toast("Good morning, Day %d! %d watered crop(s) grew back at the farm." % [TimeManager.current_day, grown])


func _on_west_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	WorldRouter.travel_to("map02_barangay", "from_newdawn")


func _on_south_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	WorldRouter.travel_to("map03_riverside", "from_newdawn")


func _on_east_exit_entered(body: Node) -> void:
	if _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	_hud.show_toast("Eastern construction service road continues beyond NewDawn's active survey boundary.")
