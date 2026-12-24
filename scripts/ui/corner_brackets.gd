class_name CornerBrackets
extends Control
## 四角 L 型直角取景框（内边距 20px、臂长 28px、线宽 1px、低透明深海蓝 #1E293B）。

@export var margin: float = 20.0
@export var arm_length: float = 28.0
@export var line_width: float = 1.0
@export var bracket_color: Color = Color(0.118, 0.161, 0.231, 0.32) # #1E293B @ 32%


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not resized.is_connected(queue_redraw):
		resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w <= margin * 2.0 or h <= margin * 2.0:
		return

	# Half-pixel offset keeps 1px strokes crisp on Retina / HiDPI displays.
	var o: float = 0.5
	var x0: float = floorf(margin) + o
	var y0: float = floorf(margin) + o
	var x1: float = floorf(w - margin) - o
	var y1: float = floorf(h - margin) - o
	var arm: float = minf(arm_length, minf((x1 - x0) * 0.4, (y1 - y0) * 0.4))

	# Top-left
	draw_line(Vector2(x0, y0 + arm), Vector2(x0, y0), bracket_color, line_width)
	draw_line(Vector2(x0, y0), Vector2(x0 + arm, y0), bracket_color, line_width)

	# Top-right
	draw_line(Vector2(x1 - arm, y0), Vector2(x1, y0), bracket_color, line_width)
	draw_line(Vector2(x1, y0), Vector2(x1, y0 + arm), bracket_color, line_width)

	# Bottom-left
	draw_line(Vector2(x0, y1 - arm), Vector2(x0, y1), bracket_color, line_width)
	draw_line(Vector2(x0, y1), Vector2(x0 + arm, y1), bracket_color, line_width)

	# Bottom-right
	draw_line(Vector2(x1 - arm, y1), Vector2(x1, y1), bracket_color, line_width)
	draw_line(Vector2(x1, y1 - arm), Vector2(x1, y1), bracket_color, line_width)
