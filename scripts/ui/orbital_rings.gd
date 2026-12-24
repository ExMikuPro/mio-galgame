class_name OrbitalRings
extends Control
## Mio Logo 后方超大尺寸、低透明度的极细金/白双层椭圆星轨环。

@export var orbit_center_ratio: Vector2 = Vector2(0.24, 0.25)
@export var gold_color: Color = Color(0.851, 0.467, 0.024, 1.0) # #D97706
@export var white_color: Color = Color(1.0, 1.0, 1.0, 1.0)
@export var segments: int = 128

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

	var center: Vector2 = Vector2(size.x * orbit_center_ratio.x, size.y * orbit_center_ratio.y)
	var base_scale: float = minf(size.x, size.y)

	# Subtle breathing opacity in ~12%–18% range
	var breath_outer: float = 0.145 + 0.025 * sin(_time * 0.55)
	var breath_inner: float = 0.155 + 0.025 * sin(_time * 0.55 + 1.4)

	# Outer ultra-thin gold ellipse (slow CW drift)
	var angle_outer: float = deg_to_rad(-19.0) + sin(_time * 0.16) * 0.06 + _time * 0.012
	_draw_ellipse_ring(
		center,
		base_scale * 0.43,
		base_scale * 0.165,
		angle_outer,
		Color(gold_color.r, gold_color.g, gold_color.b, breath_outer),
		1.0
	)

	# Secondary inner fine white ellipse (slow CCW drift)
	var angle_inner: float = deg_to_rad(14.0) - sin(_time * 0.13) * 0.05 - _time * 0.009
	_draw_ellipse_ring(
		center + Vector2(18.0, 10.0),
		base_scale * 0.35,
		base_scale * 0.13,
		angle_inner,
		Color(white_color.r, white_color.g, white_color.b, breath_inner + 0.02),
		1.0
	)

	# Subtle small orbital nodes travelling gently along the gold ring
	var rx: float = base_scale * 0.43
	var ry: float = base_scale * 0.165
	var node_t: float = _time * 0.18 + 0.7
	var local_pt: Vector2 = Vector2(cos(node_t) * rx, sin(node_t) * ry)
	var world_pt: Vector2 = center + local_pt.rotated(angle_outer)
	draw_circle(world_pt, 2.5, Color(gold_color.r, gold_color.g, gold_color.b, breath_outer * 2.2))

	var node_t2: float = node_t + PI
	var world_pt2: Vector2 = center + Vector2(cos(node_t2) * rx, sin(node_t2) * ry).rotated(angle_outer)
	draw_circle(world_pt2, 2.0, Color(white_color.r, white_color.g, white_color.b, breath_inner * 2.6))


func _draw_ellipse_ring(
	center: Vector2,
	rx: float,
	ry: float,
	rotation_rad: float,
	color: Color,
	width: float
) -> void:
	var pts := PackedVector2Array()
	pts.resize(segments + 1)
	var cos_r: float = cos(rotation_rad)
	var sin_r: float = sin(rotation_rad)

	for i in range(segments + 1):
		var theta: float = TAU * float(i) / float(segments)
		var lx: float = cos(theta) * rx
		var ly: float = sin(theta) * ry
		pts[i] = Vector2(
			center.x + lx * cos_r - ly * sin_r,
			center.y + lx * sin_r + ly * cos_r
		)

	draw_polyline(pts, color, width, true)
