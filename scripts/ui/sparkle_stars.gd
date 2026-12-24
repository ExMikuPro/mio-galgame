class_name SparkleStars
extends Control
## 9 颗大小错落的金色（#D97706）与纯白四角星 ✦，带轻微正弦漂浮与闪烁效果。

const GOLD_COLOR: Color = Color(0.851, 0.467, 0.024, 1.0) # #D97706
const WHITE_COLOR: Color = Color(1.0, 1.0, 1.0, 1.0)

# pos (normalized 0..1), radius (px), is_gold, speed, phase, amp (px), base_alpha
const STARS: Array[Dictionary] = [
	{"pos": Vector2(0.068, 0.145), "r": 10.5, "gold": true,  "spd": 1.35, "ph": 0.2, "amp": 4.0, "a": 0.72},
	{"pos": Vector2(0.325, 0.112), "r": 7.0,  "gold": false, "spd": 1.75, "ph": 1.5, "amp": 3.0, "a": 0.85},
	{"pos": Vector2(0.418, 0.215), "r": 12.0, "gold": true,  "spd": 1.10, "ph": 2.4, "amp": 4.5, "a": 0.65},
	{"pos": Vector2(0.495, 0.095), "r": 6.5,  "gold": false, "spd": 1.90, "ph": 0.9, "amp": 2.5, "a": 0.78},
	{"pos": Vector2(0.575, 0.305), "r": 9.0,  "gold": true,  "spd": 1.45, "ph": 3.1, "amp": 3.5, "a": 0.60},
	{"pos": Vector2(0.642, 0.138), "r": 11.0, "gold": false, "spd": 1.25, "ph": 4.0, "amp": 4.0, "a": 0.82},
	{"pos": Vector2(0.875, 0.165), "r": 8.0,  "gold": true,  "spd": 1.60, "ph": 2.0, "amp": 3.5, "a": 0.68},
	{"pos": Vector2(0.922, 0.340), "r": 10.0, "gold": false, "spd": 1.30, "ph": 5.1, "amp": 3.0, "a": 0.75},
	{"pos": Vector2(0.118, 0.648), "r": 6.0,  "gold": false, "spd": 1.85, "ph": 3.7, "amp": 2.5, "a": 0.72},
]

var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not resized.is_connected(queue_redraw):
		resized.connect(queue_redraw)
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return

	for s in STARS:
		var p: Vector2 = s["pos"]
		var r: float = s["r"]
		var is_gold: bool = s["gold"]
		var spd: float = s["spd"]
		var ph: float = s["ph"]
		var amp: float = s["amp"]
		var base_a: float = s["a"]

		var y_offset: float = sin(_time * spd * 0.7 + ph) * amp
		var twinkle: float = 0.55 + 0.45 * sin(_time * spd * 1.4 + ph * 1.7)
		var alpha: float = clampf(base_a * twinkle, 0.18, 1.0)
		var scale_pulse: float = 0.88 + 0.14 * twinkle

		var center: Vector2 = Vector2(p.x * size.x, p.y * size.y + y_offset)
		var base_col: Color = GOLD_COLOR if is_gold else WHITE_COLOR
		var draw_col: Color = Color(base_col.r, base_col.g, base_col.b, alpha)

		_draw_four_point_star(center, r * scale_pulse, r * 0.22 * scale_pulse, draw_col)


func _draw_four_point_star(center: Vector2, outer_r: float, inner_r: float, color: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0.0, -outer_r),
		center + Vector2(inner_r, -inner_r),
		center + Vector2(outer_r, 0.0),
		center + Vector2(inner_r, inner_r),
		center + Vector2(0.0, outer_r),
		center + Vector2(-inner_r, inner_r),
		center + Vector2(-outer_r, 0.0),
		center + Vector2(-inner_r, -inner_r),
	])
	draw_colored_polygon(pts, color)
