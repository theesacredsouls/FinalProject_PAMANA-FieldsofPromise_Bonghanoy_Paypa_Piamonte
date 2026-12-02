@tool
extends Node2D
class_name FarmPlotGrid
## PAMANA MAP 01A: Official 3-Plot Farm Grid Aligned 1:1 to Terrain Foundation (1024x900)
## Fits exactly over the 3 brown furrowed beds in `map01a_terrain_foundation.png`:
## - Plot 5 (West — Pechay):          origin (97, 560),  6 cols x 5 rows @ 36x33 px
## - Plot 6 (Center — Kamatis/Talong): origin (377, 560), 6 cols x 5 rows @ 36x33 px
## - Plot 7 (East — Mais/Palay):       origin (657, 560), 6 cols x 5 rows @ 36x33 px
## Strictly executes overnight crop growth BEFORE clearing daily watered state.

signal plot_updated(cell: Vector2i)
signal crop_planted(cell: Vector2i, crop_id: String)
signal crop_watered(cell: Vector2i)
signal crop_harvested(cell: Vector2i, crop_id: String, sell_value: int)
signal overnight_growth_completed(day: int, grown_count: int)

const TEX_TILLED_DRY: Texture2D = preload("res://art/map01a/04_soil_plots/soil_tilled_dry.png")
const TEX_TILLED_WET: Texture2D = preload("res://art/map01a/04_soil_plots/soil_tilled_watered.png")
const TEX_PARCHED_CRACKED: Texture2D = preload("res://art/map01a/04_soil_plots/soil_parched_cracked.png")
const TEX_BORDER_H: Texture2D = preload("res://art/map01a/04_soil_plots/border_h.png")
const TEX_BORDER_V: Texture2D = preload("res://art/map01a/04_soil_plots/border_v.png")
const TEX_CORNER_TL: Texture2D = preload("res://art/map01a/04_soil_plots/border_corner_tl.png")
const TEX_CORNER_TR: Texture2D = preload("res://art/map01a/04_soil_plots/border_corner_tr.png")
const TEX_CORNER_BL: Texture2D = preload("res://art/map01a/04_soil_plots/border_corner_bl.png")
const TEX_CORNER_BR: Texture2D = preload("res://art/map01a/04_soil_plots/border_corner_br.png")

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
}

const CELL_SIZE := Vector2(36.0, 33.0)

const PLOT_GROUPS: Array[Dictionary] = [
	{"id": "plot_5", "label": "Plot 5 (Pechay)", "origin": Vector2(97, 560), "cols": 6, "rows": 5, "x_offset": 0, "y_offset": 0},
	{"id": "plot_6", "label": "Plot 6 (Kamatis / Talong)", "origin": Vector2(377, 560), "cols": 6, "rows": 5, "x_offset": 6, "y_offset": 0},
	{"id": "plot_7", "label": "Plot 7 (Mais / Palay)", "origin": Vector2(657, 560), "cols": 6, "rows": 5, "x_offset": 12, "y_offset": 0},
]

@export_tool_button("Refresh Editor Preview", "Reload") var _refresh_preview_action: Callable = rebuild_grid

var catalog: Dictionary = {}
var plots: Dictionary = {}
var _cell_rects: Dictionary = {}
var _wind_time: float = 0.0
var neglected_mode: bool = true


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if not Engine.is_editor_hint():
		catalog = CropData.create_story_catalog()
	rebuild_grid()


func rebuild_grid() -> void:
	plots.clear()
	_cell_rects.clear()
	for grp: Dictionary in PLOT_GROUPS:
		var ox: int = int(grp["x_offset"])
		var oy: int = int(grp["y_offset"])
		var origin: Vector2 = grp["origin"] as Vector2
		var cols: int = int(grp["cols"])
		var rows: int = int(grp["rows"])
		for r in range(rows):
			for c in range(cols):
				var cell := Vector2i(ox + c, oy + r)
				plots[cell] = _empty_plot()
				_cell_rects[cell] = Rect2(
					origin + Vector2(float(c) * CELL_SIZE.x, float(r) * CELL_SIZE.y),
					CELL_SIZE - Vector2(1.0, 1.0)
				)
	queue_redraw()


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	_wind_time += delta * 2.1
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


func count_planted_watered_crops(target_crop: String = "") -> int:
	var n := 0
	for cell: Vector2i in plots.keys():
		var p: Dictionary = plots[cell]
		if str(p["crop_id"]) != "" and (target_crop.is_empty() or str(p["crop_id"]) == target_crop):
			if bool(p["watered"]) or int(p["watered_nights"]) > 0 or bool(p["mature"]):
				n += 1
	return n


func interact_cell(cell: Vector2i, tool_item: Dictionary) -> String:
	if not is_valid_cell(cell):
		return ""
	var plot: Dictionary = plots[cell]
	var kind: String = str(tool_item.get("kind", ""))
	var item_id: String = str(tool_item.get("id", ""))

	if bool(plot["mature"]) and (item_id == "tool_harvest" or kind == "interact"):
		return _harvest_plot(cell)

	if item_id == "tool_hoe":
		if not bool(plot["tilled"]):
			var hoe_tier := InventoryManager.get_tool_tier("hoe") if InventoryManager.has_method("get_tool_tier") else 1
			plot["tilled"] = true
			if hoe_tier >= 2:
				InventoryManager.add_farming_xp(1)
			if hoe_tier >= 3:
				var adj := cell + Vector2i(1, 0)
				if is_valid_cell(adj) and not bool(plots[adj]["tilled"]) and (adj.x / 6 == cell.x / 6):
					plots[adj]["tilled"] = true
					plot_updated.emit(adj)
			plot_updated.emit(cell)
			queue_redraw()
			return "Tilled soil (Tempered +1 XP)" if hoe_tier >= 2 else "Tilled soil"
		return ""

	if item_id == "tool_watering_can":
		if bool(plot["tilled"]) and not bool(plot["watered"]):
			var can_tier := InventoryManager.get_tool_tier("watering_can") if InventoryManager.has_method("get_tool_tier") else 1
			plot["watered"] = true
			if not bool(plot["watered_today_xp"]):
				plot["watered_today_xp"] = true
				InventoryManager.add_farming_xp(1)
			var extra_watered := false
			if can_tier >= 2:
				var adj_w := cell + Vector2i(1, 0)
				if is_valid_cell(adj_w) and bool(plots[adj_w]["tilled"]) and not bool(plots[adj_w]["watered"]) and (adj_w.x / 6 == cell.x / 6):
					plots[adj_w]["watered"] = true
					if not bool(plots[adj_w]["watered_today_xp"]):
						plots[adj_w]["watered_today_xp"] = true
						InventoryManager.add_farming_xp(1)
					crop_watered.emit(adj_w)
					plot_updated.emit(adj_w)
					extra_watered = true
			crop_watered.emit(cell)
			plot_updated.emit(cell)
			return "Watered 2 plots (+XP)!" if extra_watered else "Watered soil (+1 XP)"
		return ""

	if kind == "seed":
		var crop_id: String = str(tool_item.get("crop_id", ""))
		if bool(plot["tilled"]) and str(plot["crop_id"]) == "" and catalog.has(crop_id):
			var cdata: CropData = catalog[crop_id]
			if InventoryManager.consume_item(item_id, 1):
				plot["crop_id"] = crop_id
				plot["watered_nights"] = 0
				plot["mature"] = false
				InventoryManager.add_farming_xp(cdata.xp_on_plant)
				crop_planted.emit(cell, crop_id)
				plot_updated.emit(cell)
				return "Planted %s (+%d XP)" % [cdata.display_name, cdata.xp_on_plant]
			return "Out of %s" % str(tool_item.get("label", "seeds"))
		return "Till soil first!" if not bool(plot["tilled"]) else ""

	return ""


func _harvest_plot(cell: Vector2i) -> String:
	var plot: Dictionary = plots[cell]
	var crop_id: String = str(plot["crop_id"])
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
	return "Harvested %dx %s (+%d XP)" % [yield_qty, cdata.display_name, cdata.xp_on_harvest + bonus_xp]


func advance_overnight() -> int:
	var grown := 0
	for cell: Vector2i in plots.keys():
		var plot: Dictionary = plots[cell]
		if bool(plot["watered"]) and str(plot["crop_id"]) != "" and not bool(plot["mature"]):
			var cdata: CropData = catalog.get(str(plot["crop_id"]), null)
			if cdata:
				plot["watered_nights"] = int(plot["watered_nights"]) + 1
				grown += 1
				if int(plot["watered_nights"]) >= cdata.watered_nights_to_mature:
					plot["mature"] = true
		plot["watered"] = false
		plot["watered_today_xp"] = false

	overnight_growth_completed.emit(TimeManager.current_day, grown)
	queue_redraw()
	return grown


func populate_reference_showcase(stage: int) -> void:
	## Populates Plots 5, 6, 7 cleanly for reference-aligned preview (`[F6]`).
	for cell: Vector2i in plots.keys():
		plots[cell] = _empty_plot()
	if stage <= 0:
		queue_redraw()
		return
	var mature := (stage >= 2)
	for r in range(5):
		for c in range(6):
			# Plot 5: Pechay
			if r >= 1 and r <= 3 and c >= 1 and c <= 4 or mature:
				plots[Vector2i(c, r)] = {
					"tilled": true, "watered": true, "watered_today_xp": true,
					"crop_id": "pechay", "watered_nights": 2 if mature else 1, "mature": mature,
				}
			# Plot 6: Tomato & Eggplant rows
			if (r >= 1 and r <= 3 and c >= 1 and c <= 4) or mature:
				var cid := "tomato" if r < 3 else "eggplant"
				plots[Vector2i(6 + c, r)] = {
					"tilled": true, "watered": true, "watered_today_xp": true,
					"crop_id": cid, "watered_nights": 3 if mature else 1, "mature": mature,
				}
			# Plot 7: Corn & Rice rows
			if (r >= 1 and r <= 3 and c >= 1 and c <= 4) or mature:
				var cid2 := "corn" if c < 4 else "rice"
				plots[Vector2i(12 + c, r)] = {
					"tilled": true, "watered": true, "watered_today_xp": true,
					"crop_id": cid2, "watered_nights": 5 if mature else 2, "mature": mature,
				}
	queue_redraw()


func serialize() -> Array:
	var out: Array = []
	for cell: Vector2i in plots.keys():
		var p: Dictionary = plots[cell]
		if bool(p["tilled"]) or str(p["crop_id"]) != "":
			var copy := p.duplicate()
			copy["x"] = cell.x
			copy["y"] = cell.y
			out.append(copy)
	return out


func deserialize(saved_plots: Array) -> void:
	for cell: Vector2i in plots.keys():
		plots[cell] = _empty_plot()
	for entry: Variant in saved_plots:
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var d: Dictionary = entry
		var cell := Vector2i(int(d.get("x", 0)), int(d.get("y", 0)))
		if plots.has(cell):
			plots[cell] = {
				"tilled": bool(d.get("tilled", false)),
				"watered": bool(d.get("watered", false)),
				"watered_today_xp": bool(d.get("watered_today_xp", false)),
				"crop_id": str(d.get("crop_id", "")),
				"watered_nights": int(d.get("watered_nights", 0)),
				"mature": bool(d.get("mature", false)),
			}
	queue_redraw()


func _get_crop_stage(plot: Dictionary, cdata: CropData) -> int:
	if bool(plot["mature"]):
		return 3
	var watered_nights: int = int(plot["watered_nights"])
	if watered_nights <= 0:
		return 0
	var ratio := clampf(float(watered_nights) / float(maxi(1, cdata.watered_nights_to_mature)), 0.0, 1.0)
	return 2 if ratio >= 0.60 else 1


func _draw() -> void:
	# 1. Bamboo plot perimeter frames around each of the 3 official plots using Category 04 assets
	for grp: Dictionary in PLOT_GROUPS:
		var origin: Vector2 = grp["origin"] as Vector2
		var w: float = float(grp["cols"]) * CELL_SIZE.x
		var h: float = float(grp["rows"]) * CELL_SIZE.y
		var left := origin.x - 10.0
		var top := origin.y - 12.0
		var right := origin.x + w - 4.0
		var bottom := origin.y + h - 4.0

		draw_rect(Rect2(left + 2.0, bottom + 9.0, (right - left) + 8.0, 4.0), Color(0.06, 0.04, 0.02, 0.22), true)

		var x := left + 14.0
		while x < right - 6.0:
			var seg_w := minf(36.0, right - x)
			draw_texture_rect(TEX_BORDER_H, Rect2(x, top, seg_w, 13.0), false)
			draw_texture_rect(TEX_BORDER_H, Rect2(x, bottom - 2.0, seg_w, 13.0), false)
			x += 34.0

		var y := top + 12.0
		while y < bottom - 4.0:
			var seg_h := minf(34.0, bottom - y)
			draw_texture_rect(TEX_BORDER_V, Rect2(left, y, 10.0, seg_h), false)
			draw_texture_rect(TEX_BORDER_V, Rect2(right + 2.0, y, 10.0, seg_h), false)
			y += 32.0

		draw_texture_rect(TEX_CORNER_TL, Rect2(left - 2.0, top - 1.0, 16.0, 16.0), false)
		draw_texture_rect(TEX_CORNER_TR, Rect2(right - 2.0, top - 1.0, 16.0, 16.0), false)
		draw_texture_rect(TEX_CORNER_BL, Rect2(left - 2.0, bottom - 4.0, 16.0, 16.0), false)
		draw_texture_rect(TEX_CORNER_BR, Rect2(right - 2.0, bottom - 4.0, 16.0, 16.0), false)

	# 2. Tilled / watered furrow overlays (and neglected parched earth patches before tilling)
	for cell: Vector2i in plots.keys():
		var p: Dictionary = plots[cell]
		var rect: Rect2 = _cell_rects[cell]
		if bool(p["tilled"]):
			var tex_soil := TEX_TILLED_WET if bool(p["watered"]) else TEX_TILLED_DRY
			draw_texture_rect(tex_soil, rect.grow(0.5), false, Color(1, 1, 1, 0.96))
		elif neglected_mode and ((cell.x + cell.y * 2) % 3 == 0):
			draw_texture_rect(TEX_PARCHED_CRACKED, rect.grow(-1.0), false, Color(0.95, 0.90, 0.82, 0.72))

	# 3. Real Category 05 crop sprites bottom-aligned to each cell ridge
	for cell: Vector2i in plots.keys():
		var p: Dictionary = plots[cell]
		var crop_id: String = str(p["crop_id"])
		if crop_id == "" or not catalog.has(crop_id):
			continue
		var cdata: CropData = catalog[crop_id]
		var stage: int = _get_crop_stage(p, cdata)
		var rect: Rect2 = _cell_rects[cell]
		var sway_amp := 0.35 if stage == 0 else (0.75 if stage == 1 else 1.3)
		var sway := roundf(sin(_wind_time + float(cell.x) * 0.65 + float(cell.y) * 0.45) * sway_amp)

		if CROP_SPRITES.has(crop_id):
			var stages: Array = CROP_SPRITES[crop_id]
			var tex: Texture2D = stages[clampi(stage, 0, stages.size() - 1)]
			var draw_w := 34.0
			var draw_h := 36.0 if (crop_id == "pechay") else (42.0 if (crop_id == "tomato" or crop_id == "eggplant") else 48.0)
			var dst := Rect2(
				roundf(rect.get_center().x - draw_w * 0.5 + sway),
				roundf(rect.end.y - draw_h + 3.0),
				draw_w,
				draw_h
			)
			if stage >= 1:
				draw_rect(Rect2(rect.get_center().x - 10.0, rect.end.y - 4.0, 20.0, 3.0), Color(0.08, 0.05, 0.02, 0.32), true)
			draw_texture_rect(tex, dst, false)

			if bool(p["mature"]) and int(_wind_time * 2.4 + float(cell.x + cell.y)) % 2 == 0:
				var gp := dst.position + Vector2(draw_w * 0.68, 4.0)
				draw_rect(Rect2(gp, Vector2(3, 3)), Color("#fff3b0"), true)
