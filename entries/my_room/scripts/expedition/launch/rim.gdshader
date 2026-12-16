shader_type canvas_item;
render_mode unshaded;
// One world-pixel-pair keyline on the silhouette, never an outline over every face.
uniform float fire = 0.0;
// Hand-placed light clusters in the projected glass. Step the sky through
// blue-green, leaving the bottom third dark for the reflection of the grove.
uniform vec2 glass_center;
uniform vec2 glass_rest;
uniform sampler2D enamel : filter_nearest, repeat_disable;
vec3 glass(vec2 p) {
	float r = length(p);
	float t = length(vec2(p.x + 6.0, p.y + 8.0)*vec2(0.93, 1.13));
	vec3 v = vec3(14,43,57);
	if (t<23.0) v=vec3(20,68,73);
	if (t<19.0) v=vec3(28,92,81);
	if (t<15.5) v=vec3(42,118,92);
	if (t<12.0) v=vec3(56,144,108);
	if (t<9.0) v=vec3(73,167,128);
	if (t<5.0) v=vec3(102,187,151);
	// Curved sky, distant bank and amber return along the lower bevel.
	float ridge=5.0 - 0.022*(p.x+2.0)*(p.x+2.0);
	if (p.y>ridge-1.8) v=vec3(35,99,88);
	if (p.y>ridge) v=vec3(22,69,71);
	if (p.y>ridge+3.0) v=vec3(18,54,62);
	if (p.y>ridge+7.0) v=vec3(16,43,57);
	if (r>14.8 && p.y>7.0 && p.x<3.0) v=vec3(55,63,58);
	if (r>15.5 && r<16.8 && p.y>11.0 && p.x<0.0) v=vec3(111,95,61);
	if (r>16.5 && p.x<2.0 && p.y<0.0) v=vec3(31,93,88);
	if (r>17.6) v=vec3(16,48,57);
	// Light catching the blown glass in two strokes.
	float tip=p.y+0.44*p.x+4.5;
	if (abs(tip)<1.0 && p.x>=-9.0 && p.x<4.0) v=vec3(184,237,192);
	if (abs(tip)<1.35 && p.x>=-7.0 && p.x<1.0) v=vec3(255,248,209);
	if (abs(p.y+0.85*p.x+10.0)<0.8 && p.x>-10.0 && p.x<-4.0) v=vec3(212,255,215);
	if (p.x>4.0 && p.x<6.0 && p.y>-11.0 && p.y<-9.0) v=vec3(246,250,215);
	if (abs(p.x-4.0)+abs(p.y-0.0)<1.5) v=vec3(255,239,181);
	return v/255.0;
}

// Use the model-space pivots but rasterize each narrow stay along its
// dominant axis. The material gate lets the hub occlude the inner ends.
uniform vec2 rods[4];
float stay(vec2 p, vec2 a, vec2 b) {
	vec2 d = b-a;
	bool along_x = abs(d.x)>abs(d.y);
	float major = along_x ? d.x : d.y;
	if (abs(major) < 0.001) return 0.0;
	float t = (along_x ? p.x-a.x : p.y-a.y) / major;
	float delta = along_x ? (p.y-a.y-d.y*t) : (p.x-a.x-d.x*t);
	if (t<0.0 || t>1.0 || abs(delta)>0.5) return 0.0;
	return (t>0.84) ? 0.78 : 1.0;
}

void fragment() {
	vec2 cell=floor(UV/TEXTURE_PIXEL_SIZE)+vec2(0.5);
	vec2 uv=cell*TEXTURE_PIXEL_SIZE;
	vec2 dx=vec2(TEXTURE_PIXEL_SIZE.x,0.0);
	vec2 dy=vec2(0.0,TEXTURE_PIXEL_SIZE.y);
	vec4 c=texture(TEXTURE,uv);
	vec4 east=texture(TEXTURE,uv+dx);
	vec4 south=texture(TEXTURE,uv+dy);
	vec4 west=texture(TEXTURE,uv-dx);
	vec4 north=texture(TEXTURE,uv-dy);
	// Give an isolated end cell to the keyline. A convex corner with no
	// side support would otherwise gain a second, dangling outline pixel.
	float n = east.a + west.a + north.a + south.a;
	if (c.a < 0.45 && n > 0.5 && n < 1.5) {
		float diagonal = texture(TEXTURE,uv+dx+dy).a + texture(TEXTURE,uv+dx-dy).a
			+ texture(TEXTURE,uv-dx+dy).a + texture(TEXTURE,uv-dx-dy).a;
		if (diagonal < 0.5) discard;
	}
	if (c.a > 0.45 && n < 1.5) {
		c = vec4(0.063,0.067,0.125,1.0);
	} else if (c.a < 0.45) {
		float a=max(max(east.a,south.a),max(west.a,north.a));
		vec3 ink=vec3(16,17,32);
		if (max(east.r,south.r)>0.64) ink=vec3(61,36,44);
		else if (max(east.g,south.g)>0.46) ink=vec3(20,45,58);
		c=vec4(ink/255.0,step(0.5,a));
	} else {
		if (c.r<0.02 && c.g>0.38) {
			c.rgb=glass(cell-glass_center);
		} else {
			vec3 luma=vec3(0.27,0.57,0.16);
			float mid=dot(c.rgb,luma);
			float before=dot(max(west.rgb,north.rgb),luma);
			float after=dot(max(east.rgb,south.rgb),luma);
			// Contact at the edge of overlapping parts, and a narrow top highlight.
			if (max(before,after)-mid>0.26 && mid<0.38) c.rgb=vec3(0.105,0.103,0.169);
			if (cell.y>glass_center.y-26.0 && north.a<0.4 && mid>0.36 && east.a>0.5 && west.a>0.5 && cell.y<glass_center.y) c.rgb = mid>0.66 ? vec3(1.0,0.96,0.79) : vec3(0.62,0.68,0.73);
			c.rgb = round(clamp(c.rgb,0.0,1.0)*29.0)/29.0;
		}
		if (cell.y < glass_center.y-26.0 && c.r>0.80 && c.g>0.71 && c.b>0.55) {
			float rib=0.0;
			for (int i=1; i<4; i++) rib=max(rib,stay(cell,rods[0],rods[i]));
			c.rgb=mix(c.rgb,vec3(166.0,113.0,76.0)/255.0,rib);
		}
		vec2 marking = (cell - glass_center + glass_rest) * TEXTURE_PIXEL_SIZE;
		vec4 tint = texture(enamel,marking);
		if(tint.r>0.99 && tint.b>0.99 && tint.g<0.1) tint.rgb = glass(cell-glass_center);
		c.rgb = mix(c.rgb,tint.rgb,tint.a);
		c.rgb += vec3(0.04,0.28,0.40)*fire*smoothstep(0.56,0.84,uv.y);
	}
	COLOR=c;
}
