shader_type canvas_item;

// CI 进度树专用：蓝图扫描线 / 网格横向切幕转场（契合 DAG 从左到右的流向）
// progress: 0.0 -> 1.0 扫入覆盖；1.0 -> 2.0 继续同方向扫出揭幕
// reverse = false: 左 -> 右（进入 CI）；reverse = true: 右 -> 左（返回标题）
uniform float progress : hint_range(0.0, 2.0) = 0.0;
uniform bool reverse = false;
uniform float grid_density : hint_range(8.0, 64.0) = 28.0;
uniform vec4 base_color_left : source_color = vec4(0.953, 0.976, 1.0, 1.0);
uniform vec4 base_color_right : source_color = vec4(0.910, 0.949, 0.996, 1.0);
uniform vec4 grid_color : source_color = vec4(0.231, 0.510, 0.965, 0.12);
uniform vec4 scan_color : source_color = vec4(0.231, 0.510, 0.965, 0.92);
uniform vec4 navy_line_color : source_color = vec4(0.118, 0.161, 0.231, 0.65);

void fragment() {
	// 修正近似 16:10 网格比例，让蓝图方格呈正方形
	vec2 grid_uv = vec2(UV.x * grid_density, UV.y * (grid_density * 0.625));
	vec2 gv = abs(fract(grid_uv - 0.5) - 0.5) / fwidth(grid_uv);
	float grid_line = 1.0 - min(min(gv.x, gv.y), 1.0);
	// 每隔 4 格叠加一条略深的辅助基准线
	vec2 major_uv = grid_uv * 0.25;
	vec2 mv = abs(fract(major_uv - 0.5) - 0.5) / fwidth(major_uv);
	float major_line = 1.0 - min(min(mv.x, mv.y), 1.0);

	vec3 body_rgb = mix(base_color_left.rgb, base_color_right.rgb, UV.x);
	body_rgb = mix(body_rgb, grid_color.rgb, grid_line * grid_color.a);
	body_rgb = mix(body_rgb, navy_line_color.rgb, major_line * 0.10);

	float x = reverse ? (1.0 - UV.x) : UV.x;
	float alpha = 0.0;
	vec3 col = body_rgb;

	if (progress <= 1.0) {
		float edge = mix(-0.08, 1.08, progress);
		float cover = step(x, edge);

		// 紧贴前沿的天蓝扫描锋线 + 细微 trailing 透明拖影
		float scan_line = smoothstep(0.004, 0.0005, abs(x - edge));
		float trail = smoothstep(edge - 0.10, edge, x) * cover;

		col = mix(body_rgb, scan_color.rgb, trail * 0.10);
		col = mix(col, scan_color.rgb, scan_line * scan_color.a);
		alpha = max(cover, scan_line);
	} else {
		float exit_p = progress - 1.0;
		float edge = mix(-0.08, 1.08, exit_p);
		float cover = step(edge, x);

		// 尾沿继续同方向扫出，带深蓝细切边
		float scan_line = smoothstep(0.004, 0.0005, abs(x - edge));
		float trail = smoothstep(edge + 0.09, edge, x) * cover;

		col = mix(body_rgb, scan_color.rgb, trail * 0.10);
		col = mix(col, navy_line_color.rgb, scan_line * 0.85);
		alpha = max(cover, scan_line);
	}

	COLOR = vec4(col, clamp(alpha, 0.0, 1.0));
}
