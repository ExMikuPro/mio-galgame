class_name LightSkyTheme
extends RefCounted
## Light Sky Terrace 统一设计 Token、字体加载与 0px 直角 StyleBox 工具。
## 供 01_Title_Screen、02_Main_Stage_Normal、04_CI_Progress_Tree 共同复用。

# Design palette tokens (Light Sky Terrace)
const COLOR_SKY_BLUE: Color = Color(0.231, 0.510, 0.965, 1.0)       # #3B82F6
const COLOR_NAVY: Color = Color(0.118, 0.161, 0.231, 1.0)           # #1E293B
const COLOR_GOLD: Color = Color(0.851, 0.467, 0.024, 1.0)           # #D97706
const COLOR_TEXT_MAIN: Color = Color(0.059, 0.090, 0.165, 1.0)      # #0F172A
const COLOR_TEXT_SUB: Color = Color(0.392, 0.455, 0.545, 1.0)       # #64748B
const COLOR_BORDER: Color = Color(0.796, 0.835, 0.882, 1.0)         # #CBD5E1
const COLOR_PANEL_WHITE: Color = Color(1.0, 1.0, 1.0, 0.96)
const COLOR_DIALOGUE_BG: Color = Color(1.0, 1.0, 1.0, 0.90)
const COLOR_CONSOLE_BG: Color = Color(0.973, 0.980, 0.988, 0.98)    # #F8FAFC
const COLOR_PASSED: Color = Color(0.086, 0.639, 0.290, 1.0)         # #16A34A
const COLOR_ERROR: Color = Color(0.863, 0.149, 0.149, 1.0)          # #DC2626
const COLOR_LOCKED: Color = Color(0.278, 0.333, 0.412, 1.0)         # #475569
const COLOR_UNVISITED_LINE: Color = Color(0.580, 0.639, 0.722, 1.0) # #94A3B8
const COLOR_ACTIVE_LINE: Color = Color(0.937, 0.965, 1.0, 0.92)     # #EFF6FF
const COLOR_SELECTION: Color = Color(0.231, 0.510, 0.965, 0.22)
const COLOR_TTS_READY: Color = Color(0.063, 0.725, 0.506, 1.0)      # #10B981

const COLOR_BG_WHITE_96: Color = Color(1.0, 1.0, 1.0, 0.96)
const COLOR_BG_WHITE_92: Color = Color(1.0, 1.0, 1.0, 0.92)
const COLOR_BG_PASSED: Color = Color(0.941, 0.992, 0.957, 0.94)     # #F0FDF4
const COLOR_BG_ACTIVE: Color = Color(0.937, 0.965, 1.000, 0.96)     # #EFF6FF
const COLOR_BG_UNVISITED: Color = Color(1.0, 1.0, 1.0, 0.84)
const COLOR_BG_LOCKED: Color = Color(0.945, 0.961, 0.976, 0.90)     # #F1F5F9


static func create_sans_font(gray_aa: bool = false, include_sf_pro: bool = false) -> SystemFont:
	var font := SystemFont.new()
	if include_sf_pro:
		font.font_names = PackedStringArray([
			"PingFang SC",
			"Hiragino Sans",
			"Noto Sans CJK SC",
			"SF Pro Text",
			"Helvetica Neue",
		])
	else:
		font.font_names = PackedStringArray([
			"PingFang SC",
			"Hiragino Sans",
			"Noto Sans CJK SC",
			"Helvetica Neue",
		])
	if gray_aa:
		font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return font


static func create_mono_font(gray_aa: bool = false, extended: bool = false) -> SystemFont:
	var font := SystemFont.new()
	if extended:
		font.font_names = PackedStringArray([
			"JetBrains Mono",
			"SF Mono",
			"Menlo",
			"Monaco",
			"Consolas",
			"monospace",
		])
	else:
		font.font_names = PackedStringArray([
			"JetBrains Mono",
			"SF Mono",
			"Menlo",
			"monospace",
		])
	if gray_aa:
		font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return font


static func create_serif_font(gray_aa: bool = true) -> SystemFont:
	var font := SystemFont.new()
	font.font_names = PackedStringArray([
		"Georgia",
		"Times New Roman",
		"Hiragino Mincho ProN",
		"Songti SC",
	])
	if gray_aa:
		font.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	return font


static func make_stylebox(
	bg: Color,
	border: Color,
	border_width: int = 1,
	pad_l: int = 0,
	pad_r: int = 0,
	pad_t: int = 0,
	pad_b: int = 0
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(0) # Strictly 0px sharp corners
	sb.content_margin_left = pad_l
	sb.content_margin_right = pad_r
	sb.content_margin_top = pad_t
	sb.content_margin_bottom = pad_b
	return sb


static func style_flat_button(btn: Button, normal_col: Color, hover_col: Color, font_size: int) -> void:
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 6
	empty.content_margin_right = 6
	empty.content_margin_top = 3
	empty.content_margin_bottom = 3
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("focus", empty)
	btn.add_theme_color_override("font_color", normal_col)
	btn.add_theme_color_override("font_hover_color", hover_col)
	btn.add_theme_color_override("font_pressed_color", COLOR_NAVY)
	btn.add_theme_font_size_override("font_size", font_size)
