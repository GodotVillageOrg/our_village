shader_type canvas_item;

// Both choices use the village's single Label. Tint its glyphs by row.
uniform float split_y;
uniform bool second_selected;
uniform vec4 active_ink : source_color;
uniform vec4 quiet_ink : source_color;
varying float line_y;

void vertex() {
	line_y = VERTEX.y;
}

void fragment() {
	bool selected = (line_y >= split_y) == second_selected;
	COLOR *= selected ? active_ink : quiet_ink;
}
