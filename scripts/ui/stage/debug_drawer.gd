class_name DebugDrawer
extends Control
## 快捷调试侧栏（Light Sky Terrace 风格，严格 0px 直角）。
## 仅在 Debug 构建中挂载右上边缘 `DEV` 小标签，也可通过 `F12` 或 `` ` `` 键随时展开/收起。

signal jump_section_requested(section_key: String)
signal reload_scripts_requested()
signal skip_to_end_requested()
signal toggle_player_bg_requested()
signal preview_portrait_requested(expr_key: String)
signal preview_background_requested(bg_key: String)
signal clear_save_requested()
signal open_progress_tree_requested()

const DRAWER_WIDTH: float = 288.0

var _sans_font: SystemFont
var _mono_font: SystemFont
var _panel: PanelContainer
var _toggle_btn: Button
var _state_lbl: Label
var _portrait_opt: OptionButton
var _is_open: bool = false
var _use_external_toggle: bool = false
var _portrait_keys: Array[String] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_as_relative = false
	z_index = 100
	_sans_font = LightSkyTheme.create_sans_font(false, false)
	_mono_font = LightSkyTheme.create_mono_font(false, false)
	_build_ui()
	_layout_panel()
	if get_viewport() != null:
		get_viewport().size_changed.connect(_layout_panel)
	_set_open(false)


func toggle() -> void:
	_set_open(not _is_open)


func is_open() -> bool:
	return _is_open


func hide_builtin_toggle() -> void:
	_use_external_toggle = true
	if _toggle_btn != null:
		_toggle_btn.visible = false


func set_portrait_keys(keys: Array) -> void:
	_portrait_keys.clear()
	for k in keys:
		_portrait_keys.append(str(k))
	_portrait_keys.sort()
	if _portrait_opt != null:
		_portrait_opt.clear()
		for k in _portrait_keys:
			_portrait_opt.add_item(k)


func set_section_buttons(section_ids: Array[String], grid: GridContainer) -> void:
	for c in grid.get_children():
		c.queue_free()
	for sid in section_ids:
		var btn := _make_small_btn(sid)
		btn.pressed.connect(func() -> void: jump_section_requested.emit(sid))
		grid.add_child(btn)


func update_state(info_text: String) -> void:
	if _state_lbl != null:
		_state_lbl.text = info_text


func _layout_panel() -> void:
	if _panel == null:
		return
	var vp: Vector2 = get_viewport_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_panel.anchor_left = 0.0
	_panel.anchor_top = 0.0
	_panel.anchor_right = 0.0
	_panel.anchor_bottom = 0.0
	var h: float = maxf(240.0, vp.y - 86.0 - 180.0)
	_panel.position = Vector2(vp.x - DRAWER_WIDTH - 12.0, 86.0)
	_panel.size = Vector2(DRAWER_WIDTH, h)


func _set_open(open_now: bool) -> void:
	_is_open = open_now
	if open_now:
		_layout_panel()
		move_to_front()
	if _panel != null:
		_panel.visible = open_now
		if open_now:
			_panel.move_to_front()
	if _toggle_btn != null and not _use_external_toggle:
		_toggle_btn.text = "DEV ×" if open_now else "DEV"
		var right_offset: float = -DRAWER_WIDTH if open_now else 0.0
		_toggle_btn.offset_right = right_offset - 4.0
		_toggle_btn.offset_left = right_offset - 62.0


func _build_ui() -> void:
	# Small edge tab button
	_toggle_btn = Button.new()
	_toggle_btn.text = "DEV"
	_toggle_btn.anchor_left = 1.0
	_toggle_btn.anchor_right = 1.0
	_toggle_btn.anchor_top = 0.0
	_toggle_btn.anchor_bottom = 0.0
	_toggle_btn.offset_left = -62.0
	_toggle_btn.offset_right = -4.0
	_toggle_btn.offset_top = 86.0
	_toggle_btn.offset_bottom = 114.0
	_toggle_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_toggle_btn.add_theme_font_override("font", _mono_font)
	_toggle_btn.add_theme_font_size_override("font_size", 11)
	var tab_n := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.9), LightSkyTheme.COLOR_BORDER, 1, 6, 6, 2, 2)
	var tab_h := LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_BG_ACTIVE, LightSkyTheme.COLOR_SKY_BLUE, 1, 6, 6, 2, 2)
	_toggle_btn.add_theme_stylebox_override("normal", tab_n)
	_toggle_btn.add_theme_stylebox_override("hover", tab_h)
	_toggle_btn.add_theme_stylebox_override("pressed", tab_h)
	_toggle_btn.add_theme_stylebox_override("focus", tab_n)
	_toggle_btn.add_theme_color_override("font_color", LightSkyTheme.COLOR_NAVY)
	_toggle_btn.add_theme_color_override("font_hover_color", LightSkyTheme.COLOR_SKY_BLUE)
	_toggle_btn.pressed.connect(toggle)
	add_child(_toggle_btn)

	# Drawer panel
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(DRAWER_WIDTH, 240.0)
	_panel.add_theme_stylebox_override(
		"panel",
		LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.95), LightSkyTheme.COLOR_NAVY, 1, 12, 12, 10, 10)
	)
	add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)

	# Header
	var header_row := HBoxContainer.new()
	var header := Label.new()
	header.text = "✦ 快捷调试 · F12 / `"
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_theme_font_override("font", _mono_font)
	header.add_theme_font_size_override("font_size", 12)
	header.add_theme_color_override("font_color", LightSkyTheme.COLOR_NAVY)
	var close_btn := _make_small_btn("×")
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_END
	close_btn.custom_minimum_size = Vector2(24.0, 22.0)
	close_btn.pressed.connect(toggle)
	header_row.add_child(header)
	header_row.add_child(close_btn)
	vbox.add_child(header_row)

	# Live state label
	_state_lbl = Label.new()
	_state_lbl.text = "—"
	_state_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_state_lbl.add_theme_font_override("font", _mono_font)
	_state_lbl.add_theme_font_size_override("font_size", 10)
	_state_lbl.add_theme_color_override("font_color", LightSkyTheme.COLOR_TEXT_SUB)
	vbox.add_child(_state_lbl)

	# Section quick jump
	vbox.add_child(_make_section_label("章节速跳"))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 5)
	vbox.add_child(grid)
	var default_sections: Array[String] = [
		"ep00_0", "ep00_1", "ep00_2", "ep00_3", "ep00_4", "ep00_end",
		"ep01_1", "ep01_2", "ep01_3", "ep01_4", "ep01_end",
		"ep02_1", "ep02_2", "ep02_3", "ep02_4", "ep02_end",
		"ep03_1", "ep03_2", "ep03_3", "ep03_4", "ep03_end",
	]
	set_section_buttons(default_sections, grid)

	# Portrait preview
	vbox.add_child(_make_section_label("立绘速览"))
	_portrait_opt = OptionButton.new()
	_portrait_opt.add_theme_font_override("font", _mono_font)
	_portrait_opt.add_theme_font_size_override("font_size", 11)
	_portrait_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < _portrait_keys.size():
			preview_portrait_requested.emit(_portrait_keys[idx])
	)
	vbox.add_child(_portrait_opt)

	# Background switch
	vbox.add_child(_make_section_label("背景切换"))
	var bg_row := HBoxContainer.new()
	bg_row.add_theme_constant_override("separation", 6)
	var btn_bg_t := _make_small_btn("terrace_day")
	btn_bg_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_bg_t.pressed.connect(func() -> void: preview_background_requested.emit("terrace_day"))
	var btn_bg_s := _make_small_btn("studio_day")
	btn_bg_s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_bg_s.pressed.connect(func() -> void: preview_background_requested.emit("studio_day"))
	bg_row.add_child(btn_bg_t)
	bg_row.add_child(btn_bg_s)
	vbox.add_child(bg_row)

	# Quick actions
	vbox.add_child(_make_section_label("快捷操作"))
	var acts: Array[Array] = [
		["跳到本节末句", func() -> void: skip_to_end_requested.emit()],
		["切换 player_bg (fresh/c)", func() -> void: toggle_player_bg_requested.emit()],
		["重载 JSON 剧本", func() -> void: reload_scripts_requested.emit()],
		["打开 CI 进度树", func() -> void: open_progress_tree_requested.emit()],
		["清空本地存档", func() -> void: clear_save_requested.emit()],
	]
	for act in acts:
		var b := _make_small_btn(str(act[0]))
		b.pressed.connect(act[1] as Callable)
		vbox.add_child(b)


func _make_section_label(txt: String) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_override("font", _sans_font)
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", LightSkyTheme.COLOR_TEXT_MAIN)
	return lbl


func _make_small_btn(txt: String) -> Button:
	var btn := Button.new()
	btn.text = txt
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", _mono_font)
	btn.add_theme_font_size_override("font_size", 10)
	var n := LightSkyTheme.make_stylebox(Color(0.973, 0.980, 0.988, 1.0), LightSkyTheme.COLOR_BORDER, 1, 6, 6, 4, 4)
	var h := LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_BG_ACTIVE, LightSkyTheme.COLOR_SKY_BLUE, 1, 6, 6, 4, 4)
	btn.add_theme_stylebox_override("normal", n)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	btn.add_theme_stylebox_override("focus", n)
	btn.add_theme_color_override("font_color", LightSkyTheme.COLOR_TEXT_MAIN)
	btn.add_theme_color_override("font_hover_color", LightSkyTheme.COLOR_SKY_BLUE)
	return btn
