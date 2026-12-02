shader_type canvas_item;

// PAMANA: Tropical Foliage, Crop & Cloth Wind-Sway Shader
uniform float wind_speed : hint_range(0.2, 6.0) = 1.65;
uniform float wind_strength_px : hint_range(0.0, 4.0) = 1.4;
uniform float phase_offset = 0.0;
uniform float root_anchor_uv_y : hint_range(0.5, 1.0) = 0.86;
uniform float vertical_breath_px : hint_range(0.0, 1.5) = 0.25;

void vertex() {
	float height_weight = clamp((root_anchor_uv_y - UV.y) / root_anchor_uv_y, 0.0, 1.0);
	float w2 = height_weight * height_weight;
	float primary = sin(TIME * wind_speed + phase_offset + VERTEX.x * 0.035);
	float gust = 0.35 * sin(TIME * (wind_speed * 0.48) + phase_offset * 1.73);
	VERTEX.x += round((primary + gust) * wind_strength_px * w2);
	VERTEX.y += round(cos(TIME * (wind_speed * 0.85) + phase_offset * 1.3) * vertical_breath_px * w2);
}
