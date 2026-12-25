extends Control
## 04_CI_Progress_Tree 主控制器 — EP00 横向 DAG 进度树（Light Sky Terrace，1440×900，0px 直角）。
## 运行时从 `res://data/ep00_story.json` 读取节点标题、选项文案、台词预览、关键字与 `.mio` 文件名。
## 【导出提醒】打包导出时请在 `export_presets.cfg` 的 `include_filter` 中包含 `*.json`。

signal jump_requested(node_id: String)

const TITLE_SCENE: String = "res://scenes/01_Title_Screen.tscn"
const MAIN_STAGE_SCENE: String = "res://scenes/02_Main_Stage_Normal.tscn"
const CI_BGM_PATH: String = "res://assets/audio/Blueprint Skies.wav"
const BGM_TARGET_DB: float = -8.0
const BGM_SILENT_DB: float = -36.0
const BGM_FADE_IN_SEC: float = 1.2
const BGM_FADE_OUT_SEC: float = 0.45
const SCRIPT_PATHS: Array[String] = EP00ScriptParser.ALL_SCRIPT_PATHS

var _bgm_player: AudioStreamPlayer
var _bgm_tween: Tween
var _is_leaving: bool = false

# Design palette tokens (reused from LightSkyTheme)
const COLOR_SKY_BLUE: Color = LightSkyTheme.COLOR_SKY_BLUE
const COLOR_NAVY: Color = LightSkyTheme.COLOR_NAVY
const COLOR_GOLD: Color = LightSkyTheme.COLOR_GOLD
const COLOR_TEXT_MAIN: Color = LightSkyTheme.COLOR_TEXT_MAIN
const COLOR_TEXT_SUB: Color = LightSkyTheme.COLOR_TEXT_SUB
const COLOR_BORDER: Color = LightSkyTheme.COLOR_BORDER
const COLOR_PASSED: Color = LightSkyTheme.COLOR_PASSED
const COLOR_ERROR: Color = LightSkyTheme.COLOR_ERROR
const COLOR_LOCKED: Color = LightSkyTheme.COLOR_LOCKED
const COLOR_UNVISITED_LINE: Color = LightSkyTheme.COLOR_UNVISITED_LINE

const COLOR_BG_WHITE_96: Color = LightSkyTheme.COLOR_BG_WHITE_96
const COLOR_BG_WHITE_92: Color = LightSkyTheme.COLOR_BG_WHITE_92
const COLOR_BG_PASSED: Color = LightSkyTheme.COLOR_BG_PASSED
const COLOR_BG_ACTIVE: Color = LightSkyTheme.COLOR_BG_ACTIVE
const COLOR_BG_UNVISITED: Color = LightSkyTheme.COLOR_BG_UNVISITED
const COLOR_BG_LOCKED: Color = LightSkyTheme.COLOR_BG_LOCKED

var _sans_font: SystemFont
var _mono_font: SystemFont

var _parser: EP00ScriptParser
var _save_manager: SaveManager
var _node_map: Dictionary = {}
var _resolved_content: Dictionary = {}
var _node_buttons: Dictionary = {}
var _statuses: Dictionary = {}
var _selected_id: String = ""
var _upstream_set: Dictionary = {}
var _downstream_set: Dictionary = {}

# Drag-pan state for horizontal DAG canvas
var _is_panning: bool = false
var _pan_start_x: float = 0.0
var _pan_start_scroll: int = 0

# GitHub Actions-style running animation state (only ticked while an ACTIVE node exists)
var _spinner_phase: float = 0.0
var _active_edge_phase: float = 0.0
var _has_active_node: bool = false
var _active_spinner_controls: Array[Control] = []
var _badge_spinner: Control = null

# Node references
@onready var _bg_wash: TextureRect = $BG_SkyWash
@onready var _top_nav_bg: TextureRect = $TopFloatingNav/NavGradientBG
@onready var _btn_back_top: Button = $TopFloatingNav/NavContent/NavLeft/BtnBackTop
@onready var _nav_sep: Label = $TopFloatingNav/NavContent/NavLeft/Sep
@onready var _nav_star: Label = $TopFloatingNav/NavContent/NavLeft/StarGlyph
@onready var _nav_title: Label = $TopFloatingNav/NavContent/NavLeft/PageTitle
@onready var _stats_label: Label = $TopFloatingNav/NavContent/NavRight/StatsLabel
@onready var _legend_passed_lbl: Label = $TopFloatingNav/NavContent/NavRight/LegendPassed/Lbl
@onready var _legend_active_lbl: Label = $TopFloatingNav/NavContent/NavRight/LegendActive/Lbl
@onready var _legend_unvisited_lbl: Label = $TopFloatingNav/NavContent/NavRight/LegendUnvisited/Lbl
@onready var _legend_locked_lbl: Label = $TopFloatingNav/NavContent/NavRight/LegendLocked/Lbl

@onready var _canvas_kicker: Label = $DAGSection/CanvasHeaderMargin/CanvasHeader/KickerLabel
@onready var _btn_reload: Button = $DAGSection/CanvasHeaderMargin/CanvasHeader/BtnReloadScript
@onready var _canvas_hint: Label = $DAGSection/CanvasHeaderMargin/CanvasHeader/HintLabel
@onready var _dag_scroll: ScrollContainer = $DAGSection/DAGScroll
@onready var _dag_canvas: Control = $DAGSection/DAGScroll/DAGCanvas
@onready var _edges_layer: Control = $DAGSection/DAGScroll/DAGCanvas/EdgesLayer
@onready var _nodes_layer: Control = $DAGSection/DAGScroll/DAGCanvas/NodesLayer

@onready var _info_bar: PanelContainer = $BottomInfoBar
@onready var _info_top_rule: ColorRect = $BottomInfoBar/TopRule
@onready var _info_title: Label = $BottomInfoBar/Margin/HBox/LeftCol/MetaRow/NodeTitle
@onready var _info_status_badge: PanelContainer = $BottomInfoBar/Margin/HBox/LeftCol/MetaRow/StatusBadge
@onready var _info_status_label: Label = $BottomInfoBar/Margin/HBox/LeftCol/MetaRow/StatusBadge/StatusLabel
@onready var _info_id_label: Label = $BottomInfoBar/Margin/HBox/LeftCol/MetaRow/NodeIdLabel
@onready var _info_file_label: Label = $BottomInfoBar/Margin/HBox/LeftCol/MetaRow/FileLabel
@onready var _info_keywords_label: Label = $BottomInfoBar/Margin/HBox/LeftCol/CondRow/KeywordsLabel
@onready var _info_cond_label: Label = $BottomInfoBar/Margin/HBox/LeftCol/CondRow/CondLabel
@onready var _info_dialogue_label: Label = $BottomInfoBar/Margin/HBox/LeftCol/DialogueLabel
@onready var _btn_jump: Button = $BottomInfoBar/Margin/HBox/RightCol/BtnJump
@onready var _btn_back_bottom: Button = $BottomInfoBar/Margin/HBox/RightCol/BtnBackBottom


func _ready() -> void:
	_node_map = EP00DagData.get_node_map()
	_parser = EP00ScriptParser.new()
	_save_manager = SaveManager.new()
	_load_script_data()
	_setup_fonts()
	_setup_gradients()
	_setup_styles()
	_setup_badge_spinner()
	_setup_canvas()
	_build_dag_nodes()
	_bind_signals()
	_sync_from_save()
	_setup_ci_bgm()
	call_deferred("_scroll_to_selected_node")
	var tree := get_tree()
	if tree != null and tree.has_meta("blueprint_transition_in"):
		tree.remove_meta("blueprint_transition_in")
		_play_blueprint_transition_in()


func _play_blueprint_transition_in() -> void:
	var overlay: CanvasLayer = get_tree().root.get_node_or_null("BlueprintTransitionOverlay") as CanvasLayer
	if overlay == null:
		return
	var curtain: ColorRect = overlay.get_node_or_null("Curtain") as ColorRect
	if curtain == null:
		overlay.queue_free()
		return
	var badge: Control = overlay.get_node_or_null("BlueprintBadge") as Control
	var mat: ShaderMaterial = curtain.material as ShaderMaterial
	curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	await get_tree().process_frame
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	await get_tree().create_timer(0.06).timeout
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	var tw := create_tween()
	tw.set_parallel(true)
	if badge != null:
		tw.tween_property(badge, "modulate:a", 0.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(badge, "position:x", badge.position.x + 28.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if mat != null:
		tw.tween_method(
			func(v: float) -> void:
				if is_instance_valid(mat):
					mat.set_shader_parameter("progress", v),
			1.0, 2.0, 0.48
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(curtain, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if is_instance_valid(overlay):
		overlay.queue_free()


func _process(delta: float) -> void:
	if not _has_active_node:
		return
	# ~1.1s per full clockwise revolution for GitHub Actions-style spinner
	_spinner_phase = fmod(_spinner_phase + delta * (TAU / 1.1), TAU)
	# ~1.35s per pulse travel along incoming orthogonal edges to ACTIVE node
	_active_edge_phase = fmod(_active_edge_phase + delta * 0.74, 1.0)
	for sp in _active_spinner_controls:
		if is_instance_valid(sp) and sp.visible:
			sp.queue_redraw()
	if _badge_spinner != null and is_instance_valid(_badge_spinner) and _badge_spinner.visible:
		_badge_spinner.queue_redraw()
	_edges_layer.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		var ke: InputEventKey = event
		if ke.keycode == KEY_F5 or ke.keycode == KEY_R:
			reload_script()
			get_viewport().set_input_as_handled()


## 运行时重新读取并解析 JSON 剧本（快捷键 F5 / R）。
func _sync_from_save() -> void:
	var save_data: Dictionary = _save_manager.load_data() if _save_manager != null and _save_manager.has_save() else {}
	set_progress_state(EP00DagData.build_state_from_save(save_data))


func reload_script() -> void:
	_load_script_data()
	_apply_resolved_texts_to_cards()
	_sync_from_save()
	call_deferred("_scroll_to_selected_node")
	print("[04_CI_Progress_Tree] 已重新加载 JSON 剧本并同步进度：%s (loaded=%s)" % [str(SCRIPT_PATHS), str(_parser.loaded)])


## 将当前选中 / ACTIVE 节点自动横向滚动到视口居中偏左位置。
func _scroll_to_selected_node() -> void:
	if _dag_scroll == null:
		return
	var target_id: String = _selected_id if not _selected_id.is_empty() else _find_default_selected_id()
	if not _node_map.has(target_id):
		return
	var node_data: Dictionary = _node_map[target_id]
	var pos: Vector2 = node_data["pos"]
	var sz: Vector2 = node_data["size"]
	var node_cx: float = pos.x + sz.x * 0.5
	var view_w: float = _dag_scroll.size.x
	if view_w <= 1.0:
		view_w = 1440.0
	var max_scroll: int = maxi(0, int(EP00DagData.CANVAS_WIDTH - view_w))
	var target_scroll: int = int(node_cx - view_w * 0.38)
	_dag_scroll.scroll_horizontal = clampi(target_scroll, 0, max_scroll)


func _load_script_data() -> void:
	_parser.load_from_paths(SCRIPT_PATHS)
	_resolved_content.clear()
	for data in EP00DagData.NODES:
		var nid: String = data["id"]
		_resolved_content[nid] = EP00DagData.resolve_node_from_story(nid, _parser)


## 公开接口：接入真实玩家存档状态字典。
## 支持两种格式：
## 1) {"statuses": {"ep00_0_intro": NodeStatus.PASSED, ...}, "selected_id": "ep00_2_main"}
## 2) {"ep00_0_intro": "PASSED", "ep00_0_cfamiliar": "PASSED", ...}
func set_progress_state(state_dict: Dictionary) -> void:
	var raw_statuses: Dictionary = state_dict.get("statuses", state_dict) if state_dict.has("statuses") and state_dict["statuses"] is Dictionary else state_dict

	_statuses.clear()
	for n in EP00DagData.NODES:
		var nid: String = n["id"]
		if raw_statuses.has(nid):
			_statuses[nid] = _normalize_status(raw_statuses[nid])
		elif n["kind"] == "locked":
			_statuses[nid] = EP00DagData.NodeStatus.LOCKED
		else:
			_statuses[nid] = EP00DagData.NodeStatus.UNVISITED

	var target_sel: String = str(state_dict.get("selected_id", ""))
	if target_sel.is_empty() or not _node_map.has(target_sel):
		target_sel = _find_default_selected_id()

	_refresh_stats()
	_select_node(target_sel)


func _normalize_status(val: Variant) -> int:
	if val is int:
		return clampi(val, EP00DagData.NodeStatus.PASSED, EP00DagData.NodeStatus.LOCKED)
	if val is String:
		match val.to_upper():
			"PASSED", "DONE", "COMPLETED":
				return EP00DagData.NodeStatus.PASSED
			"ACTIVE", "RUNNING", "CURRENT":
				return EP00DagData.NodeStatus.ACTIVE
			"LOCKED":
				return EP00DagData.NodeStatus.LOCKED
			_:
				return EP00DagData.NodeStatus.UNVISITED
	return EP00DagData.NodeStatus.UNVISITED


func _find_default_selected_id() -> String:
	for n in EP00DagData.NODES:
		var nid: String = n["id"]
		if int(_statuses.get(nid, EP00DagData.NodeStatus.UNVISITED)) == EP00DagData.NodeStatus.ACTIVE:
			return nid
	return "ep00_0_intro"


func _setup_fonts() -> void:
	_sans_font = LightSkyTheme.create_sans_font(true, true)
	_mono_font = LightSkyTheme.create_mono_font(true, true)

	_btn_back_top.add_theme_font_override("font", _sans_font)
	_nav_sep.add_theme_font_override("font", _sans_font)
	_nav_star.add_theme_font_override("font", _sans_font)
	_nav_title.add_theme_font_override("font", _sans_font)
	_stats_label.add_theme_font_override("font", _mono_font)
	_legend_passed_lbl.add_theme_font_override("font", _mono_font)
	_legend_active_lbl.add_theme_font_override("font", _mono_font)
	_legend_unvisited_lbl.add_theme_font_override("font", _mono_font)
	_legend_locked_lbl.add_theme_font_override("font", _mono_font)

	_canvas_kicker.add_theme_font_override("font", _mono_font)
	_btn_reload.add_theme_font_override("font", _mono_font)
	_canvas_hint.add_theme_font_override("font", _mono_font)

	_info_title.add_theme_font_override("font", _sans_font)
	_info_status_label.add_theme_font_override("font", _mono_font)
	_info_id_label.add_theme_font_override("font", _mono_font)
	_info_file_label.add_theme_font_override("font", _mono_font)
	_info_keywords_label.add_theme_font_override("font", _mono_font)
	_info_cond_label.add_theme_font_override("font", _mono_font)
	_info_dialogue_label.add_theme_font_override("font", _sans_font)
	_btn_jump.add_theme_font_override("font", _sans_font)
	_btn_back_bottom.add_theme_font_override("font", _sans_font)


func _setup_gradients() -> void:
	# Soft sky airy wash matching Figma Overlay_Sky_Airy_Wash
	var wash_grad := Gradient.new()
	wash_grad.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	wash_grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.72),
		Color(1.0, 1.0, 1.0, 0.60),
		Color(1.0, 1.0, 1.0, 0.66),
	])
	var wash_tex := GradientTexture2D.new()
	wash_tex.gradient = wash_grad
	wash_tex.fill_from = Vector2(0.0, 0.5)
	wash_tex.fill_to = Vector2(1.0, 0.5)
	wash_tex.width = 256
	wash_tex.height = 8
	_bg_wash.texture = wash_tex

	# Light transparent-to-white gradient behind top floating nav (no heavy opaque bar)
	var nav_grad := Gradient.new()
	nav_grad.offsets = PackedFloat32Array([0.0, 1.0])
	nav_grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.76),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var nav_tex := GradientTexture2D.new()
	nav_tex.gradient = nav_grad
	nav_tex.fill_from = Vector2(0.5, 0.0)
	nav_tex.fill_to = Vector2(0.5, 1.0)
	nav_tex.width = 8
	nav_tex.height = 64
	_top_nav_bg.texture = nav_tex


func _make_stylebox(
	bg: Color,
	border: Color,
	border_width: int = 1,
	pad_l: int = 0,
	pad_r: int = 0,
	pad_t: int = 0,
	pad_b: int = 0
) -> StyleBoxFlat:
	return LightSkyTheme.make_stylebox(bg, border, border_width, pad_l, pad_r, pad_t, pad_b)


func _setup_styles() -> void:
	# Top back button (light floating link style)
	var empty_sb := _make_stylebox(Color(1, 1, 1, 0), Color(0, 0, 0, 0), 0, 4, 4, 2, 2)
	var hover_link_sb := _make_stylebox(Color(0.231, 0.510, 0.965, 0.08), Color(0, 0, 0, 0), 0, 4, 4, 2, 2)
	_btn_back_top.add_theme_stylebox_override("normal", empty_sb)
	_btn_back_top.add_theme_stylebox_override("hover", hover_link_sb)
	_btn_back_top.add_theme_stylebox_override("pressed", hover_link_sb)
	_btn_back_top.add_theme_stylebox_override("focus", empty_sb)
	_btn_back_top.add_theme_color_override("font_color", COLOR_NAVY)
	_btn_back_top.add_theme_color_override("font_hover_color", COLOR_SKY_BLUE)

	# Subtle reload script button (0px sharp, low-key)
	var reload_normal := _make_stylebox(Color(1.0, 1.0, 1.0, 0.72), COLOR_BORDER, 1, 8, 8, 2, 2)
	var reload_hover := _make_stylebox(COLOR_BG_ACTIVE, COLOR_SKY_BLUE, 1, 8, 8, 2, 2)
	_btn_reload.add_theme_stylebox_override("normal", reload_normal)
	_btn_reload.add_theme_stylebox_override("hover", reload_hover)
	_btn_reload.add_theme_stylebox_override("pressed", reload_hover)
	_btn_reload.add_theme_stylebox_override("focus", reload_normal)
	_btn_reload.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	_btn_reload.add_theme_color_override("font_hover_color", COLOR_SKY_BLUE)

	# Bottom info bar (strict 0px, 1px #CBD5E1, 2px #1E293B top rule, 96% white)
	_info_bar.add_theme_stylebox_override(
		"panel",
		_make_stylebox(COLOR_BG_WHITE_96, COLOR_BORDER, 1, 0, 0, 0, 0)
	)
	_info_top_rule.color = COLOR_NAVY

	# Primary jump button
	var jump_normal := _make_stylebox(COLOR_NAVY, COLOR_NAVY, 1, 22, 22, 11, 11)
	var jump_hover := _make_stylebox(COLOR_SKY_BLUE, COLOR_SKY_BLUE, 1, 22, 22, 11, 11)
	var jump_disabled := _make_stylebox(Color(0.945, 0.961, 0.976, 1.0), COLOR_BORDER, 1, 22, 22, 11, 11)
	_btn_jump.add_theme_stylebox_override("normal", jump_normal)
	_btn_jump.add_theme_stylebox_override("hover", jump_hover)
	_btn_jump.add_theme_stylebox_override("pressed", jump_hover)
	_btn_jump.add_theme_stylebox_override("focus", jump_normal)
	_btn_jump.add_theme_stylebox_override("disabled", jump_disabled)
	_btn_jump.add_theme_color_override("font_color", Color.WHITE)
	_btn_jump.add_theme_color_override("font_hover_color", Color.WHITE)
	_btn_jump.add_theme_color_override("font_disabled_color", COLOR_TEXT_SUB)

	# Secondary bottom back button
	var back_normal := _make_stylebox(Color(1, 1, 1, 0), Color(0, 0, 0, 0), 0, 8, 8, 4, 4)
	var back_hover := _make_stylebox(Color(0.231, 0.510, 0.965, 0.08), Color(0, 0, 0, 0), 0, 8, 8, 4, 4)
	_btn_back_bottom.add_theme_stylebox_override("normal", back_normal)
	_btn_back_bottom.add_theme_stylebox_override("hover", back_hover)
	_btn_back_bottom.add_theme_stylebox_override("pressed", back_hover)
	_btn_back_bottom.add_theme_stylebox_override("focus", back_normal)
	_btn_back_bottom.add_theme_color_override("font_color", COLOR_SKY_BLUE)
	_btn_back_bottom.add_theme_color_override("font_hover_color", COLOR_NAVY)

	# Flat 0px horizontal scrollbar styling
	var hscroll := _dag_scroll.get_h_scroll_bar()
	if hscroll != null:
		hscroll.custom_minimum_size = Vector2(0, 8)
		hscroll.add_theme_stylebox_override(
			"scroll",
			_make_stylebox(Color(1.0, 1.0, 1.0, 0.45), COLOR_BORDER, 1, 0, 0, 0, 0)
		)
		hscroll.add_theme_stylebox_override(
			"grabber",
			_make_stylebox(Color(0.392, 0.455, 0.545, 0.55), Color(0, 0, 0, 0), 0, 0, 0, 0, 0)
		)
		hscroll.add_theme_stylebox_override(
			"grabber_highlight",
			_make_stylebox(COLOR_SKY_BLUE, Color(0, 0, 0, 0), 0, 0, 0, 0, 0)
		)
		hscroll.add_theme_stylebox_override(
			"grabber_pressed",
			_make_stylebox(COLOR_NAVY, Color(0, 0, 0, 0), 0, 0, 0, 0, 0)
		)


func _setup_badge_spinner() -> void:
	if _info_status_badge == null:
		return
	var meta_row: Node = _info_status_badge.get_parent()
	if meta_row == null:
		return
	var sp := Control.new()
	sp.name = "BadgeSpinner"
	sp.custom_minimum_size = Vector2(13, 13)
	sp.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.visible = false
	sp.draw.connect(_on_spinner_draw.bind(sp, 4.6, 1.8))
	meta_row.add_child(sp)
	meta_row.move_child(sp, _info_status_badge.get_index())
	_badge_spinner = sp


func _on_spinner_draw(ctrl: Control, radius: float, thickness: float) -> void:
	var center: Vector2 = ctrl.size * 0.5
	var ring_col := Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.85)
	var arc_col: Color = COLOR_SKY_BLUE
	ctrl.draw_arc(center, radius, 0.0, TAU, 24, ring_col, thickness, true)
	ctrl.draw_arc(center, radius, _spinner_phase, _spinner_phase + PI * 0.58, 16, arc_col, thickness + 0.3, true)


func _setup_canvas() -> void:
	_dag_canvas.custom_minimum_size = Vector2(EP00DagData.CANVAS_WIDTH, EP00DagData.CANVAS_HEIGHT)
	_dag_canvas.size = Vector2(EP00DagData.CANVAS_WIDTH, EP00DagData.CANVAS_HEIGHT)
	_edges_layer.size = Vector2(EP00DagData.CANVAS_WIDTH, EP00DagData.CANVAS_HEIGHT)
	_nodes_layer.size = Vector2(EP00DagData.CANVAS_WIDTH, EP00DagData.CANVAS_HEIGHT)
	_edges_layer.draw.connect(_on_edges_draw)
	_edges_layer.queue_redraw()


func _build_dag_nodes() -> void:
	for child in _nodes_layer.get_children():
		child.queue_free()
	_node_buttons.clear()

	for data in EP00DagData.NODES:
		var nid: String = data["id"]
		var pos: Vector2 = data["pos"]
		var sz: Vector2 = data["size"]
		var is_branch: bool = data["is_branch"]

		var btn := Button.new()
		btn.name = "Node_%s" % nid
		btn.position = pos
		btn.size = sz
		btn.custom_minimum_size = sz
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.clip_contents = false

		# Panel background (styled per status in _refresh_node_visuals)
		var bg_panel := Panel.new()
		bg_panel.name = "BgPanel"
		bg_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(bg_panel)

		# Custom border overlay for dashed UNVISITED border + selected indicator
		var border_fx := Control.new()
		border_fx.name = "BorderOverlay"
		border_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
		border_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		border_fx.set_meta("node_id", nid)
		border_fx.draw.connect(_on_node_border_draw.bind(border_fx, nid))
		btn.add_child(border_fx)

		# Inner content layout
		var margin := MarginContainer.new()
		margin.name = "Margin"
		margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		margin.add_theme_constant_override("margin_left", 11)
		margin.add_theme_constant_override("margin_right", 11)
		margin.add_theme_constant_override("margin_top", 8 if is_branch else 9)
		margin.add_theme_constant_override("margin_bottom", 8 if is_branch else 9)
		btn.add_child(margin)

		var vbox := VBoxContainer.new()
		vbox.name = "VBox"
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_theme_constant_override("separation", 3 if is_branch else 5)
		margin.add_child(vbox)

		# Top row: spinner (ACTIVE only) + status badge + short code
		var top_row := HBoxContainer.new()
		top_row.name = "TopRow"
		top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top_row.add_theme_constant_override("separation", 5)
		vbox.add_child(top_row)

		var spinner := Control.new()
		spinner.name = "Spinner"
		spinner.custom_minimum_size = Vector2(12, 12)
		spinner.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		spinner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spinner.visible = false
		spinner.draw.connect(_on_spinner_draw.bind(spinner, 4.2, 1.6))
		top_row.add_child(spinner)

		var status_lbl := Label.new()
		status_lbl.name = "StatusLabel"
		status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		status_lbl.add_theme_font_override("font", _mono_font)
		status_lbl.add_theme_font_size_override("font_size", 10)
		top_row.add_child(status_lbl)

		var code_lbl := Label.new()
		code_lbl.name = "CodeLabel"
		code_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		code_lbl.text = str(data["short_code"])
		code_lbl.add_theme_font_override("font", _mono_font)
		code_lbl.add_theme_font_size_override("font_size", 10)
		code_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
		top_row.add_child(code_lbl)

		# Title (populated dynamically from EP00ScriptParser)
		var title_lbl := Label.new()
		title_lbl.name = "TitleLabel"
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.add_theme_font_override("font", _sans_font)
		title_lbl.add_theme_font_size_override("font_size", 12 if is_branch else 13)
		title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		vbox.add_child(title_lbl)

		# Subtitle / tag row (populated dynamically from EP00ScriptParser)
		var sub_lbl := Label.new()
		sub_lbl.name = "SubLabel"
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sub_lbl.add_theme_font_size_override("font_size", 10 if is_branch else 11)
		sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		vbox.add_child(sub_lbl)

		# Active node golden star corner badge (✦)
		var star_badge := Label.new()
		star_badge.name = "ActiveStarBadge"
		star_badge.text = "✦"
		star_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		star_badge.add_theme_font_override("font", _sans_font)
		star_badge.add_theme_font_size_override("font_size", 14)
		star_badge.add_theme_color_override("font_color", COLOR_GOLD)
		star_badge.position = Vector2(sz.x - 10.0, -10.0)
		star_badge.visible = false
		btn.add_child(star_badge)

		# Empty button styles so BgPanel owns visuals
		var empty_sb := _make_stylebox(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 0)
		btn.add_theme_stylebox_override("normal", empty_sb)
		btn.add_theme_stylebox_override("hover", empty_sb)
		btn.add_theme_stylebox_override("pressed", empty_sb)
		btn.add_theme_stylebox_override("focus", empty_sb)

		btn.pressed.connect(_select_node.bind(nid))
		btn.mouse_entered.connect(_on_node_hover.bind(nid, true))
		btn.mouse_exited.connect(_on_node_hover.bind(nid, false))

		_nodes_layer.add_child(btn)
		_node_buttons[nid] = btn

	_apply_resolved_texts_to_cards()


func _apply_resolved_texts_to_cards() -> void:
	for data in EP00DagData.NODES:
		var nid: String = data["id"]
		var btn: Button = _node_buttons.get(nid)
		if btn == null:
			continue
		var is_branch: bool = data["is_branch"]
		var content: Dictionary = _resolved_content.get(nid, {})
		var title_lbl: Label = btn.get_node("Margin/VBox/TitleLabel") as Label
		var sub_lbl: Label = btn.get_node("Margin/VBox/SubLabel") as Label

		title_lbl.text = str(content.get("title", nid))
		var tag_text: String = str(content.get("tag", ""))
		var mio_file: String = str(content.get("code_file", content.get("mio_file", "")))
		if is_branch and not tag_text.is_empty():
			sub_lbl.text = tag_text
			sub_lbl.add_theme_font_override("font", _mono_font)
		elif not mio_file.is_empty() and not is_branch and data["role"] != "end" and data["role"] != "locked":
			sub_lbl.text = mio_file
			sub_lbl.add_theme_font_override("font", _mono_font)
		else:
			sub_lbl.text = str(content.get("subtitle", ""))
			sub_lbl.add_theme_font_override("font", _sans_font)


func _bind_signals() -> void:
	_btn_back_top.pressed.connect(_on_back_pressed)
	_btn_back_bottom.pressed.connect(_on_back_pressed)
	_btn_jump.pressed.connect(_on_jump_pressed)
	_btn_reload.pressed.connect(reload_script)
	_dag_scroll.gui_input.connect(_on_dag_scroll_gui_input)


func _on_dag_scroll_gui_input(event: InputEvent) -> void:
	# Allow vertical mouse wheel to pan horizontally across the DAG
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_dag_scroll.scroll_horizontal += 64
			_dag_scroll.accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_dag_scroll.scroll_horizontal = maxi(0, _dag_scroll.scroll_horizontal - 64)
			_dag_scroll.accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_is_panning = true
				_pan_start_x = mb.position.x
				_pan_start_scroll = _dag_scroll.scroll_horizontal
			else:
				_is_panning = false
	elif event is InputEventMouseMotion and _is_panning:
		var mm: InputEventMouseMotion = event
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) == 0:
			_is_panning = false
			return
		var dx: float = mm.position.x - _pan_start_x
		_dag_scroll.scroll_horizontal = maxi(0, int(_pan_start_scroll - dx))


func _on_node_hover(nid: String, entered: bool) -> void:
	var btn: Button = _node_buttons.get(nid)
	if btn == null:
		return
	var fx: Control = btn.get_node("BorderOverlay") as Control
	fx.set_meta("hovered", entered)
	fx.queue_redraw()


func _select_node(nid: String) -> void:
	if not _node_map.has(nid):
		return
	_selected_id = nid
	_upstream_set = EP00DagData.get_upstream_nodes(nid)
	_downstream_set = EP00DagData.get_downstream_nodes(nid)

	_refresh_node_visuals()
	_refresh_info_bar(nid)
	_edges_layer.queue_redraw()


func _refresh_stats() -> void:
	var st: Dictionary = EP00DagData.compute_stats(_statuses)
	_stats_label.text = "已通关 %d / %d  ·  已探索分支 %d / %d" % [
		st["main_passed"],
		st["main_total"],
		st["branch_passed"],
		st["branch_total"],
	]


func _refresh_node_visuals() -> void:
	_active_spinner_controls.clear()
	_has_active_node = false
	for data in EP00DagData.NODES:
		var nid: String = data["id"]
		var btn: Button = _node_buttons.get(nid)
		if btn == null:
			continue

		var status: int = int(_statuses.get(nid, EP00DagData.NodeStatus.UNVISITED))
		var is_selected: bool = (nid == _selected_id)
		var is_related: bool = is_selected or _upstream_set.has(nid) or _downstream_set.has(nid)

		var bg_panel: Panel = btn.get_node("BgPanel") as Panel
		var border_fx: Control = btn.get_node("BorderOverlay") as Control
		var spinner: Control = btn.get_node("Margin/VBox/TopRow/Spinner") as Control
		var status_lbl: Label = btn.get_node("Margin/VBox/TopRow/StatusLabel") as Label
		var code_lbl: Label = btn.get_node("Margin/VBox/TopRow/CodeLabel") as Label
		var title_lbl: Label = btn.get_node("Margin/VBox/TitleLabel") as Label
		var sub_lbl: Label = btn.get_node("Margin/VBox/SubLabel") as Label
		var star_badge: Label = btn.get_node("ActiveStarBadge") as Label

		var meta: Dictionary = EP00DagData.STATUS_META[status]
		var is_active: bool = (status == EP00DagData.NodeStatus.ACTIVE)
		spinner.visible = is_active
		if is_active:
			_has_active_node = true
			_active_spinner_controls.append(spinner)
			status_lbl.text = "RUNNING"
		else:
			status_lbl.text = "%s %s" % [meta["glyph"], meta["label"]]
		star_badge.visible = is_active

		match status:
			EP00DagData.NodeStatus.PASSED:
				bg_panel.add_theme_stylebox_override("panel", _make_stylebox(COLOR_BG_PASSED, COLOR_PASSED, 1))
				status_lbl.add_theme_color_override("font_color", COLOR_PASSED)
				title_lbl.add_theme_color_override("font_color", COLOR_TEXT_MAIN)
				sub_lbl.add_theme_color_override("font_color", COLOR_NAVY)
				code_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
			EP00DagData.NodeStatus.ACTIVE:
				bg_panel.add_theme_stylebox_override("panel", _make_stylebox(COLOR_BG_ACTIVE, COLOR_SKY_BLUE, 2))
				status_lbl.add_theme_color_override("font_color", COLOR_SKY_BLUE)
				title_lbl.add_theme_color_override("font_color", COLOR_TEXT_MAIN)
				sub_lbl.add_theme_color_override("font_color", COLOR_SKY_BLUE)
				code_lbl.add_theme_color_override("font_color", COLOR_SKY_BLUE)
			EP00DagData.NodeStatus.LOCKED:
				bg_panel.add_theme_stylebox_override("panel", _make_stylebox(COLOR_BG_LOCKED, COLOR_LOCKED, 1))
				status_lbl.add_theme_color_override("font_color", COLOR_LOCKED)
				title_lbl.add_theme_color_override("font_color", COLOR_LOCKED)
				sub_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
				code_lbl.add_theme_color_override("font_color", COLOR_LOCKED)
			_: # UNVISITED
				# Solid border omitted here; drawn as crisp dashed line by BorderOverlay
				bg_panel.add_theme_stylebox_override("panel", _make_stylebox(COLOR_BG_UNVISITED, Color(0, 0, 0, 0), 0))
				status_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
				title_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
				sub_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
				code_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)

		btn.modulate.a = 1.0 if is_related else 0.56
		border_fx.set_meta("status", status)
		border_fx.set_meta("selected", is_selected)
		border_fx.set_meta("upstream", _upstream_set.has(nid))
		border_fx.set_meta("downstream", _downstream_set.has(nid))
		border_fx.queue_redraw()


func _on_node_border_draw(fx: Control, _nid: String) -> void:
	var status: int = int(fx.get_meta("status", EP00DagData.NodeStatus.UNVISITED))
	var is_selected: bool = bool(fx.get_meta("selected", false))
	var is_hovered: bool = bool(fx.get_meta("hovered", false))
	var w: float = fx.size.x
	var h: float = fx.size.y
	if w <= 2.0 or h <= 2.0:
		return

	# Crisp dashed outline for UNVISITED cards
	if status == EP00DagData.NodeStatus.UNVISITED and not is_selected:
		var dash_col: Color = COLOR_SKY_BLUE if is_hovered else COLOR_UNVISITED_LINE
		_draw_dashed_rect(fx, Rect2(0.5, 0.5, w - 1.0, h - 1.0), dash_col, 1.0, 5.0, 4.0)

	# Selected crisp corner accent / outline (0px sharp, no glow)
	if is_selected:
		var sel_col: Color = COLOR_GOLD if status == EP00DagData.NodeStatus.ACTIVE else COLOR_SKY_BLUE
		fx.draw_rect(Rect2(1.0, 1.0, w - 2.0, h - 2.0), sel_col, false, 2.0)
	elif is_hovered and status != EP00DagData.NodeStatus.UNVISITED:
		fx.draw_rect(Rect2(0.5, 0.5, w - 1.0, h - 1.0), COLOR_SKY_BLUE, false, 1.5)


func _refresh_info_bar(nid: String) -> void:
	var data: Dictionary = _node_map[nid]
	var content: Dictionary = _resolved_content.get(nid, {})
	var status: int = int(_statuses.get(nid, EP00DagData.NodeStatus.UNVISITED))
	var meta: Dictionary = EP00DagData.STATUS_META[status]

	var display_title: String = str(content.get("title", nid))
	var mio_file: String = str(content.get("code_file", content.get("mio_file", "")))
	var keywords: String = str(content.get("keywords", ""))
	var condition: String = str(content.get("condition", ""))
	var dialogue: String = str(content.get("dialogue", ""))
	var expr: String = str(content.get("expression", ""))

	_info_title.text = "%s · %s" % [data["short_code"], display_title]
	var is_active_sel: bool = (status == EP00DagData.NodeStatus.ACTIVE)
	if _badge_spinner != null:
		_badge_spinner.visible = is_active_sel
	_info_status_label.text = "RUNNING" if is_active_sel else ("%s %s" % [meta["glyph"], meta["label"]])
	_info_id_label.text = str(data["id"])
	_info_file_label.text = mio_file if not mio_file.is_empty() else "—"
	_info_keywords_label.text = "关键字：%s" % (keywords if not keywords.is_empty() else "—")
	_info_cond_label.text = "条件：%s" % (condition if not condition.is_empty() else "—")
	if not expr.is_empty() and not dialogue.is_empty():
		_info_dialogue_label.text = "Mio [%s]：%s" % [expr, dialogue]
	elif not dialogue.is_empty():
		_info_dialogue_label.text = dialogue
	else:
		_info_dialogue_label.text = "（暂无台词预览 · %s）" % nid

	var badge_bg: Color = COLOR_BG_UNVISITED
	var badge_fg: Color = COLOR_TEXT_SUB
	var badge_bd: Color = COLOR_BORDER
	match status:
		EP00DagData.NodeStatus.PASSED:
			badge_bg = COLOR_BG_PASSED
			badge_fg = COLOR_PASSED
			badge_bd = COLOR_PASSED
		EP00DagData.NodeStatus.ACTIVE:
			badge_bg = COLOR_BG_ACTIVE
			badge_fg = COLOR_SKY_BLUE
			badge_bd = COLOR_SKY_BLUE
		EP00DagData.NodeStatus.LOCKED:
			badge_bg = COLOR_BG_LOCKED
			badge_fg = COLOR_LOCKED
			badge_bd = COLOR_LOCKED
		_:
			badge_bg = Color(0.973, 0.980, 0.988, 1.0)
			badge_fg = COLOR_TEXT_SUB
			badge_bd = COLOR_BORDER

	_info_status_badge.add_theme_stylebox_override("panel", _make_stylebox(badge_bg, badge_bd, 1, 8, 8, 3, 3))
	_info_status_label.add_theme_color_override("font_color", badge_fg)

	var is_locked: bool = (status == EP00DagData.NodeStatus.LOCKED)
	_btn_jump.disabled = is_locked
	_btn_jump.text = "🔒 尚未解锁" if is_locked else "✦ 跳转到此节点 →"


func _on_edges_draw() -> void:
	# 1. Draw subtle chapter group headers & thin vertical dashed dividers
	for g in EP00DagData.GROUPS:
		var gx: float = g["x"]
		var gw: float = g["width"]
		var sec_key: String = str(g.get("section_key", ""))
		var sec: Dictionary = _parser.sections[sec_key] if (_parser != null and _parser.sections.has(sec_key)) else {}
		var gtitle: String = str(sec.get("header", sec_key.to_upper()))
		var gshort: String = str(sec.get("title", ""))
		if not gshort.is_empty() and not gtitle.contains(gshort):
			gtitle = "%s · %s" % [gtitle, gshort]

		# Top subtle rule over each group
		_edges_layer.draw_line(
			Vector2(gx, 46.5),
			Vector2(gx + gw, 46.5),
			Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.95),
			1.0
		)
		_edges_layer.draw_string(
			_mono_font,
			Vector2(gx, 38.0),
			gtitle,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1.0,
			11,
			COLOR_TEXT_SUB
		)

		# Vertical dashed divider before each group after the first
		if gx > 60.0:
			var div_x: float = gx - 22.0
			_draw_dashed_line(
				_edges_layer,
				Vector2(div_x, 46.0),
				Vector2(div_x, EP00DagData.CANVAS_HEIGHT - 24.0),
				Color(COLOR_BORDER.r, COLOR_BORDER.g, COLOR_BORDER.b, 0.55),
				1.0,
				4.0,
				5.0
			)

	# 2. Draw orthogonal DAG connectors between nodes
	for edge in EP00DagData.EDGES:
		var from_id: String = edge["from"]
		var to_id: String = edge["to"]
		var from_node: Dictionary = _node_map[from_id]
		var to_node: Dictionary = _node_map[to_id]

		var p0 := Vector2(
			(from_node["pos"] as Vector2).x + (from_node["size"] as Vector2).x,
			(from_node["pos"] as Vector2).y + (from_node["size"] as Vector2).y * 0.5
		)
		var p3 := Vector2(
			(to_node["pos"] as Vector2).x,
			(to_node["pos"] as Vector2).y + (to_node["size"] as Vector2).y * 0.5
		)

		var mid_x: float = (p0.x + p3.x) * 0.5
		var p1 := Vector2(mid_x, p0.y)
		var p2 := Vector2(mid_x, p3.y)

		var st_from: int = int(_statuses.get(from_id, EP00DagData.NodeStatus.UNVISITED))
		var st_to: int = int(_statuses.get(to_id, EP00DagData.NodeStatus.UNVISITED))
		var is_dashed: bool = (edge["style"] == "dashed")

		var in_upstream: bool = (to_id == _selected_id or _upstream_set.has(to_id)) and (from_id == _selected_id or _upstream_set.has(from_id))
		var in_downstream: bool = (from_id == _selected_id or _downstream_set.has(from_id)) and _downstream_set.has(to_id)

		var col: Color = COLOR_UNVISITED_LINE
		var width: float = 1.4
		if in_upstream:
			col = COLOR_PASSED if st_from == EP00DagData.NodeStatus.PASSED else COLOR_SKY_BLUE
			width = 2.4
		elif in_downstream:
			col = COLOR_LOCKED if st_to == EP00DagData.NodeStatus.LOCKED else COLOR_SKY_BLUE
			width = 2.0
		else:
			if st_from == EP00DagData.NodeStatus.PASSED and st_to == EP00DagData.NodeStatus.PASSED:
				col = Color(COLOR_PASSED.r, COLOR_PASSED.g, COLOR_PASSED.b, 0.35)
			elif st_to == EP00DagData.NodeStatus.LOCKED:
				col = Color(COLOR_LOCKED.r, COLOR_LOCKED.g, COLOR_LOCKED.b, 0.32)
			else:
				col = Color(COLOR_UNVISITED_LINE.r, COLOR_UNVISITED_LINE.g, COLOR_UNVISITED_LINE.b, 0.32)
			width = 1.2

		var segs: Array[Vector2] = [p0, p1, p2, p3]
		for i in range(segs.size() - 1):
			var a: Vector2 = segs[i]
			var b: Vector2 = segs[i + 1]
			if a.distance_to(b) < 0.5:
				continue
			if is_dashed:
				_draw_dashed_line(_edges_layer, a, b, col, width, 5.0, 4.0)
			else:
				_edges_layer.draw_line(a, b, col, width, true)

		# Crisp directional arrowhead at destination node
		var arrow_pts := PackedVector2Array([
			p3 + Vector2(-6.0, -3.5),
			p3,
			p3 + Vector2(-6.0, 3.5),
		])
		_edges_layer.draw_colored_polygon(arrow_pts, col)

		# Small edge condition label near fork (right-aligned left of vertical bend to avoid card overlap)
		var lbl: String = str(edge.get("label", ""))
		if not lbl.is_empty():
			var lbl_col: Color = col if (in_upstream or in_downstream) else Color(COLOR_TEXT_SUB.r, COLOR_TEXT_SUB.g, COLOR_TEXT_SUB.b, 0.45)
			if absf(p0.y - p3.y) > 4.0:
				_edges_layer.draw_string(_mono_font, Vector2(mid_x - 44.0, p3.y - 5.0), lbl, HORIZONTAL_ALIGNMENT_RIGHT, 38.0, 9, lbl_col)
			else:
				_edges_layer.draw_string(_mono_font, Vector2(mid_x - 16.0, p0.y - 7.0), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 9, lbl_col)

		# Flowing pulse dot along orthogonal incoming edges targeting an ACTIVE node
		if st_to == EP00DagData.NodeStatus.ACTIVE:
			var pulse_pt: Vector2 = _sample_polyline(segs, _active_edge_phase)
			var tail_t: float = maxf(0.0, _active_edge_phase - 0.14)
			var tail_pt: Vector2 = _sample_polyline(segs, tail_t)
			_edges_layer.draw_line(tail_pt, pulse_pt, Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.85), 2.8, true)
			_edges_layer.draw_circle(pulse_pt, 3.2, COLOR_SKY_BLUE)
			_edges_layer.draw_circle(pulse_pt, 1.3, Color.WHITE)


func _sample_polyline(pts: Array[Vector2], t: float) -> Vector2:
	var total: float = 0.0
	for i in range(pts.size() - 1):
		total += pts[i].distance_to(pts[i + 1])
	if total <= 0.001:
		return pts[0]
	var target_dist: float = clampf(t, 0.0, 1.0) * total
	var accum: float = 0.0
	for i in range(pts.size() - 1):
		var seg_len: float = pts[i].distance_to(pts[i + 1])
		if seg_len <= 0.001:
			continue
		if accum + seg_len >= target_dist:
			var local_t: float = (target_dist - accum) / seg_len
			return pts[i].lerp(pts[i + 1], local_t)
		accum += seg_len
	return pts[pts.size() - 1]


func _draw_dashed_line(
	canvas: CanvasItem,
	from_pt: Vector2,
	to_pt: Vector2,
	color: Color,
	width: float,
	dash_len: float,
	gap_len: float
) -> void:
	var dir: Vector2 = to_pt - from_pt
	var total_len: float = dir.length()
	if total_len < 0.5:
		return
	var step_dir: Vector2 = dir / total_len
	var dist: float = 0.0
	while dist < total_len:
		var seg_end: float = minf(dist + dash_len, total_len)
		canvas.draw_line(from_pt + step_dir * dist, from_pt + step_dir * seg_end, color, width, true)
		dist += dash_len + gap_len


func _draw_dashed_rect(
	canvas: CanvasItem,
	rect: Rect2,
	color: Color,
	width: float,
	dash_len: float,
	gap_len: float
) -> void:
	var tl: Vector2 = rect.position
	var tr: Vector2 = Vector2(rect.end.x, rect.position.y)
	var br: Vector2 = rect.end
	var bl: Vector2 = Vector2(rect.position.x, rect.end.y)
	_draw_dashed_line(canvas, tl, tr, color, width, dash_len, gap_len)
	_draw_dashed_line(canvas, tr, br, color, width, dash_len, gap_len)
	_draw_dashed_line(canvas, br, bl, color, width, dash_len, gap_len)
	_draw_dashed_line(canvas, bl, tl, color, width, dash_len, gap_len)


func _setup_ci_bgm() -> void:
	var stream: AudioStream = load(CI_BGM_PATH) as AudioStream
	if stream == null:
		push_warning("CI Progress Tree BGM not found: %s" % CI_BGM_PATH)
		return
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		if wav.loop_end <= 0 and wav.mix_rate > 0:
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
		stream = wav
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "CIProgressBGM"
	_bgm_player.stream = stream
	_bgm_player.volume_db = BGM_SILENT_DB
	_bgm_player.finished.connect(func() -> void:
		if not _is_leaving and is_instance_valid(_bgm_player):
			_bgm_player.play()
	)
	add_child(_bgm_player)
	_bgm_player.play()
	_bgm_tween = create_tween()
	_bgm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_TARGET_DB, BGM_FADE_IN_SEC)


func _fade_out_and_change_scene(scene_path: String) -> void:
	if _is_leaving:
		return
	_is_leaving = true
	if _bgm_player != null and _bgm_player.playing:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_tween = create_tween()
		_bgm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_SILENT_DB, BGM_FADE_OUT_SEC)
		await _bgm_tween.finished
	if not is_instance_valid(self) or not is_inside_tree():
		return
	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		_is_leaving = false
		push_error("Failed to switch to %s (err=%d)" % [scene_path, err])


func _on_jump_pressed() -> void:
	if _is_leaving or _selected_id.is_empty():
		return
	var status: int = int(_statuses.get(_selected_id, EP00DagData.NodeStatus.UNVISITED))
	if status == EP00DagData.NodeStatus.LOCKED:
		return
	var node_data: Dictionary = _node_map.get(_selected_id, {})
	var section_key: String = str(node_data.get("section_key", _selected_id))
	print("[04_CI_Progress_Tree] 跳转到节点：%s (section=%s)" % [_selected_id, section_key])
	jump_requested.emit(_selected_id)
	var tree := get_tree()
	if tree != null:
		tree.set_meta("start_node_id", section_key)
		_fade_out_and_change_scene(MAIN_STAGE_SCENE)


func _fade_out_with_blueprint(scene_path: String) -> void:
	if _is_leaving:
		return
	_is_leaving = true

	var root: Window = get_tree().root
	var old_overlay: Node = root.get_node_or_null("BlueprintTransitionOverlay")
	if old_overlay != null:
		old_overlay.queue_free()

	var overlay := CanvasLayer.new()
	overlay.name = "BlueprintTransitionOverlay"
	overlay.layer = 128

	var curtain := ColorRect.new()
	curtain.name = "Curtain"
	curtain.color = Color(0.953, 0.976, 1.0, 1.0)
	curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	curtain.mouse_filter = Control.MOUSE_FILTER_STOP

	var bp_shader: Shader = load("res://scripts/ui/blueprint_wipe.gdshader") as Shader
	var bp_mat: ShaderMaterial = null
	if bp_shader != null:
		bp_mat = ShaderMaterial.new()
		bp_mat.shader = bp_shader
		bp_mat.set_shader_parameter("progress", 0.0)
		bp_mat.set_shader_parameter("reverse", true)
		curtain.material = bp_mat
	else:
		curtain.modulate.a = 0.0
	overlay.add_child(curtain)

	var badge := HBoxContainer.new()
	badge.name = "BlueprintBadge"
	badge.set_anchors_preset(Control.PRESET_CENTER)
	badge.offset_left = -210.0
	badge.offset_top = -14.0
	badge.offset_right = 210.0
	badge.offset_bottom = 14.0
	badge.alignment = BoxContainer.ALIGNMENT_CENTER
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_theme_constant_override("separation", 12)
	badge.modulate.a = 0.0
	overlay.add_child(badge)

	var left_rule := ColorRect.new()
	left_rule.custom_minimum_size = Vector2(64.0, 1.0)
	left_rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	left_rule.color = Color(COLOR_NAVY.r, COLOR_NAVY.g, COLOR_NAVY.b, 0.45)
	left_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(left_rule)

	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(6.0, 6.0)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.color = COLOR_SKY_BLUE
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(dot)

	var lbl := Label.new()
	lbl.text = "← RETURN // TITLE"
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", _mono_font)
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", COLOR_NAVY)
	badge.add_child(lbl)

	var right_rule := ColorRect.new()
	right_rule.custom_minimum_size = Vector2(64.0, 1.0)
	right_rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right_rule.color = Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.65)
	right_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(right_rule)

	root.add_child(overlay)

	var sweep_sec: float = 0.48
	var tw := create_tween()
	tw.set_parallel(true)
	if bp_mat != null:
		tw.tween_method(
			func(v: float) -> void:
				if is_instance_valid(bp_mat):
					bp_mat.set_shader_parameter("progress", v),
			0.0, 1.0, sweep_sec
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	else:
		tw.tween_property(curtain, "modulate:a", 1.0, sweep_sec).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	badge.position.x += 24.0
	tw.tween_property(badge, "modulate:a", 1.0, 0.22).set_delay(0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(badge, "position:x", badge.position.x - 24.0, 0.28).set_delay(0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if _bgm_player != null and _bgm_player.playing:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_tween = create_tween()
		_bgm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_SILENT_DB, sweep_sec)

	await tw.finished
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	await get_tree().create_timer(0.18).timeout
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	get_tree().set_meta("blueprint_return_in", true)
	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		get_tree().remove_meta("blueprint_return_in")
		if is_instance_valid(overlay):
			overlay.queue_free()
		_is_leaving = false
		push_error("Failed to switch to %s (err=%d)" % [scene_path, err])


func _on_back_pressed() -> void:
	_fade_out_with_blueprint(TITLE_SCENE)
