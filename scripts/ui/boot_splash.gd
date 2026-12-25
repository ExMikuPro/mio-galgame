extends Control
## 00_Boot_Splash 启动品牌页 — Mio工房 / MIO KOBO（1440×900，0px 直角，晴空露台浅色系）。

const TITLE_SCREEN_SCENE: String = "res://scenes/01_Title_Screen.tscn"
const VOICE_CANDIDATES: Array[String] = [
	"res://assets/audio/mio_kobo.wav",
	"res://assets/audio/mio_kobo.ogg",
	"res://assets/audio/mio_kobo.mp3",
	"res://assets/audio/mio_kobo_call.wav",
]

const COLOR_BG: Color = Color(0.945, 0.965, 0.992, 1.0)
const COLOR_SKY_BLUE: Color = LightSkyTheme.COLOR_SKY_BLUE
const COLOR_GOLD: Color = LightSkyTheme.COLOR_GOLD
const COLOR_TEXT_MAIN: Color = LightSkyTheme.COLOR_TEXT_MAIN
const COLOR_TEXT_SUB: Color = LightSkyTheme.COLOR_TEXT_SUB
const COLOR_BORDER: Color = LightSkyTheme.COLOR_BORDER

const HOLD_BEFORE_VOICE_SEC: float = 0.35
const MIN_DISPLAY_AFTER_REVEAL_SEC: float = 1.60
const MAX_WAIT_FOR_VOICE_SEC: float = 5.0
const FADE_OUT_SEC: float = 0.48
const SOLO_LOGO_HOLD_SEC: float = 0.14

var _sans_font: SystemFont
var _serif_font: SystemFont
var _voice_player: AudioStreamPlayer
var _brand_group: Control
var _star_label: Label
var _hairline: TextureRect
var _credits_label: Label
var _skip_label: Label
var _fade_overlay: ColorRect
var _is_leaving: bool = false
var _voice_finished: bool = true
var _timeline_done: bool = false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_sans_font = LightSkyTheme.create_sans_font(true, true)
	_serif_font = LightSkyTheme.create_serif_font(true)
	_build_ui()
	_setup_voice()
	_play_intro_sequence()


func _unhandled_input(event: InputEvent) -> void:
	if _is_leaving:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		_finish_and_go_title(0.28)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed:
		_finish_and_go_title(0.28)
		get_viewport().set_input_as_handled()


func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.name = "BG_SkyBase"
	bg.color = COLOR_BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var shader: Shader = load("res://scripts/ui/sunlight_rays.gdshader") as Shader
	if shader != null:
		var mat := ShaderMaterial.new()
		mat.shader = shader
		var rays := ColorRect.new()
		rays.name = "FX_MorningRays"
		rays.color = Color.WHITE
		rays.material = mat
		rays.modulate.a = 0.45
		rays.set_anchors_preset(Control.PRESET_FULL_RECT)
		rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(rays)

	_build_corner_ticks()

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	var vbox := VBoxContainer.new()
	vbox.name = "Brand_Lockup"
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(vbox)
	_brand_group = vbox

	var logo_tex: Texture2D = load("res://assets/title/logo_mio.png") as Texture2D
	if logo_tex != null:
		var logo_wrap := CenterContainer.new()
		logo_wrap.name = "LogoWrap"
		logo_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(logo_wrap)

		var logo_rect := TextureRect.new()
		logo_rect.name = "LogoImage"
		logo_rect.texture = logo_tex
		logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo_rect.custom_minimum_size = Vector2(360.0, 120.0)
		logo_rect.pivot_offset = Vector2(180.0, 60.0)
		logo_rect.scale = Vector2(0.94, 0.94)
		logo_rect.modulate.a = 0.0
		logo_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		logo_wrap.add_child(logo_rect)

	_star_label = Label.new()
	_star_label.text = "✦"
	_star_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_star_label.add_theme_font_override("font", _sans_font)
	_star_label.add_theme_font_size_override("font_size", 18)
	_star_label.add_theme_color_override("font_color", COLOR_GOLD)
	_star_label.modulate.a = 0.35
	vbox.add_child(_star_label)

	var title_lbl := Label.new()
	title_lbl.name = "LogoTitle"
	title_lbl.text = "Mio工房"
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_override("font", _serif_font)
	title_lbl.add_theme_font_size_override("font_size", 42)
	title_lbl.add_theme_color_override("font_color", COLOR_TEXT_MAIN)
	title_lbl.modulate.a = 0.0
	vbox.add_child(title_lbl)

	var en_lbl := Label.new()
	en_lbl.name = "LogoSub"
	en_lbl.text = "M I O   K O B O"
	en_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	en_lbl.add_theme_font_override("font", _sans_font)
	en_lbl.add_theme_font_size_override("font_size", 13)
	en_lbl.add_theme_color_override("font_color", COLOR_TEXT_SUB)
	en_lbl.modulate.a = 0.0
	vbox.add_child(en_lbl)

	var line_holder := CenterContainer.new()
	line_holder.custom_minimum_size = Vector2(240.0, 12.0)
	line_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(line_holder)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	grad.colors = PackedColorArray([
		Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.0),
		Color(COLOR_SKY_BLUE.r, COLOR_SKY_BLUE.g, COLOR_SKY_BLUE.b, 0.85),
		Color(COLOR_GOLD.r, COLOR_GOLD.g, COLOR_GOLD.b, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.0, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 240
	tex.height = 2

	_hairline = TextureRect.new()
	_hairline.name = "Sweep_Hairline"
	_hairline.texture = tex
	_hairline.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_hairline.custom_minimum_size = Vector2(0.0, 1.5)
	_hairline.modulate.a = 0.0
	line_holder.add_child(_hairline)

	var tag_lbl := Label.new()
	tag_lbl.name = "Tagline"
	tag_lbl.text = "INTERACTIVE TUTORIAL · v2.3.0"
	tag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag_lbl.add_theme_font_override("font", _sans_font)
	tag_lbl.add_theme_font_size_override("font_size", 11)
	tag_lbl.add_theme_color_override("font_color", Color(COLOR_TEXT_SUB.r, COLOR_TEXT_SUB.g, COLOR_TEXT_SUB.b, 0.85))
	tag_lbl.modulate.a = 0.0
	vbox.add_child(tag_lbl)

	_credits_label = Label.new()
	_credits_label.name = "Footer_Credits"
	_credits_label.text = "Built with Godot 4.8  ·  Powered by Mio v2.3.0"
	_credits_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_credits_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_credits_label.offset_top = -54.0
	_credits_label.offset_bottom = -28.0
	_credits_label.add_theme_font_override("font", _sans_font)
	_credits_label.add_theme_font_size_override("font_size", 11)
	_credits_label.add_theme_color_override("font_color", Color(COLOR_TEXT_SUB.r, COLOR_TEXT_SUB.g, COLOR_TEXT_SUB.b, 0.72))
	_credits_label.modulate.a = 0.0
	_credits_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_credits_label)

	_skip_label = Label.new()
	_skip_label.name = "Hint_Skip"
	_skip_label.text = "点击或按任意键跳过"
	_skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip_label.offset_left = -220.0
	_skip_label.offset_right = -40.0
	_skip_label.offset_top = -54.0
	_skip_label.offset_bottom = -28.0
	_skip_label.add_theme_font_override("font", _sans_font)
	_skip_label.add_theme_font_size_override("font_size", 11)
	_skip_label.add_theme_color_override("font_color", Color(COLOR_TEXT_SUB.r, COLOR_TEXT_SUB.g, COLOR_TEXT_SUB.b, 0.55))
	_skip_label.modulate.a = 0.0
	_skip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_skip_label)

	_fade_overlay = ColorRect.new()
	_fade_overlay.name = "FX_FadeOverlay"
	_fade_overlay.color = Color(1.0, 1.0, 1.0, 1.0)
	_fade_overlay.modulate.a = 0.0
	_fade_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_overlay)


func _build_corner_ticks() -> void:
	var ticks := Control.new()
	ticks.name = "Corner_Ticks"
	ticks.set_anchors_preset(Control.PRESET_FULL_RECT)
	ticks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ticks.modulate.a = 0.65
	add_child(ticks)

	var margin: float = 34.0
	var length: float = 16.0
	var thickness: float = 1.0
	var specs: Array = [
		[Control.PRESET_TOP_LEFT, Vector2(margin, margin), Vector2(margin, margin)],
		[Control.PRESET_TOP_RIGHT, Vector2(-margin - length, margin), Vector2(-margin - thickness, margin)],
		[Control.PRESET_BOTTOM_LEFT, Vector2(margin, -margin - thickness), Vector2(margin, -margin - length)],
		[Control.PRESET_BOTTOM_RIGHT, Vector2(-margin - length, -margin - thickness), Vector2(-margin - thickness, -margin - length)],
	]
	for spec in specs:
		var preset: int = spec[0]
		var h_pos: Vector2 = spec[1]
		var v_pos: Vector2 = spec[2]

		var h_bar := ColorRect.new()
		h_bar.color = COLOR_BORDER
		h_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h_bar.set_anchors_preset(preset)
		h_bar.offset_left = h_pos.x
		h_bar.offset_top = h_pos.y
		h_bar.offset_right = h_pos.x + length
		h_bar.offset_bottom = h_pos.y + thickness
		ticks.add_child(h_bar)

		var v_bar := ColorRect.new()
		v_bar.color = COLOR_BORDER
		v_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v_bar.set_anchors_preset(preset)
		v_bar.offset_left = v_pos.x
		v_bar.offset_top = v_pos.y
		v_bar.offset_right = v_pos.x + thickness
		v_bar.offset_bottom = v_pos.y + length
		ticks.add_child(v_bar)


func _setup_voice() -> void:
	for path in VOICE_CANDIDATES:
		if ResourceLoader.exists(path):
			var stream: AudioStream = load(path) as AudioStream
			if stream != null:
				_voice_player = AudioStreamPlayer.new()
				_voice_player.name = "MioKoboVoice"
				_voice_player.stream = stream
				_voice_player.volume_db = 0.0
				_voice_player.finished.connect(func() -> void:
					_voice_finished = true
					if not _is_leaving and is_instance_valid(self):
						_finish_after_voice()
				)
				add_child(_voice_player)
				return


func _finish_after_voice() -> void:
	await get_tree().create_timer(0.15).timeout
	if not _is_leaving and is_instance_valid(self):
		_finish_and_go_title(FADE_OUT_SEC)


func _play_intro_sequence() -> void:
	var title_lbl: Label = _brand_group.get_node("LogoTitle") as Label
	var en_lbl: Label = _brand_group.get_node("LogoSub") as Label
	var tag_lbl: Label = _brand_group.get_node("Tagline") as Label

	await get_tree().create_timer(HOLD_BEFORE_VOICE_SEC).timeout
	if _is_leaving or not is_instance_valid(self):
		return

	if _voice_player != null:
		_voice_finished = false
		_voice_player.play()

	var tw := create_tween()
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var logo_img: TextureRect = _brand_group.get_node_or_null("LogoWrap/LogoImage") as TextureRect
	if logo_img != null:
		tw.tween_property(logo_img, "modulate:a", 1.0, 0.55)
		tw.tween_property(logo_img, "scale", Vector2.ONE, 0.65)
	tw.tween_property(_star_label, "modulate:a", 1.0, 0.45)
	tw.tween_property(title_lbl, "modulate:a", 1.0, 0.65)
	tw.tween_property(en_lbl, "modulate:a", 1.0, 0.72).set_delay(0.12)
	tw.tween_property(_hairline, "custom_minimum_size:x", 220.0, 0.65).set_delay(0.14)
	tw.tween_property(_hairline, "modulate:a", 1.0, 0.5).set_delay(0.14)
	tw.tween_property(tag_lbl, "modulate:a", 1.0, 0.55).set_delay(0.28)
	tw.tween_property(_credits_label, "modulate:a", 1.0, 0.55).set_delay(0.42)
	tw.tween_property(_skip_label, "modulate:a", 1.0, 0.55).set_delay(0.55)

	if _voice_player == null:
		await get_tree().create_timer(MIN_DISPLAY_AFTER_REVEAL_SEC).timeout
		if not _is_leaving and is_instance_valid(self):
			_finish_and_go_title(FADE_OUT_SEC)
	else:
		await get_tree().create_timer(MAX_WAIT_FOR_VOICE_SEC).timeout
		if not _is_leaving and is_instance_valid(self):
			_finish_and_go_title(FADE_OUT_SEC)


func _finish_and_go_title(fade_sec: float) -> void:
	if _is_leaving:
		return
	_is_leaving = true
	var logo_img: TextureRect = _brand_group.get_node_or_null("LogoWrap/LogoImage") as TextureRect
	var title_lbl: Label = _brand_group.get_node_or_null("LogoTitle") as Label
	var en_lbl: Label = _brand_group.get_node_or_null("LogoSub") as Label
	var tag_lbl: Label = _brand_group.get_node_or_null("Tagline") as Label
	var ticks: Control = get_node_or_null("Corner_Ticks") as Control
	var rays: Control = get_node_or_null("FX_MorningRays") as Control

	var tw := create_tween()
	tw.set_parallel(true)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if logo_img != null:
		# 说完 Mio工房 后仅淡出其他文字和装饰，只留下居中 Logo
		if _star_label != null:
			tw.tween_property(_star_label, "modulate:a", 0.0, fade_sec)
		if title_lbl != null:
			tw.tween_property(title_lbl, "modulate:a", 0.0, fade_sec)
		if en_lbl != null:
			tw.tween_property(en_lbl, "modulate:a", 0.0, fade_sec)
		if _hairline != null:
			tw.tween_property(_hairline, "modulate:a", 0.0, fade_sec)
		if tag_lbl != null:
			tw.tween_property(tag_lbl, "modulate:a", 0.0, fade_sec)
		if _credits_label != null:
			tw.tween_property(_credits_label, "modulate:a", 0.0, fade_sec)
		if _skip_label != null:
			tw.tween_property(_skip_label, "modulate:a", 0.0, fade_sec)
		if ticks != null:
			tw.tween_property(ticks, "modulate:a", 0.0, fade_sec)
		if rays != null:
			tw.tween_property(rays, "modulate:a", 0.0, fade_sec)
	else:
		tw.tween_property(_fade_overlay, "modulate:a", 1.0, fade_sec)
	if _voice_player != null and _voice_player.playing:
		tw.tween_property(_voice_player, "volume_db", -36.0, fade_sec)
	await tw.finished
	if not is_instance_valid(self) or not is_inside_tree():
		return
	if logo_img != null:
		await get_tree().create_timer(SOLO_LOGO_HOLD_SEC).timeout
		if not is_instance_valid(self) or not is_inside_tree():
			return
		var start_rect: Rect2 = logo_img.get_global_rect()
		var start_alpha: float = logo_img.modulate.a
		# 挂在 SceneTree.root 上的常驻过渡层，切场景期间 Logo 始终在屏上不消失不闪烁
		var old_overlay: Node = get_tree().root.get_node_or_null("BootTransitionOverlay")
		if old_overlay != null:
			old_overlay.queue_free()
		var overlay := CanvasLayer.new()
		overlay.name = "BootTransitionOverlay"
		overlay.layer = 128

		var curtain := ColorRect.new()
		curtain.name = "Curtain"
		curtain.color = COLOR_BG
		curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
		curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(curtain)

		var flying_logo := TextureRect.new()
		flying_logo.name = "FlyingLogo"
		flying_logo.texture = logo_img.texture
		flying_logo.expand_mode = logo_img.expand_mode
		flying_logo.stretch_mode = logo_img.stretch_mode
		flying_logo.texture_filter = logo_img.texture_filter
		flying_logo.position = start_rect.position
		flying_logo.size = start_rect.size
		flying_logo.modulate.a = start_alpha
		flying_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(flying_logo)

		get_tree().root.add_child(overlay)
		get_tree().set_meta("boot_logo_start_rect", start_rect)
		get_tree().set_meta("boot_logo_start_alpha", start_alpha)
	var err: Error = get_tree().change_scene_to_file(TITLE_SCREEN_SCENE)
	if err != OK:
		_is_leaving = false
		var failed_overlay: Node = get_tree().root.get_node_or_null("BootTransitionOverlay")
		if failed_overlay != null:
			failed_overlay.queue_free()
		push_error("Failed to switch to %s (err=%d)" % [TITLE_SCREEN_SCENE, err])
