extends Node2D
## PAMANA MAP 01B: Expanded Farming Area (Free Farming) — Controller (2304x1792)
## Post-Story Good Ending exclusive interactive map (Lv 10-15 progression).
## Bidirectional CON-003 with Family Farm (MAP 01A) via NorthExitArea only.

const BarnLedgerCatalog := [
	{"key": "seed_sitaw", "name": "Sitaw Seeds (x3)", "cost": 35, "req_lv": 10, "cat": "Seeds", "desc": "Climbing string beans (regrows after 1st harvest)."},
	{"key": "seed_kalabasa", "name": "Kalabasa Seeds (x3)", "cost": 45, "req_lv": 10, "cat": "Seeds", "desc": "Rich golden squash harvest."},
	{"key": "chicken_coop", "name": "Build Chicken Coop", "cost": 450, "req_lv": 10, "cat": "Facilities", "desc": "Unlocks poultry housing in NW-Central yard."},
	{"key": "chicken", "name": "Buy Chicken", "cost": 120, "req_lv": 10, "cat": "Animals", "req_fac": "chicken_coop", "max": 6, "desc": "Produces fresh Farm Eggs overnight (max 6)."},
	{"key": "small_decorations", "name": "Small Farm Decorations", "cost": 220, "req_lv": 10, "cat": "Upgrades", "desc": "Adds path lanterns & flower boxes."},
	{"key": "sapling_banana", "name": "Banana Sapling", "cost": 180, "req_lv": 11, "cat": "Orchard", "desc": "Plant in Eastern Orchard Middle tier."},
	{"key": "sapling_papaya", "name": "Papaya Sapling", "cost": 160, "req_lv": 11, "cat": "Orchard", "desc": "Plant in Eastern Orchard Lower tier."},
	{"key": "improved_hoe", "name": "Improved Hoe (Lv.2)", "cost": 400, "req_lv": 11, "cat": "Tools", "desc": "Upgrades Hoe to Tier 2 (+1 Bonus XP per till)."},
	{"key": "duck_pen", "name": "Build Duck Pen", "cost": 600, "req_lv": 12, "cat": "Facilities", "desc": "Expands poultry enclosure for ducks."},
	{"key": "duck", "name": "Buy Duck", "cost": 160, "req_lv": 12, "cat": "Animals", "req_fac": "duck_pen", "max": 4, "desc": "Produces Duck Eggs overnight (max 4)."},
	{"key": "sprinklers", "name": "Install Farm Sprinklers", "cost": 850, "req_lv": 12, "cat": "Upgrades", "desc": "Auto-waters tilled cultivation beds overnight."},
	{"key": "sapling_mango", "name": "Mango Sapling", "cost": 260, "req_lv": 13, "cat": "Orchard", "desc": "Plant in Eastern Orchard Upper tier."},
	{"key": "seed_maker", "name": "Build Seed Maker", "cost": 750, "req_lv": 13, "cat": "Facilities", "desc": "Converts 1 harvested crop -> 2 seed packets."},
	{"key": "storage_upgrade", "name": "Storage Shed Annex", "cost": 700, "req_lv": 13, "cat": "Facilities", "desc": "Builds annex shed beside the Main Barn."},
	{"key": "goat_shed", "name": "Build Goat Shed", "cost": 950, "req_lv": 14, "cat": "Facilities", "desc": "Unlocks NE-Central livestock pasture housing."},
	{"key": "goat", "name": "Buy Goat", "cost": 280, "req_lv": 14, "cat": "Animals", "req_fac": "goat_shed", "max": 4, "desc": "Produces Fresh Goat Milk overnight (max 4)."},
	{"key": "field_expansion_7", "name": "Field Expansion (Block 7)", "cost": 1100, "req_lv": 14, "cat": "Upgrades", "desc": "Opens Southwestern 16x6 cultivation block."},
	{"key": "field_expansion_8", "name": "Final Expansion (Block 8)", "cost": 1500, "req_lv": 15, "cat": "Upgrades", "desc": "Opens Southeastern 16x6 cultivation block."},
	{"key": "irrigation_upgrade", "name": "Improved Canal Irrigation", "cost": 1200, "req_lv": 15, "cat": "Upgrades", "desc": "Sluice boost: +50% orchard & plot vigor."},
	{"key": "farmhouse_cosmetics", "name": "Farmhouse Cosmetics", "cost": 900, "req_lv": 15, "cat": "Upgrades", "desc": "Lantern promenade & festive blooms."},
]

@onready var world_modulate: CanvasModulate = $WorldModulate
@onready var visual_props: Map01BVisualProps = $VisualProps
@onready var farm_grid: Map01BFarmGrid = $Map01BFarmGrid
@onready var north_exit: Area2D = $NorthExitArea
@onready var north_label: Label = $NorthExitArea/NorthLabel
@onready var player: MapExplorerPlayer = $MapExplorerPlayer
@onready var ui_layer: CanvasLayer = $UI

var _hud: Map01AHud
var _dialogue: PamanaDialogueBox
var _prompt_label: Label
var _barn_modal: Control
var _barn_rows_box: VBoxContainer
var _barn_header_lbl: Label
var _barn_status_lbl: Label

var _overview_zoom: bool = false
var _portal_cooldown: float = 0.65
var _authorized: bool = false
var _cursor_cell: Vector2i = Vector2i(-1, -1)

const HOTSPOTS: Array[Dictionary] = [
	{"id": "signpost", "pos": Vector2(1062, 134), "r": 76.0, "hint": "[E] Read Entrance Signpost (↑ MAP 01A)"},
	{"id": "barn", "pos": Vector2(510, 456), "r": 116.0, "hint": "[E] Open Farm Expansion & Livestock Ledger (Main Barn)"},
	{"id": "poultry", "pos": Vector2(918, 424), "r": 120.0, "hint": "[E] Inspect Poultry Yard & Collect Eggs"},
	{"id": "livestock", "pos": Vector2(1522, 424), "r": 135.0, "hint": "[E] Inspect Goat Pasture & Collect Milk"},
	{"id": "seed_maker", "pos": Vector2(1816, 1280), "r": 76.0, "hint": "[E] Use Seed Maker / Utility Yard"},
	{"id": "reservoir", "pos": Vector2(1745, 1465), "r": 118.0, "hint": "[E] Draw Irrigation Water (SE Reservoir & Sluice)"},
]


func _ready() -> void:
	# Defense-in-depth runtime lock: NEVER allow Map 01B outside Canonical Good Ending
	var gate := WorldRouter.can_access_free_farming()
	if not bool(gate.get("allowed", false)):
		push_warning("[MAP 01B] Unauthorized entry blocked: %s" % str(gate.get("reason", "Locked")))
		set_process(false)
		set_process_unhandled_input(false)
		if player:
			player.set_physics_process(false)
		call_deferred("_redirect_unauthorized")
		return

	_authorized = true
	WorldRouter.current_area_id = "map01b_free_farm"
	_apply_spawn()

	if player and player.cam:
		player.cam.limit_left = 10
		player.cam.limit_top = 15
		player.cam.limit_right = 2294
		player.cam.limit_bottom = 1776

	_hud = Map01AHud.new()
	_hud.setup(_sleep_overnight)
	ui_layer.add_child(_hud)

	_dialogue = PamanaDialogueBox.new()
	ui_layer.add_child(_dialogue)

	_build_barn_modal()

	_prompt_label = Label.new()
	_prompt_label.name = "InteractPrompt"
	_prompt_label.z_index = 95
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.add_theme_font_size_override("font_size", 11)
	_prompt_label.add_theme_color_override("font_color", Color("#fff2b2"))
	_prompt_label.add_theme_color_override("font_outline_color", Color("#122016"))
	_prompt_label.add_theme_constant_override("outline_size", 3)
	_prompt_label.modulate.a = 0.0
	add_child(_prompt_label)
	PamanaUITheme.attach_prompt_decor_to_label(_prompt_label)

	if north_label:
		north_label.modulate.a = 0.0
	if north_exit:
		north_exit.body_entered.connect(_on_north_exit_entered)

	if farm_grid:
		farm_grid.locked_block_touched.connect(_on_locked_block_touched)
		farm_grid.crop_harvested.connect(_on_crop_harvested)

	_sync_all_from_state()
	_hud.show_toast("MAP 01B — Expanded Farming Area")


func _redirect_unauthorized() -> void:
	WorldRouter.travel_to("map01a_farm", "default", true)


func _exit_tree() -> void:
	if _authorized:
		_persist_grid()


func _apply_spawn() -> void:
	if not player:
		return
	var saved_pos := GameStateManager.consume_deferred_player_restore()
	if WorldRouter.pending_spawn_tag == "default" and not saved_pos.is_empty() and str(saved_pos.get("area_id", "")) == "map01b_free_farm":
		player.global_position = Vector2(float(saved_pos.get("x", 1163.0)), float(saved_pos.get("y", 148.0)))
		player.facing = str(saved_pos.get("facing", "down"))
	else:
		# Always spawn south of NorthExitArea so transition never ping-pongs
		player.global_position = Vector2(1163, 148)
		player.facing = "down"
	WorldRouter.pending_spawn_tag = "default"


func _sync_all_from_state() -> void:
	var m1b := GameStateManager.ensure_map01b_state()
	var facs := m1b.get("facilities", {}) as Dictionary
	if farm_grid:
		farm_grid.sync_facility_flags(facs)
		farm_grid.deserialize(m1b.get("plots", []) as Array)
	if visual_props:
		visual_props.sync_state(m1b)
	if _hud:
		_hud.refresh()


func _persist_grid() -> void:
	if not _authorized or not farm_grid:
		return
	var m1b := GameStateManager.ensure_map01b_state()
	m1b["plots"] = farm_grid.serialize()


func _process(delta: float) -> void:
	if not _authorized:
		return
	if _portal_cooldown > 0.0:
		_portal_cooldown -= delta
	if world_modulate:
		world_modulate.color = TimeManager.get_ambient_tint()

	var barn_open := _barn_modal != null and _barn_modal.visible
	var blocked := (
		barn_open
		or (_dialogue != null and _dialogue.is_dialogue_active())
		or (_hud != null and _hud.is_modal_open())
		or TimeManager.is_paused()
	)
	if player:
		player.set_physics_process(not blocked)
		if blocked:
			player.velocity = Vector2.ZERO
		_update_proximity_prompts(delta)
		_update_target_cell()


func _update_target_cell() -> void:
	if not player or not farm_grid:
		return
	var dir := Vector2(0, 28)
	match player.facing:
		"up": dir = Vector2(0, -28)
		"down": dir = Vector2(0, 28)
		"left": dir = Vector2(-28, 0)
		"right": dir = Vector2(28, 0)
	_cursor_cell = farm_grid.world_to_cell(player.global_position + dir)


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
	for spec: Dictionary in Map01BVisualProps.ORCHARD_POSITIONS:
		var opos := spec["pos"] as Vector2
		var d := ppos.distance_to(opos)
		if d <= 86.0 and d < best_d:
			best = {
				"id": "orchard_%d" % int(spec["slot"]),
				"slot": int(spec["slot"]),
				"species": str(spec["species"]),
				"pos": opos,
				"hint": "[E] Tend Eastern Orchard (%s #%d)" % [str(spec["species"]).capitalize(), int(spec["slot"]) + 1],
			}
			best_d = d
	return best


func _update_proximity_prompts(delta: float) -> void:
	var ppos := player.global_position
	if north_label and north_exit:
		var target_a := 1.0 if ppos.distance_to(north_exit.global_position) <= 112.0 else 0.0
		north_label.modulate.a = move_toward(north_label.modulate.a, target_a, delta * 9.0)

	if _prompt_label:
		var hs := _find_nearest_hotspot()
		if not hs.is_empty():
			_prompt_label.text = str(hs["hint"])
			var pw := clampf(float(_prompt_label.text.length()) * 5.2 + 32.0, 130.0, 270.0)
			_prompt_label.position = ppos + Vector2(-pw * 0.5, -50.0)
			_prompt_label.size = Vector2(pw, 18.0)
			_prompt_label.modulate.a = move_toward(_prompt_label.modulate.a, 1.0, delta * 10.0)
		else:
			_prompt_label.modulate.a = move_toward(_prompt_label.modulate.a, 0.0, delta * 10.0)


func _unhandled_input(event: InputEvent) -> void:
	if not _authorized:
		return
	if _barn_modal and _barn_modal.visible:
		if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
			_close_barn_modal()
			get_viewport().set_input_as_handled()
		return
	if CinematicCoordinator.is_active() or (_dialogue and _dialogue.is_dialogue_active()) or (_hud and _hud.is_modal_open()):
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var wpos := get_global_mouse_position()
			var cell := farm_grid.world_to_cell(wpos) if farm_grid else Vector2i(-1, -1)
			if cell != Vector2i(-1, -1) and player and player.global_position.distance_to(farm_grid.get_cell_center(cell)) <= 104.0:
				_perform_farming_on_cell(cell)
				get_viewport().set_input_as_handled()
				return

	if event is InputEventKey and event.pressed and not event.echo:
		match (event as InputEventKey).keycode:
			KEY_1: InventoryManager.select_slot(0)
			KEY_2: InventoryManager.select_slot(1)
			KEY_3: InventoryManager.select_slot(2)
			KEY_4: InventoryManager.select_slot(3)
			KEY_5: InventoryManager.select_slot(4)
			KEY_6: InventoryManager.select_slot(5)
			KEY_N:
				_hud.open_sleep_modal()
			KEY_Z:
				_overview_zoom = not _overview_zoom
				if player:
					player.set_full_map_overview(_overview_zoom, Vector2(1152, 896), Vector2(2304, 1792))
				_hud.show_toast("Overview Zoom: FULL MAP 01B (2304x1792)" if _overview_zoom else "Camera Zoom: Farm Close-Up")
			KEY_E:
				_handle_interact()
			KEY_SPACE:
				if _cursor_cell != Vector2i(-1, -1):
					_perform_farming_on_cell(_cursor_cell)
				else:
					_handle_interact()


func _handle_interact() -> void:
	var hs := _find_nearest_hotspot()
	if hs.is_empty():
		if _cursor_cell != Vector2i(-1, -1):
			_perform_farming_on_cell(_cursor_cell)
		return

	var hid := str(hs["id"])
	if hid.begins_with("orchard_"):
		_interact_orchard_slot(int(hs["slot"]))
		return

	match hid:
		"signpost":
			_dialogue.start_dialogue([
				{"speaker": "Boundary Signpost", "text": "↑ North Path (CON-003): Return to Family Farm (MAP 01A). Beyond this gate lies our expanded homestead — fertile blocks, orchard slopes, poultry & goat yards, and irrigated reservoir."},
			])
		"barn":
			_open_barn_modal()
		"poultry":
			_interact_poultry()
		"livestock":
			_interact_livestock()
		"seed_maker":
			_interact_seed_maker()
		"reservoir":
			PamanaUITheme.play_sfx("confirm")
			PamanaVFXSpawner.spawn_floating_text(self, player.global_position + Vector2(0, -24), "Watering Can Refilled!", Color("#8ce0ff"))
			_hud.show_toast("Drew fresh canal water from the SE Reservoir & Sluice!")


func _perform_farming_on_cell(cell: Vector2i) -> void:
	if not farm_grid or not farm_grid.is_valid_cell(cell):
		return
	var sel: Dictionary = InventoryManager.hotbar[InventoryManager.selected_slot]
	var action_name := "hoe"
	match str(sel.get("id", "")):
		"tool_watering_can": action_name = "water"
		"tool_harvest": action_name = "sickle"
		_:
			if str(sel.get("kind", "")) == "seed":
				action_name = "plant"

	var center := farm_grid.get_cell_center(cell)
	var exec_fn := func():
		var res := farm_grid.interact_cell(cell, sel)
		if not res.is_empty():
			_persist_grid()
			PamanaVFXSpawner.spawn_floating_text(self, center + Vector2(0, -14), res, Color("#fff2b2"))
			_hud.show_toast(res)
			_hud.refresh()

	if player and not player.is_acting:
		player.perform_action(action_name, center, exec_fn)
	else:
		exec_fn.call()


func interact_cell_direct(cell: Vector2i) -> String:
	## Deterministic helper used cleanly by verification/automation runners as well as gameplay.
	if not _authorized or not farm_grid:
		return ""
	var sel: Dictionary = InventoryManager.hotbar[InventoryManager.selected_slot]
	var res := farm_grid.interact_cell(cell, sel)
	if not res.is_empty():
		_persist_grid()
		_hud.refresh()
	return res


func _on_locked_block_touched(block_num: int, req_lv: int) -> void:
	PamanaUITheme.play_sfx("error")
	_hud.show_toast("Block %d is locked! Unlock Lv.%d Field Expansion at the Main Barn." % [block_num, req_lv])


func _on_crop_harvested(_cell: Vector2i, _crop_id: String, _val: int) -> void:
	PamanaUITheme.play_sfx("confirm")


func _interact_poultry() -> void:
	var m1b := GameStateManager.ensure_map01b_state()
	var facs := m1b.get("facilities", {}) as Dictionary
	var animals := m1b.get("animals", {}) as Dictionary
	var ready := m1b.get("animal_products_ready", {}) as Dictionary
	if not bool(facs.get("chicken_coop", false)) and not bool(facs.get("duck_pen", false)):
		_dialogue.start_dialogue([
			{"speaker": "Poultry Yard", "text": "This fenced enclosure awaits a Chicken Coop (Lv.10) or Duck Pen (Lv.12). Visit the Main Barn Ledger to construct housing and adopt poultry."},
		])
		return

	var eggs := int(ready.get("eggs", 0))
	var duck_eggs := int(ready.get("duck_eggs", 0))
	if eggs > 0 or duck_eggs > 0:
		if eggs > 0:
			InventoryManager.add_item("produce_egg", eggs)
			InventoryManager.add_farming_xp(eggs * 6)
			ready["eggs"] = 0
		if duck_eggs > 0:
			InventoryManager.add_item("produce_duck_egg", duck_eggs)
			InventoryManager.add_farming_xp(duck_eggs * 8)
			ready["duck_eggs"] = 0
		PamanaUITheme.play_sfx("confirm")
		visual_props.sync_state(m1b)
		_hud.refresh()
		var msg := "Collected %d Egg(s) & %d Duck Egg(s)!" % [eggs, duck_eggs]
		PamanaVFXSpawner.spawn_floating_text(self, Vector2(918, 390), msg, Color("#ffe27a"))
		_hud.show_toast(msg)
	else:
		_dialogue.start_dialogue([
			{"speaker": "Poultry Yard", "text": "Chickens: %d/6 | Ducks: %d/4. Rest overnight ([N]) so your poultry lay fresh eggs by morning!" % [int(animals.get("chickens", 0)), int(animals.get("ducks", 0))]},
		])


func _interact_livestock() -> void:
	var m1b := GameStateManager.ensure_map01b_state()
	var facs := m1b.get("facilities", {}) as Dictionary
	var animals := m1b.get("animals", {}) as Dictionary
	var ready := m1b.get("animal_products_ready", {}) as Dictionary
	if not bool(facs.get("goat_shed", false)):
		_dialogue.start_dialogue([
			{"speaker": "Goat Pasture", "text": "The northeastern livestock pasture requires the Goat Shed upgrade (Farming Lv.14 at the Main Barn)."},
		])
		return

	var milk := int(ready.get("goat_milk", 0))
	if milk > 0:
		InventoryManager.add_item("produce_goat_milk", milk)
		InventoryManager.add_farming_xp(milk * 12)
		ready["goat_milk"] = 0
		PamanaUITheme.play_sfx("confirm")
		visual_props.sync_state(m1b)
		_hud.refresh()
		var msg := "Collected %d Bottle(s) of Goat Milk!" % milk
		PamanaVFXSpawner.spawn_floating_text(self, Vector2(1522, 390), msg, Color("#fff2b2"))
		_hud.show_toast(msg)
	else:
		_dialogue.start_dialogue([
			{"speaker": "Goat Pasture", "text": "Goats: %d/4 resting happily by the shed. Rest overnight ([N]) to collect fresh Goat Milk!" % int(animals.get("goats", 0))},
		])


func _interact_orchard_slot(slot: int) -> void:
	var m1b := GameStateManager.ensure_map01b_state()
	var orchard := m1b.get("orchard", []) as Array
	if slot < 0 or slot >= orchard.size():
		return
	var tree := orchard[slot] as Dictionary
	var sp_name := str(tree.get("species", Map01BVisualProps.ORCHARD_POSITIONS[slot]["species"]))
	var pos := Map01BVisualProps.ORCHARD_POSITIONS[slot]["pos"] as Vector2

	if not bool(tree.get("planted", false)):
		var sap_id := "sapling_" + sp_name
		if InventoryManager.get_item_count(sap_id) > 0:
			InventoryManager.consume_item(sap_id, 1)
			tree["planted"] = true
			tree["stage"] = 0
			tree["nights"] = 0
			tree["fruit_ready"] = false
			InventoryManager.add_farming_xp(18)
			visual_props.sync_state(m1b)
			_hud.refresh()
			PamanaUITheme.play_sfx("confirm")
			var pmsg := "Planted %s Sapling in Slot #%d!" % [sp_name.capitalize(), slot + 1]
			PamanaVFXSpawner.spawn_floating_text(self, pos + Vector2(0, -28), pmsg, Color("#9ef08a"))
			_hud.show_toast(pmsg)
		else:
			_dialogue.start_dialogue([
				{"speaker": "Orchard Planting Spot #%d (%s)" % [slot + 1, sp_name.capitalize()], "text": "Buy a %s Sapling at the Main Barn Ledger, then return here to plant this Eastern Orchard slope!" % sp_name.capitalize()},
			])
		return

	if bool(tree.get("fruit_ready", false)) or int(tree.get("stage", 0)) >= 3:
		InventoryManager.add_item("produce_" + sp_name, 2)
		InventoryManager.add_farming_xp(24)
		tree["fruit_ready"] = false
		tree["stage"] = 2
		visual_props.sync_state(m1b)
		_hud.refresh()
		PamanaUITheme.play_sfx("confirm")
		var hmsg := "Harvested 2x Fresh %s (+24 XP)!" % sp_name.capitalize()
		PamanaVFXSpawner.spawn_floating_text(self, pos + Vector2(0, -34), hmsg, Color("#ffe27a"))
		_hud.show_toast(hmsg)
	else:
		_dialogue.start_dialogue([
			{"speaker": "Orchard %s Tree #%d" % [sp_name.capitalize(), slot + 1], "text": "Growth Stage %d/3 — Water & sleep overnight to mature its fruit harvest." % int(tree.get("stage", 0))},
		])


func _interact_seed_maker() -> void:
	var m1b := GameStateManager.ensure_map01b_state()
	var facs := m1b.get("facilities", {}) as Dictionary
	if not bool(facs.get("seed_maker", false)):
		_dialogue.start_dialogue([
			{"speaker": "SE Utility Shelter", "text": "Here stands the irrigation hand pump and tool bench. Construct the Seed Maker (Lv.13 at the Main Barn) to press harvested crops into extra seeds!"},
		])
		return

	for cid: String in ["kalabasa", "sitaw", "rice", "corn", "eggplant", "tomato", "pechay"]:
		var prod_id := "produce_" + cid
		if InventoryManager.get_item_count(prod_id) > 0:
			InventoryManager.consume_item(prod_id, 1)
			InventoryManager.add_item("seed_" + cid, 2)
			InventoryManager.add_farming_xp(8)
			PamanaUITheme.play_sfx("confirm")
			_hud.refresh()
			var msg := "Seed Maker: 1x %s -> 2x %s Seeds (+8 XP)!" % [cid.capitalize(), cid.capitalize()]
			PamanaVFXSpawner.spawn_floating_text(self, Vector2(1802, 1220), msg, Color("#9ef08a"))
			_hud.show_toast(msg)
			return
	_dialogue.start_dialogue([
		{"speaker": "Seed Maker", "text": "No harvested vegetables in your satchel right now. Bring harvested crops here to convert 1 crop -> 2 seed packets!"},
	])


func _sleep_overnight() -> void:
	_persist_grid()
	var res := GameStateManager.advance_map01b_overnight()
	var old_grown := WorldRouter.advance_pending_plots_overnight(CropData.create_full_catalog())
	TimeManager.advance_to_morning()
	_sync_all_from_state()
	var msg := "Good morning, Day %d! Map 01B grew %d crop(s), %d orchard tree(s), +%d eggs, +%d milk (Map 01A: %d)." % [
		TimeManager.current_day,
		int(res.get("crops_grown", 0)),
		int(res.get("orchard_grown", 0)),
		int(res.get("eggs", 0)) + int(res.get("duck_eggs", 0)),
		int(res.get("milk", 0)),
		old_grown,
	]
	_hud.show_toast(msg)


func _on_north_exit_entered(body: Node) -> void:
	if not _authorized or _portal_cooldown > 0.0 or body != player:
		return
	_portal_cooldown = 1.2
	_persist_grid()
	WorldRouter.travel_to("map01a_farm", "from_free_farm")


func purchase_postgame_item(item_key: String) -> Dictionary:
	if not _authorized:
		return {"ok": false, "reason": "Map 01B is locked."}
	var def := {}
	for d: Dictionary in BarnLedgerCatalog:
		if str(d["key"]) == item_key:
			def = d
			break
	if def.is_empty():
		return {"ok": false, "reason": "Unknown upgrade item."}

	var req_lv := int(def["req_lv"])
	if InventoryManager.farming_level < req_lv:
		PamanaUITheme.play_sfx("error")
		return {"ok": false, "reason": "Requires Farming Level %d (Current: Lv.%d)." % [req_lv, InventoryManager.farming_level]}

	var cost := int(def["cost"])
	if InventoryManager.pesos < cost:
		PamanaUITheme.play_sfx("error")
		return {"ok": false, "reason": "Insufficient Pesos (Needs ₱%d)." % cost}

	var m1b := GameStateManager.ensure_map01b_state()
	var facs := m1b.get("facilities", {}) as Dictionary
	var animals := m1b.get("animals", {}) as Dictionary

	if def.has("req_fac") and not bool(facs.get(str(def["req_fac"]), false)):
		PamanaUITheme.play_sfx("error")
		return {"ok": false, "reason": "Build required housing (%s) first." % str(def["req_fac"]).replace("_", " ").capitalize()}

	match item_key:
		"seed_sitaw", "seed_kalabasa":
			InventoryManager.add_pesos(-cost)
			InventoryManager.add_item(item_key, 3)
			var crop_id := item_key.trim_prefix("seed_")
			InventoryManager.equip_seed_on_slot(3, crop_id, crop_id.capitalize() + " Seeds")
		"sapling_banana", "sapling_papaya", "sapling_mango":
			InventoryManager.add_pesos(-cost)
			InventoryManager.add_item(item_key, 1)
		"improved_hoe":
			if InventoryManager.get_tool_tier("hoe") >= 2 and bool(facs.get("improved_hoe", false)):
				return {"ok": false, "reason": "Improved Hoe already unlocked."}
			InventoryManager.add_pesos(-cost)
			if InventoryManager.get_tool_tier("hoe") < 2:
				InventoryManager.upgrade_tool("hoe")
			facs["improved_hoe"] = true
		"chicken":
			var c_cur := int(animals.get("chickens", 0))
			if c_cur >= int(def["max"]):
				return {"ok": false, "reason": "Chicken Coop is at full capacity (6/6)."}
			InventoryManager.add_pesos(-cost)
			animals["chickens"] = c_cur + 1
		"duck":
			var d_cur := int(animals.get("ducks", 0))
			if d_cur >= int(def["max"]):
				return {"ok": false, "reason": "Duck Pen is at full capacity (4/4)."}
			InventoryManager.add_pesos(-cost)
			animals["ducks"] = d_cur + 1
		"goat":
			var g_cur := int(animals.get("goats", 0))
			if g_cur >= int(def["max"]):
				return {"ok": false, "reason": "Goat Shed is at full capacity (4/4)."}
			InventoryManager.add_pesos(-cost)
			animals["goats"] = g_cur + 1
		_:
			if bool(facs.get(item_key, false)):
				return {"ok": false, "reason": "Already built or unlocked."}
			InventoryManager.add_pesos(-cost)
			facs[item_key] = true

	PamanaUITheme.play_sfx("coin")
	_sync_all_from_state()
	_refresh_barn_modal()
	var ok_msg := "Acquired: %s (-₱%d)!" % [str(def["name"]), cost]
	if _barn_status_lbl:
		_barn_status_lbl.text = ok_msg
	_hud.show_toast(ok_msg)
	return {"ok": true, "reason": ok_msg}


func _build_barn_modal() -> void:
	_barn_modal = Control.new()
	_barn_modal.name = "BarnLedgerModal"
	_barn_modal.set_anchors_preset(Control.PRESET_FULL_RECT)
	_barn_modal.mouse_filter = Control.MOUSE_FILTER_STOP
	_barn_modal.visible = false
	ui_layer.add_child(_barn_modal)

	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.05, 0.08, 0.06, 0.65)
	_barn_modal.add_child(scrim)

	var box := PanelContainer.new()
	box.position = Vector2(76, 30)
	box.size = Vector2(488, 298)
	box.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	_barn_modal.add_child(box)

	var mg := MarginContainer.new()
	mg.add_theme_constant_override("margin_left", 16)
	mg.add_theme_constant_override("margin_right", 16)
	mg.add_theme_constant_override("margin_top", 14)
	mg.add_theme_constant_override("margin_bottom", 12)
	box.add_child(mg)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	mg.add_child(vb)

	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	vb.add_child(top)

	var title := Label.new()
	title.text = "MAIN BARN — POST-GAME EXPANSION & LIVESTOCK LEDGER (LV.10–15)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 9)
	title.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	top.add_child(title)

	var close_b := Button.new()
	close_b.text = "Close"
	PamanaUITheme.style_button(close_b, "secondary", Vector2(64, 22), "close")
	close_b.pressed.connect(_close_barn_modal)
	top.add_child(close_b)

	_barn_header_lbl = Label.new()
	_barn_header_lbl.add_theme_font_size_override("font_size", 8)
	_barn_header_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	vb.add_child(_barn_header_lbl)

	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(sc)

	_barn_rows_box = VBoxContainer.new()
	_barn_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_barn_rows_box.add_theme_constant_override("separation", 4)
	sc.add_child(_barn_rows_box)

	_barn_status_lbl = Label.new()
	_barn_status_lbl.text = "Select seeds, orchard saplings, livestock housing, or field expansions (Lv.10–15)."
	_barn_status_lbl.add_theme_font_size_override("font_size", 7)
	_barn_status_lbl.add_theme_color_override("font_color", Color("#264c2d"))
	vb.add_child(_barn_status_lbl)


func _open_barn_modal() -> void:
	if not _barn_modal:
		return
	_refresh_barn_modal()
	_barn_modal.visible = true
	TimeManager.add_pause_reason("barn_ledger")
	PamanaUITheme.play_sfx("click")


func _close_barn_modal() -> void:
	if not _barn_modal or not _barn_modal.visible:
		return
	_barn_modal.visible = false
	TimeManager.remove_pause_reason("barn_ledger")


func _refresh_barn_modal() -> void:
	if not _barn_rows_box:
		return
	for ch: Node in _barn_rows_box.get_children():
		ch.queue_free()
	var m1b := GameStateManager.ensure_map01b_state()
	var facs := m1b.get("facilities", {}) as Dictionary
	var animals := m1b.get("animals", {}) as Dictionary
	_barn_header_lbl.text = "Farming Lv.%d / 15  |  Pesos: ₱%d  |  Poultry: %d Chickens, %d Ducks  |  Goats: %d" % [
		InventoryManager.farming_level,
		InventoryManager.pesos,
		int(animals.get("chickens", 0)),
		int(animals.get("ducks", 0)),
		int(animals.get("goats", 0)),
	]

	for def: Dictionary in BarnLedgerCatalog:
		var item_key := str(def["key"])
		var req_lv := int(def["req_lv"])
		var cost := int(def["cost"])
		var owned := false
		if item_key == "improved_hoe":
			owned = InventoryManager.get_tool_tier("hoe") >= 2 and bool(facs.get("improved_hoe", false))
		elif def.get("cat") in ["Facilities", "Upgrades"]:
			owned = bool(facs.get(item_key, false))

		var row_pc := PanelContainer.new()
		row_pc.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("nested"))
		_barn_rows_box.add_child(row_pc)

		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 6)
		row_pc.add_child(hb)

		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.text = "[Lv.%d] %s — %s" % [req_lv, str(def["name"]), str(def["desc"])]
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_font_size_override("font_size", 7)
		info.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK if InventoryManager.farming_level >= req_lv else Color("#786d5c"))
		hb.add_child(info)

		var btn := Button.new()
		if owned:
			btn.text = "Owned"
			btn.disabled = true
			PamanaUITheme.style_button(btn, "minimal", Vector2(78, 22))
		elif InventoryManager.farming_level < req_lv:
			btn.text = "Lv.%d Lock" % req_lv
			btn.disabled = true
			PamanaUITheme.style_button(btn, "minimal", Vector2(78, 22))
		else:
			btn.text = "₱%d" % cost
			btn.disabled = InventoryManager.pesos < cost
			PamanaUITheme.style_button(btn, "primary", Vector2(78, 22), "trading")
			var k := item_key
			btn.pressed.connect(func():
				var res := purchase_postgame_item(k)
				if not bool(res.get("ok", false)) and _barn_status_lbl:
					_barn_status_lbl.text = str(res.get("reason", ""))
			)
		hb.add_child(btn)
