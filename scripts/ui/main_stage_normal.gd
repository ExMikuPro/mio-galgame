extends Control
## 02_Main_Stage_Normal 主控制器 — Light Sky Terrace（1440×900，严格 0px 直角）。
## 动态读取 res://data/ep00_story.json，编排 StageVisuals / CursorChoreographer /
## DialoguePresenter / CodeEvaluator / MioRunner / SaveManager。
## 【导出提醒】打包导出时请在 `export_presets.cfg` 的 `include_filter` 中包含 `*.json`。

const PROGRESS_TREE_SCENE: String = "res://scenes/04_CI_Progress_Tree.tscn"

const MIO_KEYWORDS: Array[String] = [
	"kaku", "teisu", "moshi", "sore", "aida", "nukeru",
	"tsuzuku", "waza", "kaesu", "mu", "hai", "iie", "chant",
]

@export var mcp_enabled: bool = false
@export var play_intro_cursor_on_ready: bool = false

var _sans_font: SystemFont
var _mono_font: SystemFont

var _parser: EP00ScriptParser
var _save_manager: SaveManager
var _runner: MioRunner
var _visuals: StageVisuals
var _cursor: CursorChoreographer
var _dialogue: DialoguePresenter

var _current_lang: String = "ZH"
var _current_section_key: String = "ep00_0"
var _current_node_id: String = "ep00_0"
var _player_bg: String = "fresh"
var _player_name: String = ""
var _visited_nodes: Array[String] = ["ep00_0"]
var _passed_nodes: Array[String] = []

var _dialogue_queue: Array[Dictionary] = []
var _dialogue_index: int = 0
var _triggered_cursor_steps: Dictionary = {}
var _in_pass_feedback: bool = false
var _ep00_2_still_hai_count: int = 0
var _ep00_2_mio_autofixed: bool = false
var _section_nudge_counts: Dictionary = {}
var _active_ui_state: Dictionary = {
	"show_editor": false,
	"show_run_btn": false,
	"show_mcp": false,
}
var _autosave_tween: Tween

# Background
@onready var _bg_rect: TextureRect = $BG_Terrace

# Top Nav nodes
@onready var _top_nav_bg: TextureRect = $TopFloatingNav/NavGradientBG
@onready var _top_nav_divider: ColorRect = $TopFloatingNav/BottomDivider
@onready var _btn_progress_tree: Button = $TopFloatingNav/NavContent/NavLeft/BtnProgressTree
@onready var _nav_sep: Label = $TopFloatingNav/NavContent/NavLeft/Sep
@onready var _nav_star: Label = $TopFloatingNav/NavContent/NavLeft/StarGlyph
@onready var _nav_title: Label = $TopFloatingNav/NavContent/NavLeft/PageTitle
@onready var _mcp_status_chip: PanelContainer = $TopFloatingNav/NavContent/NavRight/MCPStatusChip
@onready var _mcp_status_dot: Label = $TopFloatingNav/NavContent/NavRight/MCPStatusChip/HBox/Dot
@onready var _mcp_status_lbl: Label = $TopFloatingNav/NavContent/NavRight/MCPStatusChip/HBox/Lbl
@onready var _btn_lang: Button = $TopFloatingNav/NavContent/NavRight/BtnLang
@onready var _btn_settings: Button = $TopFloatingNav/NavContent/NavRight/BtnSettings

# Portrait & Cursor
@onready var _mio_portrait: TextureRect = $MioPortrait
@onready var _mio_cursor: TextureRect = $FX_MioCursor

# Code Terminal
@onready var _code_terminal: PanelContainer = $CodeTerminal
@onready var _tab_bar: PanelContainer = $CodeTerminal/VBox/TabBar
@onready var _tab_star: Label = $CodeTerminal/VBox/TabBar/HBox/TabItem/Star
@onready var _tab_filename: Label = $CodeTerminal/VBox/TabBar/HBox/TabItem/FileName
@onready var _tab_indicator: ColorRect = $CodeTerminal/VBox/TabBar/HBox/TabItem/ActiveLine
@onready var _btn_run: Button = $CodeTerminal/VBox/TabBar/HBox/BtnRun
@onready var _code_edit: CodeEdit = $CodeTerminal/VBox/CodeEdit
@onready var _console_panel: PanelContainer = $CodeTerminal/VBox/ConsolePanel
@onready var _console_dot: Label = $CodeTerminal/VBox/ConsolePanel/VBox/ConsoleHeader/HBox/StatusDot
@onready var _console_status: Label = $CodeTerminal/VBox/ConsolePanel/VBox/ConsoleHeader/HBox/StatusLabel
@onready var _console_hint: Label = $CodeTerminal/VBox/ConsolePanel/VBox/ConsoleHeader/HBox/ShortcutHint
@onready var _console_output: RichTextLabel = $CodeTerminal/VBox/ConsolePanel/VBox/OutputScroll/OutputText

# Bottom Dialogue Box
@onready var _dialogue_panel: PanelContainer = $DialogueArea/DialoguePanel
@onready var _dialogue_top_rule: ColorRect = $DialogueArea/DialoguePanel/TopRule
@onready var _nameplate: PanelContainer = $DialogueArea/Nameplate
@onready var _nameplate_label: Label = $DialogueArea/Nameplate/NameLabel
@onready var _dialogue_text: RichTextLabel = $DialogueArea/DialoguePanel/Margin/VBox/DialogueText
@onready var _autosave_status: Label = $DialogueArea/DialoguePanel/Margin/VBox/Footer/AutoSaveStatus
@onready var _btn_history: Button = $DialogueArea/DialoguePanel/Margin/VBox/Footer/Controls/BtnHistory
@onready var _btn_auto: Button = $DialogueArea/DialoguePanel/Margin/VBox/Footer/Controls/BtnAuto
@onready var _btn_skip: Button = $DialogueArea/DialoguePanel/Margin/VBox/Footer/Controls/BtnSkip
@onready var _footer_sep: Label = $DialogueArea/DialoguePanel/Margin/VBox/Footer/Controls/Sep
@onready var _btn_save: Button = $DialogueArea/DialoguePanel/Margin/VBox/Footer/Controls/BtnSave
@onready var _btn_load: Button = $DialogueArea/DialoguePanel/Margin/VBox/Footer/Controls/BtnLoad
@onready var _btn_free_ask: Button = $DialogueArea/DialoguePanel/Margin/VBox/Footer/Controls/BtnFreeAsk

# History / Settings lightweight modal
@onready var _overlay_modal: PanelContainer = $OverlayModal
@onready var _modal_title: Label = $OverlayModal/Margin/VBox/Header/Title
@onready var _btn_modal_close: Button = $OverlayModal/Margin/VBox/Header/BtnClose
@onready var _modal_body: RichTextLabel = $OverlayModal/Margin/VBox/Body


func _ready() -> void:
	_parser = EP00ScriptParser.load_default()
	_save_manager = SaveManager.new()
	_runner = MioRunner.new()
	_runner.name = "MioRunner"
	add_child(_runner)

	_setup_fonts()
	_setup_gradients()
	_setup_styles()
	_setup_code_highlighter()

	_visuals = StageVisuals.new()
	_visuals.setup(self, _bg_rect, _mio_portrait, _parser)
	_cursor = CursorChoreographer.new()
	_cursor.setup(self, _mio_cursor, _code_edit, _parser)
	_dialogue = DialoguePresenter.new()
	_dialogue.setup(self, _dialogue_text, _sans_font)

	_apply_mcp_visibility()
	_bind_signals()
	_visuals.set_portrait_expression("normal")

	var tree := get_tree()
	if tree != null and tree.has_meta("start_node_id"):
		var target_id: String = str(tree.get_meta("start_node_id"))
		tree.remove_meta("start_node_id")
		if not target_id.is_empty():
			_current_section_key = target_id
			_current_node_id = target_id

	load_section(_current_section_key, _current_node_id, true)
	_autosave_status.modulate.a = 0.0
	_overlay_modal.visible = false

	if play_intro_cursor_on_ready:
		call_deferred("play_cursor_intro_demo")


func _process(delta: float) -> void:
	if _dialogue.tick_auto_play(delta, _overlay_modal.visible or _cursor.is_typing_active()):
		advance_dialogue()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var ke: InputEventKey = event
		var cmd_or_ctrl: bool = ke.meta_pressed or ke.ctrl_pressed
		if cmd_or_ctrl and (ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER):
			_on_run_pressed()
			get_viewport().set_input_as_handled()
		elif cmd_or_ctrl and ke.keycode == KEY_S:
			manual_save()
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_ESCAPE and _overlay_modal.visible:
			_overlay_modal.visible = false
			get_viewport().set_input_as_handled()


func _setup_fonts() -> void:
	_sans_font = LightSkyTheme.create_sans_font(false, false)
	_mono_font = LightSkyTheme.create_mono_font(false, false)
	for lbl in [
		_nav_sep, _nav_star, _nav_title, _mcp_status_dot, _mcp_status_lbl,
		_tab_star, _nameplate_label, _autosave_status, _footer_sep,
		_console_dot, _console_status, _console_hint, _modal_title,
	]:
		lbl.add_theme_font_override("font", _sans_font)
	for btn in [
		_btn_progress_tree, _btn_lang, _btn_settings, _btn_run,
		_btn_history, _btn_auto, _btn_skip, _btn_save, _btn_load,
		_btn_free_ask, _btn_modal_close,
	]:
		btn.add_theme_font_override("font", _sans_font)
	_tab_filename.add_theme_font_override("font", _mono_font)
	_code_edit.add_theme_font_override("font", _mono_font)
	_console_output.add_theme_font_override("normal_font", _mono_font)
	_dialogue_text.add_theme_font_override("normal_font", _sans_font)
	_modal_body.add_theme_font_override("normal_font", _sans_font)


func _setup_gradients() -> void:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(0.96, 0.98, 1.0, 0.88),
		Color(0.96, 0.98, 1.0, 0.42),
		Color(0.96, 0.98, 1.0, 0.0),
	])
	grad.offsets = PackedFloat32Array([0.0, 0.65, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	_top_nav_bg.texture = tex


func _setup_styles() -> void:
	var border := LightSkyTheme.COLOR_BORDER
	var navy := LightSkyTheme.COLOR_NAVY
	var sky := LightSkyTheme.COLOR_SKY_BLUE
	var text_main := LightSkyTheme.COLOR_TEXT_MAIN
	var text_sub := LightSkyTheme.COLOR_TEXT_SUB

	_top_nav_divider.color = Color(border.r, border.g, border.b, 0.72)
	LightSkyTheme.style_flat_button(_btn_progress_tree, navy, sky, 13)
	LightSkyTheme.style_flat_button(_btn_lang, text_sub, sky, 12)
	LightSkyTheme.style_flat_button(_btn_settings, text_sub, sky, 12)
	_nav_star.add_theme_color_override("font_color", LightSkyTheme.COLOR_GOLD)
	_nav_title.add_theme_color_override("font_color", text_main)
	_nav_sep.add_theme_color_override("font_color", border)

	_mcp_status_chip.add_theme_stylebox_override("panel", LightSkyTheme.make_stylebox(Color(0.941, 0.992, 0.957, 0.92), Color(0.086, 0.639, 0.290, 0.45), 1, 8, 8, 3, 3))
	_mcp_status_dot.add_theme_color_override("font_color", LightSkyTheme.COLOR_PASSED)
	_mcp_status_lbl.add_theme_color_override("font_color", navy)

	_code_terminal.add_theme_stylebox_override("panel", LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_PANEL_WHITE, border, 1))
	var tab_sb := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.98), border, 0, 16, 12, 0, 0)
	tab_sb.border_width_bottom = 1
	_tab_bar.add_theme_stylebox_override("panel", tab_sb)
	_tab_star.add_theme_color_override("font_color", LightSkyTheme.COLOR_GOLD)
	_tab_filename.add_theme_color_override("font_color", text_main)
	_tab_indicator.color = sky

	var run_normal := LightSkyTheme.make_stylebox(navy, navy, 1, 14, 14, 6, 6)
	var run_hover := LightSkyTheme.make_stylebox(Color(0.165, 0.227, 0.325, 1.0), sky, 1, 14, 14, 6, 6)
	var run_press := LightSkyTheme.make_stylebox(sky, sky, 1, 14, 14, 6, 6)
	_btn_run.add_theme_stylebox_override("normal", run_normal)
	_btn_run.add_theme_stylebox_override("hover", run_hover)
	_btn_run.add_theme_stylebox_override("pressed", run_press)
	_btn_run.add_theme_stylebox_override("focus", run_hover)
	_btn_run.add_theme_color_override("font_color", Color.WHITE)
	_btn_run.add_theme_color_override("font_hover_color", Color.WHITE)
	_btn_run.add_theme_color_override("font_pressed_color", Color.WHITE)

	var ce_sb := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.96), Color.TRANSPARENT, 0, 12, 12, 10, 10)
	_code_edit.add_theme_stylebox_override("normal", ce_sb)
	_code_edit.add_theme_stylebox_override("focus", ce_sb)
	_code_edit.add_theme_stylebox_override("read_only", ce_sb)
	_code_edit.add_theme_color_override("font_color", text_main)
	_code_edit.add_theme_color_override("font_placeholder_color", text_sub)
	_code_edit.add_theme_color_override("background_color", Color(1.0, 1.0, 1.0, 0.96))
	_code_edit.add_theme_color_override("current_line_color", LightSkyTheme.COLOR_ACTIVE_LINE)
	_code_edit.add_theme_color_override("line_number_color", text_sub)
	_code_edit.add_theme_color_override("caret_color", sky)
	_code_edit.add_theme_color_override("selection_color", LightSkyTheme.COLOR_SELECTION)
	_code_edit.add_theme_constant_override("line_spacing", 6)

	var con_sb := LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_CONSOLE_BG, border, 0)
	con_sb.border_width_top = 1
	_console_panel.add_theme_stylebox_override("panel", con_sb)
	_console_dot.add_theme_color_override("font_color", LightSkyTheme.COLOR_PASSED)
	_console_status.add_theme_color_override("font_color", text_sub)
	_console_hint.add_theme_color_override("font_color", text_sub)
	_console_output.add_theme_color_override("default_color", text_main)

	_dialogue_panel.add_theme_stylebox_override("panel", LightSkyTheme.make_stylebox(LightSkyTheme.COLOR_DIALOGUE_BG, border, 1))
	_dialogue_top_rule.color = navy
	_dialogue_text.add_theme_color_override("default_color", text_main)
	_nameplate.add_theme_stylebox_override("panel", LightSkyTheme.make_stylebox(navy, navy, 1, 14, 16, 5, 5))
	_nameplate_label.add_theme_color_override("font_color", Color.WHITE)
	_autosave_status.add_theme_color_override("font_color", LightSkyTheme.COLOR_PASSED)
	_footer_sep.add_theme_color_override("font_color", border)

	for fb in [_btn_history, _btn_auto, _btn_skip, _btn_save, _btn_load]:
		LightSkyTheme.style_flat_button(fb, text_sub, sky, 12)

	var ask_normal := LightSkyTheme.make_stylebox(Color(0.937, 0.965, 1.0, 0.95), sky, 1, 10, 10, 3, 3)
	var ask_hover := LightSkyTheme.make_stylebox(sky, sky, 1, 10, 10, 3, 3)
	_btn_free_ask.add_theme_stylebox_override("normal", ask_normal)
	_btn_free_ask.add_theme_stylebox_override("hover", ask_hover)
	_btn_free_ask.add_theme_stylebox_override("pressed", ask_hover)
	_btn_free_ask.add_theme_stylebox_override("focus", ask_hover)
	_btn_free_ask.add_theme_color_override("font_color", sky)
	_btn_free_ask.add_theme_color_override("font_hover_color", Color.WHITE)

	_overlay_modal.add_theme_stylebox_override("panel", LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.97), navy, 1))
	_modal_title.add_theme_color_override("font_color", text_main)
	_modal_body.add_theme_color_override("default_color", text_main)
	LightSkyTheme.style_flat_button(_btn_modal_close, text_sub, LightSkyTheme.COLOR_ERROR, 13)


func _setup_code_highlighter() -> void:
	var hl := CodeHighlighter.new()
	hl.number_color = LightSkyTheme.COLOR_GOLD
	hl.symbol_color = LightSkyTheme.COLOR_NAVY
	hl.function_color = LightSkyTheme.COLOR_SKY_BLUE
	hl.member_variable_color = LightSkyTheme.COLOR_TEXT_MAIN
	for kw in MIO_KEYWORDS:
		hl.add_keyword_color(kw, LightSkyTheme.COLOR_SKY_BLUE)
	hl.add_keyword_color("int64", Color(0.055, 0.455, 0.565, 1.0))
	hl.add_keyword_color("float64", Color(0.055, 0.455, 0.565, 1.0))
	hl.add_color_region("\"", "\"", Color(0.086, 0.539, 0.240, 1.0), false)
	hl.add_color_region("//", "", LightSkyTheme.COLOR_TEXT_SUB, true)
	_code_edit.syntax_highlighter = hl


func _apply_mcp_visibility() -> void:
	var visible_now: bool = mcp_enabled and bool(_active_ui_state.get("show_mcp", false))
	_mcp_status_chip.visible = visible_now
	_btn_free_ask.visible = visible_now


func _apply_ui_state(ui_state: Dictionary) -> void:
	for k in ui_state.keys():
		_active_ui_state[str(k)] = ui_state[k]
	_code_terminal.visible = bool(_active_ui_state.get("show_editor", true))
	_btn_run.visible = bool(_active_ui_state.get("show_run_btn", true))
	_apply_mcp_visibility()


func _get_story_vars() -> Dictionary:
	return {"player_bg": _player_bg, "player_name": _player_name}


func set_mcp_enabled(enabled: bool) -> void:
	mcp_enabled = enabled
	_apply_mcp_visibility()


func _bind_signals() -> void:
	_btn_progress_tree.pressed.connect(_on_progress_tree_pressed)
	_btn_lang.pressed.connect(_on_lang_pressed)
	_btn_settings.pressed.connect(_on_settings_pressed)
	_btn_run.pressed.connect(_on_run_pressed)
	_btn_history.pressed.connect(_on_history_pressed)
	_btn_auto.pressed.connect(_on_auto_pressed)
	_btn_skip.pressed.connect(_on_skip_pressed)
	_btn_save.pressed.connect(manual_save)
	_btn_load.pressed.connect(manual_load)
	_btn_free_ask.pressed.connect(_on_free_ask_pressed)
	_btn_modal_close.pressed.connect(func() -> void: _overlay_modal.visible = false)
	_dialogue_panel.gui_input.connect(_on_dialogue_gui_input)
	_runner.output_received.connect(_on_runner_output)


## 动态加载 res://data/ep00_story.json 中的指定章节。
func load_section(section_key: String, node_id: String = "", reset_code: bool = true) -> void:
	var sec: Dictionary = _parser.get_section(section_key)
	if sec.is_empty():
		_nav_title.text = "EP00 · %s" % section_key
		_dialogue_text.text = ""
		return

	_current_section_key = section_key
	if not node_id.is_empty():
		_current_node_id = node_id
	if not _visited_nodes.has(_current_node_id):
		_visited_nodes.append(_current_node_id)

	var short_code: String = section_key.replace("ep", "").replace("_", "-")
	_nav_title.text = "EP00 · %s %s" % [short_code, str(sec.get("title", section_key))]
	var mio_file: String = str(sec.get("code_file", sec.get("mio_file", "ch00_01_hello.mio")))
	_tab_filename.text = mio_file if not mio_file.is_empty() else "—"

	if reset_code:
		var has_cursor_intro: bool = false
		for st in sec.get("steps", []):
			if st is Dictionary and (st as Dictionary).has("cursor_action"):
				if str((st["cursor_action"] as Dictionary).get("mode", "")) == "type_and_select":
					has_cursor_intro = true
					break
		_code_edit.text = "" if has_cursor_intro else "\n".join(PackedStringArray(sec.get("initial_code", [])))

	var sec_bg: String = str(sec.get("bg", ""))
	if not sec_bg.is_empty():
		_visuals.set_background_path(sec_bg)

	_dialogue.hide_choice_overlay()
	_triggered_cursor_steps.clear()
	_in_pass_feedback = false
	_ep00_2_still_hai_count = 0
	_ep00_2_mio_autofixed = false
	_section_nudge_counts.clear()
	_cursor.reset_typing_state()
	_dialogue_queue = _parser.get_resolved_steps(section_key, _get_story_vars())
	_dialogue_index = 0
	_render_current_dialogue()


func _render_current_dialogue() -> void:
	_dialogue.clear_pending()
	if _dialogue_queue.is_empty():
		_dialogue_text.text = ""
		return

	var entry: Dictionary = _dialogue_queue[_dialogue_index]
	if str(entry.get("type", "dialogue")) == "choice":
		_dialogue.finish_typewriter()
		_dialogue.show_choice_overlay(entry, _on_choice_selected)
		return

	_dialogue.hide_choice_overlay()
	if entry.has("ui") and entry["ui"] is Dictionary:
		_apply_ui_state(entry["ui"])

	var bg_path: String = str(entry.get("bg", ""))
	if not bg_path.is_empty():
		_visuals.set_background_path(bg_path, str(entry.get("transition", "")), float(entry.get("transition_sec", 0.4)))

	_nameplate_label.text = "✦ %s" % str(entry.get("speaker", "Mio"))
	var portrait_path: String = str(entry.get("portrait", ""))
	if not portrait_path.is_empty():
		_visuals.set_portrait_path(portrait_path)
	else:
		_visuals.set_portrait_expression(str(entry.get("expression", "smile")))
	_visuals.apply_portrait_transform(str(entry.get("slot", "left")), float(entry.get("scale", 1.0)))

	_dialogue.show_text(str(entry.get("text", "")), float(entry.get("delay_sec", 0.0)))

	if entry.has("cursor_action") and entry["cursor_action"] is Dictionary:
		var ca: Dictionary = entry["cursor_action"]
		var step_key: String = "%s:%s:%d" % [_current_section_key, str(entry.get("tts_id", "")), _dialogue_index]
		if not _triggered_cursor_steps.has(step_key):
			_triggered_cursor_steps[step_key] = true
			var mode: String = str(ca.get("mode", ""))
			if mode == "type_and_select" and _code_edit.text.strip_edges().is_empty():
				call_deferred("play_cursor_intro_demo", "", str(ca.get("select_text", "")))
			elif mode == "select_keyword":
				call_deferred("highlight_keyword_with_cursor", str(ca.get("select_text", "")))

	_dialogue.record_history(entry)


func _on_choice_selected(save_key: String, value: String) -> void:
	if save_key == "player_bg":
		_player_bg = value
	elif save_key == "player_name":
		_player_name = value
	_dialogue.hide_choice_overlay()
	auto_save()

	var refreshed: Array[Dictionary] = _parser.get_resolved_steps(_current_section_key, _get_story_vars())
	var next_idx: int = 0
	var filtered: Array[Dictionary] = []
	for i in range(refreshed.size()):
		if str(refreshed[i].get("type", "")) == "choice":
			next_idx = mini(i + 1, refreshed.size() - 1)
			continue
		filtered.append(refreshed[i])
	_dialogue_queue = filtered
	_dialogue_index = clampi(next_idx, 0, maxi(0, _dialogue_queue.size() - 1))
	_render_current_dialogue()


func advance_dialogue() -> void:
	if _dialogue.is_waiting_for_choice() or _dialogue_queue.is_empty():
		return
	if _dialogue.is_typing_active() or _cursor.is_typing_active():
		if _dialogue.is_typing_active():
			var fallback_txt: String = str(_dialogue_queue[_dialogue_index].get("text", "")) if _dialogue_index < _dialogue_queue.size() else ""
			_dialogue.finish_typewriter(fallback_txt)
		if _cursor.is_typing_active():
			_cursor.finish_immediately()
		return
	if _dialogue_index + 1 < _dialogue_queue.size():
		_dialogue_index += 1
		_render_current_dialogue()
		auto_save()
	elif _in_pass_feedback:
		_in_pass_feedback = false
		var next_id: String = str(_parser.get_section(_current_section_key).get("next", ""))
		if not next_id.is_empty():
			load_section(next_id, next_id, next_id != "ep00_1")
			auto_save()
	else:
		_dialogue_index = _dialogue_queue.size() - 1


func set_portrait_path(path: String) -> void:
	_visuals.set_portrait_path(path)


func set_portrait_expression(expr: String) -> void:
	_visuals.set_portrait_expression(expr)


func set_background_path(path: String, transition: String = "", duration: float = 0.4) -> void:
	_visuals.set_background_path(path, transition, duration)


func play_cursor_intro_demo(target_code: String = "", select_text: String = "") -> void:
	_cursor.play_intro_demo(_current_section_key, target_code, select_text)


func finish_cursor_intro_immediately() -> void:
	_cursor.finish_immediately()


func highlight_keyword_with_cursor(keyword: String) -> void:
	_cursor.highlight_keyword(_current_section_key, keyword)


func _on_run_pressed() -> void:
	var src: String = _code_edit.text
	var eval_res: Dictionary = CodeEvaluator.evaluate(_runner, src)
	var used_real_compiler: bool = bool(eval_res["used_real_compiler"])
	var outputs: Array[String] = eval_res["outputs"]
	var errors: Array[String] = eval_res["errors"]
	var vars: Dictionary = eval_res["vars"]

	if not errors.is_empty():
		var err_text: String = "\n".join(PackedStringArray(errors))
		_set_console_state(LightSkyTheme.COLOR_ERROR, "编译/运行出错 · %d 行 | 输出 / Console" % errors.size())
		_console_output.text = err_text
		var picked: Dictionary = CodeEvaluator.pick_error_feedback(_parser, _current_section_key, src, err_text, _get_story_vars())
		var dlg: String = str(picked.get("text", picked.get("dialogue", "")))
		if not dlg.is_empty():
			_dialogue.start_typewriter(dlg)
			var p_path: String = str(picked.get("portrait", ""))
			if not p_path.is_empty():
				_visuals.set_portrait_path(p_path)
			else:
				_visuals.set_portrait_expression(str(picked.get("expression", "annoyed")))
		return

	var engine_tag: String = "Mio 编译器" if used_real_compiler else "预览模式"
	_set_console_state(LightSkyTheme.COLOR_PASSED, "运行完成（%s） · %d 行输出 | 输出 / Console" % [engine_tag, outputs.size()])
	_console_output.text = "(无输出)" if outputs.is_empty() else "\n".join(PackedStringArray(outputs))

	var call_check: Dictionary = CodeEvaluator.check_call_vars_feedback(_parser, _current_section_key, _tab_filename.text, vars, _get_story_vars(), src)
	if bool(call_check["has_player_name"]):
		_player_name = str(call_check["player_name"])
	if bool(call_check["intercepted"]):
		_in_pass_feedback = false
		if str(call_check.get("reason", "")) == "still_hai":
			_ep00_2_still_hai_count += 1
			if _ep00_2_still_hai_count >= 2:
				var fix_fb1: Dictionary = _parser.get_fail_branch("ep00_2", "still_hai_auto_fix", _get_story_vars())
				var fix_fb2: Dictionary = _parser.get_fail_branch("ep00_2", "still_hai_auto_fix_done", _get_story_vars())
				var fix_queue: Array[Dictionary] = []
				if not fix_fb1.is_empty():
					fix_queue.append(fix_fb1)
				if not fix_fb2.is_empty():
					fix_queue.append(fix_fb2)
				if not fix_queue.is_empty():
					_play_feedback_queue(fix_queue)
				_ep00_2_mio_autofixed = true
				call_deferred("_auto_replace_ep00_2_hai")
				return
		var reason: String = str(call_check.get("reason", ""))
		if reason == "still_skip_2" or reason == "still_default_21":
			var cnt: int = int(_section_nudge_counts.get(reason, 0)) + 1
			_section_nudge_counts[reason] = cnt
			if cnt >= 2:
				var insist_id: String = reason + "_insist"
				var insist_fb: Dictionary = _parser.get_fail_branch(_current_section_key, insist_id, _get_story_vars())
				if not insist_fb.is_empty():
					_play_feedback_queue([insist_fb])
					var kw: String = "2" if reason == "still_skip_2" else "21"
					call_deferred("highlight_keyword_with_cursor", kw)
					return
		_play_feedback_queue(call_check["queue"])
		return

	if not _passed_nodes.has(_current_node_id):
		_passed_nodes.append(_current_node_id)

	var pass_steps: Array[Dictionary] = _parser.get_pass_feedback(_current_section_key, _get_story_vars())
	if _current_section_key == "ep00_2" and _ep00_2_mio_autofixed:
		var autofix_raw: Array = _parser.get_section(_current_section_key).get("pass_feedback_autofix", [])
		if not autofix_raw.is_empty():
			var sv: Dictionary = _get_story_vars()
			pass_steps = []
			for item in autofix_raw:
				if item is Dictionary:
					var copy_item: Dictionary = (item as Dictionary).duplicate(true)
					copy_item["text"] = str(copy_item.get("text", "")).replace("{player_name}", str(sv.get("player_name", "")))
					pass_steps.append(copy_item)
	if not pass_steps.is_empty():
		_in_pass_feedback = true
		_play_feedback_queue(pass_steps)
	auto_save()


func _auto_replace_ep00_2_hai() -> void:
	_cursor.replace_keyword_with_cursor("hai", "iie", "ready")


func _play_feedback_queue(entries: Array) -> void:
	_dialogue.hide_choice_overlay()
	_dialogue_queue.clear()
	for item in entries:
		if item is Dictionary:
			_dialogue_queue.append((item as Dictionary).duplicate(true))
	_dialogue_index = 0
	_render_current_dialogue()


func _set_console_state(dot_color: Color, label_text: String) -> void:
	_console_dot.add_theme_color_override("font_color", dot_color)
	_console_status.text = label_text


func _on_runner_output(line: String) -> void:
	_console_output.text = line if _console_output.text.is_empty() else _console_output.text + "\n" + line


func collect_save_data() -> Dictionary:
	return {
		"current_node_id": _current_node_id,
		"player_bg": _player_bg,
		"player_name": _player_name,
		"visited_nodes": _visited_nodes,
		"passed_nodes": _passed_nodes,
		"code_draft": _code_edit.text,
	}


func apply_save_data(data: Dictionary) -> void:
	if data.is_empty():
		return
	_current_node_id = str(data.get("current_node_id", _current_node_id))
	_player_bg = str(data.get("player_bg", _player_bg))
	_player_name = str(data.get("player_name", _player_name))
	_visited_nodes.clear()
	for v in data.get("visited_nodes", []):
		_visited_nodes.append(str(v))
	_passed_nodes.clear()
	for p in data.get("passed_nodes", []):
		_passed_nodes.append(str(p))
	var draft: String = str(data.get("code_draft", ""))
	if not draft.is_empty():
		_code_edit.text = draft


func auto_save() -> void:
	if _save_manager.save_data(collect_save_data()):
		_flash_autosave_indicator("● 已自动保存", LightSkyTheme.COLOR_PASSED)


func manual_save() -> void:
	if _save_manager.save_data(collect_save_data()):
		_flash_autosave_indicator("● 已手动存档", LightSkyTheme.COLOR_SKY_BLUE)
	else:
		_flash_autosave_indicator("● 存档失败", LightSkyTheme.COLOR_ERROR)


func manual_load() -> void:
	if not _save_manager.has_save():
		_flash_autosave_indicator("● 暂无存档", LightSkyTheme.COLOR_GOLD)
		return
	var data: Dictionary = _save_manager.load_data()
	if data.is_empty():
		_flash_autosave_indicator("● 读档失败", LightSkyTheme.COLOR_ERROR)
		return
	apply_save_data(data)
	_flash_autosave_indicator("● 已读取存档", LightSkyTheme.COLOR_PASSED)


func _flash_autosave_indicator(msg: String, color: Color) -> void:
	_autosave_status.text = msg
	_autosave_status.add_theme_color_override("font_color", color)
	if _autosave_tween != null and _autosave_tween.is_valid():
		_autosave_tween.kill()
	_autosave_tween = create_tween()
	_autosave_tween.tween_property(_autosave_status, "modulate:a", 1.0, 0.22)
	_autosave_tween.tween_interval(1.5)
	_autosave_tween.tween_property(_autosave_status, "modulate:a", 0.0, 0.45)


func _on_dialogue_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance_dialogue()


func _on_progress_tree_pressed() -> void:
	auto_save()
	var err: Error = get_tree().change_scene_to_file(PROGRESS_TREE_SCENE)
	if err != OK:
		push_error("Failed to open %s (err=%d)" % [PROGRESS_TREE_SCENE, err])


func _on_lang_pressed() -> void:
	_current_lang = "JA" if _current_lang == "ZH" else "ZH"
	_btn_lang.text = "ZH | JA"
	_flash_autosave_indicator("● 语言：%s" % _current_lang, LightSkyTheme.COLOR_SKY_BLUE)


func _on_settings_pressed() -> void:
	_modal_title.text = "设置 · Settings"
	_modal_body.text = (
		"分辨率基准：1440×900（Light Sky Terrace）\n"
		+ "运行快捷键：Cmd/Ctrl + Enter\n"
		+ "快速存档：Cmd/Ctrl + S（user://mio_save.json）\n"
		+ "MCP 状态：%s" % ("已启用" if mcp_enabled else "未启用（可选）")
	)
	_overlay_modal.visible = true


func _on_history_pressed() -> void:
	_modal_title.text = "回看 · Dialogue Log"
	_modal_body.text = _dialogue.get_history_text()
	_overlay_modal.visible = true


func _on_auto_pressed() -> void:
	_dialogue.auto_play_enabled = not _dialogue.auto_play_enabled
	_dialogue.reset_auto_play_timer()
	_btn_auto.add_theme_color_override("font_color", LightSkyTheme.COLOR_SKY_BLUE if _dialogue.auto_play_enabled else LightSkyTheme.COLOR_TEXT_SUB)


func _on_skip_pressed() -> void:
	if not _dialogue_queue.is_empty():
		_dialogue_index = _dialogue_queue.size() - 1
		_render_current_dialogue()


func _on_free_ask_pressed() -> void:
	if not mcp_enabled:
		return
	_modal_title.text = "自由提问（MCP）"
	_modal_body.text = "MCP 助手通道已就绪。"
	_overlay_modal.visible = true
