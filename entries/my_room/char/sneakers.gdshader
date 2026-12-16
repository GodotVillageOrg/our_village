shader_type canvas_item;

// Tailor the original shorts to the shorter jacket. The toe caps are
// attached to the two alternating steps in console_art.gd.
uniform vec4 seam : source_color = vec4(0.095, 0.12, 0.21, 1.0);
uniform vec4 denim : source_color = vec4(0.22, 0.31, 0.49, 1.0);
uniform vec4 cuff : source_color = vec4(0.34, 0.55, 0.74, 1.0);
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 cell = mod(px, vec2(48.0, 96.0));
	float row = floor(px.y / 96.0);
	if (row < 3.0) {
		float column = floor(px.x / 48.0);
		float facing = row == 0.0 ? column : floor(column / 6.0);
		bool profile = mod(facing, 2.0) == 0.0;
		float x = abs(cell.x - 23.5);
		float width = profile ? 10.0 : 13.0;
		if (cell.y < 81.0 || cell.y > 87.0 || x >= width) {
			discard;
		}
		vec4 source = texture(TEXTURE, UV);
		vec4 dye = cell.y == 86.0 ? cuff : denim;
		if (x >= width - 1.5 || cell.y == 87.0 || (!profile && x < 1.5 && cell.y >= 84.0)) {
			dye = seam;
		}
		COLOR = vec4(dye.rgb, source.a) * tint;
	}
}
