shader_type canvas_item;

// 日系 Galgame「晴空露台」斜向光带扫屏转场
// progress: 0.0 -> 1.0 从右上向左下扫入覆盖；1.0 -> 2.0 继续向左下扫出揭幕
uniform float progress : hint_range(0.0, 2.0) = 0.0;
uniform float angle_slope : hint_range(0.1, 1.0) = 0.34;
uniform float edge_softness : hint_range(0.001, 0.08) = 0.012;

uniform vec4 body_color_top : source_color = vec4(0.953, 0.976, 1.0, 1.0);
uniform vec4 body_color_bottom : source_color = vec4(0.898, 0.945, 0.996, 1.0);
uniform vec4 ribbon_color : source_color = vec4(0.231, 0.510, 0.965, 0.32);
uniform vec4 gold_line_color : source_color = vec4(0.910, 0.725, 0.345, 0.85);

void fragment() {
	// 归一化斜向坐标：右上角 = 0.0，左下角 = 1.0
	float diag = ((1.0 - UV.x) + UV.y * angle_slope) / (1.0 + angle_slope);

	// 幕布主体渐变（浅晴空白 -> 极浅天蓝）
	vec3 body_rgb = mix(body_color_top.rgb, body_color_bottom.rgb, UV.y * 0.7 + (1.0 - UV.x) * 0.3);

	float alpha = 0.0;
	vec3 col = body_rgb;

	if (progress <= 1.0) {
		// 扫入阶段：前沿从 0.0 推进到 1.0，稍微拉宽范围保证四角完全盖住
		float edge = mix(-0.18, 1.18, progress);

		// 主体白幕
		float cover = smoothstep(edge + edge_softness, edge - edge_softness, diag);

		// 前沿天蓝半透明折光带（经典 Galgame 分层切幕）
		float lead_band = smoothstep(edge + 0.085, edge + 0.055, diag) * smoothstep(edge - 0.01, edge + 0.01, diag);

		// 紧贴幕布前沿的金色细锋线
		float gold_line = smoothstep(0.008, 0.001, abs(diag - edge));

		col = mix(body_rgb, ribbon_color.rgb, lead_band * 0.65);
		col = mix(col, gold_line_color.rgb, gold_line * gold_line_color.a);
		alpha = max(max(cover, lead_band * ribbon_color.a * 1.4), gold_line * 0.85);
	} else {
		// 扫出阶段：尾沿继续从右上往左下拉开，实现一气呵成的单向流逝感
		float exit_p = progress - 1.0;
		float edge = mix(-0.18, 1.18, exit_p);

		// 主体白幕（edge 之后仍保留覆盖）
		float cover = smoothstep(edge - edge_softness, edge + edge_softness, diag);

		// 尾沿天蓝半透明折光带
		float trail_band = smoothstep(edge - 0.075, edge - 0.045, diag) * smoothstep(edge + 0.01, edge - 0.01, diag);

		// 尾沿金色细锋线
		float gold_line = smoothstep(0.008, 0.001, abs(diag - edge));

		col = mix(body_rgb, ribbon_color.rgb, trail_band * 0.55);
		col = mix(col, gold_line_color.rgb, gold_line * gold_line_color.a);
		alpha = max(max(cover, trail_band * ribbon_color.a * 1.2), gold_line * 0.80);
	}

	COLOR = vec4(col, clamp(alpha, 0.0, 1.0));
}
