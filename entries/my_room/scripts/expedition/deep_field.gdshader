shader_type canvas_item;
render_mode unshaded;
uniform vec2 field = vec2(576,324);
uniform vec3 ahead = vec3(0,1,0);
uniform vec3 right = vec3(1,0,0);
uniform vec3 down = vec3(0,0,-1);
uniform float travel = 0.0;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx)*vec3(0.1031,0.1030,0.0973));
	p3 += dot(p3,p3.yzx+33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float dust(vec2 p) {
	vec2 a = floor(p), f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),
		mix(hash(a+vec2(0,1)),hash(a+vec2(1)),f.x),f.y);
}
void fragment() {
	vec2 pix = floor((UV-0.5)*field)+vec2(0,23);
	vec3 ray = normalize(ahead*263.0+right*pix.x+down*pix.y);
	vec3 arm = normalize(vec3(0.24,-0.52,0.89));
	vec2 cell = vec2(ray.x+ray.z*0.58,ray.y+ray.z*0.9);
	float fog = 0.50*dust(cell*7.0)+0.29*dust(cell*17.0)+0.16*dust(cell*42.0)+0.05*dust(cell*131.0);
	float space = abs(dot(ray,arm)+0.22*(fog-0.5));
	float cloud = smoothstep(0.15,0.73,fog)*(1.0-smoothstep(0.0,0.53,space));
	vec3 blue = vec3(0.038,0.16,0.30);
	vec3 rose = vec3(0.36,0.15,0.38);
	vec3 rgb = mix(vec3(0.017,0.037,0.084),vec3(0.038,0.059,0.13),fog);
	rgb += mix(blue,rose,dust(cell*3.5))*cloud;
	rgb += vec3(0.113,0.22,0.25)*cloud*cloud;
	rgb += vec3(0.03,0.14,0.15)*travel*smoothstep(112.0,377.0,length(pix));
	float grain = (hash(floor(pix))-0.5)*0.016;
	COLOR = vec4(floor((rgb+grain)*64.0)/64.0,1.0);
}
