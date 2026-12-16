shader_type canvas_item;
render_mode unshaded;
// Brief darkening around the peripheral field as the projection resolves.
// The centre, player and HUD stay readable. No screen copy or distortion.
uniform float weight = 0.0;
uniform vec2 center = vec2(0.5);
void fragment(){
	vec2 diff = UV-center;
	diff.x *= 1.26;
	float f = length(diff);
	float shade = smoothstep(.16,.84,f);
	COLOR = vec4(0.013,0.018,0.045,weight*shade*.69);
}
