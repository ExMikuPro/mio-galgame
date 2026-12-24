shader_type canvas_item;

uniform vec4 color_start : source_color = vec4(0.231, 0.510, 0.965, 1.0); // #3B82F6 天空蓝
uniform vec4 color_end : source_color = vec4(0.851, 0.467, 0.024, 1.0);   // #D97706 星芒金
uniform vec4 shimmer_color : source_color = vec4(1.0, 0.985, 0.92, 1.0);  // 柔白暖金高光
uniform float sweep_speed : hint_range(0.1, 2.0) = 0.42;
uniform float sweep_width : hint_range(0.05, 0.4) = 0.14;

void fragment() {
	float x = UV.x;
	// 天空蓝 -> 星芒金 -> 右侧透明渐隐
	vec3 base_rgb = mix(color_start.rgb, color_end.rgb, smoothstep(0.05, 0.62, x));
	float base_a = smoothstep(1.0, 0.66, x);

	// 周期性从左向右滑过的流光高光带
	float t = fract(TIME * sweep_speed);
	float center = mix(-0.30, 1.25, t);
	float dist = abs(x - center);
	float sheen = exp(-pow(dist / sweep_width, 2.0) * 2.6);

	// 轻微的流动波纹光泽
	float wave = 0.07 * sin(x * 10.0 - TIME * 2.4);
	vec3 final_rgb = mix(base_rgb, shimmer_color.rgb, clamp(sheen * 0.90 + max(wave, 0.0), 0.0, 1.0));
	float final_a = clamp(base_a * (0.94 + sheen * 0.06), 0.0, 1.0);

	COLOR = vec4(final_rgb, final_a * COLOR.a);
}
