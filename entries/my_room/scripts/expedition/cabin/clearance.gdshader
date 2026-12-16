shader_type canvas_item;
render_mode unshaded;
// Only reveal the part of the field rack that is actually in front of
// a visitor's boots. All textures, including the empty yoke, share the cut.
uniform vec2 visitor = vec2(-999.0,-999.0);
varying vec2 surface;
void vertex() {
	surface=(MODEL_MATRIX*vec4(VERTEX,0.0,1.0)).xy;
}
void fragment() {
	vec2 p=surface-visitor;
	float foot=(1.0-smoothstep(17.0,30.0,abs(p.x)))*(1.0-smoothstep(-1.0,6.0,p.y));
	COLOR.a*=mix(1.0,0.04,foot);
}
