shader_type canvas_item;
render_mode unshaded;

// One rotating hemisphere per visible planet, lit from the actual star.
// The ridges, eddies and fractures live on the sphere, independent of the lens.
uniform int body = 0;
uniform float r_px = 96.0;
uniform vec3 sun = vec3(-0.6,-0.4,0.7);
uniform float tick = 0.0;
uniform float spin = 0.0;
uniform float seed = 2.0;

float hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031,0.1030,0.0973));
	p3 += dot(p3,p3.yzx + 33.33);
	return fract((p3.x+p3.y)*p3.z);
}
float terrain(vec2 p) {
	vec2 a = floor(p), f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),
		mix(hash(a+vec2(0,1)),hash(a+vec2(1)),f.x),f.y);
}
float clouds(vec2 p) {
	mat2 t = mat2(vec2(1.72,1.21),vec2(-1.21,1.72));
	float a = terrain(p)*0.52;
	p = t*p+vec2(16.0);
	a += 0.28*terrain(p);
	p = t*p+vec2(29.0);
	a += 0.14*terrain(p);
	return a+0.06*terrain(t*p);
}
vec2 turn(vec2 p, float a) {
	float c = cos(a), s = sin(a);
	return vec2(c*p.x-s*p.y,c*p.y+s*p.x);
}
vec2 vortex(vec2 p, vec2 center, float amount, float radius) {
	vec2 off = p-center;
	return center+turn(off,amount*pow(max(0.0,1.0-length(off)/radius),2.0));
}
// First and second nearest cell distances give independent shorelines and seams.
vec3 faults(vec2 p) {
	vec2 a = floor(p);
	float best = 8.0, next = 8.0, stone = 0.0;
	for (int j=-1;j<=1;j++) {
		for (int i=-1;i<=1;i++) {
			vec2 cell = a+vec2(float(i),float(j));
			float h = hash(cell);
			vec2 edge = cell+vec2(0.14)+0.72*vec2(h,hash(cell+22.0))-p;
			float d = dot(edge,edge);
			if (d<best) {
				next = best;
				best = d;
				stone = h;
			} else {
				next = min(next,d);
			}
		}
	}
	return vec3(sqrt(next)-sqrt(best),stone,sqrt(best));
}
vec3 banding(vec3 c) {
	return floor(c*22.0+0.5)/22.0;
}

void fragment() {
	vec2 p = (floor((UV-0.5)*r_px*3.0)+0.5)/r_px;
	float r = length(p);
	float z = sqrt(max(0.0,1.0-r*r));
	vec3 n = vec3(p,z);
	float phase = spin;
	vec2 map = vec2(p.x*cos(phase)+z*sin(phase),p.y);
	float back = z*cos(phase)-p.x*sin(phase);
	vec2 land = map*3.5 + vec2(0.47,-0.54)*back + seed;
	vec2 air = p*3.5 + vec2(0.7,0.29)*z + vec2(tick*0.077,seed);
	float landmass = clouds(land*1.65);
	float albedo = clamp(dot(n,sun)*0.68+0.42,0.0,1.0);
	float side = 0.45+0.55*albedo;
	float phase_light = floor(albedo*6.0+0.35)/6.0;
	vec3 shadow = vec3(0.047,0.061,0.155);
	vec3 base = vec3(0.24,0.52,0.76);
	vec3 rim = vec3(0.42,0.81,1.0);
	vec3 light = vec3(0.0);
	float opacity = 1.0;
	float glow = 0.0;
	if (body==0) {
		rim = vec3(1.0,0.42,0.09);
		float flares = clouds(p*6.0+vec2(tick*0.07,z));
		float rings = sin(30.0*r+9.5*flares-0.55*tick);
		base = mix(vec3(1.0,0.46,0.09),vec3(1.0,0.98,0.71),0.45+0.44*z+flares*0.24+rings*0.12);
		glow = exp(-max(0.0,r-1.0)*5.0)*(0.6+0.4*flares);
		phase_light = 1.0;
	} else if (body==6) {
		// Dark jade ocean turns under luminous spiral storm fronts.
		rim = vec3(0.58,1.0,0.9);
		vec2 flow = turn(p,0.19);
		flow = vortex(flow,vec2(-0.30+0.09*sin(tick*0.2),0.18),7.4,0.68);
		flow = vortex(flow,vec2(0.44,-0.31),-8.5,0.50);
		flow = vortex(flow,vec2(-0.45,-0.49),5.2,0.33);
		float curl = clouds(flow*4.0+z*0.7+vec2(tick*0.06,0.0));
		curl += 0.18*(clouds(air*1.6)-0.5);
		float storm = 0.5+0.25*sin(flow.y*21.0+curl*9.2+flow.x*4.5)+0.55*(curl-0.5);
		base = mix(vec3(0.025,0.28,0.34),vec3(0.11,0.74,0.64),smoothstep(0.1,0.66,storm));
		base = mix(base,vec3(1.0,0.94,0.72),smoothstep(0.63,1.0,storm));
		float thunder = pow(max(0.0,sin(tick*2.35)),38.0);
		float bolt = abs(flow.x+flow.y*0.28-0.23+0.19*(terrain(flow*27.0)-0.5));
		light += vec3(0.6,1.0,0.91)*thunder*(1.0-smoothstep(0.007,0.018,bolt))*(1.0-smoothstep(0.1,0.35,abs(flow.y-0.14)));
	} else if (body==5) {
		// Obsidian plates breaking away from a violet crust around a dark core.
		rim = vec3(0.59,0.6,1.0);
		float grit = terrain(land*6.0);
		vec3 plates = faults(land*1.08+(landmass-0.5)*0.43);
		float seam = plates.x-0.045*grit;
		base = mix(vec3(0.27,0.24,0.45),vec3(0.66,0.62,0.85),plates.y*0.6+landmass*0.55);
		if (seam<0.118) { base *= 0.6; }
		if (seam<0.085) { base = vec3(0.14,0.115,0.22); }
		if (seam<0.032) { light += vec3(0.24,0.28,0.6)*grit; }
		if (plates.y>0.92) { base = mix(base,vec3(0.89,0.82,0.68),0.55); }
		vec2 off = p-vec2(-0.17+0.065*cos(tick*0.21),0.07);
		float hole = length(off);
		if (hole<0.36+(grit-0.45)*0.14 || (hole<0.57 && plates.y<0.23)) {
			float lens = abs(hole-0.196);
			base = vec3(0.022,0.023,0.061);
			light += vec3(0.42,0.62,1.0)*(0.16+0.19*grit)*smoothstep(0.195,0.32,hole);
			light += vec3(0.8,0.91,1.0)*exp(-65.0*lens);
			light += vec3(0.47,0.47,1.0)*exp(-14.0*lens)*step(0.196,hole);
			if (hole<0.178) { base *= 0.4; light *= 0.0; }
		}
	} else if (body==3) {
		float sea = clouds(land*1.55);
		base = mix(vec3(0.05,0.31,0.43),vec3(0.09,0.54,0.67),sea*1.8);
		if (sea>0.48) { base = vec3(0.80,0.70,0.39); }
		if (sea>0.505) { base = mix(vec3(0.07,0.37,0.25),vec3(0.62,0.74,0.36),smoothstep(0.505,0.72,sea)); }
		if (sea>0.64) { base = mix(vec3(0.48,0.39,0.35),vec3(1.0,0.94,0.79),smoothstep(0.64,0.74,sea)); }
		base = mix(base,vec3(0.93,0.95,0.88),smoothstep(0.55,0.71,clouds(air*vec2(0.95,2.1)))*0.77);
	} else if (body==1 || body==2 || body==9) {
		rim = vec3(1.0,0.61,0.29);
		float dust = clouds(land*vec2(0.8,3.1));
		vec3 split = faults(land*0.77+0.77*dust);
		base = mix(vec3(0.53,0.16,0.12),vec3(1.0,0.7,0.31),smoothstep(0.26,0.81,dust));
		if (body==2) {
			base = mix(base,vec3(0.97,0.82,0.55),0.35+0.32*sin(31.0*landmass));
		} else if (body==1) {
			if (split.x<0.13 || landmass<0.32) { base *= 0.48; }
			if (split.x<0.045) { base = vec3(0.16,0.08,0.15); }
		} else {
			base *= 0.53;
			light = vec3(1.0,0.39,0.076)*(1.0-smoothstep(0.04,0.25,split.x))*(dust+0.3);
		}
	} else if (body==7) {
		float ice = clouds(land*1.3);
		vec3 veins = faults(land*0.7+ice*0.83);
		base = mix(vec3(0.17,0.4,0.50),vec3(0.89,0.99,0.91),ice);
		if (veins.x<0.31) { base = vec3(0.16,0.16,0.20); }
		if (veins.x<0.22 && r>0.77+0.16*ice) { opacity = 0.02; }
		if (r<0.43 && veins.x<0.22) { light = vec3(0.35,0.52,0.66)*ice; }
		if (veins.x<0.105) { base = vec3(0.055,0.099,0.126); }
		if (veins.z<0.14) { light = vec3(0.75,0.95,0.9)*exp(-veins.z*10.0); }
	} else {
		rim = vec3(0.83,0.87,1.0);
		base = mix(vec3(0.4,0.37,0.45),vec3(0.93,0.84,0.72),landmass);
		vec3 pits = faults(land*1.6);
		if (pits.z<pits.y*0.36) { base *= 1.3; }
		if (pits.z<pits.y*0.265) { base *= 0.53; }
	}
	vec3 result = mix(shadow+base*0.16,base,phase_light)+light;
	result += rim*pow(1.0-z,2.5)*0.7*side;
	if (r>1.0) {
		float rim_width = (body==6 || body==3) ? 0.105 : 0.032;
		opacity = (glow+0.68*exp(-3.0*(r-1.0)/rim_width)*side)*(1.0-smoothstep(1.0,1.48,r));
		result = rim;
	}
	COLOR = vec4(banding(result),clamp(opacity,0.0,1.0));
}
