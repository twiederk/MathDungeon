shader_type canvas_item;

uniform float target_hue = 0.0;
uniform float target_saturation = 0.75;

void fragment() {
	vec4 pixel = COLOR;
	float highest = max(pixel.r, max(pixel.g, pixel.b));
	float lowest = min(pixel.r, min(pixel.g, pixel.b));
	float chroma = highest - lowest;
	if (chroma > 0.001 && pixel.b > pixel.r && pixel.b > pixel.g) {
		vec3 shifted = clamp(abs(mod(target_hue * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
		float recolored_chroma = highest * target_saturation;
		pixel.rgb = (highest - recolored_chroma) + recolored_chroma * shifted;
	}
	COLOR = pixel;
}