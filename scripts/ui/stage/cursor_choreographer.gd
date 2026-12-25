class_name CursorChoreographer
extends RefCounted
## Q 版小手指针编排器：
## - 精灵图裁剪（CURSOR_REGION / CURSOR_FINGERTIP_PIVOT）
## - play_intro_demo()：逐字手打代码并拖拽选中占位文本
## - finish_immediately()：点击快进时立即补全代码并定位指针
## - highlight_keyword()：移动指针并框选指定关键字

signal typing_state_changed(active: bool)

const CURSOR_REGION: Rect2 = Rect2(878.0, 280.0, 1002.0, 1034.0)
const CURSOR_SIZE: Vector2 = Vector2(36.0, 37.0)
const CURSOR_FINGERTIP_PIVOT: Vector2 = Vector2(2.4, 0.5)
const CURSOR_TEXTURE_PATH: String = "res://assets/ui/Anime_mouse_cursor_icon_pointing_4d3e7a95.png"
const CLICK_SFX_PATH: String = "res://assets/audio/mio_click.wav"
const CLICK_SFX_DB: float = -4.0

const TYPE_ORIGIN_OFFSET: Vector2 = Vector2(72.0, 26.0)
const LINE_HEIGHT: float = 28.0
const CHAR_WIDTH: float = 8.8

var _host: Node
var _cursor: TextureRect
var _code_edit: CodeEdit
var _parser: EP00ScriptParser
var _click_sfx_player: AudioStreamPlayer

var _tween: Tween
var _typing_active: bool = false
var _typing_full_code: String = ""
var _typing_select_text: String = ""


func setup(host: Node, cursor_rect: TextureRect, code_edit: CodeEdit, parser: EP00ScriptParser) -> void:
	_host = host
	_cursor = cursor_rect
	_code_edit = code_edit
	_parser = parser
	_setup_sprite()
	_setup_click_sfx()


func _setup_click_sfx() -> void:
	if _host == null or _click_sfx_player != null:
		return
	var stream: AudioStream = load(CLICK_SFX_PATH)
	if stream == null:
		return
	_click_sfx_player = AudioStreamPlayer.new()
	_click_sfx_player.name = "MioCursorClickSfx"
	_click_sfx_player.stream = stream
	_click_sfx_player.volume_db = CLICK_SFX_DB
	_host.add_child(_click_sfx_player)


func _play_click_sfx() -> void:
	if _click_sfx_player == null:
		return
	_click_sfx_player.stop()
	_click_sfx_player.play()


func _setup_sprite() -> void:
	var base_tex: Texture2D = load(CURSOR_TEXTURE_PATH)
	if base_tex != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = base_tex
		atlas.region = CURSOR_REGION
		_cursor.texture = atlas
	_cursor.size = CURSOR_SIZE
	_cursor.pivot_offset = CURSOR_FINGERTIP_PIVOT
	_cursor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cursor.visible = false


func is_typing_active() -> bool:
	return _typing_active


func _set_typing_active(active: bool) -> void:
	if _typing_active == active:
		return
	_typing_active = active
	typing_state_changed.emit(active)


func reset_typing_state() -> void:
	_set_typing_active(false)


func hide_cursor(fade_sec: float = 0.18) -> void:
	if _cursor == null or not _cursor.visible:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if fade_sec <= 0.0:
		_cursor.modulate.a = 0.0
		_cursor.visible = false
		return
	_tween = _host.create_tween()
	_tween.tween_property(_cursor, "modulate:a", 0.0, fade_sec).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void:
		_cursor.visible = false
	)


func play_intro_demo(section_key: String, target_code: String = "", select_text: String = "") -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()

	var code_to_type: String = target_code
	if code_to_type.is_empty():
		var sec: Dictionary = _parser.get_section(section_key)
		var lines: Array = sec.get("initial_code", [])
		if not lines.is_empty():
			code_to_type = "\n".join(PackedStringArray(lines))

	if code_to_type.is_empty():
		return

	var target_select: String = select_text
	if target_select.is_empty():
		var re := RegEx.new()
		re.compile("\"([^\"]+)\"")
		var m := re.search(code_to_type)
		if m != null:
			target_select = m.get_string(1)

	_set_typing_active(true)
	_typing_full_code = code_to_type
	_typing_select_text = target_select

	_code_edit.text = ""
	_code_edit.deselect()

	var editor_pos: Vector2 = _code_edit.global_position
	var start_pos: Vector2 = editor_pos + Vector2(360.0, 220.0)
	var type_origin: Vector2 = editor_pos + TYPE_ORIGIN_OFFSET

	_cursor.global_position = start_pos
	_cursor.rotation_degrees = 0.0
	_cursor.scale = Vector2.ONE
	_cursor.modulate.a = 0.0
	_cursor.visible = true

	_tween = _host.create_tween()
	_tween.tween_property(_cursor, "modulate:a", 1.0, 0.16)
	_tween.parallel().tween_property(_cursor, "global_position", type_origin, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	var cur_line: int = 0
	var cur_col: int = 0

	var typed_lines: PackedStringArray = code_to_type.split("\n")
	var match_pos: Vector2i = _find_text_position(typed_lines, target_select)
	var sel_line: int = match_pos.x
	var sel_col_start: int = match_pos.y
	var sel_col_end: int = sel_col_start + target_select.length() if sel_line >= 0 else -1

	var step_idx: int = 0
	var total_len: int = code_to_type.length()
	for i in range(total_len):
		var ch: String = code_to_type.substr(i, 1)
		var sub_str: String = code_to_type.substr(0, i + 1)
		if ch == "\n":
			cur_line += 1
			cur_col = 0
		else:
			cur_col += 1
		var cap_line: int = cur_line
		var cap_col: int = cur_col
		_tween.tween_callback(func() -> void:
			_code_edit.text = sub_str
			_code_edit.set_caret_line(cap_line)
			_code_edit.set_caret_column(cap_col)
		)
		var advance_x: float = minf(float(cur_col) * CHAR_WIDTH, 380.0)
		var advance_y: float = float(cur_line) * LINE_HEIGHT
		_tween.tween_property(_cursor, "global_position", type_origin + Vector2(advance_x, advance_y), 0.024)
		if step_idx % 4 == 0 and ch != "\n":
			_tween.parallel().tween_property(_cursor, "rotation_degrees", -7.0, 0.03)
			_tween.parallel().tween_property(_cursor, "scale", Vector2(0.94, 0.94), 0.03)
			_tween.tween_property(_cursor, "rotation_degrees", 0.0, 0.04)
			_tween.parallel().tween_property(_cursor, "scale", Vector2.ONE, 0.04)
		step_idx += 1

	if sel_line >= 0:
		var sel_y: float = float(sel_line) * LINE_HEIGHT
		var sel_start_pos: Vector2 = type_origin + Vector2(float(sel_col_start) * CHAR_WIDTH, sel_y)
		var sel_end_pos: Vector2 = type_origin + Vector2(float(sel_col_end) * CHAR_WIDTH, sel_y)
		_tween.tween_interval(0.14)
		_tween.tween_property(_cursor, "global_position", sel_start_pos, 0.24).set_trans(Tween.TRANS_SINE)
		_tween.tween_property(_cursor, "rotation_degrees", -8.0, 0.07)
		_tween.parallel().tween_property(_cursor, "scale", Vector2(0.94, 0.94), 0.07)
		_tween.tween_callback(func() -> void:
			_play_click_sfx()
			_code_edit.select(sel_line, sel_col_start, sel_line, sel_col_end)
		)
		_tween.tween_property(_cursor, "global_position", sel_end_pos, 0.24).set_trans(Tween.TRANS_SINE)
		_tween.tween_property(_cursor, "rotation_degrees", 0.0, 0.09)
		_tween.parallel().tween_property(_cursor, "scale", Vector2.ONE, 0.09)
		_tween.tween_property(_cursor, "global_position", sel_end_pos + Vector2(36.0, 32.0), 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(func() -> void:
		_set_typing_active(false)
	)
	_tween.tween_interval(0.9)
	_tween.tween_property(_cursor, "modulate:a", 0.0, 0.25).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void:
		_cursor.visible = false
	)


func finish_immediately() -> void:
	_set_typing_active(false)
	if _tween != null and _tween.is_valid():
		_tween.kill()

	if not _typing_full_code.is_empty():
		_code_edit.text = _typing_full_code

	var lines: PackedStringArray = _code_edit.text.replace("\r\n", "\n").split("\n")
	var match_pos: Vector2i = _find_text_position(lines, _typing_select_text)
	var sel_line: int = match_pos.x
	var sel_col_start: int = match_pos.y
	var sel_col_end: int = sel_col_start + _typing_select_text.length() if sel_line >= 0 else -1

	_cursor.rotation_degrees = 0.0
	_cursor.scale = Vector2.ONE
	_cursor.modulate.a = 1.0
	_cursor.visible = true

	var type_origin: Vector2 = _code_edit.global_position + TYPE_ORIGIN_OFFSET
	if sel_line >= 0:
		_code_edit.grab_focus()
		_code_edit.select(sel_line, sel_col_start, sel_line, sel_col_end)
		_code_edit.set_caret_line(sel_line)
		_code_edit.set_caret_column(sel_col_end)
		_cursor.global_position = type_origin + Vector2(float(sel_col_end) * CHAR_WIDTH + 36.0, float(sel_line) * LINE_HEIGHT + 32.0)
	elif not lines.is_empty():
		var last_li: int = lines.size() - 1
		_cursor.global_position = type_origin + Vector2(minf(float(lines[last_li].length()) * CHAR_WIDTH, 380.0) + 28.0, float(last_li) * LINE_HEIGHT + 26.0)


func highlight_keyword(section_key: String, keyword: String) -> void:
	if keyword.is_empty():
		return
	_set_typing_active(false)
	if _tween != null and _tween.is_valid():
		_tween.kill()

	if _code_edit.text.find(keyword) < 0:
		var sec: Dictionary = _parser.get_section(section_key)
		var init_lines: Array = sec.get("initial_code", [])
		if not init_lines.is_empty():
			_code_edit.text = "\n".join(PackedStringArray(init_lines))

	var lines: PackedStringArray = _code_edit.text.replace("\r\n", "\n").split("\n")
	var match_pos: Vector2i = _find_text_position(lines, keyword)
	var found_line: int = match_pos.x
	var found_col: int = match_pos.y
	if found_line < 0:
		return

	var col_end: int = found_col + keyword.length()
	var type_origin: Vector2 = _code_edit.global_position + TYPE_ORIGIN_OFFSET
	var sel_y: float = float(found_line) * LINE_HEIGHT
	var sel_start_pos: Vector2 = type_origin + Vector2(float(found_col) * CHAR_WIDTH, sel_y)
	var sel_end_pos: Vector2 = type_origin + Vector2(float(col_end) * CHAR_WIDTH, sel_y)

	if not _cursor.visible:
		_cursor.global_position = sel_start_pos + Vector2(180.0, 90.0)
		_cursor.modulate.a = 0.0
		_cursor.visible = true

	_tween = _host.create_tween()
	_tween.tween_property(_cursor, "modulate:a", 1.0, 0.14)
	_tween.parallel().tween_property(_cursor, "global_position", sel_start_pos, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_cursor, "rotation_degrees", -8.0, 0.07)
	_tween.parallel().tween_property(_cursor, "scale", Vector2(0.94, 0.94), 0.07)
	_tween.tween_callback(func() -> void:
		_play_click_sfx()
		_code_edit.grab_focus()
		_code_edit.select(found_line, found_col, found_line, col_end)
		_code_edit.set_caret_line(found_line)
		_code_edit.set_caret_column(col_end)
	)
	_tween.tween_property(_cursor, "global_position", sel_end_pos, 0.22).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(_cursor, "rotation_degrees", 0.0, 0.09)
	_tween.parallel().tween_property(_cursor, "scale", Vector2.ONE, 0.09)
	_tween.tween_property(_cursor, "global_position", sel_end_pos + Vector2(28.0, 26.0), 0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_interval(0.9)
	_tween.tween_property(_cursor, "modulate:a", 0.0, 0.25).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void:
		_cursor.visible = false
	)


## 移动 Q 版小手指针到指定关键字（可按 line_filter 限定所在行），选中后逐字替换为 new_text。
func replace_keyword_with_cursor(old_text: String, new_text: String, line_filter: String = "") -> bool:
	if old_text.is_empty():
		return false
	if _tween != null and _tween.is_valid():
		_tween.kill()

	var full_src: String = _code_edit.text.replace("\r\n", "\n")
	var lines: PackedStringArray = full_src.split("\n")
	var match_pos: Vector2i = _find_text_position(lines, old_text, line_filter)
	var found_line: int = match_pos.x
	var found_col: int = match_pos.y
	if found_line < 0:
		return false

	var col_end: int = found_col + old_text.length()
	var line_before: String = lines[found_line].substr(0, found_col)
	var line_after: String = lines[found_line].substr(col_end)
	var final_lines: PackedStringArray = lines.duplicate()
	final_lines[found_line] = line_before + new_text + line_after
	var final_code: String = "\n".join(final_lines)

	_set_typing_active(true)
	_typing_full_code = final_code
	_typing_select_text = new_text

	var type_origin: Vector2 = _code_edit.global_position + TYPE_ORIGIN_OFFSET
	var sel_y: float = float(found_line) * LINE_HEIGHT
	var sel_start_pos: Vector2 = type_origin + Vector2(float(found_col) * CHAR_WIDTH, sel_y)
	var sel_end_pos: Vector2 = type_origin + Vector2(float(col_end) * CHAR_WIDTH, sel_y)

	if not _cursor.visible:
		_cursor.global_position = sel_start_pos + Vector2(220.0, 110.0)
		_cursor.modulate.a = 0.0
		_cursor.visible = true

	_tween = _host.create_tween()
	_tween.tween_property(_cursor, "modulate:a", 1.0, 0.14)
	_tween.parallel().tween_property(_cursor, "global_position", sel_start_pos, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_cursor, "rotation_degrees", -8.0, 0.07)
	_tween.parallel().tween_property(_cursor, "scale", Vector2(0.94, 0.94), 0.07)
	_tween.tween_callback(func() -> void:
		_play_click_sfx()
		_code_edit.grab_focus()
		_code_edit.select(found_line, found_col, found_line, col_end)
		_code_edit.set_caret_line(found_line)
		_code_edit.set_caret_column(col_end)
	)
	_tween.tween_property(_cursor, "global_position", sel_end_pos, 0.24).set_trans(Tween.TRANS_SINE)
	_tween.tween_interval(0.18)

	# 逐字替换 old_text -> new_text
	for i in range(new_text.length()):
		var partial: String = new_text.substr(0, i + 1)
		var step_lines: PackedStringArray = lines.duplicate()
		step_lines[found_line] = line_before + partial + line_after
		var step_code: String = "\n".join(step_lines)
		var step_col: int = found_col + i + 1
		_tween.tween_callback(func() -> void:
			_code_edit.text = step_code
			_code_edit.set_caret_line(found_line)
			_code_edit.set_caret_column(step_col)
		)
		_tween.tween_property(_cursor, "global_position", type_origin + Vector2(float(step_col) * CHAR_WIDTH, sel_y), 0.09)
		_tween.parallel().tween_property(_cursor, "rotation_degrees", -7.0, 0.04)
		_tween.parallel().tween_property(_cursor, "scale", Vector2(0.94, 0.94), 0.04)
		_tween.tween_property(_cursor, "rotation_degrees", 0.0, 0.05)
		_tween.parallel().tween_property(_cursor, "scale", Vector2.ONE, 0.05)

	var new_end_pos: Vector2 = type_origin + Vector2(float(found_col + new_text.length()) * CHAR_WIDTH, sel_y)
	_tween.tween_property(_cursor, "global_position", new_end_pos + Vector2(34.0, 28.0), 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(func() -> void:
		_set_typing_active(false)
	)
	_tween.tween_interval(0.9)
	_tween.tween_property(_cursor, "modulate:a", 0.0, 0.25).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void:
		_cursor.visible = false
	)
	return true


## 在代码行数组中查找目标文本的首个 (line, column) 位置；未找到返回 Vector2i(-1, -1)。
func _find_text_position(lines: PackedStringArray, needle: String, line_filter: String = "") -> Vector2i:
	if needle.is_empty():
		return Vector2i(-1, -1)
	for li in range(lines.size()):
		if not line_filter.is_empty() and lines[li].find(line_filter) < 0:
			continue
		var col: int = lines[li].find(needle)
		if col >= 0:
			return Vector2i(li, col)
	return Vector2i(-1, -1)
