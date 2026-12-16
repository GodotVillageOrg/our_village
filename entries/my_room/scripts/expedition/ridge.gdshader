shader_type canvas_item;
render_mode unshaded;

// A soft night-time silhouette, so a distant landscape can meet the house's star field.
void fragment() {
	vec2 uv = (floor(UV * 148.0) + 0.5) / 148.0;
	vec4 ink = texture(TEXTURE, uv);
	float side = smoothstep(0.0, 0.11, uv.x + 0.011*sin(uv.y*51.0));
	float sky = smoothstep(0.0, 0.135, uv.y + 0.016*sin(uv.x*16.0));
	float near = smoothstep(0.0,0.075,1.0-uv.y);
	COLOR = vec4(ink.rgb, side * sky * near * smoothstep(0.0, 0.09, 1.0-uv.x));
}
