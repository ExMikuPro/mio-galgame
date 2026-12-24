shader_type canvas_item;

// 模拟右上角斜射下来的晴空动态日光与丁达尔光束
uniform vec2 sun_origin = vec2(0.96, -0.06);
uniform vec4 ray_color : source_color = vec4(1.0, 0.985, 0.93, 1.0);
uniform vec4 bloom_color : source_color = vec4(1.0, 0.965, 0.86, 1.0);
uniform float ray_intensity : hint_range(0.0, 0.6) = 0.30;
uniform float bloom_intensity : hint_range(0.0, 0.5) = 0.16;
uniform float drift_speed : hint_range(0.05, 1.5) = 0.28;

// 单层柔化光束
float ray_layer(float angle, float freq, float phase, float sharpness) {
	float s = 0.5 + 0.5 * sin(angle * freq + phase);
	return pow(clamp(s, 0.0, 1.0), sharpness);
}

void fragment() {
	// 修正为近似 16:10 视觉比例，让斜射角度更自然
	vec2 aspect_uv = vec2(UV.x * 1.6, UV.y);
	vec2 aspect_origin = vec2(sun_origin.x * 1.6, sun_origin.y);
	vec2 dir = aspect_uv - aspect_origin;

	float dist = length(dir);
	float angle = atan(dir.y, dir.x);

	float t = TIME * drift_speed;

	// 仅在左下扇区（约 105° ~ 170°）产生斜射光束
	float sector_mask = smoothstep(3.05, 2.55, angle) * smoothstep(1.65, 2.15, angle);

	// 随距离平滑衰减，保证左侧标题/菜单区域保持干净可读
	float dist_mask = smoothstep(1.55, 0.10, dist);
	float left_fade = smoothstep(0.22, 0.68, UV.x);

	// 叠加三组不同频率与漂移速度的光束，模拟云层移动带来的明暗呼吸
	float r1 = ray_layer(angle, 13.0, t * 0.65 + sin(t * 0.35) * 0.4, 3.2);
	float r2 = ray_layer(angle, 21.0, -t * 0.45 + 1.7, 4.5);
	float r3 = ray_layer(angle, 8.0, t * 0.28 + 3.1, 2.4);

	float rays = (r1 * 0.48 + r2 * 0.30 + r3 * 0.22) * sector_mask * dist_mask * left_fade;

	// 右上角太阳本体周围的柔和暖白光晕（微弱呼吸）
	float breathe = 0.90 + 0.10 * sin(t * 1.4);
	float bloom = exp(-dist * dist * 2.8) * bloom_intensity * breathe * smoothstep(0.35, 0.85, UV.x);

	// 微弱缓慢的云影波动
	float cloud_mod = 0.82 + 0.18 * sin(t * 0.9 + dist * 2.5);
	float alpha_rays = rays * ray_intensity * cloud_mod;

	float total_alpha = clamp(alpha_rays + bloom, 0.0, 0.42);
	vec3 mixed_rgb = mix(ray_color.rgb, bloom_color.rgb, clamp(bloom / max(total_alpha, 0.001), 0.0, 1.0));

	COLOR = vec4(mixed_rgb, total_alpha * COLOR.a);
}
