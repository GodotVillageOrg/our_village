shader_type canvas_item;
render_mode unshaded;

// Outline the orthographic stone render directly. Only the ship has an
// enamel atlas, cockpit glass and antenna markings.
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.45) {
		vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
		vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
		float edge = max(max(texture(TEXTURE, UV + dx).a, texture(TEXTURE, UV - dx).a),
				max(texture(TEXTURE, UV + dy).a, texture(TEXTURE, UV - dy).a));
		c = vec4(0.067, 0.078, 0.14, step(0.5, edge));
	} else {
		c.rgb = floor(clamp(c.rgb, 0.0, 1.0) * 29.0 + 0.5) / 29.0;
	}
	COLOR = c;
}
