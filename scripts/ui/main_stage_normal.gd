extends Control
## 02_Main_Stage_Normal 主控制器 — Light Sky Terrace（1440×900，严格 0px 直角）。
## 动态读取 res://data/ep00_story.json，编排 StageVisuals / CursorChoreographer /
## DialoguePresenter / CodeEvaluator / MioRunner / SaveManager。
## 【导出提醒】打包导出时请在 `export_presets.cfg` 的 `include_filter` 中包含 `*.json`。

const PROGRESS_TREE_SCENE: String = "res://scenes/04_CI_Progress_Tree.tscn"
const WAVES_SFX_PATH: String = "res://assets/audio/waves_intro.wav"
const WAVES_SFX_DB: float = -10.0
const STAGE_BGM_PATH: String = "res://assets/audio/Sunny Terrace.wav"
const BGM_TARGET_DB: float = -10.5
const BGM_SILENT_DB: float = -36.0
const BGM_DELAY_AFTER_WAVES_SEC: float = 3.7
const BGM_FADE_IN_SEC: float = 2.0
const BGM_FADE_OUT_SEC: float = 0.45
const VOICE_DIR_ZH: String = "res://data/voice/ep00/"
const VOICE_DIR_JA: String = "res://data/voice/ep00_ja/"
const VOICE_DB: float = -2.0
const DEBUG_DRAWER_SCRIPT := preload("res://scripts/ui/stage/debug_drawer.gd")
const FILE_TREE_PANEL_SCRIPT := preload("res://scripts/ui/stage/file_tree_panel.gd")
const SETTINGS_DRAWER_SCRIPT := preload("res://scripts/ui/settings_drawer.gd")

const MIO_KEYWORDS: Array[String] = [
	"kaku", "teisu", "moshi", "sore", "aida", "nukeru",
	"tsuzuku", "waza", "kaesu", "mu", "hai", "iie", "chant",
	"yobu", "koukai",
]

const DEFAULT_NUDGE_KEYWORDS: Dictionary = {
	"still_skip_2": "2",
	"still_default_21": "21",
	"still_default_144": "144.0",
	"missing_koukai": "waza greet",
	"still_default_str": "\" v2.0.0\"",
	"still_default_42": "\"42\"",
}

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
var _debug_drawer: Control
var _settings_drawer: Control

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
	"show_file_tree": false,
	"show_run_btn": false,
	"show_mcp": false,
}
var _is_readonly_preview: bool = false
var _is_compiling: bool = false
var _run_request_id: int = 0
var _waves_player: AudioStreamPlayer
var _waves_tween: Tween
var _bgm_player: AudioStreamPlayer
var _bgm_tween: Tween
var _bgm_request_id: int = 0
var _voice_player: AudioStreamPlayer
var _is_leaving_stage: bool = false
var _active_compile_task_id: int = -1
var _active_compile_state: Dictionary = {}
var _run_btn_default_text: String = "▸ 运行"
var _main_file_name: String = "ch00_01_hello.mio"
var _main_code_draft: String = ""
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
@onready var _editor_row: HBoxContainer = $CodeTerminal/VBox/EditorRow
@onready var _file_tree_panel: PanelContainer = $CodeTerminal/VBox/EditorRow/FileTreePanel
@onready var _code_edit: CodeEdit = $CodeTerminal/VBox/EditorRow/CodeEdit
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
	_parser = EP00ScriptParser.load_all_episodes()
	_save_manager = SaveManager.new()
	_runner = MioRunner.new()
	_runner.name = "MioRunner"
	add_child(_runner)

	_setup_fonts()
	_setup_gradients()
	_setup_styles()
	_setup_code_highlighter()
	_file_tree_panel.setup(_mono_font, _sans_font)
	if not _btn_run.text.is_empty():
		_run_btn_default_text = _btn_run.text

	_visuals = StageVisuals.new()
	_visuals.setup(self, _bg_rect, _mio_portrait, _parser)
	_cursor = CursorChoreographer.new()
	_cursor.setup(self, _mio_cursor, _code_edit, _parser)
	_cursor.typing_state_changed.connect(_on_cursor_typing_state_changed)
	_dialogue = DialoguePresenter.new()
	_dialogue.setup(self, _dialogue_text, _sans_font)
	_dialogue.apply_settings(SETTINGS_DRAWER_SCRIPT.load_settings())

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

	if OS.is_debug_build():
		_setup_debug_drawer()

	if play_intro_cursor_on_ready:
		call_deferred("play_cursor_intro_demo")

	if tree != null and tree.has_meta("scene_transition_in"):
		tree.remove_meta("scene_transition_in")
		_play_scene_transition_in()


func _play_scene_transition_in() -> void:
	var overlay: CanvasLayer = get_tree().root.get_node_or_null("SceneTransitionOverlay") as CanvasLayer
	if overlay == null:
		return
	var curtain: ColorRect = overlay.get_node_or_null("Curtain") as ColorRect
	if curtain == null:
		overlay.queue_free()
		return
	var accent: Control = overlay.get_node_or_null("CenterAccent") as Control
	var wipe_mat: ShaderMaterial = curtain.material as ShaderMaterial
	curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	await get_tree().process_frame
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	await get_tree().create_timer(0.12).timeout
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	var tw := create_tween()
	tw.set_parallel(true)
	if accent != null:
		tw.tween_property(accent, "modulate:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(accent, "scale", Vector2(1.06, 1.06), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if wipe_mat != null:
		tw.tween_method(
			func(v: float) -> void:
				if is_instance_valid(wipe_mat):
					wipe_mat.set_shader_parameter("progress", v),
			1.0, 2.0, 0.58
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(curtain, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished
	if is_instance_valid(overlay):
		overlay.queue_free()


func _exit_tree() -> void:
	_cancel_pending_compile()
	_bgm_request_id += 1
	if _waves_tween != null and _waves_tween.is_valid():
		_waves_tween.kill()
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	if is_instance_valid(_waves_player):
		_waves_player.stop()
	if is_instance_valid(_bgm_player):
		_bgm_player.stop()
	_stop_voice()


func _ensure_stage_bgm_player() -> bool:
	if _bgm_player != null:
		return true
	if not ResourceLoader.exists(STAGE_BGM_PATH):
		return false
	var stream: AudioStream = load(STAGE_BGM_PATH) as AudioStream
	if stream == null:
		return false
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		if wav.loop_end <= 0 and wav.mix_rate > 0:
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
		stream = wav
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "StageBGM"
	_bgm_player.stream = stream
	_bgm_player.volume_db = BGM_SILENT_DB
	_bgm_player.finished.connect(func() -> void:
		if not _is_leaving_stage and is_instance_valid(_bgm_player):
			_bgm_player.play()
	)
	add_child(_bgm_player)
	return true


func _schedule_stage_bgm(delay_sec: float, fade_in_sec: float) -> void:
	if _bgm_player != null and _bgm_player.playing:
		return
	_bgm_request_id += 1
	var req_id: int = _bgm_request_id
	if delay_sec > 0.0:
		await get_tree().create_timer(delay_sec).timeout
		if req_id != _bgm_request_id or _is_leaving_stage or not is_instance_valid(self) or not is_inside_tree():
			return
	if not _ensure_stage_bgm_player():
		return
	if _bgm_player.playing:
		return
	if _bgm_tween != null and _bgm_tween.is_valid():
		_bgm_tween.kill()
	_bgm_player.volume_db = BGM_SILENT_DB
	_bgm_player.play()
	_bgm_tween = create_tween()
	_bgm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_TARGET_DB, fade_in_sec)


func _play_opening_waves() -> void:
	if not ResourceLoader.exists(WAVES_SFX_PATH):
		return
	if _waves_player == null:
		var stream: AudioStream = load(WAVES_SFX_PATH) as AudioStream
		if stream == null:
			return
		_waves_player = AudioStreamPlayer.new()
		_waves_player.name = "OpeningWavesSFX"
		_waves_player.stream = stream
		add_child(_waves_player)
	if _waves_tween != null and _waves_tween.is_valid():
		_waves_tween.kill()
	_waves_player.volume_db = WAVES_SFX_DB
	_waves_player.stop()
	_waves_player.play()


func _stop_opening_waves() -> void:
	if _waves_player == null or not _waves_player.playing:
		return
	if _waves_tween != null and _waves_tween.is_valid():
		_waves_tween.kill()
	_waves_tween = create_tween()
	_waves_tween.tween_property(_waves_player, "volume_db", BGM_SILENT_DB, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_waves_tween.chain().tween_callback(func() -> void:
		if is_instance_valid(_waves_player):
			_waves_player.stop()
	)


func _stop_voice() -> void:
	if is_instance_valid(_voice_player) and _voice_player.playing:
		_voice_player.stop()


func _get_voice_dir() -> String:
	return VOICE_DIR_JA if _current_lang == "JA" else VOICE_DIR_ZH


func _play_voice_for_entry(entry: Dictionary) -> void:
	_stop_voice()
	var tts_id: String = str(entry.get("tts_id", ""))
	if tts_id.is_empty():
		return
	var voice_path: String = "%s%s.wav" % [_get_voice_dir(), tts_id]
	if not ResourceLoader.exists(voice_path):
		return
	var stream: AudioStream = load(voice_path) as AudioStream
	if stream == null:
		return
	if _voice_player == null:
		_voice_player = AudioStreamPlayer.new()
		_voice_player.name = "DialogueVoicePlayer"
		add_child(_voice_player)
	_voice_player.volume_db = VOICE_DB
	_voice_player.stream = stream
	_voice_player.play()


func _process(delta: float) -> void:
	var drawer_open: bool = _settings_drawer != null and bool(_settings_drawer.call("is_drawer_open"))
	var voice_playing: bool = is_instance_valid(_voice_player) and _voice_player.playing
	if _dialogue.tick_auto_play(delta, _overlay_modal.visible or drawer_open or _cursor.is_typing_active() or voice_playing):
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
		elif (ke.keycode == KEY_F12 or ke.keycode == KEY_QUOTELEFT) and _debug_drawer != null:
			_debug_drawer.toggle()
			_refresh_debug_drawer()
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
	var run_disabled := LightSkyTheme.make_stylebox(Color(0.580, 0.639, 0.722, 0.85), Color(0.580, 0.639, 0.722, 0.85), 1, 14, 14, 6, 6)
	_btn_run.add_theme_stylebox_override("normal", run_normal)
	_btn_run.add_theme_stylebox_override("hover", run_hover)
	_btn_run.add_theme_stylebox_override("pressed", run_press)
	_btn_run.add_theme_stylebox_override("focus", run_hover)
	_btn_run.add_theme_stylebox_override("disabled", run_disabled)
	_btn_run.add_theme_color_override("font_color", Color.WHITE)
	_btn_run.add_theme_color_override("font_hover_color", Color.WHITE)
	_btn_run.add_theme_color_override("font_pressed_color", Color.WHITE)
	_btn_run.add_theme_color_override("font_disabled_color", Color(1.0, 1.0, 1.0, 0.92))

	var ce_sb := LightSkyTheme.make_stylebox(Color(1.0, 1.0, 1.0, 0.96), Color.TRANSPARENT, 0, 12, 12, 10, 10)
	_code_edit.add_theme_stylebox_override("normal", ce_sb)
	_code_edit.add_theme_stylebox_override("focus", ce_sb)
	_code_edit.add_theme_stylebox_override("read_only", ce_sb)
	_code_edit.add_theme_color_override("font_color", text_main)
	_code_edit.add_theme_color_override("font_readonly_color", text_main)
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
	hl.add_keyword_color("string", Color(0.055, 0.455, 0.565, 1.0))
	hl.add_keyword_color("unit", Color(0.055, 0.455, 0.565, 1.0))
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
	var want_tree: bool = bool(_active_ui_state.get("show_file_tree", false))
	var tree_changed: bool = (_file_tree_panel.visible != want_tree)
	_file_tree_panel.visible = want_tree
	_code_terminal.offset_left = 480.0 if want_tree else 592.0
	if tree_changed and _editor_row != null:
		_editor_row.notification(Container.NOTIFICATION_SORT_CHILDREN)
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
	_file_tree_panel.file_selected.connect(_on_file_tree_selected)
	_code_edit.text_changed.connect(_on_code_edit_text_changed)
	_runner.output_received.connect(_on_runner_output)


## 动态加载 res://data/ep00_story.json 中的指定章节。
func load_section(section_key: String, node_id: String = "", reset_code: bool = true) -> void:
	_cancel_pending_compile()
	_stop_voice()
	var sec: Dictionary = _parser.get_section(section_key)
	if sec.is_empty():
		_nav_title.text = "EP00 · %s" % section_key
		_dialogue_text.text = ""
		_refresh_editor_lock_state()
		return

	_current_section_key = section_key
	if section_key == "ep00_0":
		_play_opening_waves()
		_schedule_stage_bgm(BGM_DELAY_AFTER_WAVES_SEC, BGM_FADE_IN_SEC)
	else:
		_stop_opening_waves()
		_schedule_stage_bgm(0.0, 1.2)
	if not node_id.is_empty():
		_current_node_id = node_id
	if not _visited_nodes.has(_current_node_id):
		_visited_nodes.append(_current_node_id)

	var ep_label: String = str(sec.get("episode", "EP01" if section_key.begins_with("ep01_") else "EP00"))
	var short_code: String = section_key.replace("ep", "").replace("_", "-")
	_nav_title.text = "%s · %s %s" % [ep_label, short_code, str(sec.get("title", section_key))]
	var mio_file: String = str(sec.get("code_file", sec.get("mio_file", "ch00_01_hello.mio")))
	_main_file_name = mio_file if not mio_file.is_empty() else "—"
	_is_readonly_preview = false
	_tab_filename.text = _main_file_name
	_tab_indicator.color = LightSkyTheme.COLOR_SKY_BLUE

	var raw_tree: Variant = sec.get("file_tree", [])
	if raw_tree is Array and not (raw_tree as Array).is_empty():
		_file_tree_panel.set_tree_data(raw_tree as Array)
	elif section_key.begins_with("ep01_") and not mio_file.is_empty():
		_file_tree_panel.set_tree_data(FILE_TREE_PANEL_SCRIPT.get_default_ep01_tree(mio_file))

	if reset_code:
		var has_cursor_intro: bool = false
		for st in sec.get("steps", []):
			if st is Dictionary and (st as Dictionary).has("cursor_action"):
				if str((st["cursor_action"] as Dictionary).get("mode", "")) == "type_and_select":
					has_cursor_intro = true
					break
		_code_edit.text = "" if has_cursor_intro else "\n".join(PackedStringArray(sec.get("initial_code", [])))
		_main_code_draft = _code_edit.text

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
		_stop_voice()
		_dialogue_text.text = ""
		_refresh_editor_lock_state()
		return

	var entry: Dictionary = _dialogue_queue[_dialogue_index]
	if str(entry.get("type", "dialogue")) == "choice":
		_stop_voice()
		_dialogue.finish_typewriter()
		_dialogue.show_choice_overlay(entry, _on_choice_selected)
		_refresh_editor_lock_state()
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
	_play_voice_for_entry(entry)

	if entry.has("demo_console") and entry["demo_console"] is Dictionary:
		var dc: Dictionary = entry["demo_console"]
		var dc_status: String = str(dc.get("status", "ready"))
		var dc_label: String = str(dc.get("label", "输出就绪 · 等待运行 | 输出 / Console"))
		var dc_out: String = str(dc.get("output", ""))
		var dc_color: Color = LightSkyTheme.COLOR_PASSED
		if dc_status == "error":
			dc_color = LightSkyTheme.COLOR_ERROR
		elif dc_status == "ready":
			dc_color = LightSkyTheme.COLOR_PASSED
		_set_console_state(dc_color, dc_label)
		_console_output.text = dc_out

	var target_file: String = str(entry.get("select_file", ""))
	if not target_file.is_empty() and _file_tree_panel != null and _file_tree_panel.visible:
		call_deferred("_guide_select_file", target_file, entry.get("cursor_action", {}))
	elif entry.has("cursor_action") and entry["cursor_action"] is Dictionary:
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
	_refresh_editor_lock_state()
	_refresh_debug_drawer()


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
		if next_id.is_empty() and _current_section_key == "ep00_end" and _parser.sections.has("ep01_1"):
			next_id = "ep01_1"
		if not next_id.is_empty():
			load_section(next_id, next_id, next_id != "ep00_1")
			auto_save()
	elif _current_section_key == "ep00_end" and _parser.sections.has("ep01_1"):
		if not _passed_nodes.has("ep00_end"):
			_passed_nodes.append("ep00_end")
		load_section("ep01_1", "ep01_1", true)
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


func _is_mio_explaining() -> bool:
	if _cursor != null and _cursor.is_typing_active():
		return true
	if _dialogue != null and _dialogue.is_waiting_for_choice():
		return true
	if _dialogue_queue.is_empty():
		return false
	return _dialogue_index < _dialogue_queue.size() - 1


func _refresh_editor_lock_state() -> void:
	var explaining: bool = _is_mio_explaining()
	var locked: bool = explaining or _is_compiling or _is_readonly_preview
	if _code_edit != null:
		_code_edit.editable = not locked
		_code_edit.modulate.a = 1.0
	if _btn_run != null:
		var run_disabled: bool = _is_compiling or explaining
		_btn_run.disabled = run_disabled
		_btn_run.modulate.a = 0.72 if run_disabled else 1.0


func _on_cursor_typing_state_changed(_active: bool) -> void:
	_refresh_editor_lock_state()


func _cancel_pending_compile() -> void:
	_run_request_id += 1
	if not _active_compile_state.is_empty():
		_active_compile_state["cancelled"] = true
		_active_compile_state = {}
	_active_compile_task_id = -1
	if _is_compiling:
		_is_compiling = false
		if _btn_run != null:
			_btn_run.text = _run_btn_default_text


func _on_file_tree_selected(entry: Dictionary) -> void:
	var entry_path: String = str(entry.get("path", entry.get("name", "")))
	if entry_path == _file_tree_panel.get_main_file_path() or bool(entry.get("active", false)):
		_exit_readonly_preview(true)
		return

	if not _is_readonly_preview:
		_main_code_draft = _code_edit.text
	_is_readonly_preview = true
	_refresh_editor_lock_state()
	var preview_code: String = str(entry.get("preview_code", ""))
	if preview_code.is_empty():
		var badge: String = str(entry.get("badge", ""))
		var note: String = " [%s]" % badge if not badge.is_empty() else ""
		preview_code = "// 只读预览：%s%s\n// 切回主文件 %s 继续编辑。" % [entry_path, note, _main_file_name]
	_code_edit.text = preview_code
	_tab_filename.text = "%s [只读预览]" % str(entry.get("name", entry_path))
	_tab_indicator.color = LightSkyTheme.COLOR_TEXT_SUB


func _guide_select_file(target_path: String, cursor_action: Variant = {}) -> void:
	if _file_tree_panel == null or not _file_tree_panel.visible:
		return
	var row_pos: Vector2 = _file_tree_panel.get_row_global_center(target_path)
	var do_select := func() -> void:
		_file_tree_panel.select_file_by_path(target_path, true)
		if cursor_action is Dictionary and not (cursor_action as Dictionary).is_empty():
			var ca: Dictionary = cursor_action
			var mode: String = str(ca.get("mode", ""))
			if mode == "select_keyword":
				var kw: String = str(ca.get("select_text", ""))
				if _is_readonly_preview:
					call_deferred("_highlight_keyword_in_current_view", kw)
				else:
					call_deferred("highlight_keyword_with_cursor", kw)
	if row_pos.x < 0.0 or _mio_cursor == null:
		do_select.call()
		return
	if not _mio_cursor.visible:
		_mio_cursor.global_position = row_pos + Vector2(120.0, 40.0)
		_mio_cursor.modulate.a = 0.0
		_mio_cursor.visible = true
	var tw := create_tween()
	tw.tween_property(_mio_cursor, "modulate:a", 1.0, 0.12)
	tw.parallel().tween_property(_mio_cursor, "global_position", row_pos, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(_mio_cursor, "rotation_degrees", -8.0, 0.06)
	tw.parallel().tween_property(_mio_cursor, "scale", Vector2(0.92, 0.92), 0.06)
	tw.tween_callback(do_select)
	tw.tween_property(_mio_cursor, "rotation_degrees", 0.0, 0.08)
	tw.parallel().tween_property(_mio_cursor, "scale", Vector2.ONE, 0.08)


func _exit_readonly_preview(restore_draft: bool) -> void:
	if not _is_readonly_preview:
		return
	_is_readonly_preview = false
	if restore_draft:
		_code_edit.text = _main_code_draft
	_tab_filename.text = _main_file_name
	_tab_indicator.color = LightSkyTheme.COLOR_SKY_BLUE
	_file_tree_panel.select_main_file()
	_refresh_editor_lock_state()


func _highlight_keyword_in_current_view(keyword: String) -> void:
	if _file_tree_panel.visible and _editor_row != null:
		_editor_row.notification(Container.NOTIFICATION_SORT_CHILDREN)
	_cursor.highlight_keyword(_current_section_key, keyword)


func highlight_keyword_with_cursor(keyword: String) -> void:
	if _is_readonly_preview:
		_exit_readonly_preview(true)
	if _file_tree_panel.visible and _editor_row != null:
		_editor_row.notification(Container.NOTIFICATION_SORT_CHILDREN)
	_cursor.highlight_keyword(_current_section_key, keyword)


func _on_code_edit_text_changed() -> void:
	if not _cursor.is_typing_active():
		_cursor.hide_cursor(0.15)


func _on_run_pressed() -> void:
	if _is_compiling or _is_mio_explaining():
		return
	_cursor.hide_cursor(0.12)
	if _is_readonly_preview:
		_exit_readonly_preview(true)
		_flash_autosave_indicator("● 已切回主文件并运行", LightSkyTheme.COLOR_SKY_BLUE)

	var src: String = _code_edit.text
	var raw_proj: Variant = _parser.get_section(_current_section_key).get("run_project", {})
	var project_cfg: Dictionary = raw_proj if raw_proj is Dictionary else {}
	var job: Dictionary = CodeEvaluator.prepare_eval_job(_runner, src, project_cfg)
	var run_ctx: Dictionary = {
		"section_key": _current_section_key,
		"node_id": _current_node_id,
		"src": src,
		"tab_filename": _tab_filename.text,
	}

	_run_request_id += 1
	var req_id: int = _run_request_id
	var job_state: Dictionary = {"cancelled": false}
	_active_compile_state = job_state
	_is_compiling = true
	_btn_run.text = "编译中…"
	_refresh_editor_lock_state()
	_set_console_state(LightSkyTheme.COLOR_SKY_BLUE, "正在编译运行… | 输出 / Console")

	var weak_self: WeakRef = weakref(self)
	var task_id: int = WorkerThreadPool.add_task(func() -> void:
		var eval_res: Dictionary = CodeEvaluator.execute_eval_job(job)
		if bool(job_state.get("cancelled", false)):
			return
		var host: Object = weak_self.get_ref()
		if host != null and is_instance_valid(host):
			host.call_deferred("_on_compile_finished", req_id, eval_res, run_ctx)
	)
	_active_compile_task_id = task_id
	if task_id == -1:
		_active_compile_state = {}
		_is_compiling = false
		_btn_run.text = _run_btn_default_text
		_refresh_editor_lock_state()
		_set_console_state(LightSkyTheme.COLOR_ERROR, "编译任务启动失败 | 输出 / Console")


func _on_compile_finished(req_id: int, eval_res: Dictionary, run_ctx: Dictionary) -> void:
	if not is_instance_valid(self) or not is_inside_tree():
		return
	if req_id != _run_request_id:
		return

	_is_compiling = false
	_active_compile_task_id = -1
	_active_compile_state = {}
	_btn_run.text = _run_btn_default_text
	_refresh_editor_lock_state()

	var section_key: String = str(run_ctx.get("section_key", _current_section_key))
	var node_id: String = str(run_ctx.get("node_id", _current_node_id))
	var src: String = str(run_ctx.get("src", ""))
	var tab_filename: String = str(run_ctx.get("tab_filename", _tab_filename.text))
	var used_real_compiler: bool = bool(eval_res.get("used_real_compiler", false))
	var outputs: Array[String] = eval_res.get("outputs", [] as Array[String])
	var errors: Array[String] = eval_res.get("errors", [] as Array[String])
	var vars: Dictionary = eval_res.get("vars", {})

	if not errors.is_empty():
		var err_text: String = "\n".join(PackedStringArray(errors))
		_set_console_state(LightSkyTheme.COLOR_ERROR, "编译/运行出错 · %d 行 | 输出 / Console" % errors.size())
		_console_output.text = err_text
		if section_key == "ep01_2" and err_text.contains("E0205"):
			var cnt_e2: int = int(_section_nudge_counts.get("missing_koukai", 0)) + 1
			_section_nudge_counts["missing_koukai"] = cnt_e2
			if cnt_e2 >= 2:
				var insist_e2: Dictionary = _parser.get_fail_branch("ep01_2", "missing_koukai_insist", _get_story_vars())
				if not insist_e2.is_empty():
					_play_feedback_queue([insist_e2])
					call_deferred("highlight_keyword_with_cursor", str(insist_e2.get("cursor_keyword", "waza greet")))
					return
			var q_e2_err: Array[Dictionary] = _build_fail_queue("ep01_2", ["missing_koukai", "missing_koukai_followup"])
			if not q_e2_err.is_empty():
				_play_feedback_queue(q_e2_err)
				return
		var picked: Dictionary = CodeEvaluator.pick_error_feedback(_parser, section_key, src, err_text, _get_story_vars())
		var dlg: String = str(picked.get("text", picked.get("dialogue", "")))
		if not dlg.is_empty():
			_dialogue.start_typewriter(dlg)
			_play_voice_for_entry(picked)
			var p_path: String = str(picked.get("portrait", ""))
			if not p_path.is_empty():
				_visuals.set_portrait_path(p_path)
			else:
				_visuals.set_portrait_expression(str(picked.get("expression", "annoyed")))
		return

	var engine_tag: String = "Mio 编译器" if used_real_compiler else "预览模式"
	_set_console_state(LightSkyTheme.COLOR_PASSED, "运行完成（%s） · %d 行输出 | 输出 / Console" % [engine_tag, outputs.size()])
	_console_output.text = "(无输出)" if outputs.is_empty() else "\n".join(PackedStringArray(outputs))

	var call_check: Dictionary = CodeEvaluator.check_call_vars_feedback(_parser, section_key, tab_filename, vars, _get_story_vars(), src)
	if bool(call_check["has_player_name"]):
		_player_name = str(call_check["player_name"])
	if bool(call_check["intercepted"]):
		_in_pass_feedback = false
		if str(call_check.get("reason", "")) == "still_hai":
			_ep00_2_still_hai_count += 1
			if _ep00_2_still_hai_count >= 2:
				var fix_queue: Array[Dictionary] = _build_fail_queue("ep00_2", ["still_hai_auto_fix", "still_hai_auto_fix_done"])
				if not fix_queue.is_empty():
					_play_feedback_queue(fix_queue)
				_ep00_2_mio_autofixed = true
				call_deferred("_auto_replace_ep00_2_hai")
				return
		var reason: String = str(call_check.get("reason", ""))
		if DEFAULT_NUDGE_KEYWORDS.has(reason):
			var cnt: int = int(_section_nudge_counts.get(reason, 0)) + 1
			_section_nudge_counts[reason] = cnt
			if cnt >= 2:
				var insist_id: String = reason + "_insist"
				var insist_fb: Dictionary = _parser.get_fail_branch(section_key, insist_id, _get_story_vars())
				if not insist_fb.is_empty():
					_play_feedback_queue([insist_fb])
					var kw: String = str(insist_fb.get("cursor_keyword", ""))
					if kw.is_empty():
						kw = str(_parser.get_section(section_key).get("nudge_keyword", ""))
					if kw.is_empty():
						kw = str(DEFAULT_NUDGE_KEYWORDS.get(reason, ""))
					if not kw.is_empty():
						call_deferred("highlight_keyword_with_cursor", kw)
					return
		_play_feedback_queue(call_check["queue"])
		return

	if not _passed_nodes.has(node_id):
		_passed_nodes.append(node_id)

	var pass_steps: Array[Dictionary] = _parser.get_pass_feedback(section_key, _get_story_vars())
	if section_key == "ep00_2" and _ep00_2_mio_autofixed:
		var autofix_raw: Array = _parser.get_section(section_key).get("pass_feedback_autofix", [])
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


func _build_fail_queue(section_key: String, branch_ids: Array[String]) -> Array[Dictionary]:
	var queue: Array[Dictionary] = []
	var story_vars: Dictionary = _get_story_vars()
	for branch_id in branch_ids:
		var fb: Dictionary = _parser.get_fail_branch(section_key, branch_id, story_vars)
		if not fb.is_empty():
			queue.append(fb)
	return queue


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
		"code_draft": _main_code_draft if _is_readonly_preview else _code_edit.text,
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
	if _is_leaving_stage:
		return
	_is_leaving_stage = true
	_cancel_pending_compile()
	auto_save()
	_stop_voice()
	_stop_opening_waves()
	if _bgm_player != null and _bgm_player.playing:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_tween = create_tween()
		_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_SILENT_DB, BGM_FADE_OUT_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		await _bgm_tween.finished
	if not is_instance_valid(self) or not is_inside_tree():
		return
	var err: Error = get_tree().change_scene_to_file(PROGRESS_TREE_SCENE)
	if err != OK:
		_is_leaving_stage = false
		push_error("Failed to open %s (err=%d)" % [PROGRESS_TREE_SCENE, err])


func _on_lang_pressed() -> void:
	_current_lang = "JA" if _current_lang == "ZH" else "ZH"
	_btn_lang.text = "ZH | JA"
	_flash_autosave_indicator("● 配音：%s" % ("日语（傲）" if _current_lang == "JA" else "中文"), LightSkyTheme.COLOR_SKY_BLUE)
	if not _dialogue_queue.is_empty() and _dialogue_index < _dialogue_queue.size():
		var cur_entry: Dictionary = _dialogue_queue[_dialogue_index]
		if str(cur_entry.get("type", "dialogue")) != "choice":
			_play_voice_for_entry(cur_entry)


func _on_settings_pressed() -> void:
	if _settings_drawer == null:
		_settings_drawer = SETTINGS_DRAWER_SCRIPT.new()
		_settings_drawer.name = "SettingsDrawer"
		add_child(_settings_drawer)
		_settings_drawer.settings_changed.connect(func(st: Dictionary) -> void:
			_dialogue.apply_settings(st)
		)
	_settings_drawer.call("open_drawer")


func _on_history_pressed() -> void:
	_modal_title.text = "回看 · Dialogue Log"
	_modal_body.text = _dialogue.get_history_text()
	_overlay_modal.visible = true


func _on_auto_pressed() -> void:
	_dialogue.auto_play_enabled = not _dialogue.auto_play_enabled
	_dialogue.reset_auto_play_timer()
	_btn_auto.add_theme_color_override("font_color", LightSkyTheme.COLOR_SKY_BLUE if _dialogue.auto_play_enabled else LightSkyTheme.COLOR_TEXT_SUB)


func _on_skip_pressed() -> void:
	if _dialogue_queue.is_empty():
		return
	if _cursor.is_typing_active():
		_cursor.finish_immediately()
	_dialogue_index = _dialogue_queue.size() - 1
	_render_current_dialogue()


func _on_free_ask_pressed() -> void:
	if not mcp_enabled:
		return
	_modal_title.text = "自由提问（MCP）"
	_modal_body.text = "MCP 助手通道已就绪。"
	_overlay_modal.visible = true


func _setup_debug_drawer() -> void:
	_debug_drawer = DEBUG_DRAWER_SCRIPT.new()
	_debug_drawer.name = "DebugDrawer"
	add_child(_debug_drawer)
	_debug_drawer.call("hide_builtin_toggle")
	var nav_right: Container = _btn_lang.get_parent() as Container
	if nav_right != null:
		var dev_btn := Button.new()
		dev_btn.name = "BtnDev"
		dev_btn.text = "DEV"
		dev_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		dev_btn.add_theme_font_override("font", _mono_font)
		LightSkyTheme.style_flat_button(dev_btn, LightSkyTheme.COLOR_GOLD, LightSkyTheme.COLOR_SKY_BLUE, 12)
		dev_btn.pressed.connect(func() -> void:
			_debug_drawer.toggle()
			_refresh_debug_drawer()
		)
		nav_right.add_child(dev_btn)
		nav_right.move_child(dev_btn, _btn_lang.get_index() + 1)
	_debug_drawer.set_portrait_keys(_parser.portraits.keys())
	_debug_drawer.jump_section_requested.connect(func(sec_key: String) -> void:
		load_section(sec_key, sec_key, true)
		_refresh_debug_drawer()
	)
	_debug_drawer.skip_to_end_requested.connect(func() -> void:
		_on_skip_pressed()
		_refresh_debug_drawer()
	)
	_debug_drawer.toggle_player_bg_requested.connect(func() -> void:
		_player_bg = "c_familiar" if _player_bg == "fresh" else "fresh"
		load_section(_current_section_key, _current_node_id, false)
		_flash_autosave_indicator("● player_bg -> %s" % _player_bg, LightSkyTheme.COLOR_SKY_BLUE)
	)
	_debug_drawer.preview_portrait_requested.connect(func(expr_key: String) -> void:
		_visuals.set_portrait_expression(expr_key)
		_flash_autosave_indicator("● 立绘：%s" % expr_key, LightSkyTheme.COLOR_SKY_BLUE)
	)
	_debug_drawer.preview_background_requested.connect(func(bg_key: String) -> void:
		var bp: String = _parser.resolve_background_path(bg_key)
		if not bp.is_empty():
			_visuals.set_background_path(bp)
	)
	_debug_drawer.reload_scripts_requested.connect(func() -> void:
		_parser = EP00ScriptParser.load_all_episodes()
		_debug_drawer.set_portrait_keys(_parser.portraits.keys())
		load_section(_current_section_key, _current_node_id, false)
		_flash_autosave_indicator("● 已重载 JSON 剧本", LightSkyTheme.COLOR_PASSED)
	)
	_debug_drawer.open_progress_tree_requested.connect(_on_progress_tree_pressed)
	_debug_drawer.clear_save_requested.connect(func() -> void:
		var abs_path: String = ProjectSettings.globalize_path(SaveManager.DEFAULT_SAVE_PATH)
		if FileAccess.file_exists(SaveManager.DEFAULT_SAVE_PATH):
			DirAccess.remove_absolute(abs_path)
		_visited_nodes = ["ep00_0"]
		_passed_nodes = []
		_player_bg = "fresh"
		_player_name = ""
		_refresh_debug_drawer()
		_flash_autosave_indicator("● 已清空本地存档", LightSkyTheme.COLOR_GOLD)
	)
	_refresh_debug_drawer()


func _refresh_debug_drawer() -> void:
	if _debug_drawer == null:
		return
	_debug_drawer.update_state(
		"section: %s (%d/%d)\nplayer_bg: %s | name: %s\npassed: %d | visited: %d" % [
			_current_section_key,
			_dialogue_index + 1 if not _dialogue_queue.is_empty() else 0,
			_dialogue_queue.size(),
			_player_bg,
			_player_name if not _player_name.is_empty() else "(空)",
			_passed_nodes.size(),
			_visited_nodes.size(),
		]
	)
