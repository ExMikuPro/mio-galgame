class_name DialoguePresenter
extends RefCounted
## 对话框呈现器：
## - 逐字打字机动画（DIALOGUE_CHARS_PER_SEC）与延迟显示
## - 快进补全、自动播放计时
## - 历史记录（History Log）
## - 选项覆盖层（ChoiceOverlay）

const DIALOGUE_CHARS_PER_SEC: float = 34.0
const AUTO_PLAY_INTERVAL: float = 3.2
const MIN_CHARS_PER_SEC: float = 14.0
const MAX_CHARS_PER_SEC: float = 57.0 # 0.65 -> ~42.0 chars/sec
const MIN_AUTO_INTERVAL: float = 1.2
const MAX_AUTO_INTERVAL: float = 6.0  # 0.45 -> 3.36s

var _host: Control
var _dialogue_text: RichTextLabel
var _sans_font: SystemFont

var _pending_delay_tween: Tween
var _type_tween: Tween
var _typing_active: bool = false
var _pending_delay_active: bool = false
var _last_full_text: String = ""

var _chars_per_sec: float = DIALOGUE_CHARS_PER_SEC
var _auto_play_interval: float = AUTO_PLAY_INTERVAL
var _instant_text: bool = false

var _choice_box: VBoxContainer
var _waiting_for_choice: bool = false

var _history_log: Array[Dictionary] = []
var auto_play_enabled: bool = false
var _auto_play_timer: float = 0.0


func setup(host: Control, dialogue_text: RichTextLabel, sans_font: SystemFont) -> void:
	_host = host
	_dialogue_text = dialogue_text
	_sans_font = sans_font


func is_typing_active() -> bool:
	return _typing_active


func is_waiting_for_choice() -> bool:
	return _waiting_for_choice


func reset_auto_play_timer() -> void:
	_auto_play_timer = 0.0


func apply_settings(settings: Dictionary) -> void:
	if settings.has("text_speed"):
		var speed: float = clampf(float(settings.get("text_speed", 0.65)), 0.0, 1.0)
		if speed >= 0.99:
			_instant_text = true
			_chars_per_sec = 9999.0
		else:
			_instant_text = false
			_chars_per_sec = lerpf(MIN_CHARS_PER_SEC, MAX_CHARS_PER_SEC, speed)
	if settings.has("auto_interval"):
		var interval_norm: float = clampf(float(settings.get("auto_interval", 0.45)), 0.0, 1.0)
		_auto_play_interval = lerpf(MIN_AUTO_INTERVAL, MAX_AUTO_INTERVAL, interval_norm)


func tick_auto_play(delta: float, blocked: bool) -> bool:
	if not auto_play_enabled or blocked or _typing_active or _pending_delay_active:
		_auto_play_timer = 0.0
		return false
	_auto_play_timer += delta
	if _auto_play_timer >= _auto_play_interval:
		_auto_play_timer = 0.0
		return true
	return false


func clear_pending() -> void:
	if _pending_delay_tween != null and _pending_delay_tween.is_valid():
		_pending_delay_tween.kill()
	if _type_tween != null and _type_tween.is_valid():
		_type_tween.kill()
	_typing_active = false
	_pending_delay_active = false


func show_text(text: String, delay_sec: float = 0.0) -> void:
	clear_pending()
	_last_full_text = text
	if delay_sec > 0.0:
		_pending_delay_active = true
		_dialogue_text.text = ""
		_dialogue_text.visible_characters = 0
		_pending_delay_tween = _host.create_tween()
		_pending_delay_tween.tween_interval(delay_sec)
		_pending_delay_tween.tween_callback(func() -> void:
			start_typewriter(text)
		)
	else:
		start_typewriter(text)


func start_typewriter(full_text: String) -> void:
	_pending_delay_active = false
	if _type_tween != null and _type_tween.is_valid():
		_type_tween.kill()
	_last_full_text = full_text
	_dialogue_text.text = full_text
	if full_text.is_empty():
		_dialogue_text.visible_characters = -1
		_typing_active = false
		return
	if _instant_text:
		_dialogue_text.visible_characters = -1
		_typing_active = false
		return
	var total_chars: int = _dialogue_text.get_total_character_count()
	if total_chars <= 0:
		total_chars = full_text.length()
	_dialogue_text.visible_characters = 0
	_typing_active = true
	var duration: float = maxf(0.18, float(total_chars) / maxf(1.0, _chars_per_sec))
	_type_tween = _host.create_tween()
	_type_tween.tween_property(_dialogue_text, "visible_characters", total_chars, duration).set_trans(Tween.TRANS_LINEAR)
	_type_tween.tween_callback(func() -> void:
		_dialogue_text.visible_characters = -1
		_typing_active = false
	)


func finish_typewriter(fallback_text: String = "") -> void:
	if _type_tween != null and _type_tween.is_valid():
		_type_tween.kill()
	if _pending_delay_tween != null and _pending_delay_tween.is_valid():
		_pending_delay_tween.kill()
		var restored: String = fallback_text if not fallback_text.is_empty() else _last_full_text
		_dialogue_text.text = restored
	_dialogue_text.visible_characters = -1
	_typing_active = false
	_pending_delay_active = false


func show_choice_overlay(choice_entry: Dictionary, on_selected: Callable) -> void:
	_waiting_for_choice = true
	if _choice_box == null:
		_choice_box = VBoxContainer.new()
		_choice_box.name = "ChoiceOverlay"
		_choice_box.add_theme_constant_override("separation", 10)
		_choice_box.set_anchors_preset(Control.PRESET_CENTER)
		_choice_box.offset_left = -220.0
		_choice_box.offset_right = 220.0
		_choice_box.offset_top = -90.0
		_choice_box.offset_bottom = 90.0
		_host.add_child(_choice_box)
	for child in _choice_box.get_children():
		child.queue_free()

	var save_key: String = str(choice_entry.get("save_key", "player_bg"))
	var opts: Array = choice_entry.get("options", []) if choice_entry.get("options", []) is Array else []
	for opt_item in opts:
		if not (opt_item is Dictionary):
			continue
		var opt_d: Dictionary = opt_item
		var label_txt: String = str(opt_d.get("label", ""))
		var value_txt: String = str(opt_d.get("value", ""))
		var btn := Button.new()
		btn.text = "✦  %s" % label_txt
		btn.custom_minimum_size = Vector2(440.0, 46.0)
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.add_theme_font_override("font", _sans_font)
		btn.add_theme_font_size_override("font_size", 15)
		btn.add_theme_stylebox_override("normal", LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.94), LightSkyTheme.COLOR_BORDER, 1, 18, 18, 10, 10))
		btn.add_theme_stylebox_override("hover", LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_ACTIVE_LINE, LightSkyTheme.COLOR_SKY_BLUE, 1, 18, 18, 10, 10))
		btn.add_theme_stylebox_override("pressed", LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_NAVY, LightSkyTheme.COLOR_NAVY, 1, 18, 18, 10, 10))
		btn.add_theme_stylebox_override("focus", LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_ACTIVE_LINE, LightSkyTheme.COLOR_SKY_BLUE, 1, 18, 18, 10, 10))
		btn.add_theme_color_override("font_color", LightSkyTheme.COLOR_TEXT_MAIN)
		btn.add_theme_color_override("font_hover_color", LightSkyTheme.COLOR_SKY_BLUE)
		btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		btn.pressed.connect(on_selected.bind(save_key, value_txt))
		_choice_box.add_child(btn)
	_choice_box.visible = true


func hide_choice_overlay() -> void:
	_waiting_for_choice = false
	if _choice_box != null:
		_choice_box.visible = false


func record_history(entry: Dictionary) -> void:
	var text: String = str(entry.get("text", ""))
	if text.is_empty():
		return
	if _history_log.is_empty() or _history_log[_history_log.size() - 1].get("text", "") != text:
		_history_log.append(entry)


func get_history_text() -> String:
	var lines: Array[String] = []
	for item in _history_log:
		lines.append("[%s] %s" % [str(item.get("speaker", "Mio")), str(item.get("text", ""))])
	return "\n\n".join(PackedStringArray(lines))
