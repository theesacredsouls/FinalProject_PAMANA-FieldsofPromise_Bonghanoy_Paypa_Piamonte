@tool
extends Node2D
class_name Map01BFarmGrid
## PAMANA MAP 01B: Official 8-Block (3-3-2) Post-Story Expanded Farming Grid (2304x1792)
## Aligned 1:1 over the 8 brown-bordered grass cultivation beds in `map01b_terrain_foundation.png`.
## Blocks 1-6 (Rows 1-2) open immediately after Good Ending; Block 7 unlocks via Lv.14 Field Expansion;
## Block 8 unlocks via Lv.15 Final Farm Expansion.

signal plot_updated(cell: Vector2i)
signal crop_planted(cell: Vector2i, crop_id: String)
signal crop_watered(cell: Vector2i)
signal crop_harvested(cell: Vector2i, crop_id: String, sell_value: int)
signal locked_block_touched(block_num: int, req_level: int)

const TEX_SOIL_DRY: Texture2D = preload("res://art/map01b/07_crops/soil_dry_32.png")
const TEX_SOIL_WET: Texture2D = preload("res://art/map01b/07_crops/soil_wet_32.png")

const CROP_SPRITES: Dictionary = {
	"pechay": [
		preload("res://art/map01a/05_crops/pechay_0.png"),
		preload("res://art/map01a/05_crops/pechay_1.png"),
		preload("res://art/map01a/05_crops/pechay_2.png"),
		preload("res://art/map01a/05_crops/pechay_3.png"),
	],
	"tomato": [
		preload("res://art/map01a/05_crops/tomato_0.png"),
		preload("res://art/map01a/05_crops/tomato_1.png"),
		preload("res://art/map01a/05_crops/tomato_2.png"),
		preload("res://art/map01a/05_crops/tomato_3.png"),
	],
	"eggplant": [
		preload("res://art/map01a/05_crops/eggplant_0.png"),
		preload("res://art/map01a/05_crops/eggplant_1.png"),
		preload("res://art/map01a/05_crops/eggplant_2.png"),
		preload("res://art/map01a/05_crops/eggplant_3.png"),
	],
	"corn": [
		preload("res://art/map01a/05_crops/corn_0.png"),
		preload("res://art/map01a/05_crops/corn_1.png"),
		preload("res://art/map01a/05_crops/corn_2.png"),
		preload("res://art/map01a/05_crops/corn_3.png"),
	],
	"rice": [
		preload("res://art/map01a/05_crops/rice_0.png"),
		preload("res://art/map01a/05_crops/rice_1.png"),
		preload("res://art/map01a/05_crops/rice_2.png"),
		preload("res://art/map01a/05_crops/rice_3.png"),
	],
	"sitaw": [
		preload("res://art/map01b/07_crops/sitaw_0.png"),
		preload("res://art/map01b/07_crops/sitaw_1.png"),
		preload("res://art/map01b/07_crops/sitaw_2.png"),
		preload("res://art/map01b/07_crops/sitaw_3.png"),
	],
	"kalabasa": [
		preload("res://art/map01b/07_crops/kalabasa_0.png"),
		preload("res://art/map01b/07_crops/kalabasa_1.png"),
		preload("res://art/map01b/07_crops/kalabasa_2.png"),
		preload("res://art/map01b/07_crops/kalabasa_3.png"),
	],
}

const CELL_SIZE := Vector2(32.0, 34.0)

const BLOCK_SPECS: Array[Dictionary] = [
	{"num": 1, "id": "block_1", "origin": Vector2(284, 605),  "cols": 12, "rows": 6, "x_off": 0,  "y_off": 0,  "flag": "", "req_lv": 10},
	{"num": 2, "id": "block_2", "origin": Vector2(797, 605),  "cols": 12, "rows": 6, "x_off": 12, "y_off": 0,  "flag": "", "req_lv": 10},
	{"num": 3, "id": "block_3", "origin": Vector2(1316, 605), "cols": 12, "rows": 6, "x_off": 24, "y_off": 0,  "flag": "", "req_lv": 10},
	{"num": 4, "id": "block_4", "origin": Vector2(289, 924),  "cols": 12, "rows": 6, "x_off": 0,  "y_off": 6,  "flag": "", "req_lv": 10},
	{"num": 5, "id": "block_5", "origin": Vector2(797, 924),  "cols": 12, "rows": 6, "x_off": 12, "y_off": 6,  "flag": "", "req_lv": 10},
	{"num": 6, "id": "block_6", "origin": Vector2(1316, 924), "cols": 12, "rows": 6, "x_off": 24, "y_off": 6,  "flag": "", "req_lv": 10},
	{"num": 7, "id": "block_7", "origin": Vector2(292, 1244), "cols": 16, "rows": 6, "x_off": 0,  "y_off": 12, "flag": "field_expansion_7", "req_lv": 14},
	{"num": 8, "id": "block_8", "origin": Vector2(941, 1244), "cols": 16, "rows": 6, "x_off": 16, "y_off": 12, "flag": "field_expansion_8", "req_lv": 15},
]

var catalog: Dictionary = {}
var plots: Dictionary = {}
var _cell_rects: Dictionary = {}
var _cell_block: Dictionary = {}
var _unlocked_flags: Dictionary = {}
var _sprinklers_active: bool = false
var _wind_time: float = 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not Engine.is_editor_hint():
		catalog = CropData.create_full_catalog()
	rebuild_grid()


func rebuild_grid() -> void:
	plots.clear()
	_cell_rects.clear()
	_cell_block.clear()
	for b: Dictionary in BLOCK_SPECS:
		var ox := int(b["x_off"])
		var oy := int(b["y_off"])
		var origin := b["origin"] as Vector2
		var cols := int(b["cols"])
		var rows := int(b["rows"])
		var bnum := int(b["num"])
		for r: int in range(rows):
			for c: int in range(cols):
				var cell := Vector2i(ox + c, oy + r)
				plots[cell] = _empty_plot()
				_cell_rects[cell] = Rect2(
					origin + Vector2(float(c) * CELL_SIZE.x, float(r) * CELL_SIZE.y),
					CELL_SIZE - Vector2(1.0, 1.0)
				)
				_cell_block[cell] = bnum
	queue_redraw()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_wind_time += delta * 2.0
	queue_redraw()


func _empty_plot() -> Dictionary:
	return {
		"tilled": false,
		"watered": false,
		"watered_today_xp": false,
		"crop_id": "",
		"watered_nights": 0,
		"mature": false,
	}


func sync_facility_flags(facs: Dictionary) -> void:
	_unlocked_flags = facs.duplicate(true)
	_sprinklers_active = bool(facs.get("sprinklers", false)) or bool(facs.get("irrigation_upgrade", false))
	if _sprinklers_active:
		for cell: Vector2i in plots.keys():
			var p := plots[cell] as Dictionary
			if bool(p.get("tilled", false)):
				p["watered"] = true
	queue_redraw()


func is_block_unlocked(block_num: int) -> bool:
	for b: Dictionary in BLOCK_SPECS:
		if int(b["num"]) == block_num:
			var flg := str(b["flag"])
			if flg.is_empty():
				return true
			return bool(_unlocked_flags.get(flg, false))
	return false


func is_cell_unlocked(cell: Vector2i) -> bool:
	return is_block_unlocked(int(_cell_block.get(cell, 0)))


func world_to_cell(world_pos: Vector2) -> Vector2i:
	for cell: Vector2i in _cell_rects.keys():
		if (_cell_rects[cell] as Rect2).grow(3.0).has_point(world_pos):
			return cell
	return Vector2i(-1, -1)


func get_cell_center(cell: Vector2i) -> Vector2:
	if _cell_rects.has(cell):
		return (_cell_rects[cell] as Rect2).get_center()
	return Vector2.ZERO


func is_valid_cell(cell: Vector2i) -> bool:
	return plots.has(cell)


func interact_cell(cell: Vector2i, tool_item: Dictionary) -> String:
	if not is_valid_cell(cell):
		return ""
	var bnum := int(_cell_block.get(cell, 1))
	if not is_block_unlocked(bnum):
		var req_lv := 14 if bnum == 7 else 15
		locked_block_touched.emit(bnum, req_lv)
		return "Cultivation Block %d unlocks via Level %d Field Expansion (Main Barn)." % [bnum, req_lv]

	var plot := plots[cell] as Dictionary
	var kind := str(tool_item.get("kind", ""))
	var item_id := str(tool_item.get("id", ""))

	if bool(plot["mature"]) and (item_id == "tool_harvest" or kind == "interact"):
		return _harvest_plot(cell)

	if item_id == "tool_hoe":
		if not bool(plot["tilled"]):
			var hoe_tier := InventoryManager.get_tool_tier("hoe") if InventoryManager.has_method("get_tool_tier") else 1
			plot["tilled"] = true
			if _sprinklers_active:
				plot["watered"] = true
			if hoe_tier >= 2:
				InventoryManager.add_farming_xp(1)
			if hoe_tier >= 3:
				var adj := cell + Vector2i(1, 0)
				if is_valid_cell(adj) and int(_cell_block.get(adj, -1)) == bnum and not bool(plots[adj]["tilled"]):
					plots[adj]["tilled"] = true
					if _sprinklers_active:
						plots[adj]["watered"] = true
					plot_updated.emit(adj)
			plot_updated.emit(cell)
			queue_redraw()
			return "Tilled soil (Improved Hoe)" if hoe_tier >= 2 else "Tilled soil"
		return ""

	if item_id == "tool_watering_can":
		if bool(plot["tilled"]) and not bool(plot["watered"]):
			var can_tier := InventoryManager.get_tool_tier("watering_can") if InventoryManager.has_method("get_tool_tier") else 1
			plot["watered"] = true
			if not bool(plot["watered_today_xp"]):
				plot["watered_today_xp"] = true
				InventoryManager.add_farming_xp(1)
			if can_tier >= 2:
				var adj_w := cell + Vector2i(1, 0)
				if is_valid_cell(adj_w) and int(_cell_block.get(adj_w, -1)) == bnum and bool(plots[adj_w]["tilled"]) and not bool(plots[adj_w]["watered"]):
					plots[adj_w]["watered"] = true
					if not bool(plots[adj_w]["watered_today_xp"]):
						plots[adj_w]["watered_today_xp"] = true
						InventoryManager.add_farming_xp(1)
					crop_watered.emit(adj_w)
					plot_updated.emit(adj_w)
			crop_watered.emit(cell)
			plot_updated.emit(cell)
			queue_redraw()
			return "Watered soil (+1 XP)"
		return ""

	if kind == "seed":
		var crop_id := str(tool_item.get("crop_id", ""))
		if bool(plot["tilled"]) and str(plot["crop_id"]) == "" and catalog.has(crop_id):
			var cdata: CropData = catalog[crop_id]
			if InventoryManager.consume_item(item_id, 1):
				plot["crop_id"] = crop_id
				plot["watered_nights"] = 0
				plot["mature"] = false
				if _sprinklers_active:
					plot["watered"] = true
				InventoryManager.add_farming_xp(cdata.xp_on_plant)
				crop_planted.emit(cell, crop_id)
				plot_updated.emit(cell)
				queue_redraw()
				return "Planted %s (+%d XP)" % [cdata.display_name, cdata.xp_on_plant]
			return "Out of %s" % str(tool_item.get("label", "seeds"))
		return "Till soil first!" if not bool(plot["tilled"]) else ""

	return ""


func _harvest_plot(cell: Vector2i) -> String:
	var plot := plots[cell] as Dictionary
	var crop_id := str(plot["crop_id"])
	if not catalog.has(crop_id):
		return ""
	var cdata: CropData = catalog[crop_id]
	var sickle_tier := InventoryManager.get_tool_tier("sickle") if InventoryManager.has_method("get_tool_tier") else 1
	var yield_qty := 1 + maxi(0, sickle_tier - 1)
	var bonus_xp := (sickle_tier - 1) * 2
	InventoryManager.add_item("produce_" + crop_id, yield_qty)
	InventoryManager.add_farming_xp(cdata.xp_on_harvest + bonus_xp)
	crop_harvested.emit(cell, crop_id, cdata.sell_price * yield_qty)

	if cdata.regrows:
		plot["mature"] = false
		plot["watered_nights"] = maxi(0, cdata.watered_nights_to_mature - cdata.regrow_nights)
	else:
		plot["crop_id"] = ""
		plot["watered_nights"] = 0
		plot["mature"] = false

	plot_updated.emit(cell)
	queue_redraw()
	return "Harvested %dx %s (+%d XP)" % [yield_qty, cdata.display_name, cdata.xp_on_harvest + bonus_xp]


func serialize() -> Array:
	var out: Array = []
	for cell: Vector2i in plots.keys():
		var p := plots[cell] as Dictionary
		if bool(p["tilled"]) or str(p["crop_id"]) != "":
			var copy := p.duplicate()
			copy["x"] = cell.x
			copy["y"] = cell.y
			out.append(copy)
	return out


func deserialize(arr: Array) -> void:
	rebuild_grid()
	for entry_v: Variant in arr:
		if not (entry_v is Dictionary):
			continue
		var entry := entry_v as Dictionary
		var cell := Vector2i(int(entry.get("x", -1)), int(entry.get("y", -1)))
		if plots.has(cell):
			plots[cell] = {
				"tilled": bool(entry.get("tilled", false)),
				"watered": bool(entry.get("watered", false)),
				"watered_today_xp": bool(entry.get("watered_today_xp", false)),
				"crop_id": str(entry.get("crop_id", "")),
				"watered_nights": int(entry.get("watered_nights", 0)),
				"mature": bool(entry.get("mature", false)),
			}
	queue_redraw()


func _draw() -> void:
	for b: Dictionary in BLOCK_SPECS:
		var bnum := int(b["num"])
		var origin := b["origin"] as Vector2
		var bw := float(int(b["cols"])) * CELL_SIZE.x
		var bh := float(int(b["rows"])) * CELL_SIZE.y
		if not is_block_unlocked(bnum):
			var lock_rect := Rect2(origin, Vector2(bw, bh))
			draw_rect(lock_rect, Color(0.14, 0.20, 0.11, 0.24))
			draw_rect(lock_rect, Color(0.68, 0.56, 0.34, 0.55), false, 2.0)

	for cell: Vector2i in _cell_rects.keys():
		var r := _cell_rects[cell] as Rect2
		var p := plots.get(cell, {}) as Dictionary
		var tilled := bool(p.get("tilled", false))
		var watered := bool(p.get("watered", false))
		var crop_id := str(p.get("crop_id", ""))

		if tilled:
			var soil_tex := TEX_SOIL_WET if watered else TEX_SOIL_DRY
			draw_texture_rect(soil_tex, r, false)
			if not crop_id.is_empty() and CROP_SPRITES.has(crop_id):
				var frames := CROP_SPRITES[crop_id] as Array
				var stage := 0
				if bool(p.get("mature", false)):
					stage = 3
				else:
					var cd: CropData = catalog.get(crop_id, null)
					var req := cd.watered_nights_to_mature if cd else 3
					var wn := int(p.get("watered_nights", 0))
					if wn >= maxi(1, req - 1):
						stage = 2
					elif wn >= 1:
						stage = 1
				var sp_tex := frames[clampi(stage, 0, frames.size() - 1)] as Texture2D
				if sp_tex:
					var sway := sin(_wind_time + float(cell.x) * 0.45 + float(cell.y) * 0.25) * 0.9
					var sz := sp_tex.get_size()
					var fit := minf(30.0 / maxf(sz.x, 1.0), 34.0 / maxf(sz.y, 1.0))
					var dw := sz.x * fit
					var dh := sz.y * fit
					var dst := Rect2(
						Vector2(r.position.x + (r.size.x - dw) * 0.5 + sway, r.end.y - dh - 1.0),
						Vector2(dw, dh)
					)
					draw_texture_rect(sp_tex, dst, false)
