extends Control
## 01_Title_Screen 主控制器 — 正统日系 Galgame「晴空露台」浅色系（1440×900，0px 直角）。

const MAIN_STAGE_SCENE: String = "res://scenes/02_Main_Stage_Normal.tscn"
const PROGRESS_TREE_SCENE: String = "res://scenes/04_CI_Progress_Tree.tscn"
const TITLE_BGM_PATH: String = "res://assets/audio/Seaside Breeze.wav"
const HOVER_SFX_PATH: String = "res://assets/audio/ui_hover.wav"
const HOVER_SFX_DB: float = -6.0
const CLICK_SFX_PATH: String = "res://assets/audio/mio_click.wav"
const CLICK_SFX_DB: float = -2.0
const BGM_TARGET_DB: float = -8.0
const BGM_SILENT_DB: float = -36.0
const BGM_FADE_IN_SEC: float = 1.4
const BGM_FADE_OUT_SEC: float = 0.45
const DEBUG_DRAWER_SCRIPT := preload("res://scripts/ui/stage/debug_drawer.gd")
const SETTINGS_DRAWER_SCRIPT := preload("res://scripts/ui/settings_drawer.gd")
const TRANSITION_STICKERS: Array[String] = [
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_087b887b.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_0b10185d.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_1a4f1f45.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_3403ffd7.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_3b19603c.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_5516e310.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_61fcf74b.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_7352efd8.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_75236b62.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_7fd116d5.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_831befb6.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_8ea226d0.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_cbf25625.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_ed7d7f8e.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_f8f866ac.png",
	"res://assets/ui/transition/按照第一张图的人设，重绘第二张图的表情包，透明背景，人物居中_faf42663.png",
]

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
var _settings_drawer: Control
var _voice_preview_player: AudioStreamPlayer
var _left_menu_base_x: float = 0.0
var _left_menu_tween: Tween
var _bgm_player: AudioStreamPlayer
var _hover_sfx_player: AudioStreamPlayer
var _click_sfx_player: AudioStreamPlayer
var _mio_pat_tween: Tween
var _mio_base_y: float = 0.0
var _bgm_tween: Tween
var _is_leaving: bool = false

var _sans_font: SystemFont
var _serif_font: SystemFont

# Node references
@onready var _bg_gradient: TextureRect = $BG_LeftGradient
@onready var _left_brand_menu: Control = $UI_Layer/LeftBrandMenu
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
	_mio_base_y = _mio_sprite.position.y
	_left_menu_base_x = _left_brand_menu.position.x
	_setup_title_bgm()
	_setup_hover_sfx()
	_setup_click_sfx()
	_setup_settings_drawer()
	if OS.is_debug_build():
		_setup_debug_drawer()
	if get_tree().has_meta("boot_logo_start_rect"):
		var start_rect: Rect2 = get_tree().get_meta("boot_logo_start_rect") as Rect2
		var start_alpha: float = float(get_tree().get_meta("boot_logo_start_alpha")) if get_tree().has_meta("boot_logo_start_alpha") else 1.0
		get_tree().remove_meta("boot_logo_start_rect")
		if get_tree().has_meta("boot_logo_start_alpha"):
			get_tree().remove_meta("boot_logo_start_alpha")
		_play_boot_logo_landing(start_rect, start_alpha)
	elif get_tree().has_meta("blueprint_return_in"):
		get_tree().remove_meta("blueprint_return_in")
		_play_blueprint_return_in()


func _play_blueprint_return_in() -> void:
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
		tw.tween_property(badge, "position:x", badge.position.x - 28.0, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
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


func _play_boot_logo_landing(start_rect: Rect2, start_alpha: float) -> void:
	if _logo_rect == null or _logo_rect.texture == null:
		return
	var overlay: CanvasLayer = get_tree().root.get_node_or_null("BootTransitionOverlay") as CanvasLayer
	var curtain: ColorRect = null
	var flying_logo: TextureRect = null
	if overlay != null:
		curtain = overlay.get_node_or_null("Curtain") as ColorRect
		flying_logo = overlay.get_node_or_null("FlyingLogo") as TextureRect
	if curtain == null or flying_logo == null:
		if overlay != null:
			overlay.queue_free()
		overlay = CanvasLayer.new()
		overlay.name = "BootTransitionOverlay"
		overlay.layer = 128

		curtain = ColorRect.new()
		curtain.name = "Curtain"
		curtain.color = Color(0.945, 0.965, 0.992, 1.0)
		curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
		curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(curtain)

		flying_logo = TextureRect.new()
		flying_logo.name = "FlyingLogo"
		flying_logo.texture = _logo_rect.texture
		flying_logo.expand_mode = _logo_rect.expand_mode
		flying_logo.stretch_mode = _logo_rect.stretch_mode
		flying_logo.texture_filter = _logo_rect.texture_filter
		flying_logo.position = start_rect.position
		flying_logo.size = start_rect.size
		flying_logo.modulate.a = start_alpha
		flying_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(flying_logo)
		get_tree().root.add_child(overlay)

	# 初始化标题页元素透明度，配合 Logo 飞行同步显现
	_logo_rect.modulate.a = 0.0
	_eyebrow_label.modulate.a = 0.0
	_subtitle_label.modulate.a = 0.0
	_accent_rule.modulate.a = 0.0
	_lang_container.modulate.a = 0.0
	var footer_bar: Control = $UI_Layer/FooterBar
	var corner_brackets: Control = $FX_CornerBrackets
	footer_bar.modulate.a = 0.0
	corner_brackets.modulate.a = 0.0

	var mio_rest_y: float = _mio_sprite.position.y
	_mio_sprite.modulate.a = 0.0
	_mio_sprite.position.y = mio_rest_y + 18.0

	var menu_order: Array[String] = ["start", "continue", "progress", "gallery", "config", "exit"]
	var menu_rows: Array[Control] = []
	var menu_row_rest_y: Array[float] = []
	for key in menu_order:
		var btn: Button = _menu_buttons[key]
		var row: Control = btn.get_node("Row") as Control
		btn.modulate.a = 0.0
		menu_rows.append(row)
		menu_row_rest_y.append(row.position.y)
		row.position.y -= 14.0

	await get_tree().process_frame
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	var target_rect: Rect2 = _logo_rect.get_global_rect()

	# 1) 直接驱动 root 上的飞行 Logo 移动缩放 + 背景幕布淡出 + 立绘浮现
	var logo_tw := create_tween()
	logo_tw.set_parallel(true)
	logo_tw.tween_property(flying_logo, "position", target_rect.position, 1.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	logo_tw.tween_property(flying_logo, "size", target_rect.size, 1.05).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if start_alpha < 0.99:
		logo_tw.tween_property(flying_logo, "modulate:a", 1.0, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	logo_tw.chain().tween_callback(func() -> void:
		if not is_instance_valid(self):
			return
		# 同一帧内先显示原 Logo 再隐藏飞行副本，避免双层叠绘闪烁
		_logo_rect.modulate.a = 1.0
		if is_instance_valid(flying_logo):
			flying_logo.visible = false
	)

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(curtain, "modulate:a", 0.0, 1.00).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	tw.tween_property(_mio_sprite, "modulate:a", 1.0, 0.98).set_delay(0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_mio_sprite, "position:y", mio_rest_y, 1.08).set_delay(0.10).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# 辅助文案与边框随后柔和显现
	tw.tween_property(_eyebrow_label, "modulate:a", 1.0, 0.58).set_delay(0.40)
	tw.tween_property(_subtitle_label, "modulate:a", 1.0, 0.60).set_delay(0.48)
	tw.tween_property(_accent_rule, "modulate:a", 1.0, 0.60).set_delay(0.55)
	tw.tween_property(_lang_container, "modulate:a", 1.0, 0.58).set_delay(0.65)
	tw.tween_property(footer_bar, "modulate:a", 1.0, 0.58).set_delay(0.70)
	tw.tween_property(corner_brackets, "modulate:a", 1.0, 0.62).set_delay(0.52)

	# 2) 主页面 6 个选项从上到下依次柔和弹出
	for i in range(menu_order.size()):
		var key: String = menu_order[i]
		var btn: Button = _menu_buttons[key]
		var row: Control = menu_rows[i]
		var rest_y: float = menu_row_rest_y[i]
		var d: float = 0.42 + float(i) * 0.13
		tw.tween_property(btn, "modulate:a", 1.0, 0.48).set_delay(d).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(row, "position:y", rest_y, 0.56).set_delay(d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await tw.finished
	if is_instance_valid(overlay):
		overlay.visible = false
		overlay.queue_free()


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


func _gui_input(event: InputEvent) -> void:
	if not _modal_overlay.visible and not _is_leaving and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var sprite_rect: Rect2 = _mio_sprite.get_global_rect()
		var head_rect := Rect2(
			sprite_rect.position + Vector2(sprite_rect.size.x * 0.14, sprite_rect.size.y * 0.02),
			Vector2(sprite_rect.size.x * 0.72, sprite_rect.size.y * 0.36)
		)
		if head_rect.has_point(event.global_position):
			_on_mio_head_patted(event.global_position)
			accept_event()


func _on_mio_head_patted(click_pos: Vector2) -> void:
	if _click_sfx_player != null:
		_click_sfx_player.stop()
		_click_sfx_player.play()
	# Mio 立绘轻微下沉再回弹
	if _mio_base_y == 0.0:
		_mio_base_y = _mio_sprite.position.y
	if _mio_pat_tween != null and _mio_pat_tween.is_valid():
		_mio_pat_tween.kill()
	_mio_sprite.position.y = _mio_base_y
	_mio_pat_tween = create_tween()
	_mio_pat_tween.tween_property(_mio_sprite, "position:y", _mio_base_y + 10.0, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_mio_pat_tween.tween_property(_mio_sprite, "position:y", _mio_base_y, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# 从点击位置往上飘出 bug - 1
	var float_lbl := Label.new()
	float_lbl.text = "bug - 1"
	float_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	float_lbl.z_index = 50
	float_lbl.add_theme_font_override("font", _sans_font)
	float_lbl.add_theme_font_size_override("font_size", 20)
	float_lbl.add_theme_color_override("font_color", COLOR_GOLD)
	float_lbl.add_theme_color_override("font_outline_color", Color(1.0, 1.0, 1.0, 0.92))
	float_lbl.add_theme_constant_override("outline_size", 4)
	float_lbl.position = click_pos + Vector2(-36.0 + randf_range(-10.0, 10.0), -26.0)
	float_lbl.pivot_offset = Vector2(36.0, 12.0)
	float_lbl.scale = Vector2(0.85, 0.85)
	add_child(float_lbl)

	var ft := create_tween()
	ft.set_parallel(true)
	ft.tween_property(float_lbl, "position:y", float_lbl.position.y - 54.0, 0.78).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	ft.tween_property(float_lbl, "scale", Vector2(1.06, 1.06), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ft.tween_property(float_lbl, "scale", Vector2.ONE, 0.16).set_delay(0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ft.tween_property(float_lbl, "modulate:a", 0.0, 0.48).set_delay(0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	ft.chain().tween_callback(func() -> void:
		if is_instance_valid(float_lbl):
			float_lbl.queue_free()
	)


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
	if not instant and _hover_sfx_player != null:
		_hover_sfx_player.stop()
		_hover_sfx_player.play()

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
	(_menu_buttons["config"] as Button).pressed.connect(_open_settings_drawer)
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
	if _settings_drawer != null:
		_settings_drawer.call("set_ui_language_silent", lang)


func _setup_click_sfx() -> void:
	var stream: AudioStream = load(CLICK_SFX_PATH) as AudioStream
	if stream == null:
		push_warning("Click SFX not found: %s" % CLICK_SFX_PATH)
		return
	_click_sfx_player = AudioStreamPlayer.new()
	_click_sfx_player.name = "MioClickSFX"
	_click_sfx_player.stream = stream
	_click_sfx_player.volume_db = CLICK_SFX_DB
	add_child(_click_sfx_player)


func _setup_hover_sfx() -> void:
	var stream: AudioStream = load(HOVER_SFX_PATH) as AudioStream
	if stream == null:
		push_warning("Hover SFX not found: %s" % HOVER_SFX_PATH)
		return
	_hover_sfx_player = AudioStreamPlayer.new()
	_hover_sfx_player.name = "UIHoverSFX"
	_hover_sfx_player.stream = stream
	_hover_sfx_player.volume_db = HOVER_SFX_DB
	add_child(_hover_sfx_player)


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
	if _click_sfx_player != null:
		_click_sfx_player.stop()
		_click_sfx_player.play()

	var root: Window = get_tree().root
	var old_overlay: Node = root.get_node_or_null("SceneTransitionOverlay")
	if old_overlay != null:
		old_overlay.queue_free()

	var overlay := CanvasLayer.new()
	overlay.name = "SceneTransitionOverlay"
	overlay.layer = 128

	var curtain := ColorRect.new()
	curtain.name = "Curtain"
	curtain.color = Color(0.953, 0.976, 1.0, 1.0)
	curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	curtain.mouse_filter = Control.MOUSE_FILTER_STOP

	var wipe_shader: Shader = load("res://scripts/ui/scene_wipe.gdshader") as Shader
	var wipe_mat: ShaderMaterial = null
	if wipe_shader != null:
		wipe_mat = ShaderMaterial.new()
		wipe_mat.shader = wipe_shader
		wipe_mat.set_shader_parameter("progress", 0.0)
		curtain.material = wipe_mat
	else:
		curtain.modulate.a = 0.0
	overlay.add_child(curtain)

	# 居中随机表情包与极细水平线（经典日系 VN 切幕点缀）
	var accent := Control.new()
	accent.name = "CenterAccent"
	accent.set_anchors_preset(Control.PRESET_CENTER)
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	accent.modulate.a = 0.0
	overlay.add_child(accent)

	var left_line := ColorRect.new()
	left_line.color = Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.55)
	left_line.position = Vector2(-210.0, -0.5)
	left_line.size = Vector2(72.0, 1.0)
	left_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	accent.add_child(left_line)

	var right_line := ColorRect.new()
	right_line.color = Color(COLOR_GOLD.r, COLOR_GOLD.g, COLOR_GOLD.b, 0.72)
	right_line.position = Vector2(138.0, -0.5)
	right_line.size = Vector2(72.0, 1.0)
	right_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	accent.add_child(right_line)

	var sticker_tex: Texture2D = null
	if not TRANSITION_STICKERS.is_empty():
		var chosen_path: String = TRANSITION_STICKERS.pick_random()
		if ResourceLoader.exists(chosen_path):
			sticker_tex = load(chosen_path) as Texture2D

	if sticker_tex != null:
		var sticker := TextureRect.new()
		sticker.name = "Sticker"
		sticker.texture = sticker_tex
		sticker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sticker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sticker.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		sticker.position = Vector2(-115.0, -115.0)
		sticker.size = Vector2(230.0, 230.0)
		sticker.pivot_offset = Vector2(115.0, 115.0)
		sticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
		accent.add_child(sticker)
	else:
		left_line.position = Vector2(-110.0, -0.5)
		left_line.size = Vector2(90.0, 1.0)
		right_line.position = Vector2(20.0, -0.5)
		right_line.size = Vector2(90.0, 1.0)
		var star := Label.new()
		star.text = "✦"
		star.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		star.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		star.position = Vector2(-18.0, -18.0)
		star.size = Vector2(36.0, 36.0)
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		star.add_theme_font_override("font", _sans_font)
		star.add_theme_font_size_override("font_size", 20)
		star.add_theme_color_override("font_color", COLOR_GOLD)
		accent.add_child(star)

	root.add_child(overlay)

	var fade_in_sec: float = 0.56
	var hold_sec: float = 0.85
	var tw := create_tween()
	tw.set_parallel(true)
	if wipe_mat != null:
		tw.tween_method(
			func(v: float) -> void:
				if is_instance_valid(wipe_mat):
					wipe_mat.set_shader_parameter("progress", v),
			0.0, 1.0, fade_in_sec
		).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	else:
		tw.tween_property(curtain, "modulate:a", 1.0, fade_in_sec).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	# 幕布将近合拢时，随机表情包弹跳显现并轻轻摇晃停留
	accent.scale = Vector2(0.72, 0.72)
	tw.tween_property(accent, "modulate:a", 1.0, 0.24).set_delay(0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(accent, "scale", Vector2.ONE, 0.34).set_delay(0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(accent, "rotation_degrees", -4.0, 0.22).set_delay(0.58).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(accent, "rotation_degrees", 3.0, 0.28).set_delay(0.80).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(accent, "rotation_degrees", 0.0, 0.24).set_delay(1.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	if _bgm_player != null and _bgm_player.playing:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_tween = create_tween()
		_bgm_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_bgm_tween.tween_property(_bgm_player, "volume_db", BGM_SILENT_DB, fade_in_sec)
	await tw.finished
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	await get_tree().create_timer(hold_sec * 0.15).timeout
	if not is_instance_valid(self) or not is_inside_tree():
		if is_instance_valid(overlay):
			overlay.queue_free()
		return
	get_tree().set_meta("scene_transition_in", true)
	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		get_tree().remove_meta("scene_transition_in")
		if is_instance_valid(overlay):
			overlay.queue_free()
		_is_leaving = false
		push_error("Failed to switch to %s (err=%d)" % [scene_path, err])


func _on_start_pressed() -> void:
	# 新游戏始终从 ep00_0（晴空露台初见）启动
	get_tree().set_meta("start_node_id", "ep00_0")
	_fade_out_and_change_scene(MAIN_STAGE_SCENE)


func _fade_out_to_progress_tree(scene_path: String) -> void:
	if _is_leaving:
		return
	_is_leaving = true
	if _click_sfx_player != null:
		_click_sfx_player.stop()
		_click_sfx_player.play()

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
		curtain.material = bp_mat
	else:
		curtain.modulate.a = 0.0
	overlay.add_child(curtain)

	# 居中蓝图流水线标识（契合 CI 进度树的工程/DAG 气质）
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
	left_rule.color = Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.65)
	left_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(left_rule)

	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(6.0, 6.0)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.color = COLOR_SKY_BLUE
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(dot)

	var lbl := Label.new()
	lbl.text = "PIPELINE // CI PROGRESS"
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", LightSkyTheme.create_mono_font(true, true))
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", COLOR_NAVY)
	badge.add_child(lbl)

	var right_rule := ColorRect.new()
	right_rule.custom_minimum_size = Vector2(64.0, 1.0)
	right_rule.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	right_rule.color = Color(COLOR_NAVY.r, COLOR_NAVY.g, COLOR_NAVY.b, 0.45)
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

	badge.position.x -= 24.0
	tw.tween_property(badge, "modulate:a", 1.0, 0.22).set_delay(0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(badge, "position:x", badge.position.x + 24.0, 0.28).set_delay(0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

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
	get_tree().set_meta("blueprint_transition_in", true)
	var err: Error = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		get_tree().remove_meta("blueprint_transition_in")
		if is_instance_valid(overlay):
			overlay.queue_free()
		_is_leaving = false
		push_error("Failed to switch to %s (err=%d)" % [scene_path, err])


func _on_progress_pressed() -> void:
	_fade_out_to_progress_tree(PROGRESS_TREE_SCENE)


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


func _setup_settings_drawer() -> void:
	_settings_drawer = SETTINGS_DRAWER_SCRIPT.new()
	_settings_drawer.name = "SettingsDrawer"
	$Modal_Layer.add_child(_settings_drawer)
	_settings_drawer.drawer_visibility_changed.connect(_on_settings_drawer_toggled)
	_settings_drawer.settings_changed.connect(_on_settings_changed)
	_settings_drawer.language_changed.connect(func(lang: String) -> void:
		_apply_language(lang)
	)
	_settings_drawer.preview_voice_requested.connect(_on_preview_voice_requested)
	_settings_drawer.clear_save_requested.connect(func() -> void:
		var abs_path: String = ProjectSettings.globalize_path(SaveManager.DEFAULT_SAVE_PATH)
		if FileAccess.file_exists(SaveManager.DEFAULT_SAVE_PATH):
			DirAccess.remove_absolute(abs_path)
		if _debug_drawer != null:
			_debug_drawer.update_state("scene: 01_Title_Screen\n已清空本地存档")
	)
	_on_settings_changed(_settings_drawer.call("get_settings"))


func _open_settings_drawer() -> void:
	if _settings_drawer == null:
		_open_modal("config")
		return
	if _click_sfx_player != null:
		_click_sfx_player.stop()
		_click_sfx_player.play()
	_settings_drawer.call("open_drawer")


func _on_settings_drawer_toggled(is_open: bool) -> void:
	if _left_menu_tween != null and _left_menu_tween.is_valid():
		_left_menu_tween.kill()
	_left_menu_tween = create_tween()
	_left_menu_tween.set_parallel(true)
	var target_alpha: float = 0.0 if is_open else 1.0
	var target_x: float = (_left_menu_base_x - 24.0) if is_open else _left_menu_base_x
	var dur: float = 0.24 if is_open else 0.30
	var trans := Tween.TRANS_CUBIC
	var ease_mode := Tween.EASE_IN if is_open else Tween.EASE_OUT
	_left_menu_tween.tween_property(_left_brand_menu, "modulate:a", target_alpha, dur).set_trans(trans).set_ease(ease_mode)
	_left_menu_tween.tween_property(_left_brand_menu, "position:x", target_x, dur).set_trans(trans).set_ease(ease_mode)


func _on_settings_changed(settings: Dictionary) -> void:
	var bgm_v: float = clampf(float(settings.get("bgm_volume", 0.72)), 0.0, 1.0)
	var sfx_v: float = clampf(float(settings.get("sfx_volume", 0.75)), 0.0, 1.0)
	var voice_v: float = clampf(float(settings.get("voice_volume", 0.88)), 0.0, 1.0)
	var bgm_db: float = BGM_SILENT_DB if bgm_v <= 0.01 else (BGM_TARGET_DB + linear_to_db(bgm_v / 0.72))
	var sfx_offset: float = -40.0 if sfx_v <= 0.01 else linear_to_db(sfx_v / 0.75)
	var voice_db: float = -40.0 if voice_v <= 0.01 else clampf(-2.0 + linear_to_db(voice_v / 0.88), -48.0, 2.0)
	if _bgm_player != null and not _is_leaving:
		if _bgm_tween != null and _bgm_tween.is_valid():
			_bgm_tween.kill()
		_bgm_player.volume_db = clampf(bgm_db, -48.0, 2.0)
	if _hover_sfx_player != null:
		_hover_sfx_player.volume_db = clampf(HOVER_SFX_DB + sfx_offset, -48.0, 2.0)
	if _click_sfx_player != null:
		_click_sfx_player.volume_db = clampf(CLICK_SFX_DB + sfx_offset, -48.0, 2.0)
	if _voice_preview_player != null:
		_voice_preview_player.volume_db = voice_db


func _on_preview_voice_requested(lang: String) -> void:
	var sample_path: String = "res://data/voice/ep00_ja/ep00_0_s02.wav" if lang == "JA" else "res://data/voice/ep00/ep00_0_s02.wav"
	if not ResourceLoader.exists(sample_path):
		if _click_sfx_player != null:
			_click_sfx_player.stop()
			_click_sfx_player.play()
		return
	var stream: AudioStream = load(sample_path) as AudioStream
	if stream == null:
		return
	if _voice_preview_player == null:
		_voice_preview_player = AudioStreamPlayer.new()
		_voice_preview_player.name = "VoicePreviewPlayer"
		add_child(_voice_preview_player)
	var voice_v: float = 0.88
	if _settings_drawer != null:
		var st: Dictionary = _settings_drawer.call("get_settings")
		voice_v = clampf(float(st.get("voice_volume", 0.88)), 0.0, 1.0)
	var voice_db: float = -40.0 if voice_v <= 0.01 else clampf(-2.0 + linear_to_db(voice_v / 0.88), -48.0, 2.0)
	_voice_preview_player.volume_db = voice_db
	_voice_preview_player.stream = stream
	_voice_preview_player.stop()
	_voice_preview_player.play()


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
