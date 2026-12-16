shader_type canvas_item;
render_mode unshaded;

uniform vec2 pixels = vec2(137.0);
uniform bool borrowed = false;

// Resolve the large source paintings to the same two-world-pixel clusters as
// the room sprites. Sample both sides of a cluster to avoid glitter in motion.
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	vec2 p = (floor(UV*pixels)+0.5) / pixels;
	vec2 d = vec2(0.18)/pixels;
	vec4 art = texture(TEXTURE,p)*2.0;
	art += texture(TEXTURE,p+d) + texture(TEXTURE,p-d);
	art += texture(TEXTURE,p+vec2(d.x,-d.y)) + texture(TEXTURE,p+vec2(-d.x,d.y));
	art /= 6.0;
	float l = dot(art.rgb,vec3(0.22,0.68,0.1));
	art.rgb = mix(art.rgb,vec3(l),0.09) * vec3(.87,.84,.83) + vec3(.052,.046,.082);
	art.a = step(0.45,art.a);
	if (borrowed && p.y<0.316 && p.x<0.47) {
		art.a = 0.0;
	}
	COLOR = art * tint;
}
