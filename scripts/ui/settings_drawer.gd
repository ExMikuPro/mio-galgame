extends Control
## 主标题页左侧滑出式设置抽屉（Light Sky Terrace，0px 直角，通透浅白玻璃底）。
## 保持右侧晴空露台与 Mio 立绘完整可见，设置即时写入 user://mio_settings.json。

signal settings_changed(settings: Dictionary)
signal language_changed(lang: String)
signal preview_voice_requested(lang: String)
signal clear_save_requested()
signal drawer_visibility_changed(is_open: bool)

const SETTINGS_PATH: String = "user://mio_settings.json"
const DRAWER_WIDTH: float = 620.0

const DEFAULT_SETTINGS: Dictionary = {
	"bgm_volume": 0.72,
	"voice_volume": 0.88,
	"sfx_volume": 0.75,
	"voice_lang": "ZH",
	"ui_lang": "ZH",
	"fullscreen": false,
	"text_speed": 0.65,
	"auto_interval": 0.45,
	"skip_unread": false,
	"editor_font_size": 15,
	"pin_preview": true,
	"auto_save": true,
	"mcp_enabled": false,
}

const COLOR_SKY_BLUE: Color = LightSkyTheme.COLOR_SKY_BLUE
const COLOR_NAVY: Color = LightSkyTheme.COLOR_NAVY
const COLOR_GOLD: Color = LightSkyTheme.COLOR_GOLD
const COLOR_TEXT_MAIN: Color = LightSkyTheme.COLOR_TEXT_MAIN
const COLOR_TEXT_SUB: Color = LightSkyTheme.COLOR_TEXT_SUB
const COLOR_BORDER: Color = LightSkyTheme.COLOR_BORDER
const COLOR_PASSED: Color = LightSkyTheme.COLOR_PASSED
const COLOR_ERROR: Color = LightSkyTheme.COLOR_ERROR

const TABS: Array[Dictionary] = [
	{"key": "audio", "label": "音频与语音", "en": "AUDIO"},
	{"key": "display", "label": "显示与阅读", "en": "DISPLAY"},
	{"key": "editor", "label": "编辑器与预览", "en": "EDITOR"},
	{"key": "system", "label": "系统与存档", "en": "SYSTEM"},
]

var _settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)
var _sans_font: SystemFont
var _mono_font: SystemFont
var _is_open: bool = false
var _active_tab: String = "audio"
var _slide_tween: Tween

var _backdrop: ColorRect
var _panel: PanelContainer
var _tab_buttons: Dictionary = {}
var _tab_indicators: Dictionary = {}
var _tab_pages: Dictionary = {}
var _sync_label: Label

# 动态控件引用（用于“恢复默认”与外部语言同步）
var _slider_controls: Dictionary = {}
var _toggle_buttons: Dictionary = {}
var _seg_groups: Dictionary = {}
var _speed_preview_lbl: Label
var _speed_preview_tween: Tween


static func load_settings() -> Dictionary:
	var result: Dictionary = DEFAULT_SETTINGS.duplicate(true)
	if not FileAccess.file_exists(SETTINGS_PATH):
		return result
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return result
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		for k in (parsed as Dictionary).keys():
			if result.has(k):
				result[k] = parsed[k]
	return result


func get_settings() -> Dictionary:
	return _settings.duplicate(true)


func is_drawer_open() -> bool:
	return _is_open


func set_ui_language_silent(lang: String) -> void:
	if lang != "ZH" and lang != "JA":
		return
	_settings["ui_lang"] = lang
	_refresh_seg_visual("ui_lang", lang)


func _ready() -> void:
	_settings = load_settings()
	_sans_font = LightSkyTheme.create_sans_font(true, true)
	_mono_font = LightSkyTheme.create_mono_font(true, true)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()
	_select_tab("audio")
	_apply_fullscreen_setting(bool(_settings.get("fullscreen", false)))


func _unhandled_input(event: InputEvent) -> void:
	if _is_open and event.is_action_pressed("ui_cancel"):
		close_drawer()
		get_viewport().set_input_as_handled()


func open_drawer() -> void:
	if _is_open:
		return
	_is_open = true
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.position.x = -DRAWER_WIDTH - 24.0
	_backdrop.modulate.a = 0.0

	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_backdrop, "modulate:a", 1.0, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_slide_tween.tween_property(_panel, "position:x", 0.0, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	drawer_visibility_changed.emit(true)


func close_drawer() -> void:
	if not _is_open:
		return
	_is_open = false
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.tween_property(_backdrop, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_slide_tween.tween_property(_panel, "position:x", -DRAWER_WIDTH - 24.0, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	drawer_visibility_changed.emit(false)
	await _slide_tween.finished
	if not _is_open and is_instance_valid(self):
		visible = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build_ui() -> void:
	# 右侧轻透点击遮罩（极浅雾白，不遮暗晴空和 Mio）
	_backdrop = ColorRect.new()
	_backdrop.name = "Backdrop"
	_backdrop.color = Color(0.059, 0.090, 0.165, 0.06)
	_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			close_drawer()
	)
	add_child(_backdrop)

	# 左侧抽屉主面板（严格 0px 直角，通透浅白底 + 右侧 1px 细边框）
	_panel = PanelContainer.new()
	_panel.name = "DrawerPanel"
	_panel.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
	_panel.offset_left = -DRAWER_WIDTH - 24.0
	_panel.offset_right = -24.0
	_panel.offset_top = 0.0
	_panel.offset_bottom = 0.0
	_panel.custom_minimum_size = Vector2(DRAWER_WIDTH, 0.0)
	var panel_sb := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.88), COLOR_BORDER, 0)
	panel_sb.border_width_right = 1
	_panel.add_theme_stylebox_override("panel", panel_sb)
	add_child(_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 0)
	_panel.add_child(root_vbox)

	# 顶部 2px 深藏蓝强调线
	var top_rule := ColorRect.new()
	top_rule.custom_minimum_size = Vector2(0.0, 2.0)
	top_rule.color = COLOR_NAVY
	top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(top_rule)

	var margin := MarginContainer.new()
	margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 36)
	margin.add_theme_constant_override("margin_right", 32)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	root_vbox.add_child(margin)

	var inner := VBoxContainer.new()
	inner.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 18)
	margin.add_child(inner)

	# 1. Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	inner.add_child(header)

	var star := Label.new()
	star.text = "✦"
	star.add_theme_font_override("font", _sans_font)
	star.add_theme_font_size_override("font_size", 16)
	star.add_theme_color_override("font_color", COLOR_GOLD)
	header.add_child(star)

	var en_lbl := Label.new()
	en_lbl.text = "CONFIG · 设置"
	en_lbl.size_flags_vertical = Control.SIZE_SHRINK_END
	en_lbl.add_theme_font_override("font", _mono_font)
	en_lbl.add_theme_font_size_override("font_size", 12)
	en_lbl.add_theme_color_override("font_color", COLOR_NAVY)
	header.add_child(en_lbl)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var btn_x := Button.new()
	btn_x.text = "×"
	btn_x.custom_minimum_size = Vector2(28.0, 28.0)
	btn_x.focus_mode = Control.FOCUS_NONE
	btn_x.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_x.add_theme_font_override("font", _sans_font)
	btn_x.add_theme_font_size_override("font_size", 15)
	var x_norm := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.72), Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.85), 1, 0, 0, 0, 0)
	var x_hov := LightSkyTheme.make_stylebox(Color(0.937, 0.965, 1.0, 0.95), COLOR_SKY_BLUE, 1, 0, 0, 0, 0)
	btn_x.add_theme_stylebox_override("normal", x_norm)
	btn_x.add_theme_stylebox_override("hover", x_hov)
	btn_x.add_theme_stylebox_override("pressed", x_hov)
	btn_x.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	btn_x.add_theme_color_override("font_hover_color", COLOR_NAVY)
	btn_x.pressed.connect(close_drawer)
	header.add_child(btn_x)

	# 2. 横向 4 分类 Tab 行（蓝金指示底线）
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 20)
	inner.add_child(tab_bar)

	for td in TABS:
		var tkey: String = str(td["key"])
		var tbtn := Button.new()
		tbtn.flat = true
		tbtn.focus_mode = Control.FOCUS_NONE
		tbtn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var empty_sb := LightSkyTheme.make_stylebox(Color.TRANSPARENT, Color.TRANSPARENT, 0, 0, 0, 4, 8)
		tbtn.add_theme_stylebox_override("normal", empty_sb)
		tbtn.add_theme_stylebox_override("hover", empty_sb)
		tbtn.add_theme_stylebox_override("pressed", empty_sb)
		tbtn.add_theme_stylebox_override("focus", empty_sb)
		tbtn.text = str(td["label"])
		tbtn.add_theme_font_override("font", _sans_font)
		tbtn.add_theme_font_size_override("font_size", 14)
		tbtn.pressed.connect(_select_tab.bind(tkey))

		var ind := ColorRect.new()
		ind.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		ind.offset_top = -2.0
		ind.offset_bottom = 0.0
		ind.color = COLOR_SKY_BLUE
		ind.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ind.visible = false
		tbtn.add_child(ind)

		tab_bar.add_child(tbtn)
		_tab_buttons[tkey] = tbtn
		_tab_indicators[tkey] = ind

	# 细分隔线
	inner.add_child(_make_gradient_divider())

	# 3. 中部可滚动内容区
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inner.add_child(scroll)

	var content_holder := VBoxContainer.new()
	content_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content_holder)

	_tab_pages["audio"] = _build_audio_page()
	_tab_pages["display"] = _build_display_page()
	_tab_pages["editor"] = _build_editor_page()
	_tab_pages["system"] = _build_system_page()
	for k in _tab_pages.keys():
		content_holder.add_child(_tab_pages[k])

	# 4. 底部操作栏（基线对齐）
	inner.add_child(_make_gradient_divider())
	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 12)
	inner.add_child(footer)

	_sync_label = Label.new()
	_sync_label.text = "● 本地已同步"
	_sync_label.add_theme_font_override("font", _mono_font)
	_sync_label.add_theme_font_size_override("font_size", 11)
	_sync_label.add_theme_color_override("font_color", COLOR_PASSED)
	footer.add_child(_sync_label)

	var f_sep := ColorRect.new()
	f_sep.custom_minimum_size = Vector2(1.0, 12.0)
	f_sep.color = COLOR_BORDER
	footer.add_child(f_sep)

	var btn_reset := _make_secondary_button("恢复默认", 11, 10, 5)
	btn_reset.pressed.connect(_reset_defaults)
	footer.add_child(btn_reset)

	var f_spacer := Control.new()
	f_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(f_spacer)

	var btn_apply := _make_primary_button("应用并返回", 13, 20, 8)
	btn_apply.pressed.connect(close_drawer)
	footer.add_child(btn_apply)


func _build_audio_page() -> VBoxContainer:
	var page := _make_page_vbox()
	page.add_child(_make_slider_row("bgm_volume", "背景音乐音量 (BGM)", "晴空露台与剧情章节环境音乐"))
	page.add_child(_make_hairline())
	page.add_child(_make_slider_row("voice_volume", "配音音量 (Voice)", "Mio 角色语音播报音量（本地 TTS）"))
	page.add_child(_make_hairline())
	page.add_child(_make_slider_row("sfx_volume", "UI 音效音量", "菜单悬停、点击切换与运行提示音"))
	page.add_child(_make_hairline())
	page.add_child(_make_segmented_row(
		"voice_lang", "语音语言", "切换 Mio 的对话语音包与台词语气",
		[{"val": "ZH", "text": "ZH 中文"}, {"val": "JA", "text": "JA 日语（傲）"}]
	))
	page.add_child(_make_hairline())
	var preview_row := _make_base_row("试听当前语音", "播放一句示例台词以确认音量与语言")
	var btn_prev := _make_secondary_button("▸ 试听语音", 12, 16, 6)
	btn_prev.pressed.connect(func() -> void:
		preview_voice_requested.emit(str(_settings.get("voice_lang", "ZH")))
	)
	preview_row.add_child(btn_prev)
	page.add_child(preview_row)

	# 轻量 Mio 台词预览条（对齐 Figma 06_Settings）
	var quote_box := PanelContainer.new()
	quote_box.add_theme_stylebox_override(
		"panel",
		LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.42), Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.9), 1, 16, 16, 12, 12)
	)
	var qv := VBoxContainer.new()
	qv.add_theme_constant_override("separation", 6)
	quote_box.add_child(qv)
	var qh := HBoxContainer.new()
	qh.add_theme_constant_override("separation", 6)
	qv.add_child(qh)
	var qstar := Label.new()
	qstar.text = "✦"
	qstar.add_theme_font_override("font", _sans_font)
	qstar.add_theme_font_size_override("font_size", 11)
	qstar.add_theme_color_override("font_color", COLOR_GOLD)
	qh.add_child(qstar)
	var qname := Label.new()
	qname.text = "Mio"
	qname.add_theme_font_override("font", _mono_font)
	qname.add_theme_font_size_override("font_size", 11)
	qname.add_theme_color_override("font_color", COLOR_NAVY)
	qh.add_child(qname)
	var qtag := Label.new()
	qtag.text = "VOICE PREVIEW"
	qtag.add_theme_font_override("font", _mono_font)
	qtag.add_theme_font_size_override("font_size", 9)
	qtag.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	qh.add_child(qtag)
	var qtext := Label.new()
	qtext.text = "「把配音调大一点的话……倒、倒也不是不行啦！」"
	qtext.add_theme_font_override("font", _sans_font)
	qtext.add_theme_font_size_override("font_size", 13)
	qtext.add_theme_color_override("font_color", COLOR_TEXT_MAIN)
	qv.add_child(qtext)
	page.add_child(quote_box)
	return page


func _build_display_page() -> VBoxContainer:
	var page := _make_page_vbox()
	page.add_child(_make_segmented_row(
		"ui_lang", "界面语言", "同步切换标题页与菜单显示语言",
		[{"val": "ZH", "text": "ZH"}, {"val": "JA", "text": "JA"}]
	))
	page.add_child(_make_hairline())
	page.add_child(_make_segmented_row(
		"fullscreen", "显示模式", "切换窗口化或全屏显示",
		[{"val": false, "text": "窗口化"}, {"val": true, "text": "全屏"}]
	))
	page.add_child(_make_hairline())
	page.add_child(_make_slider_row("text_speed", "文字流速", "对话打字机显示速度（慢 → 快）"))
	_speed_preview_lbl = Label.new()
	_speed_preview_lbl.text = "预览：「晴空露台的风很舒服……你敲代码的速度也不赖嘛。」"
	_speed_preview_lbl.add_theme_font_override("font", _sans_font)
	_speed_preview_lbl.add_theme_font_size_override("font_size", 11)
	_speed_preview_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	page.add_child(_speed_preview_lbl)
	page.add_child(_make_hairline())
	page.add_child(_make_slider_row("auto_interval", "自动播放间隔", "Auto 模式下每句停留时长"))
	page.add_child(_make_hairline())
	page.add_child(_make_toggle_row("skip_unread", "跳过未读对话", "允许 Skip 按钮快进尚未阅读的台词"))
	return page


func _build_editor_page() -> VBoxContainer:
	var page := _make_page_vbox()
	page.add_child(_make_segmented_row(
		"editor_font_size", "代码字号", "调整主舞台代码编辑器字体大小",
		[{"val": 14, "text": "14 px"}, {"val": 15, "text": "15 px"}, {"val": 17, "text": "17 px"}]
	))
	page.add_child(_make_hairline())
	page.add_child(_make_toggle_row("pin_preview", "独立预览窗口置顶", "运行 Mio 原生窗口时默认保持在最前"))
	page.add_child(_make_hairline())
	page.add_child(_make_toggle_row("auto_save", "自动保存进度", "每推进一段对话或通过关卡后自动写入存档"))
	page.add_child(_make_hairline())
	var hint_row := _make_base_row("快捷操作", "Cmd/Ctrl + Enter 运行代码  ·  Cmd/Ctrl + S 手动存档")
	var tag := Label.new()
	tag.text = "SHORTCUTS"
	tag.add_theme_font_override("font", _mono_font)
	tag.add_theme_font_size_override("font_size", 10)
	tag.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	hint_row.add_child(tag)
	page.add_child(hint_row)
	return page


func _build_system_page() -> VBoxContainer:
	var page := _make_page_vbox()
	var tts_row := _make_base_row("本地 TTS 状态", "离线语音库：EP00 中文 103 条 / 日语 60 条")
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override(
		"panel",
		LightSkyTheme.make_stylebox(Color(0.941, 0.992, 0.957, 0.95), Color(0.086, 0.639, 0.290, 0.45), 1, 10, 10, 4, 4)
	)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 6)
	badge.add_child(bh)
	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(6.0, 6.0)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.color = COLOR_PASSED
	bh.add_child(dot)
	var bl := Label.new()
	bl.text = "已就绪"
	bl.add_theme_font_override("font", _mono_font)
	bl.add_theme_font_size_override("font_size", 11)
	bl.add_theme_color_override("font_color", COLOR_PASSED)
	bh.add_child(bl)
	tts_row.add_child(badge)
	page.add_child(tts_row)
	page.add_child(_make_hairline())
	page.add_child(_make_toggle_row("mcp_enabled", "MCP 辅助提示", "允许在主舞台启用进阶报错诊断与自由提问"))
	page.add_child(_make_hairline())
	var clear_row := _make_base_row("清空本地存档", "删除 user://mio_save.json 并重置已通关记录")
	var btn_clear := _make_danger_button("清空存档", 12, 14, 6)
	btn_clear.pressed.connect(func() -> void:
		clear_save_requested.emit()
		_flash_sync("● 已清空本地存档", COLOR_GOLD)
	)
	clear_row.add_child(btn_clear)
	page.add_child(clear_row)
	return page


func _select_tab(target_key: String) -> void:
	_active_tab = target_key
	for k in _tab_pages.keys():
		var is_cur: bool = (k == target_key)
		(_tab_pages[k] as Control).visible = is_cur
		var btn: Button = _tab_buttons[k]
		btn.add_theme_color_override("font_color", COLOR_TEXT_MAIN if is_cur else COLOR_TEXT_SUB)
		btn.add_theme_color_override("font_hover_color", COLOR_TEXT_MAIN if is_cur else COLOR_SKY_BLUE)
		(_tab_indicators[k] as Control).visible = is_cur


func _make_page_vbox() -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.add_theme_constant_override("separation", 14)
	return vb


func _make_base_row(title: String, desc: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 3)
	var t_lbl := Label.new()
	t_lbl.text = title
	t_lbl.add_theme_font_override("font", _sans_font)
	t_lbl.add_theme_font_size_override("font_size", 14)
	t_lbl.add_theme_color_override("font_color", COLOR_TEXT_MAIN)
	left.add_child(t_lbl)
	var d_lbl := Label.new()
	d_lbl.text = desc
	d_lbl.add_theme_font_override("font", _sans_font)
	d_lbl.add_theme_font_size_override("font_size", 11)
	d_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	left.add_child(d_lbl)
	row.add_child(left)
	return row


func _make_slider_row(key: String, title: String, desc: String) -> HBoxContainer:
	var row := _make_base_row(title, desc)
	var right := HBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(right)

	var val: float = float(_settings.get(key, 0.75))
	var val_lbl := Label.new()
	val_lbl.custom_minimum_size = Vector2(40.0, 0.0)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.text = "%d%%" % int(round(val * 100.0))
	val_lbl.add_theme_font_override("font", _mono_font)
	val_lbl.add_theme_font_size_override("font_size", 12)
	val_lbl.add_theme_color_override("font_color", COLOR_SKY_BLUE)

	var slider := _DiamondSlider.new()
	slider.custom_minimum_size = Vector2(180.0, 24.0)
	slider.set_value_no_signal(val)
	slider.value_changed.connect(func(v: float) -> void:
		val_lbl.text = "%d%%" % int(round(v * 100.0))
		_settings[key] = v
		_save_and_emit()
		if key == "text_speed":
			_replay_speed_preview(v)
	)
	right.add_child(slider)
	right.add_child(val_lbl)
	_slider_controls[key] = {"slider": slider, "label": val_lbl}
	return row


func _make_toggle_row(key: String, title: String, desc: String) -> HBoxContainer:
	var row := _make_base_row(title, desc)
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(64.0, 26.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.add_theme_font_override("font", _mono_font)
	btn.add_theme_font_size_override("font_size", 11)
	btn.pressed.connect(func() -> void:
		var next_val: bool = not bool(_settings.get(key, false))
		_settings[key] = next_val
		_refresh_toggle_visual(key, next_val)
		_save_and_emit()
	)
	row.add_child(btn)
	_toggle_buttons[key] = btn
	_refresh_toggle_visual(key, bool(_settings.get(key, false)))
	return row


func _refresh_toggle_visual(key: String, is_on: bool) -> void:
	if not _toggle_buttons.has(key):
		return
	var btn: Button = _toggle_buttons[key]
	btn.text = "ON" if is_on else "OFF"
	var sb := LightSkyTheme.make_stylebox(
		COLOR_SKY_BLUE if is_on else Color(1.0, 1.0, 1.0, 0.72),
		COLOR_SKY_BLUE if is_on else COLOR_BORDER,
		1, 10, 10, 3, 3
	)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	btn.add_theme_color_override("font_color", Color.WHITE if is_on else COLOR_TEXT_SUB)
	btn.add_theme_color_override("font_hover_color", Color.WHITE if is_on else COLOR_TEXT_MAIN)


func _make_segmented_row(key: String, title: String, desc: String, options: Array) -> HBoxContainer:
	var row := _make_base_row(title, desc)
	var wrap := PanelContainer.new()
	wrap.add_theme_stylebox_override("panel", LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.75), COLOR_BORDER, 1))
	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 0)
	wrap.add_child(hbox)

	var entries: Array[Dictionary] = []
	for opt in options:
		var opt_val: Variant = opt["val"]
		var b := Button.new()
		b.text = str(opt["text"])
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_override("font", _sans_font)
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(func() -> void:
			_settings[key] = opt_val
			_refresh_seg_visual(key, opt_val)
			if key == "ui_lang":
				language_changed.emit(str(opt_val))
			elif key == "fullscreen":
				_apply_fullscreen_setting(bool(opt_val))
			_save_and_emit()
		)
		hbox.add_child(b)
		entries.append({"btn": b, "val": opt_val})

	row.add_child(wrap)
	_seg_groups[key] = entries
	_refresh_seg_visual(key, _settings.get(key))
	return row


func _refresh_seg_visual(key: String, current_val: Variant) -> void:
	if not _seg_groups.has(key):
		return
	var active_sb := LightSkyTheme.make_stylebox(COLOR_NAVY, COLOR_NAVY, 0, 11, 11, 5, 5)
	var idle_sb := LightSkyTheme.make_stylebox(Color.TRANSPARENT, Color.TRANSPARENT, 0, 11, 11, 5, 5)
	var hover_sb := LightSkyTheme.make_stylebox(Color(0.231, 0.510, 0.965, 0.12), Color.TRANSPARENT, 0, 11, 11, 5, 5)
	for entry in _seg_groups[key]:
		var b: Button = entry["btn"]
		var is_sel: bool = (entry["val"] == current_val)
		b.add_theme_stylebox_override("normal", active_sb if is_sel else idle_sb)
		b.add_theme_stylebox_override("hover", active_sb if is_sel else hover_sb)
		b.add_theme_stylebox_override("pressed", active_sb)
		b.add_theme_color_override("font_color", Color.WHITE if is_sel else COLOR_TEXT_SUB)
		b.add_theme_color_override("font_hover_color", Color.WHITE if is_sel else COLOR_TEXT_MAIN)


func _reset_defaults() -> void:
	_settings = DEFAULT_SETTINGS.duplicate(true)
	for k in _slider_controls.keys():
		var v: float = float(_settings[k])
		(_slider_controls[k]["slider"] as _DiamondSlider).set_value_no_signal(v)
		(_slider_controls[k]["label"] as Label).text = "%d%%" % int(round(v * 100.0))
	for k in _toggle_buttons.keys():
		_refresh_toggle_visual(k, bool(_settings[k]))
	for k in _seg_groups.keys():
		_refresh_seg_visual(k, _settings[k])
	_apply_fullscreen_setting(bool(_settings["fullscreen"]))
	language_changed.emit(str(_settings["ui_lang"]))
	_save_and_emit()
	_flash_sync("● 已恢复默认设置", COLOR_SKY_BLUE)


func _apply_fullscreen_setting(is_fs: bool) -> void:
	var target := DisplayServer.WINDOW_MODE_FULLSCREEN if is_fs else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target:
		DisplayServer.window_set_mode(target)


func _save_and_emit() -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_settings, "\t"))
		f.close()
	settings_changed.emit(get_settings())
	_flash_sync("● 已保存至本地", COLOR_PASSED)


func _replay_speed_preview(speed_norm: float) -> void:
	if _speed_preview_lbl == null:
		return
	if _speed_preview_tween != null and _speed_preview_tween.is_valid():
		_speed_preview_tween.kill()
	var sample: String = "预览：「晴空露台的风很舒服……你敲代码的速度也不赖嘛。」"
	_speed_preview_lbl.text = sample
	if speed_norm >= 0.99:
		_speed_preview_lbl.visible_characters = -1
		return
	var cps: float = lerpf(14.0, 57.0, clampf(speed_norm, 0.0, 1.0))
	var total: int = sample.length()
	var dur: float = maxf(0.18, float(total) / maxf(1.0, cps))
	_speed_preview_lbl.visible_characters = 0
	_speed_preview_tween = create_tween()
	_speed_preview_tween.tween_property(_speed_preview_lbl, "visible_characters", total, dur).set_trans(Tween.TRANS_LINEAR)
	_speed_preview_tween.tween_callback(func() -> void:
		if is_instance_valid(_speed_preview_lbl):
			_speed_preview_lbl.visible_characters = -1
	)


func _flash_sync(msg: String, color: Color) -> void:
	if _sync_label == null:
		return
	_sync_label.text = msg
	_sync_label.add_theme_color_override("font_color", color)


func _make_hairline() -> ColorRect:
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(0.0, 1.0)
	line.color = Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.55)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


func _make_gradient_divider() -> TextureRect:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	grad.colors = PackedColorArray([
		Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.55),
		Color(COLOR_GOLD.r, COLOR_GOLD.g, COLOR_GOLD.b, 0.48),
		Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.15),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.0, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 1
	var rect := TextureRect.new()
	rect.texture = tex
	rect.custom_minimum_size = Vector2(0.0, 1.0)
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect


func _make_primary_button(txt: String, fs: int, px: int, py: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", _sans_font)
	b.add_theme_font_size_override("font_size", fs)
	var n := LightSkyTheme.make_stylebox(COLOR_NAVY, COLOR_NAVY, 1, px, px, py, py)
	var h := LightSkyTheme.make_stylebox(COLOR_SKY_BLUE, COLOR_SKY_BLUE, 1, px, px, py, py)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	return b


func _make_secondary_button(txt: String, fs: int, px: int, py: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", _sans_font)
	b.add_theme_font_size_override("font_size", fs)
	var n := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.85), COLOR_BORDER, 1, px, px, py, py)
	var h := LightSkyTheme.make_stylebox(Color(0.937, 0.965, 1.0, 0.95), COLOR_SKY_BLUE, 1, px, px, py, py)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_color_override("font_color", COLOR_NAVY)
	b.add_theme_color_override("font_hover_color", COLOR_SKY_BLUE)
	return b


func _make_danger_button(txt: String, fs: int, px: int, py: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", _sans_font)
	b.add_theme_font_size_override("font_size", fs)
	var n := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.85), COLOR_ERROR, 1, px, px, py, py)
	var h := LightSkyTheme.make_stylebox(COLOR_ERROR, COLOR_ERROR, 1, px, px, py, py)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", h)
	b.add_theme_color_override("font_color", COLOR_ERROR)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	return b


## 统一菱形游标滑块（矢量直绘，锐利无锯齿，对齐 Light Sky Terrace 蓝金配色）
class _DiamondSlider extends Control:
	signal value_changed(value: float)

	var _value: float = 0.75
	var _dragging: bool = false
	var _hovered: bool = false

	func _init() -> void:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mouse_entered.connect(func() -> void:
			_hovered = true
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			_hovered = false
			queue_redraw()
		)

	func set_value_no_signal(v: float) -> void:
		_value = clampf(v, 0.0, 1.0)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
			if _dragging:
				_update_from_x(event.position.x)
				accept_event()
		elif event is InputEventMouseMotion and _dragging:
			_update_from_x(event.position.x)
			accept_event()

	func _update_from_x(x: float) -> void:
		var pad: float = 9.0
		var usable: float = maxf(1.0, size.x - pad * 2.0)
		var next_v: float = clampf((x - pad) / usable, 0.0, 1.0)
		if absf(next_v - _value) > 0.004:
			_value = next_v
			queue_redraw()
			value_changed.emit(_value)

	func _draw() -> void:
		var pad: float = 9.0
		var cy: float = size.y * 0.5
		var usable: float = maxf(1.0, size.x - pad * 2.0)
		var tx: float = pad + usable * _value

		# 轨道背景（未填充）
		draw_rect(Rect2(pad, cy - 1.5, usable, 3.0), Color(0.886, 0.910, 0.941, 1.0), true)
		# 已填充轨道（天空蓝）
		draw_rect(Rect2(pad, cy - 1.5, usable * _value, 3.0), LightSkyTheme.COLOR_SKY_BLUE, true)

		# 菱形游标（白底 + 天蓝描边 + 星金中心小菱形，对齐 Figma Diamond_slider_thumb）
		var r: float = 8.0 if (_dragging or _hovered) else 7.2
		var diamond := PackedVector2Array([
			Vector2(tx, cy - r),
			Vector2(tx + r, cy),
			Vector2(tx, cy + r),
			Vector2(tx - r, cy),
		])
		draw_colored_polygon(diamond, Color.WHITE)
		var closed := PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3], diamond[0]])
		draw_polyline(closed, LightSkyTheme.COLOR_SKY_BLUE, 1.9, true)
		var ir: float = 2.8
		var inner_diamond := PackedVector2Array([
			Vector2(tx, cy - ir),
			Vector2(tx + ir, cy),
			Vector2(tx, cy + ir),
			Vector2(tx - ir, cy),
		])
		draw_colored_polygon(inner_diamond, LightSkyTheme.COLOR_GOLD)
