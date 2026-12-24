class_name FileTreePanel
extends PanelContainer
## EP01+ 编辑器左侧文件树（Light Sky Terrace 浅色主题，严格 0px 直角）。
## 使用从 mio-vscode 复制的文件类型图标（res://assets/ui/file_icons/），
## 递归渲染 data/ep01_story.json 中的 `file_tree`，直观展示包结构与文件类型。

signal file_selected(entry: Dictionary)

const PANEL_WIDTH: float = 192.0
const ICON_SIZE: float = 15.0

const ICON_PATHS: Dictionary = {
	"mio": "res://assets/ui/file_icons/mio-file.png",
	"test": "res://assets/ui/file_icons/test-file.png",
	"mioi": "res://assets/ui/file_icons/mioi-file.png",
	"mochi": "res://assets/ui/file_icons/mochi-file.png",
	"mttd": "res://assets/ui/file_icons/mttd-file.png",
	"shio": "res://assets/ui/file_icons/shio-file.png",
	"pkg": "res://assets/ui/file_icons/mio.svg",
}

var _mono_font: SystemFont
var _sans_font: SystemFont
var _icon_cache: Dictionary = {}
var _rows_vbox: VBoxContainer
var _root_nodes: Array = []
var _expanded_dirs: Dictionary = {}
var _selected_path: String = ""
var _main_file_path: String = ""
var _row_buttons: Dictionary = {}
var _built: bool = false


func _ready() -> void:
	if _mono_font == null:
		_mono_font = LightSkyTheme.create_mono_font(false, false)
	if _sans_font == null:
		_sans_font = LightSkyTheme.create_sans_font(false, false)
	_ensure_built()


func setup(mono_font: SystemFont, sans_font: SystemFont) -> void:
	_mono_font = mono_font
	_sans_font = sans_font
	_ensure_built()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	custom_minimum_size = Vector2(PANEL_WIDTH, 0.0)
	size_flags_vertical = Control.SIZE_EXPAND_FILL

	var panel_sb := LightSkyTheme.make_stylebox(Color(0.973, 0.980, 0.988, 0.98), LightSkyTheme.COLOR_BORDER, 0, 0, 0, 0, 0)
	panel_sb.border_width_right = 1
	add_theme_stylebox_override("panel", panel_sb)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 0)
	add_child(root_vbox)

	# Header bar
	var header := PanelContainer.new()
	var hdr_sb := LightSkyTheme.make_stylebox(Color(0.945, 0.961, 0.976, 0.98), LightSkyTheme.COLOR_BORDER, 0, 10, 8, 6, 6)
	hdr_sb.border_width_bottom = 1
	header.add_theme_stylebox_override("panel", hdr_sb)
	root_vbox.add_child(header)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)
	header.add_child(hdr_row)

	var title_lbl := Label.new()
	title_lbl.text = "EXPLORER"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_override("font", _mono_font)
	title_lbl.add_theme_font_size_override("font_size", 10)
	title_lbl.add_theme_color_override("font_color", LightSkyTheme.COLOR_TEXT_SUB)
	hdr_row.add_child(title_lbl)

	var tag_lbl := Label.new()
	tag_lbl.text = "PKG"
	tag_lbl.add_theme_font_override("font", _mono_font)
	tag_lbl.add_theme_font_size_override("font_size", 9)
	tag_lbl.add_theme_color_override("font_color", LightSkyTheme.COLOR_SKY_BLUE)
	hdr_row.add_child(tag_lbl)

	# Scrollable list
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_vbox.add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 0)
	margin.add_theme_constant_override("margin_right", 0)
	margin.add_theme_constant_override("margin_top", 5)
	margin.add_theme_constant_override("margin_bottom", 8)
	scroll.add_child(margin)

	_rows_vbox = VBoxContainer.new()
	_rows_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_vbox.add_theme_constant_override("separation", 1)
	margin.add_child(_rows_vbox)


func set_tree_data(tree_data: Array) -> void:
	_ensure_built()
	_root_nodes = tree_data.duplicate(true)
	_expanded_dirs.clear()
	_selected_path = ""
	_main_file_path = ""
	_collect_initial_state(_root_nodes)
	if _selected_path.is_empty():
		_selected_path = _main_file_path
	_rebuild_rows()


func get_main_file_path() -> String:
	return _main_file_path


func select_main_file() -> void:
	if not _main_file_path.is_empty():
		_selected_path = _main_file_path
		_rebuild_rows()


func select_file_by_path(target: String, emit_selection: bool = true) -> bool:
	var found: Dictionary = _find_node_by_path_or_name(_root_nodes, target)
	if found.is_empty():
		return false
	var fpath: String = str(found.get("path", found.get("name", "")))
	_expand_parents_for(_root_nodes, fpath)
	_selected_path = fpath
	_rebuild_rows()
	if emit_selection:
		file_selected.emit(found)
	return true


func get_row_global_center(target: String) -> Vector2:
	var key: String = target
	if not _row_buttons.has(key):
		var found: Dictionary = _find_node_by_path_or_name(_root_nodes, target)
		if not found.is_empty():
			key = str(found.get("path", found.get("name", "")))
	if _row_buttons.has(key):
		var b: Control = _row_buttons[key] as Control
		if b != null and is_instance_valid(b):
			return b.get_global_rect().get_center()
	return Vector2(-1.0, -1.0)


func _find_node_by_path_or_name(items: Array, target: String) -> Dictionary:
	for item in items:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item
		var path: String = str(d.get("path", ""))
		var name_s: String = str(d.get("name", ""))
		if path == target or name_s == target:
			return d
		var children: Variant = d.get("children", [])
		if children is Array:
			var sub: Dictionary = _find_node_by_path_or_name(children as Array, target)
			if not sub.is_empty():
				return sub
	return {}


func _expand_parents_for(items: Array, target_path: String) -> bool:
	for item in items:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item
		var path: String = str(d.get("path", d.get("name", "")))
		if path == target_path:
			return true
		var children: Variant = d.get("children", [])
		if children is Array and _expand_parents_for(children as Array, target_path):
			_expanded_dirs[path] = true
			return true
	return false


static func get_default_ep01_tree(main_file_name: String) -> Array:
	return [
		{
			"name": "mio-project/",
			"path": "mio-project/",
			"kind": "dir",
			"expanded": true,
			"children": [
				{
					"name": main_file_name,
					"path": "mio-project/%s" % main_file_name,
					"kind": "file",
					"active": true,
				},
				{
					"name": "bunko/",
					"path": "mio-project/bunko/",
					"kind": "dir",
					"expanded": true,
					"children": [
						{
							"name": "kiso/",
							"path": "mio-project/bunko/kiso/",
							"kind": "dir",
							"expanded": true,
							"children": [
								{
									"name": "math/",
									"path": "mio-project/bunko/kiso/math/",
									"kind": "dir",
									"badge": "kiso",
									"expanded": false,
								}
							],
						}
					],
				},
			],
		}
	]


func _collect_initial_state(items: Array) -> void:
	for item in items:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item
		var kind: String = str(d.get("kind", "file"))
		var path: String = str(d.get("path", d.get("name", "")))
		if kind == "dir":
			_expanded_dirs[path] = bool(d.get("expanded", true))
			var children: Variant = d.get("children", [])
			if children is Array:
				_collect_initial_state(children as Array)
		elif bool(d.get("active", false)) and _main_file_path.is_empty():
			_main_file_path = path
			_selected_path = path


func _rebuild_rows() -> void:
	if _rows_vbox == null:
		return
	_row_buttons.clear()
	for c in _rows_vbox.get_children():
		c.queue_free()
	_append_nodes_recursive(_root_nodes, 0)


func _append_nodes_recursive(items: Array, depth: int) -> void:
	for item in items:
		if not (item is Dictionary):
			continue
		var d: Dictionary = item
		var kind: String = str(d.get("kind", "file"))
		var path: String = str(d.get("path", d.get("name", "")))
		_rows_vbox.add_child(_create_row(d, depth))
		if kind == "dir" and bool(_expanded_dirs.get(path, true)):
			var children: Variant = d.get("children", [])
			if children is Array:
				_append_nodes_recursive(children as Array, depth + 1)


func _create_row(entry: Dictionary, depth: int) -> Control:
	var kind: String = str(entry.get("kind", "file"))
	var path: String = str(entry.get("path", entry.get("name", "")))
	var display_name: String = str(entry.get("name", path))
	var badge: String = str(entry.get("badge", ""))
	var is_dir: bool = (kind == "dir")
	var is_selected: bool = (not is_dir and path == _selected_path)
	var is_expanded: bool = bool(_expanded_dirs.get(path, true))
	var is_physical_bunko: bool = (display_name == "bunko/" or display_name == "bunko")

	var btn := Button.new()
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0.0, 26.0)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn.clip_contents = true

	var bg_n: Color = LightSkyTheme.COLOR_BG_ACTIVE if is_selected else Color(1, 1, 1, 0.0)
	var bg_h: Color = LightSkyTheme.COLOR_BG_ACTIVE if is_selected else Color(0.231, 0.510, 0.965, 0.07)
	var sb_n := LightSkyTheme.make_stylebox(bg_n, LightSkyTheme.COLOR_SKY_BLUE, 0, 0, 5, 0, 0)
	var sb_h := LightSkyTheme.make_stylebox(bg_h, LightSkyTheme.COLOR_SKY_BLUE, 0, 0, 5, 0, 0)
	if is_selected:
		sb_n.border_width_left = 2
		sb_h.border_width_left = 2
	btn.add_theme_stylebox_override("normal", sb_n)
	btn.add_theme_stylebox_override("hover", sb_h)
	btn.add_theme_stylebox_override("pressed", sb_h)
	btn.add_theme_stylebox_override("focus", sb_n)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.offset_left = 7.0 + float(depth) * 10.0
	hbox.offset_right = -5.0
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 4)
	btn.add_child(hbox)

	if is_dir:
		var arrow := Label.new()
		arrow.text = "▾" if is_expanded else "▸"
		arrow.custom_minimum_size = Vector2(9.0, 0.0)
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		arrow.add_theme_font_override("font", _mono_font)
		arrow.add_theme_font_size_override("font_size", 10)
		arrow.add_theme_color_override("font_color", LightSkyTheme.COLOR_UNVISITED_LINE if is_physical_bunko else LightSkyTheme.COLOR_TEXT_SUB)
		arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		hbox.add_child(arrow)
	else:
		var icon_tex := _resolve_icon_texture(entry)
		if icon_tex != null:
			var icon_rect := TextureRect.new()
			icon_rect.texture = icon_tex
			icon_rect.custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hbox.add_child(icon_rect)

	var name_lbl := Label.new()
	name_lbl.text = display_name
	name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_lbl.add_theme_font_override("font", _mono_font)
	name_lbl.add_theme_font_size_override("font_size", 11)
	name_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var text_col: Color = LightSkyTheme.COLOR_TEXT_MAIN
	if is_physical_bunko:
		text_col = LightSkyTheme.COLOR_UNVISITED_LINE
	elif is_dir:
		text_col = LightSkyTheme.COLOR_NAVY
	elif not is_selected and (kind == "readonly" or kind == "test"):
		text_col = LightSkyTheme.COLOR_TEXT_SUB
	name_lbl.add_theme_color_override("font_color", text_col)
	hbox.add_child(name_lbl)

	if not badge.is_empty():
		hbox.add_child(_make_badge(badge, kind))

	if is_dir:
		btn.pressed.connect(func() -> void:
			_expanded_dirs[path] = not bool(_expanded_dirs.get(path, true))
			_rebuild_rows()
		)
	else:
		btn.pressed.connect(func() -> void:
			_selected_path = path
			_rebuild_rows()
			file_selected.emit(entry)
		)

	_row_buttons[path] = btn
	return btn


func _make_badge(text: String, kind: String) -> PanelContainer:
	var bg := Color(0.945, 0.961, 0.976, 1.0)
	var border := LightSkyTheme.COLOR_BORDER
	var fg := LightSkyTheme.COLOR_TEXT_SUB

	if text == "kiso":
		bg = Color(0.937, 0.965, 1.0, 1.0)
		border = Color(0.231, 0.510, 0.965, 0.45)
		fg = LightSkyTheme.COLOR_SKY_BLUE
	elif text == "独立包":
		bg = Color(1.0, 0.973, 0.922, 1.0)
		border = Color(0.851, 0.467, 0.024, 0.45)
		fg = LightSkyTheme.COLOR_GOLD
	elif text == "private":
		bg = Color(0.953, 0.957, 0.965, 1.0)
		border = LightSkyTheme.COLOR_BORDER
		fg = LightSkyTheme.COLOR_LOCKED
	elif kind == "test" or text == "mio test":
		bg = Color(0.941, 0.992, 0.957, 1.0)
		border = Color(0.086, 0.639, 0.290, 0.45)
		fg = LightSkyTheme.COLOR_PASSED

	var p := PanelContainer.new()
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", LightSkyTheme.make_stylebox(bg, border, 1, 3, 3, 1, 1))
	var lbl := Label.new()
	lbl.text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", _mono_font)
	lbl.add_theme_font_size_override("font_size", 8)
	lbl.add_theme_color_override("font_color", fg)
	p.add_child(lbl)
	return p


func _resolve_icon_texture(entry: Dictionary) -> Texture2D:
	var icon_key: String = str(entry.get("icon", ""))
	if icon_key.is_empty():
		var name_lower: String = str(entry.get("name", "")).to_lower()
		var kind: String = str(entry.get("kind", "file"))
		if name_lower.ends_with("_test.mio") or kind == "test":
			icon_key = "test"
		elif name_lower.ends_with(".mioi"):
			icon_key = "mioi"
		elif name_lower.ends_with(".mochi"):
			icon_key = "mochi"
		elif name_lower.ends_with(".mttd"):
			icon_key = "mttd"
		elif name_lower.ends_with(".shio"):
			icon_key = "shio"
		else:
			icon_key = "mio"

	if _icon_cache.has(icon_key):
		return _icon_cache[icon_key] as Texture2D

	var res_path: String = str(ICON_PATHS.get(icon_key, ICON_PATHS["mio"]))
	if not ResourceLoader.exists(res_path):
		return null
	var tex := load(res_path) as Texture2D
	_icon_cache[icon_key] = tex
	return tex
