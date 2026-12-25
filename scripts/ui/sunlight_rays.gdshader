shader_type canvas_item;

// 模拟右上角斜射下来的晴空动态日光与丁达尔光束
uniform vec2 sun_origin = vec2(0.96, -0.06);
uniform vec4 ray_color : source_color = vec4(1.0, 0.985, 0.93, 1.0);
uniform vec4 bloom_color : source_color = vec4(1.0, 0.965, 0.86, 1.0);
uniform float ray_intensity : hint_range(0.0, 0.6) = 0.30;
uniform float bloom_intensity : hint_range(0.0, 0.5) = 0.16;
uniform float drift_speed : hint_range(0.05, 1.5) = 0.62;

// 单层柔化光束
float ray_layer(float angle, float freq, float phase, float sharpness) {
	float s = 0.5 + 0.5 * sin(angle * freq + phase);
	return pow(clamp(s, 0.0, 1.0), sharpness);
}

void fragment() {
	float t = TIME * drift_speed;

	// 让光源位置做极轻微的缓慢摆动，模拟云层移动时的日光折射漂移
	vec2 animated_origin = sun_origin + vec2(sin(t * 0.42) * 0.035, cos(t * 0.31) * 0.02);

	// 修正为近似 16:10 视觉比例，让斜射角度更自然
	vec2 aspect_uv = vec2(UV.x * 1.6, UV.y);
	vec2 aspect_origin = vec2(animated_origin.x * 1.6, animated_origin.y);
	vec2 dir = aspect_uv - aspect_origin;

	float dist = length(dir);
	float angle = atan(dir.y, dir.x);

	// 仅在左下扇区（约 105° ~ 170°）产生斜射光束
	float sector_mask = smoothstep(3.05, 2.55, angle) * smoothstep(1.65, 2.15, angle);

	// 随距离平滑衰减，保证左侧标题/菜单区域保持干净可读
	float dist_mask = smoothstep(1.55, 0.10, dist);
	float left_fade = smoothstep(0.22, 0.68, UV.x);

	// 叠加三组不同频率与反向漂移速度的光束，让光带缓慢交错流动
	float r1 = ray_layer(angle, 13.0, t * 1.0 + sin(t * 0.55) * 0.45, 3.2);
	float r2 = ray_layer(angle, 21.0, -t * 0.72 + 1.7, 4.5);
	float r3 = ray_layer(angle, 8.0, t * 0.48 + 3.1, 2.4);

	float rays = (r1 * 0.48 + r2 * 0.30 + r3 * 0.22) * sector_mask * dist_mask * left_fade;

	// 右上角太阳本体周围的柔和暖白光晕（缓慢呼吸）
	float breathe = 0.88 + 0.12 * sin(t * 1.35);
	float bloom = exp(-dist * dist * 2.8) * bloom_intensity * breathe * smoothstep(0.35, 0.85, UV.x);

	// 沿光束向外传播的柔和云影波动
	float cloud_mod = 0.76 + 0.24 * sin(t * 1.15 - dist * 3.0 + angle * 1.5);
	float alpha_rays = rays * ray_intensity * cloud_mod;

	float total_alpha = clamp(alpha_rays + bloom, 0.0, 0.42);
	vec3 mixed_rgb = mix(ray_color.rgb, bloom_color.rgb, clamp(bloom / max(total_alpha, 0.001), 0.0, 1.0));

	COLOR = vec4(mixed_rgb, total_alpha * COLOR.a);
}
