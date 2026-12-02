extends Control
class_name CharacterSetupModal
## PAMANA Character Creation, Protagonist Switcher (Male/Female + Name), Prologue Trigger & Save/Load UI
## Opened cleanly with [C] from gameplay without crowding the HUD or blocking automated tests.

signal closed
signal replay_prologue_requested

var _panel: PanelContainer
var _name_edit: LineEdit
var _male_btn: Button
var _female_btn: Button
var _mc_preview: TextureRect
var _mc_summary_lbl: Label
var _status_lbl: Label
var _selected_gender: String = "male"


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(640, 360)
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()


func _build_ui() -> void:
	var dim := ColorRect.new()
	dim.position = Vector2.ZERO
	dim.size = Vector2(640, 360)
	dim.color = PamanaUITheme.COLOR_SCRIM
	add_child(dim)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)

	_panel = PanelContainer.new()
	_panel.position = Vector2(76, 32)
	_panel.size = Vector2(488, 296)
	_panel.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("ornate"))
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 7)
	_panel.add_child(vbox)

	var title_row := HBoxContainer.new()
	vbox.add_child(title_row)
	var title := Label.new()
	title.text = "PROTAGONIST SETUP & JOURNAL SAVE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 10)
	title.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	title_row.add_child(title)

	var close_b := Button.new()
	close_b.text = "Close [Esc]"
	PamanaUITheme.style_button(close_b, "secondary", Vector2(78, 22), "close")
	close_b.pressed.connect(close_modal)
	title_row.add_child(close_b)

	var choice_row := HBoxContainer.new()
	choice_row.add_theme_constant_override("separation", 10)
	vbox.add_child(choice_row)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 5)
	choice_row.add_child(left_col)

	var lbl_g := Label.new()
	lbl_g.text = "Choose Playable Protagonist:"
	lbl_g.add_theme_font_size_override("font_size", 9)
	lbl_g.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	left_col.add_child(lbl_g)

	var g_btns := HBoxContainer.new()
	g_btns.add_theme_constant_override("separation", 6)
	left_col.add_child(g_btns)
	_male_btn = Button.new()
	_male_btn.text = "Male (Marco)"
	PamanaUITheme.style_button(_male_btn, "secondary", Vector2(114, 24))
	_male_btn.pressed.connect(func(): _select_gender("male"))
	g_btns.add_child(_male_btn)

	_female_btn = Button.new()
	_female_btn.text = "Female (Lia)"
	PamanaUITheme.style_button(_female_btn, "secondary", Vector2(114, 24))
	_female_btn.pressed.connect(func(): _select_gender("female"))
	g_btns.add_child(_female_btn)

	var lbl_n := Label.new()
	lbl_n.text = "Protagonist Name:"
	lbl_n.add_theme_font_size_override("font_size", 9)
	lbl_n.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	left_col.add_child(lbl_n)

	_name_edit = LineEdit.new()
	_name_edit.text = "Marco"
	_name_edit.max_length = 18
	_name_edit.placeholder_text = "Enter character name..."
	PamanaUITheme.style_line_edit(_name_edit, false)
	left_col.add_child(_name_edit)

	var apply_b := Button.new()
	apply_b.text = "Confirm Protagonist & Name"
	PamanaUITheme.style_button(apply_b, "primary", Vector2(190, 24), "confirm")
	apply_b.pressed.connect(_apply_choice)
	left_col.add_child(apply_b)

	var prev_col := HBoxContainer.new()
	prev_col.add_theme_constant_override("separation", 8)
	choice_row.add_child(prev_col)

	var mc_wrap := PanelContainer.new()
	mc_wrap.custom_minimum_size = Vector2(92, 92)
	mc_wrap.add_theme_stylebox_override("panel", PamanaUITheme.make_panel_style("nested"))
	prev_col.add_child(mc_wrap)

	_mc_preview = TextureRect.new()
	_mc_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_mc_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mc_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mc_wrap.add_child(_mc_preview)

	_mc_summary_lbl = Label.new()
	_mc_summary_lbl.add_theme_font_size_override("font_size", 8)
	_mc_summary_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_FOREST)
	vbox.add_child(_mc_summary_lbl)

	var save_row := HBoxContainer.new()
	save_row.add_theme_constant_override("separation", 6)
	vbox.add_child(save_row)

	var save_b := Button.new()
	save_b.text = "Save Game"
	PamanaUITheme.style_button(save_b, "secondary", Vector2(96, 24), "save")
	save_b.pressed.connect(_on_save_pressed)
	save_row.add_child(save_b)

	var load_b := Button.new()
	load_b.text = "Load Save"
	PamanaUITheme.style_button(load_b, "secondary", Vector2(96, 24), "continue")
	load_b.pressed.connect(_on_load_pressed)
	save_row.add_child(load_b)

	var cp_b := Button.new()
	cp_b.text = "MQ6 Checkpoint"
	PamanaUITheme.style_button(cp_b, "secondary", Vector2(114, 24), "lock")
	cp_b.pressed.connect(_on_checkpoint_save)
	save_row.add_child(cp_b)

	var replay_b := Button.new()
	replay_b.text = "Cutscene #1"
	PamanaUITheme.style_button(replay_b, "secondary", Vector2(104, 24), "dialogue")
	replay_b.pressed.connect(func():
		close_modal()
		replay_prologue_requested.emit()
	)
	save_row.add_child(replay_b)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 8)
	_status_lbl.add_theme_color_override("font_color", PamanaUITheme.COLOR_INK)
	vbox.add_child(_status_lbl)


func open_modal() -> void:
	var ml := Engine.get_main_loop() as SceneTree
	var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
	if gsm:
		_selected_gender = str(gsm.get("mc_gender"))
		_name_edit.text = str(gsm.get("mc_name"))
	_refresh_previews()
	visible = true
	TimeManager.add_pause_reason("character_setup")
	PamanaUITheme.animate_modal_open(self, _panel)


func close_modal() -> void:
	if not visible:
		return
	visible = false
	TimeManager.remove_pause_reason("character_setup")
	closed.emit()


func _select_gender(g: String) -> void:
	_selected_gender = g
	if _name_edit.text == "Marco" or _name_edit.text == "Lia":
		_name_edit.text = "Lia" if g == "female" else "Marco"
	_refresh_previews()


func _refresh_previews() -> void:
	var mc_id := "PAM-MC-FEMALE" if _selected_gender == "female" else "PAM-MC-MALE"
	_mc_preview.texture = CharacterLibrary.get_portrait(mc_id, "happy")
	_mc_summary_lbl.text = "Selected Protagonist: %s (%s)" % [mc_id, "Female" if _selected_gender == "female" else "Male"]
	PamanaUITheme.style_button(_male_btn, "primary" if _selected_gender == "male" else "secondary", Vector2(114, 24))
	PamanaUITheme.style_button(_female_btn, "primary" if _selected_gender == "female" else "secondary", Vector2(114, 24))
	_male_btn.disabled = (_selected_gender == "male")
	_female_btn.disabled = (_selected_gender == "female")


func _apply_choice() -> void:
	var trimmed := _name_edit.text.strip_edges()
	if trimmed.is_empty():
		PamanaUITheme.style_line_edit(_name_edit, true)
		_status_lbl.text = "Please enter a non-empty protagonist name."
		return
	PamanaUITheme.style_line_edit(_name_edit, false)
	var ml := Engine.get_main_loop() as SceneTree
	var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
	if gsm and gsm.has_method("set_protagonist"):
		gsm.call("set_protagonist", _selected_gender, trimmed)
		_status_lbl.text = "Updated Protagonist: %s (%s)" % [
			str(gsm.get("mc_name")),
			_selected_gender.capitalize()
		]
	close_modal()


func _on_save_pressed() -> void:
	var ml := Engine.get_main_loop() as SceneTree
	var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
	var player := get_tree().current_scene.get_node_or_null("MapExplorerPlayer") as Node2D if get_tree() and get_tree().current_scene else null
	if gsm and bool(gsm.call("save_game", false, player)):
		_status_lbl.text = "Saved progress cleanly to user://pamana_save_v2.json!"
	else:
		_status_lbl.text = "Save failed."


func _on_load_pressed() -> void:
	var ml := Engine.get_main_loop() as SceneTree
	var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
	if gsm and bool(gsm.call("load_game", false)):
		close_modal()
	else:
		_status_lbl.text = "No saved game found yet."


func _on_checkpoint_save() -> void:
	var ml := Engine.get_main_loop() as SceneTree
	var gsm := ml.root.get_node_or_null("GameStateManager") if ml else null
	var player := get_tree().current_scene.get_node_or_null("MapExplorerPlayer") as Node2D if get_tree() and get_tree().current_scene else null
	if gsm and bool(gsm.call("save_game", true, player)):
		_status_lbl.text = "Protected Pre-Rescue Checkpoint captured!"
	else:
		_status_lbl.text = "Checkpoint save failed."
