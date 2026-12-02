extends Control
class_name MQ5RecordsReviewModal
## PAMANA Main Quest 5 ("Before the Promise Breaks") — Approved Barangay Hall Records & Reporting UI
## Supports:
##   - "sq51": SQ 5.1 ("The Paper Trail") — Manual correspondence review + comparison with prior evidence (never auto-grants SQ4)
##   - "sq52": SQ 5.2 ("Where the Road Ends") — Manual matching of delivery designation NDD-SVR-021 to Restricted Annex (probable lead only)
##   - "sq53": SQ 5.3 ("No One Goes Alone") — Required evidence checklist submission to Kapitana Teresa (no checkpoint or MQ6 start)

signal closed
signal sq51_completed
signal sq52_verified
signal sq53_submitted

const C12_PARCHMENT := "res://art/ui/c12_journal/PAMANA_C12_parchment_page.png"

const SQ51_DOCS: Array[Dictionary] = [
	{
		"id": "doc_correspondence_chavez_a",
		"label": "Land Correspondence #A — NewDawn Municipal Filing",
		"source": "Barangay Hall Authenticated Correspondence Ledger (File BH-2025-14)",
		"body": "Signed municipal land correspondence authorizes NewDawn local operations under corporate directives from Mr. Chavez's headquarters through local intermediary Rogelio Vargas.",
		"req_evidence": "ev_newdawn_permit_notice",
	},
	{
		"id": "doc_correspondence_intermediary_b",
		"label": "Land Correspondence #B — Intermediary Acquisition Memo",
		"source": "Barangay Secretary Certified Copy (File BH-2025-19)",
		"body": "Follow-up memo directs local supervisors to expedite disputed riverside boundary parcels ahead of Elias's planned barangay assembly. Supports involvement through intermediaries (not a written confession).",
		"req_evidence": "ev_newdawn_vehicle_log",
	},
]

const SQ52_RECORDS: Array[Dictionary] = [
	{
		"id": "rec_delivery_ndd_svr_021",
		"label": "Delivery Designation NDD-SVR-021",
		"source": "Public Supplier & Vehicle Registry (NDD-SVR-021)",
		"body": "Matches Cargo Truck NDD-7390 and white NewDawn service pickups reported in Nico's testimony to unscheduled late-night drop-offs behind the northeast site yard.",
		"req_evidence": "ev_newdawn_vehicle_log",
	},
	{
		"id": "rec_annex_blueprint",
		"label": "Restricted Annex Utility & Access Filing",
		"source": "Barangay Public Works Archive (Parcel NDD-04 Annex)",
		"body": "Identifies the locked northeast Restricted Annex as the sole enclosed holding wing on the NDD-04 parcel. Supports a probable location pending official verification — no independent entry authorized.",
		"req_evidence": "ev_chavez_intermediary_link",
	},
]

var _mode: String = "sq51"
var _panel: PanelContainer
var _title_lbl: Label
var _subtitle_lbl: Label
var _items_box: VBoxContainer
var _detail_lbl: Label
var _status_lbl: Label
var _action_btn: Button
var _close_btn: Button


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _exit_tree() -> void:
	if TimeManager:
		TimeManager.remove_pause_reason("mq5_records_modal")


func _build_ui() -> void:
	var scrim := ColorRect.new()
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.color = Color(0.04, 0.08, 0.06, 0.72)
	add_child(scrim)

	_panel = PanelContainer.new()
	_panel.position = Vector2(54, 24)
	_panel.size = Vector2(532, 312)
	_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	add_child(_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 6)
	_panel.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)

	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 1)
	hdr.add_child(titles)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 11)
	_title_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	titles.add_child(_title_lbl)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.add_theme_font_size_override("font_size", 7)
	_subtitle_lbl.add_theme_color_override("font_color", Color("#5d4429"))
	titles.add_child(_subtitle_lbl)

	_close_btn = Button.new()
	_close_btn.text = "Close [Esc]"
	PamanaUITheme.style_button(_close_btn, "secondary", Vector2(78, 22), "close")
	_close_btn.pressed.connect(close_modal)
	hdr.add_child(_close_btn)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 8)
	vb.add_child(split)

	var left_wrap := PanelContainer.new()
	left_wrap.custom_minimum_size = Vector2(246, 176)
	left_wrap.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("nested"))
	split.add_child(left_wrap)

	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_wrap.add_child(left_scroll)

	_items_box = VBoxContainer.new()
	_items_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_items_box.add_theme_constant_override("separation", 5)
	left_scroll.add_child(_items_box)

	var right_wrap := PanelContainer.new()
	right_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_wrap.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("nested"))
	split.add_child(right_wrap)

	_detail_lbl = Label.new()
	_detail_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_detail_lbl.add_theme_font_size_override("font_size", 8)
	_detail_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	right_wrap.add_child(_detail_lbl)

	_status_lbl = Label.new()
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 8)
	_status_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	vb.add_child(_status_lbl)

	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_END
	foot.add_theme_constant_override("separation", 8)
	vb.add_child(foot)

	_action_btn = Button.new()
	PamanaUITheme.style_button(_action_btn, "primary", Vector2(230, 24), "confirm")
	_action_btn.pressed.connect(_on_primary_action)
	foot.add_child(_action_btn)


func open_mode(mode_id: String) -> void:
	_mode = mode_id
	visible = true
	TimeManager.add_pause_reason("mq5_records_modal")
	_refresh_view()
	PamanaUITheme.animate_modal_open(self, _panel)


func close_modal() -> void:
	if not visible:
		return
	visible = false
	TimeManager.remove_pause_reason("mq5_records_modal")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close_modal()


func _refresh_view() -> void:
	for c: Node in _items_box.get_children():
		c.queue_free()

	match _mode:
		"sq51":
			_title_lbl.text = "SQ 5.1 — AUTHENTICATED LAND CORRESPONDENCE"
			_subtitle_lbl.text = "Manually review both certified documents, then compare against your prior evidence."
			_populate_doc_list(SQ51_DOCS, "sq51_reviewed_docs")
			var rev := _get_reviewed_array("sq51_reviewed_docs")
			var has_prereqs := InventoryManager.evidence.has("ev_newdawn_permit_notice") and InventoryManager.evidence.has("ev_newdawn_vehicle_log")
			var ready := rev.size() >= SQ51_DOCS.size() and has_prereqs
			_action_btn.text = "Compare & Record Link to Chavez"
			_action_btn.disabled = not ready
			if not has_prereqs:
				_status_lbl.text = "Missing verified prior evidence (NewDawn Notice / Vehicle Log) — cannot complete comparison yet."
			elif rev.size() < SQ51_DOCS.size():
				_status_lbl.text = "Reviewed %d/%d correspondence entries. Click each document to inspect it." % [rev.size(), SQ51_DOCS.size()]
			else:
				_status_lbl.text = "Both entries reviewed! Click Compare to document the intermediary link to Chavez (separate from optional SQ4)."
		"sq52":
			_title_lbl.text = "SQ 5.2 — DELIVERY & ANNEX RECORD VERIFICATION"
			_subtitle_lbl.text = "Verify both authorized public records to establish a probable location (no restricted access)."
			_populate_doc_list(SQ52_RECORDS, "sq52_reviewed_records")
			var rev2 := _get_reviewed_array("sq52_reviewed_records")
			var has_prereqs2 := InventoryManager.evidence.has("ev_newdawn_vehicle_log") and InventoryManager.evidence.has("ev_chavez_intermediary_link")
			var ready2 := rev2.size() >= SQ52_RECORDS.size() and has_prereqs2
			_action_btn.text = "Verify Probable Annex Location"
			_action_btn.disabled = not ready2
			if not has_prereqs2:
				_status_lbl.text = "Missing prerequisite vehicle log or Chavez intermediary link — complete prior verification first."
			elif rev2.size() < SQ52_RECORDS.size():
				_status_lbl.text = "Reviewed %d/%d authorized records. Inspect each record before verification." % [rev2.size(), SQ52_RECORDS.size()]
			else:
				_status_lbl.text = "Records ready! Click Verify to confirm the probable location, then speak with Aling Rosa."
		"sq53":
			_title_lbl.text = "SQ 5.3 — OFFICIAL EVIDENCE REPORT TO KAPITANA TERESA"
			_subtitle_lbl.text = "Mandatory evidence checklist (optional Rescue Readiness preparations remain separate)."
			var missing := 0
			for ev_id: String in QuestManager.MQ5_MANDATORY_EVIDENCE_IDS:
				var present := InventoryManager.evidence.has(ev_id)
				if not present:
					missing += 1
				var row := Button.new()
				var ev_rec: Dictionary = (InventoryManager.evidence.get(ev_id, {}) as Dictionary) if present else {}
				var ev_title := str(ev_rec.get("title", ev_id))
				row.text = ("%s %s" % ["[✓]" if present else "[✗]", ev_title])
				PamanaUITheme.style_button(row, "secondary", Vector2(228, 24))
				row.pressed.connect(func():
					_detail_lbl.text = "%s\n\nStatus: %s\n%s" % [
						ev_title,
						"VERIFIED IN EVIDENCE JOURNAL" if present else "MISSING REQUIRED EVIDENCE",
						str(ev_rec.get("summary", "Not yet documented in your journal."))
					]
				)
				_items_box.add_child(row)
			_detail_lbl.text = "Mandatory Evidence Package (%d/%d verified).\n\nSubmitting this report arranges a lawful response through Kapitana Teresa and the proper authorities.\n\nOptional preparations (SQ1 Community Support, SQ4 Validated CEO Evidence, SQ5 Trusted Rescue Backup) are NOT required to finish MQ5 and no MQ6 checkpoint is created here." % [
				QuestManager.MQ5_MANDATORY_EVIDENCE_IDS.size() - missing,
				QuestManager.MQ5_MANDATORY_EVIDENCE_IDS.size(),
			]
			_action_btn.text = "Submit Verified Report to Kapitana"
			_action_btn.disabled = (missing > 0) or QuestManager.completed_subquests.has("5.3")
			if QuestManager.completed_subquests.has("5.3"):
				_status_lbl.text = "Official report already submitted. Gather at the Barangay Hall center marker."
			elif missing > 0:
				_status_lbl.text = "Incomplete report: %d mandatory evidence item(s) missing." % missing
			else:
				_status_lbl.text = "All 5 mandatory evidence entries verified. Ready to submit to Kapitana Teresa."


func _populate_doc_list(docs: Array[Dictionary], state_key: String) -> void:
	var reviewed := _get_reviewed_array(state_key)
	for doc: Dictionary in docs:
		var doc_id := str(doc["id"])
		var is_read := reviewed.has(doc_id)
		var btn := Button.new()
		btn.text = "%s %s" % ["[✓]" if is_read else "[•]", str(doc["label"])]
		PamanaUITheme.style_button(btn, "secondary", Vector2(228, 28))
		btn.pressed.connect(func(): _inspect_doc(doc, state_key))
		_items_box.add_child(btn)
	if _detail_lbl.text.strip_edges().is_empty():
		_detail_lbl.text = "Select a certified record on the left to inspect its source label and contents."


func _get_reviewed_array(state_key: String) -> Array:
	var arr: Variant = GameStateManager.mq5_state.get(state_key, [])
	if not (arr is Array):
		GameStateManager.mq5_state[state_key] = []
		return GameStateManager.mq5_state[state_key] as Array
	return arr as Array


func inspect_document_by_id(doc_id: String) -> bool:
	## Deterministic helper for both UI clicks and automated runtime acceptance checks.
	var list := SQ51_DOCS if _mode == "sq51" else SQ52_RECORDS
	var key := "sq51_reviewed_docs" if _mode == "sq51" else "sq52_reviewed_records"
	for doc: Dictionary in list:
		if str(doc["id"]) == doc_id:
			_inspect_doc(doc, key)
			return true
	return false


func _inspect_doc(doc: Dictionary, state_key: String) -> void:
	var doc_id := str(doc["id"])
	var rev := _get_reviewed_array(state_key)
	if not rev.has(doc_id):
		rev.append(doc_id)
	var req_ev := str(doc.get("req_evidence", ""))
	var ev_ok := req_ev.is_empty() or InventoryManager.evidence.has(req_ev)
	PamanaUITheme.play_sfx("page")
	_detail_lbl.text = "%s\nSource: %s\nPrior Reference (%s): %s\n\n%s" % [
		str(doc["label"]),
		str(doc["source"]),
		req_ev,
		"MATCHED IN JOURNAL" if ev_ok else "MISSING",
		str(doc["body"]),
	]
	_refresh_view()


func trigger_primary_action_for_test() -> bool:
	if _action_btn == null or _action_btn.disabled:
		return false
	_on_primary_action()
	return true


func _on_primary_action() -> void:
	PamanaUITheme.play_sfx("confirm")
	match _mode:
		"sq51":
			GameStateManager.mq5_state["sq51_compared"] = true
			if QuestManager.commit_sq51_link():
				close_modal()
				sq51_completed.emit()
		"sq52":
			var rev2 := _get_reviewed_array("sq52_reviewed_records")
			if rev2.size() >= SQ52_RECORDS.size() and InventoryManager.evidence.has("ev_newdawn_vehicle_log") and InventoryManager.evidence.has("ev_chavez_intermediary_link"):
				GameStateManager.mq5_state["sq52_records_verified"] = true
				close_modal()
				sq52_verified.emit()
		"sq53":
			if QuestManager.commit_sq53_report():
				close_modal()
				sq53_submitted.emit()
