extends Control
## 01_Title_Screen 主控制器 — 正统日系 Galgame「晴空露台」浅色系（1440×900，0px 直角）。

const MAIN_STAGE_SCENE: String = "res://scenes/02_Main_Stage_Normal.tscn"
const PROGRESS_TREE_SCENE: String = "res://scenes/04_CI_Progress_Tree.tscn"
const TITLE_BGM_PATH: String = "res://assets/audio/Seaside Breeze.wav"
const BGM_TARGET_DB: float = -8.0
const BGM_SILENT_DB: float = -36.0
const BGM_FADE_IN_SEC: float = 1.4
const BGM_FADE_OUT_SEC: float = 0.45
const DEBUG_DRAWER_SCRIPT := preload("res://scripts/ui/stage/debug_drawer.gd")

# Design palette tokens (reused from LightSkyTheme)
const COLOR_SKY_BLUE: Color = LightSkyTheme.COLOR_SKY_BLUE
const COLOR_NAVY: Color = LightSkyTheme.COLOR_NAVY
const COLOR_GOLD: Color = LightSkyTheme.COLOR_GOLD
const COLOR_TEXT_MAIN: Color = LightSkyTheme.COLOR_TEXT_MAIN
const COLOR_TEXT_SUB: Color = LightSkyTheme.COLOR_TEXT_SUB
const COLOR_BORDER: Color = LightSkyTheme.COLOR_BORDER
const COLOR_TTS_READY: Color = LightSkyTheme.COLOR_TTS_READY

const I18N: Dictionary = {
	"ZH": {
		"eyebrow": "INTERACTIVE TUTORIAL · v2.3.0",
		"subtitle": "和 Mio 一起写下第一个原生窗口",
		"menu_start": "开始教程",
		"menu_start_en": "START",
		"menu_continue": "继续进度",
		"menu_continue_en": "CONTINUE",
		"continue_tag": "Ch.01 · 03",
		"menu_progress": "CI 进度树",
		"menu_progress_en": "PROGRESS",
		"menu_gallery": "回忆画廊",
		"menu_gallery_en": "GALLERY",
		"menu_config": "设置",
		"menu_config_en": "CONFIG",
		"menu_exit": "退出",
		"menu_exit_en": "EXIT",
		"footer_left": "© 2026 Mio Kobo · v2.3.0",
		"footer_right_prefix": "macOS · Linux · ",
		"footer_right_status": "本地 TTS 就绪",
		"modal_close": "关闭  ESC",
		"modal_continue_title": "继续进度  CONTINUE",
		"modal_continue_body": "当前尚未检测到本地存档（占位提示）。\n请点击「开始教程」进入主舞台骨架，后续将接入 Ch.01 · 03 进度读取。",
		"modal_progress_title": "CI 进度树  PROGRESS",
		"modal_progress_body": "章节与 CI 里程碑进度树将在后续阶段接入。\n当前状态：Ep.00 标题页与主舞台骨架已就绪。",
		"modal_gallery_title": "回忆画廊  GALLERY",
		"modal_gallery_body": "CG 鉴赏与立绘表情集锦尚未解锁（占位提示）。\n完成教程章节后将在此自动收录画面与语音。",
		"modal_config_title": "设置  CONFIG",
		"modal_config_body": "音频音量、文字流速、本地 TTS 与独立预览窗口设置将在后续阶段提供。\n当前可在右上角切换 ZH | JA 界面语言。",
	},
	"JA": {
		"eyebrow": "INTERACTIVE TUTORIAL · v2.3.0",
		"subtitle": "Mio と一緒に最初のネイティブウィンドウを書こう",
		"menu_start": "チュートリアル開始",
		"menu_start_en": "START",
		"menu_continue": "つづきから",
		"menu_continue_en": "CONTINUE",
		"continue_tag": "Ch.01 · 03",
		"menu_progress": "CI 進捗ツリー",
		"menu_progress_en": "PROGRESS",
		"menu_gallery": "ギャラリー",
		"menu_gallery_en": "GALLERY",
		"menu_config": "設定",
		"menu_config_en": "CONFIG",
		"menu_exit": "終了",
		"menu_exit_en": "EXIT",
		"footer_left": "© 2026 Mio Kobo · v2.3.0",
		"footer_right_prefix": "macOS · Linux · ",
		"footer_right_status": "ローカル TTS 準備完了",
		"modal_close": "閉じる  ESC",
		"modal_continue_title": "つづきから  CONTINUE",
		"modal_continue_body": "ローカルのセーブデータは見つかりませんでした（プレースホルダー）。\n「チュートリアル開始」からメインステージへ進んでください。",
		"modal_progress_title": "CI 進捗ツリー  PROGRESS",
		"modal_progress_body": "チャプターと CI マイルストーンのツリーは次フェーズで実装予定です。\n現在：Ep.00 タイトル画面とステージ骨組みが完成しています。",
		"modal_gallery_title": "ギャラリー  GALLERY",
		"modal_gallery_body": "イベント CG と立ち絵コレクションは未解放です（プレースホルダー）。\nチュートリアル完了後に自動で登録されます。",
		"modal_config_title": "設定  CONFIG",
		"modal_config_body": "音量、テキスト速度、ローカル TTS、外部プレビュー設定は今後追加されます。\n右上の ZH | JA から表示言語を切り替えられます。",
	},
}

var _current_lang: String = "ZH"
var _has_save: bool = false
var _active_modal_key: String = ""
var _selected_menu_key: String = "start"
var _highlight_tex: GradientTexture2D
var _shimmer_material: ShaderMaterial
var _menu_markers: Dictionary = {}
var _menu_underlines: Dictionary = {}
var _menu_tweens: Dictionary = {}
var _debug_drawer: Control
var _bgm_player: AudioStreamPlayer
var _bgm_tween: Tween
var _is_leaving: bool = false

var _sans_font: SystemFont
var _serif_font: SystemFont

# Node references
@onready var _bg_gradient: TextureRect = $BG_LeftGradient
@onready var _logo_rect: TextureRect = $UI_Layer/LeftBrandMenu/LogoWrap/LogoTexture
@onready var _logo_fallback: Label = $UI_Layer/LeftBrandMenu/LogoWrap/LogoFallback
@onready var _eyebrow_label: Label = $UI_Layer/LeftBrandMenu/EyebrowLabel
@onready var _subtitle_label: Label = $UI_Layer/LeftBrandMenu/SubtitleLabel
@onready var _accent_rule: TextureRect = $UI_Layer/LeftBrandMenu/SubtitleRule
@onready var _mio_sprite: TextureRect = $Character_Layer/MioSprite
@onready var _lang_btn_zh: Button = $UI_Layer/TopRightLangPanel/TopRightLang/LangZH
@onready var _lang_btn_ja: Button = $UI_Layer/TopRightLangPanel/TopRightLang/LangJA
@onready var _lang_container: PanelContainer = $UI_Layer/TopRightLangPanel
@onready var _footer_left: Label = $UI_Layer/FooterBar/FooterLeft
@onready var _footer_right_prefix: Label = $UI_Layer/FooterBar/FooterRightBox/FooterRightPrefix
@onready var _footer_right_dot: ColorRect = $UI_Layer/FooterBar/FooterRightBox/StatusDot
@onready var _footer_right_status: Label = $UI_Layer/FooterBar/FooterRightBox/FooterRightStatus

@onready var _menu_buttons: Dictionary = {
	"start": $UI_Layer/LeftBrandMenu/MenuList/BtnStart,
	"continue": $UI_Layer/LeftBrandMenu/MenuList/BtnContinue,
	"progress": $UI_Layer/LeftBrandMenu/MenuList/BtnProgress,
	"gallery": $UI_Layer/LeftBrandMenu/MenuList/BtnGallery,
	"config": $UI_Layer/LeftBrandMenu/MenuList/BtnConfig,
	"exit": $UI_Layer/LeftBrandMenu/MenuList/BtnExit,
}

@onready var _menu_main_labels: Dictionary = {
	"start": $UI_Layer/LeftBrandMenu/MenuList/BtnStart/Row/MainLabel,
	"continue": $UI_Layer/LeftBrandMenu/MenuList/BtnContinue/Row/MainLabel,
	"progress": $UI_Layer/LeftBrandMenu/MenuList/BtnProgress/Row/MainLabel,
	"gallery": $UI_Layer/LeftBrandMenu/MenuList/BtnGallery/Row/MainLabel,
	"config": $UI_Layer/LeftBrandMenu/MenuList/BtnConfig/Row/MainLabel,
	"exit": $UI_Layer/LeftBrandMenu/MenuList/BtnExit/Row/MainLabel,
}

@onready var _menu_en_labels: Dictionary = {
	"start": $UI_Layer/LeftBrandMenu/MenuList/BtnStart/Row/EnLabel,
	"continue": $UI_Layer/LeftBrandMenu/MenuList/BtnContinue/Row/EnLabel,
	"progress": $UI_Layer/LeftBrandMenu/MenuList/BtnProgress/Row/EnLabel,
	"gallery": $UI_Layer/LeftBrandMenu/MenuList/BtnGallery/Row/EnLabel,
	"config": $UI_Layer/LeftBrandMenu/MenuList/BtnConfig/Row/EnLabel,
	"exit": $UI_Layer/LeftBrandMenu/MenuList/BtnExit/Row/EnLabel,
}

@onready var _continue_tag_panel: PanelContainer = $UI_Layer/LeftBrandMenu/MenuList/BtnContinue/Row/ContinueTag
@onready var _continue_tag_label: Label = $UI_Layer/LeftBrandMenu/MenuList/BtnContinue/Row/ContinueTag/TagLabel
@onready var _start_underline: TextureRect = $UI_Layer/LeftBrandMenu/MenuList/BtnStart/HighlightLine

@onready var _modal_overlay: ColorRect = $Modal_Layer/ModalOverlay
@onready var _modal_panel: PanelContainer = $Modal_Layer/ModalOverlay/Center/ModalPanel
@onready var _modal_title: Label = $Modal_Layer/ModalOverlay/Center/ModalPanel/Margin/VBox/Header/ModalTitle
@onready var _modal_close_x: Button = $Modal_Layer/ModalOverlay/Center/ModalPanel/Margin/VBox/Header/CloseX
@onready var _modal_divider: ColorRect = $Modal_Layer/ModalOverlay/Center/ModalPanel/Margin/VBox/Divider
@onready var _modal_body: Label = $Modal_Layer/ModalOverlay/Center/ModalPanel/Margin/VBox/ModalBody
@onready var _modal_close_btn: Button = $Modal_Layer/ModalOverlay/Center/ModalPanel/Margin/VBox/Footer/ModalCloseBtn


func _ready() -> void:
	_setup_fonts()
	_setup_gradients()
	_setup_sunlight_rays()
	_setup_assets_fallback()
	_setup_sharp_styles()
	_setup_menu_selection_visuals()
	_bind_signals()
	_apply_language("ZH")
	_set_selected_menu("start", true)
	_modal_overlay.visible = false
	_setup_title_bgm()
	if OS.is_debug_build():
		_setup_debug_drawer()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var ke: InputEventKey = event
		if (ke.keycode == KEY_F12 or ke.keycode == KEY_QUOTELEFT) and _debug_drawer != null:
			_debug_drawer.toggle()
			get_viewport().set_input_as_handled()
			return
	if _modal_overlay.visible and event.is_action_pressed("ui_cancel"):
		_close_modal()
		get_viewport().set_input_as_handled()


func _setup_fonts() -> void:
	_sans_font = LightSkyTheme.create_sans_font(true, true)
	_serif_font = LightSkyTheme.create_serif_font(true)

	_eyebrow_label.add_theme_font_override("font", _sans_font)
	_subtitle_label.add_theme_font_override("font", _sans_font)
	_logo_fallback.add_theme_font_override("font", _serif_font)
	_footer_left.add_theme_font_override("font", _sans_font)
	_footer_right_prefix.add_theme_font_override("font", _sans_font)
	_footer_right_status.add_theme_font_override("font", _sans_font)
	_continue_tag_label.add_theme_font_override("font", _sans_font)
	_lang_btn_zh.add_theme_font_override("font", _sans_font)
	_lang_btn_ja.add_theme_font_override("font", _sans_font)
	_modal_title.add_theme_font_override("font", _sans_font)
	_modal_body.add_theme_font_override("font", _sans_font)
	_modal_close_btn.add_theme_font_override("font", _sans_font)

	for key in _menu_main_labels:
		var lbl: Label = _menu_main_labels[key]
		lbl.add_theme_font_override("font", _sans_font)
	for key in _menu_en_labels:
		var en_lbl: Label = _menu_en_labels[key]
		en_lbl.add_theme_font_override("font", _sans_font)


func _setup_gradients() -> void:
	# Soft light-white left-half brightening overlay: preserves sunny blue sky & clouds.
	var bg_grad := Gradient.new()
	bg_grad.offsets = PackedFloat32Array([0.0, 0.30, 0.56, 1.0])
	bg_grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.62),
		Color(0.97, 0.985, 1.0, 0.42),
		Color(0.97, 0.985, 1.0, 0.08),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var bg_tex := GradientTexture2D.new()
	bg_tex.gradient = bg_grad
	bg_tex.fill_from = Vector2(0.0, 0.4)
	bg_tex.fill_to = Vector2(1.0, 0.4)
	bg_tex.width = 256
	bg_tex.height = 16
	_bg_gradient.texture = bg_tex

	# Subtle sky-blue -> gold fade-out hairline under START item
	var hl_grad := Gradient.new()
	hl_grad.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	hl_grad.colors = PackedColorArray([
		COLOR_SKY_BLUE,
		Color(COLOR_GOLD.r, COLOR_GOLD.g, COLOR_GOLD.b, 0.85),
		Color(COLOR_GOLD.r, COLOR_GOLD.g, COLOR_GOLD.b, 0.0),
	])
	var hl_tex := GradientTexture2D.new()
	hl_tex.gradient = hl_grad
	hl_tex.fill_from = Vector2(0.0, 0.5)
	hl_tex.fill_to = Vector2(1.0, 0.5)
	hl_tex.width = 256
	hl_tex.height = 2
	_highlight_tex = hl_tex
	_start_underline.texture = hl_tex
	_start_underline.visible = false

	# Subtle hairline rule under subtitle
	var rule_grad := Gradient.new()
	rule_grad.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	rule_grad.colors = PackedColorArray([
		Color(COLOR_NAVY.r, COLOR_NAVY.g, COLOR_NAVY.b, 0.28),
		Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.22),
		Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.0),
	])
	var rule_tex := GradientTexture2D.new()
	rule_tex.gradient = rule_grad
	rule_tex.fill_from = Vector2(0.0, 0.5)
	rule_tex.fill_to = Vector2(1.0, 0.5)
	rule_tex.width = 256
	rule_tex.height = 1
	_accent_rule.texture = rule_tex


func _setup_sunlight_rays() -> void:
	var shader: Shader = load("res://scripts/ui/sunlight_rays.gdshader") as Shader
	if shader == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = shader
	var rays := ColorRect.new()
	rays.name = "FX_SunlightRays"
	rays.color = Color.WHITE
	rays.material = mat
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(rays)
	# 放在左半侧提亮渐变层上方、星轨/星芒与 Mio 立绘后方，保持画面通透不发白
	move_child(rays, _bg_gradient.get_index() + 1)


func _setup_assets_fallback() -> void:
	if _logo_rect.texture != null:
		_logo_rect.visible = true
		_logo_fallback.visible = false
	else:
		_logo_rect.visible = false
		_logo_fallback.visible = true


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


func _setup_sharp_styles() -> void:
	# Menu buttons: airy Galgame rows; active item uses golden ✦ + blue-gold sweep underline
	for key in _menu_buttons:
		var btn: Button = _menu_buttons[key]
		var empty_sb := _make_stylebox(Color(1, 1, 1, 0.0), Color(0, 0, 0, 0), 0)
		var pressed_sb := _make_stylebox(Color(1.0, 1.0, 1.0, 0.28), Color(0, 0, 0, 0), 0)
		btn.add_theme_stylebox_override("normal", empty_sb)
		btn.add_theme_stylebox_override("hover", empty_sb)
		btn.add_theme_stylebox_override("pressed", pressed_sb)
		btn.add_theme_stylebox_override("focus", empty_sb)

	# Continue lightweight 0px tag: Ch.01 · 03
	_continue_tag_panel.add_theme_stylebox_override(
		"panel",
		_make_stylebox(Color(1.0, 1.0, 1.0, 0.88), COLOR_BORDER, 1, 8, 8, 2, 2)
	)
	_continue_tag_label.add_theme_color_override("font_color", COLOR_TEXT_SUB)

	# Top-right ZH | JA switcher container (0px sharp, 1px #CBD5E1 border)
	_lang_container.add_theme_stylebox_override(
		"panel",
		_make_stylebox(Color(1.0, 1.0, 1.0, 0.86), COLOR_BORDER, 1, 0, 0, 0, 0)
	)

	# Modal panel: 0px sharp, 1px #CBD5E1 border, 95% opaque white
	_modal_panel.add_theme_stylebox_override(
		"panel",
		_make_stylebox(Color(1.0, 1.0, 1.0, 0.95), COLOR_BORDER, 1, 0, 0, 0, 0)
	)
	_modal_divider.color = COLOR_BORDER
	_modal_title.add_theme_color_override("font_color", COLOR_TEXT_MAIN)
	_modal_body.add_theme_color_override("font_color", COLOR_NAVY)

	var close_x_normal := _make_stylebox(Color(1, 1, 1, 0), Color(1, 1, 1, 0), 0, 6, 6, 2, 2)
	var close_x_hover := _make_stylebox(Color(0.95, 0.97, 1.0, 1.0), COLOR_BORDER, 1, 6, 6, 2, 2)
	_modal_close_x.add_theme_stylebox_override("normal", close_x_normal)
	_modal_close_x.add_theme_stylebox_override("hover", close_x_hover)
	_modal_close_x.add_theme_stylebox_override("pressed", close_x_hover)
	_modal_close_x.add_theme_stylebox_override("focus", close_x_hover)
	_modal_close_x.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	_modal_close_x.add_theme_color_override("font_hover_color", COLOR_TEXT_MAIN)

	var close_btn_normal := _make_stylebox(COLOR_NAVY, COLOR_NAVY, 1, 20, 20, 8, 8)
	var close_btn_hover := _make_stylebox(COLOR_SKY_BLUE, COLOR_SKY_BLUE, 1, 20, 20, 8, 8)
	_modal_close_btn.add_theme_stylebox_override("normal", close_btn_normal)
	_modal_close_btn.add_theme_stylebox_override("hover", close_btn_hover)
	_modal_close_btn.add_theme_stylebox_override("pressed", close_btn_hover)
	_modal_close_btn.add_theme_stylebox_override("focus", close_btn_hover)
	_modal_close_btn.add_theme_color_override("font_color", Color.WHITE)
	_modal_close_btn.add_theme_color_override("font_hover_color", Color.WHITE)

	_footer_right_dot.color = COLOR_TTS_READY


func _update_lang_button_styles() -> void:
	var active_sb := _make_stylebox(COLOR_NAVY, COLOR_NAVY, 0, 12, 12, 5, 5)
	var inactive_sb := _make_stylebox(Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0), 0, 12, 12, 5, 5)
	var hover_sb := _make_stylebox(Color(0.231, 0.510, 0.965, 0.12), Color(1, 1, 1, 0.0), 0, 12, 12, 5, 5)

	var is_zh: bool = (_current_lang == "ZH")
	_lang_btn_zh.add_theme_stylebox_override("normal", active_sb if is_zh else inactive_sb)
	_lang_btn_zh.add_theme_stylebox_override("hover", active_sb if is_zh else hover_sb)
	_lang_btn_zh.add_theme_stylebox_override("pressed", active_sb)
	_lang_btn_zh.add_theme_color_override("font_color", Color.WHITE if is_zh else COLOR_TEXT_SUB)
	_lang_btn_zh.add_theme_color_override("font_hover_color", Color.WHITE if is_zh else COLOR_TEXT_MAIN)

	_lang_btn_ja.add_theme_stylebox_override("normal", inactive_sb if is_zh else active_sb)
	_lang_btn_ja.add_theme_stylebox_override("hover", hover_sb if is_zh else active_sb)
	_lang_btn_ja.add_theme_stylebox_override("pressed", active_sb)
	_lang_btn_ja.add_theme_color_override("font_color", COLOR_TEXT_SUB if is_zh else Color.WHITE)
	_lang_btn_ja.add_theme_color_override("font_hover_color", COLOR_TEXT_MAIN if is_zh else Color.WHITE)


func _setup_menu_selection_visuals() -> void:
	var shimmer_shader: Shader = load("res://scripts/ui/shimmer_line.gdshader") as Shader
	_shimmer_material = ShaderMaterial.new()
	_shimmer_material.shader = shimmer_shader

	for key in _menu_buttons:
		var btn: Button = _menu_buttons[key]
		var row: HBoxContainer = btn.get_node("Row") as HBoxContainer

		# Left marker: golden ✦ when selected, muted · when unselected
		var marker := Label.new()
		marker.name = "MarkerLabel"
		marker.custom_minimum_size = Vector2(20, 0)
		marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marker.add_theme_font_override("font", _sans_font)
		marker.add_theme_font_size_override("font_size", 16)
		row.add_child(marker)
		row.move_child(marker, 0)
		_menu_markers[key] = marker

		# Bottom sky-blue -> gold fade-out shimmer underline
		var ul := ColorRect.new()
		ul.name = "DynamicHighlightLine"
		ul.color = Color.WHITE
		ul.material = _shimmer_material
		ul.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ul.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
		ul.offset_left = 10.0
		ul.offset_right = -10.0
		ul.offset_top = -2.0
		ul.offset_bottom = 0.0
		ul.modulate.a = 0.0
		btn.add_child(ul)
		_menu_underlines[key] = ul


func _set_selected_menu(target_key: String, instant: bool = false) -> void:
	if not _menu_buttons.has(target_key):
		return
	if not instant and target_key == _selected_menu_key:
		return
	_selected_menu_key = target_key

	for key in _menu_buttons:
		var is_active: bool = (key == _selected_menu_key)
		var marker: Label = _menu_markers[key]
		var main_lbl: Label = _menu_main_labels[key]
		var en_lbl: Label = _menu_en_labels[key]
		var ul: ColorRect = _menu_underlines[key]

		if is_active:
			marker.text = "✦"
			marker.add_theme_color_override("font_color", COLOR_GOLD)
			marker.add_theme_font_size_override("font_size", 16)
			main_lbl.add_theme_color_override("font_color", COLOR_TEXT_MAIN)
			main_lbl.add_theme_font_size_override("font_size", 18)
			en_lbl.add_theme_color_override("font_color", Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.95))
		else:
			marker.text = "·"
			marker.add_theme_color_override("font_color", Color(COLOR_TEXT_SUB.r, COLOR_TEXT_SUB.g, COLOR_TEXT_SUB.b, 0.6))
			marker.add_theme_font_size_override("font_size", 16)
			var rest_color: Color = Color(COLOR_TEXT_SUB.r, COLOR_TEXT_SUB.g, COLOR_TEXT_SUB.b, 0.92) if key == "exit" else Color(COLOR_NAVY.r, COLOR_NAVY.g, COLOR_NAVY.b, 0.90)
			main_lbl.add_theme_color_override("font_color", rest_color)
			main_lbl.add_theme_font_size_override("font_size", 17)
			en_lbl.add_theme_color_override("font_color", Color(COLOR_TEXT_SUB.r, COLOR_TEXT_SUB.g, COLOR_TEXT_SUB.b, 0.80))

		if _menu_tweens.has(key) and (_menu_tweens[key] as Tween).is_valid():
			(_menu_tweens[key] as Tween).kill()

		var target_alpha: float = 1.0 if is_active else 0.0
		if instant:
			ul.modulate.a = target_alpha
		else:
			var tw := create_tween()
			tw.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(ul, "modulate:a", target_alpha, 0.14)
			_menu_tweens[key] = tw


func _bind_signals() -> void:
	_lang_btn_zh.pressed.connect(func() -> void: _apply_language("ZH"))
	_lang_btn_ja.pressed.connect(func() -> void: _apply_language("JA"))

	for key in _menu_buttons:
		var btn: Button = _menu_buttons[key]
		btn.mouse_entered.connect(func() -> void: _set_selected_menu(key))
		btn.focus_entered.connect(func() -> void: _set_selected_menu(key))

	(_menu_buttons["start"] as Button).pressed.connect(_on_start_pressed)
	(_menu_buttons["continue"] as Button).pressed.connect(_on_continue_pressed)
	(_menu_buttons["progress"] as Button).pressed.connect(_on_progress_pressed)
	(_menu_buttons["gallery"] as Button).pressed.connect(func() -> void: _open_modal("gallery"))
	(_menu_buttons["config"] as Button).pressed.connect(func() -> void: _open_modal("config"))
	(_menu_buttons["exit"] as Button).pressed.connect(_on_exit_pressed)

	_modal_close_x.pressed.connect(_close_modal)
	_modal_close_btn.pressed.connect(_close_modal)
	_modal_overlay.gui_input.connect(_on_modal_overlay_input)


func _apply_language(lang: String) -> void:
	if not I18N.has(lang):
		return
	_current_lang = lang
	var d: Dictionary = I18N[lang]

	_eyebrow_label.text = d["eyebrow"]
	_subtitle_label.text = d["subtitle"]

	(_menu_main_labels["start"] as Label).text = d["menu_start"]
	(_menu_en_labels["start"] as Label).text = d["menu_start_en"]

	(_menu_main_labels["continue"] as Label).text = d["menu_continue"]
	(_menu_en_labels["continue"] as Label).text = d["menu_continue_en"]
	_continue_tag_label.text = d["continue_tag"]

	(_menu_main_labels["progress"] as Label).text = d["menu_progress"]
	(_menu_en_labels["progress"] as Label).text = d["menu_progress_en"]

	(_menu_main_labels["gallery"] as Label).text = d["menu_gallery"]
	(_menu_en_labels["gallery"] as Label).text = d["menu_gallery_en"]

	(_menu_main_labels["config"] as Label).text = d["menu_config"]
	(_menu_en_labels["config"] as Label).text = d["menu_config_en"]

	(_menu_main_labels["exit"] as Label).text = d["menu_exit"]
	(_menu_en_labels["exit"] as Label).text = d["menu_exit_en"]

	_footer_left.text = d["footer_left"]
	_footer_right_prefix.text = d["footer_right_prefix"]
	_footer_right_status.text = d["footer_right_status"]
	_modal_close_btn.text = d["modal_close"]

	if _modal_overlay.visible and not _active_modal_key.is_empty():
		_refresh_modal_text(_active_modal_key)

	_update_lang_button_styles()


func _setup_title_bgm() -> void:
	var stream: AudioStream = load(TITLE_BGM_PATH) as AudioStream
	if stream == null:
		push_warning("Title BGM not found: %s" % TITLE_BGM_PATH)
		return
	if stream is AudioStreamWAV:
		var wav: AudioStreamWAV = stream.duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		if wav.loop_end <= 0 and wav.mix_rate > 0:
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
		stream = wav
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "TitleBGM"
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


func _on_start_pressed() -> void:
	# 新游戏始终从 ep00_0（晴空露台初见）启动
	get_tree().set_meta("start_node_id", "ep00_0")
	_fade_out_and_change_scene(MAIN_STAGE_SCENE)


func _on_progress_pressed() -> void:
	_fade_out_and_change_scene(PROGRESS_TREE_SCENE)


func _on_continue_pressed() -> void:
	if not _has_save:
		_open_modal("continue")
	else:
		_on_start_pressed()


func _on_exit_pressed() -> void:
	get_tree().quit()


func _open_modal(key: String) -> void:
	_active_modal_key = key
	_refresh_modal_text(key)
	_modal_overlay.visible = true
	_modal_close_btn.grab_focus()


func _refresh_modal_text(key: String) -> void:
	var d: Dictionary = I18N[_current_lang]
	_modal_title.text = d.get("modal_%s_title" % key, key.to_upper())
	_modal_body.text = d.get("modal_%s_body" % key, "")


func _close_modal() -> void:
	_modal_overlay.visible = false
	_active_modal_key = ""


func _on_modal_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var panel_rect := _modal_panel.get_global_rect()
		if not panel_rect.has_point(event.global_position):
			_close_modal()


func _setup_debug_drawer() -> void:
	_debug_drawer = DEBUG_DRAWER_SCRIPT.new()
	_debug_drawer.name = "DebugDrawer"
	add_child(_debug_drawer)
	_debug_drawer.call("hide_builtin_toggle")
	var lang_row: HBoxContainer = $UI_Layer/TopRightLangPanel/TopRightLang
	var sep := ColorRect.new()
	sep.custom_minimum_size = Vector2(1.0, 0.0)
	sep.color = COLOR_BORDER
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lang_row.add_child(sep)
	var dev_btn := Button.new()
	dev_btn.name = "BtnDev"
	dev_btn.text = "DEV"
	dev_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	dev_btn.add_theme_font_override("font", _sans_font)
	dev_btn.add_theme_font_size_override("font_size", 11)
	var dev_normal := _make_stylebox(Color(1, 1, 1, 0.0), Color(0, 0, 0, 0), 0, 10, 10, 5, 5)
	var dev_hover := _make_stylebox(Color(0.231, 0.510, 0.965, 0.14), Color(0, 0, 0, 0), 0, 10, 10, 5, 5)
	dev_btn.add_theme_stylebox_override("normal", dev_normal)
	dev_btn.add_theme_stylebox_override("hover", dev_hover)
	dev_btn.add_theme_stylebox_override("pressed", dev_hover)
	dev_btn.add_theme_stylebox_override("focus", dev_normal)
	dev_btn.add_theme_color_override("font_color", COLOR_GOLD)
	dev_btn.add_theme_color_override("font_hover_color", COLOR_SKY_BLUE)
	dev_btn.pressed.connect(func() -> void: _debug_drawer.toggle())
	lang_row.add_child(dev_btn)
	_debug_drawer.update_state("scene: 01_Title_Screen\n点击任意章节可直接跳入主舞台")
	_debug_drawer.jump_section_requested.connect(func(sec_key: String) -> void:
		get_tree().set_meta("start_node_id", sec_key)
		_fade_out_and_change_scene(MAIN_STAGE_SCENE)
	)
	_debug_drawer.open_progress_tree_requested.connect(_on_progress_pressed)
	_debug_drawer.clear_save_requested.connect(func() -> void:
		var abs_path: String = ProjectSettings.globalize_path(SaveManager.DEFAULT_SAVE_PATH)
		if FileAccess.file_exists(SaveManager.DEFAULT_SAVE_PATH):
			DirAccess.remove_absolute(abs_path)
		_debug_drawer.update_state("scene: 01_Title_Screen\n已清空本地存档")
	)
