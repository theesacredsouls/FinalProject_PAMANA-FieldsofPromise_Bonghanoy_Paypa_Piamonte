extends Node
## PAMANA Map 01A: Inventory, Hotbar, Pesos, XP & Evidence Ledger

signal pesos_changed(new_amount: int)
signal xp_changed(level: int, xp: int, xp_for_next: int)
signal inventory_changed
signal hotbar_selection_changed(slot_index: int)
signal evidence_logged(evidence_id: String, title: String)
signal tool_upgraded(tool_key: String, new_tier: int)

const MAX_STORY_LEVEL := 9
const MAX_FARMING_LEVEL := 15
const MAX_TOOL_TIER := 3

var pesos: int = 120
var farming_level: int = 1
var farming_xp: int = 0
var good_ending_unlocked: bool = false
var tool_tiers: Dictionary = {"hoe": 1, "watering_can": 1, "sickle": 1}

var hotbar: Array[Dictionary] = [
	{"id": "tool_hoe", "label": "Hoe", "kind": "tool", "icon": "res://art/map01a/11_tools_items/tool_hoe.png"},
	{"id": "tool_watering_can", "label": "Watering Can", "kind": "tool", "icon": "res://art/map01a/11_tools_items/tool_watering_can.png"},
	{"id": "seed_pechay", "label": "Pechay Seed", "kind": "seed", "crop_id": "pechay", "icon": "res://art/map01a/05_crops/icons/seed_pechay.png"},
	{"id": "seed_tomato", "label": "Kamatis Seed", "kind": "seed", "crop_id": "tomato", "icon": "res://art/map01a/05_crops/icons/seed_tomato.png"},
	{"id": "tool_harvest", "label": "Sickle / Harvest", "kind": "tool", "icon": "res://art/map01a/11_tools_items/tool_sickle.png"},
	{"id": "tool_hammer", "label": "Repair Hammer", "kind": "tool", "icon": "res://art/map01a/11_tools_items/tool_hammer.png"},
]
var selected_slot: int = 0

var items: Dictionary = {
	"seed_pechay": 8,
	"seed_tomato": 4,
	"seed_eggplant": 3,
	"seed_corn": 3,
	"seed_rice": 3,
	"wood": 0,
}

var evidence: Dictionary = {}


func get_selected_hotbar_item() -> Dictionary:
	return hotbar[clampi(selected_slot, 0, hotbar.size() - 1)]


func select_slot(index: int) -> void:
	selected_slot = clampi(index, 0, hotbar.size() - 1)
	hotbar_selection_changed.emit(selected_slot)


func equip_seed_on_slot(slot_idx: int, crop_id: String, label_name: String) -> bool:
	if slot_idx < 2 or slot_idx > 3:
		return false
	var icon_path := ("res://art/map01b/07_crops/seed_%s.png" % crop_id) if crop_id in ["sitaw", "kalabasa"] else ("res://art/map01a/05_crops/icons/seed_%s.png" % crop_id)
	hotbar[slot_idx] = {
		"id": "seed_" + crop_id,
		"label": label_name,
		"kind": "seed",
		"crop_id": crop_id,
		"icon": icon_path,
	}
	select_slot(slot_idx)
	inventory_changed.emit()
	return true


func equip_seed_on_slot4(crop_id: String, label_name: String) -> void:
	equip_seed_on_slot(3, crop_id, label_name)


func get_tool_tier(tool_key: String) -> int:
	return clampi(int(tool_tiers.get(tool_key, 1)), 1, MAX_TOOL_TIER)


func upgrade_tool(tool_key: String) -> bool:
	if not tool_tiers.has(tool_key):
		return false
	var cur := get_tool_tier(tool_key)
	if cur >= MAX_TOOL_TIER:
		return false
	tool_tiers[tool_key] = cur + 1
	tool_upgraded.emit(tool_key, cur + 1)
	inventory_changed.emit()
	return true


func add_item(item_id: String, qty: int = 1) -> void:
	if qty <= 0:
		return
	items[item_id] = int(items.get(item_id, 0)) + qty
	inventory_changed.emit()


func consume_item(item_id: String, qty: int = 1) -> bool:
	var have := int(items.get(item_id, 0))
	if have < qty:
		return false
	items[item_id] = have - qty
	inventory_changed.emit()
	return true


func get_item_count(item_id: String) -> int:
	return int(items.get(item_id, 0))


func add_pesos(amount: int) -> void:
	pesos = maxi(0, pesos + amount)
	pesos_changed.emit(pesos)


func add_farming_xp(amount: int) -> void:
	if amount <= 0:
		return
	farming_xp += amount
	var cap := MAX_FARMING_LEVEL if good_ending_unlocked else MAX_STORY_LEVEL
	while farming_level < cap and farming_xp >= get_xp_for_next_level():
		farming_xp -= get_xp_for_next_level()
		farming_level += 1
	xp_changed.emit(farming_level, farming_xp, get_xp_for_next_level())


func get_xp_for_next_level() -> int:
	return 40 + (farming_level - 1) * 25


func log_evidence(evidence_id: String, title: String, summary: String) -> void:
	if evidence.has(evidence_id):
		return
	evidence[evidence_id] = {
		"title": title,
		"summary": summary,
		"day": TimeManager.current_day,
	}
	evidence_logged.emit(evidence_id, title)
