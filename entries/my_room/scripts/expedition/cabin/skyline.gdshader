shader_type canvas_item;
render_mode unshaded;
// A sky layer over the *distant* rooms and a matching continuation behind
// the pines. Their common projection rests in house coordinates.
uniform float amount = 0.0;
uniform float phase = 0.0;
uniform bool inside = false;
uniform float clear = 0.0;
varying vec2 world;

void vertex() {
	world = VERTEX;
}

float rnd(vec2 p) {
	vec3 r=fract(vec3(p.xyx)*vec3(0.1031,0.11369,0.13787));
	r+=dot(r,r.yzx+19.19);
	return fract((r.x+r.y)*r.z);
}

float haze(vec2 p) {
	vec2 k=floor(p), t=fract(p);
	t=t*t*(3.0-2.0*t);
	return mix(mix(rnd(k),rnd(k+vec2(1,0)),t.x),mix(rnd(k+vec2(0,1)),rnd(k+1.0),t.x),t.y);
}

vec3 dust(vec2 p,float spacing,vec3 ink) {
	vec2 k=floor(p/spacing);
	float star=rnd(k);
	vec2 point=floor((k+vec2(rnd(k+21.47),rnd(k-5.0)))*spacing/2.0)*2.0;
	vec2 d=abs(p-point);
	float glint=(0.64+0.36*sin(star*191.0+phase*(1.0+star)));
	float intensity=step(length(d),1.0)*glint;
	if (star>0.91 && min(d.x,d.y)<0.5) {
		intensity+=step(length(d),2.7)*glint*0.7;
	}
	return ink*intensity*(0.34+star*0.66);
}

void fragment() {
	if (amount<=0.0) { discard; }
	vec2 p = floor(world*0.5)*2.0;
	// Fade the distant room to a night silhouette before the sky lights up.
	// The wooden hallway and the star field never compete at half exposure.
	float fade=smoothstep(0.0,0.55,amount);
	if (!inside && p.x>=576.0 && p.y>=432.0) {
		// Leave an uninterrupted way to the eastern hall.
		fade *= 1.0-smoothstep(986.0,1174.0,p.x);
	}
	float altitude=clamp((p.y-340.0)*0.0055,0.0,1.0);
	vec3 ink=mix(vec3(0.023,0.042,0.117),vec3(0.095,0.159,0.306),altitude);
	vec2 uv=p/vec2(79.0,53.0);
	float vapour=haze(uv)*0.48+haze(uv*2.1)*0.33+haze(uv*5.6)*0.14+haze(uv*14.7)*0.05;
	float band=abs(p.y-461.0+0.19*p.x+(vapour-0.5)*108.0);
	float arms=(1.0-smoothstep(0.0,86.0,band))*pow(vapour,1.9);
	ink+=mix(vec3(0.12,0.35,0.44),vec3(0.36,0.17,0.46),haze(uv*1.1))*arms;
	float veil=abs(p.y-469.0-0.053*p.x+18.0*sin(p.x*0.029));
	ink+=vec3(0.018,0.18,0.13)*(1.0-smoothstep(0.0,42.0,veil))*vapour;
	ink+=dust(p,21.0,vec3(0.67,0.89,1.0))+dust(p+62.0,35.0,vec3(1.0,0.83,0.58));
	ink+=vec3(0.27,0.41,0.61)*step(0.974,rnd(p))*arms;
	vec2 v=(p-vec2(448.0,438.0))/42.0;
	float d=length(v);
	ink+=vec3(0.20,0.14,0.44)*exp(-3.4*max(0.0,d-1.0));
	if (d<=1.0) {
		float z=sqrt(max(0.0,1.0-d*d));
		vec3 n=vec3(v,z);
		float day=clamp(dot(n,vec3(-0.68,-0.71,0.39)),0.0,1.0);
		vec2 plate=(v+vec2(-0.26,0.22)*z)*3.4;
		float ridges=abs(haze(plate)-0.47);
		float gap=min(ridges,abs(haze(plate*1.34+3.07)-0.52));
		vec3 surface=mix(vec3(0.17,0.17,0.32),vec3(0.69,0.59,0.84),floor(day*5.0+0.32)*0.2);
		surface+=vec3(0.21,0.23,0.35)*floor(haze(plate*1.81)*3.7)*0.22;
		if(gap<0.056)surface*=0.47;
		if(gap<0.016)surface+=vec3(0.10,0.19,0.41);
		float eye=length(v-vec2(0.14,-0.04));
		surface=mix(vec3(0.008,0.018,0.092),surface,smoothstep(0.19,0.55,eye));
		surface+=vec3(0.40,0.68,1.0)*exp(-30.0*abs(eye-0.21));
		if(eye<0.18)surface=vec3(0.021,0.014,0.051);
		ink=surface+vec3(0.36,0.49,0.82)*pow(1.0-z,3.0);
	}
	// A small volcanic moon on a slow oblique orbit.
	float a=phase*0.046-0.85;
	vec2 moon=vec2(448.0,438.0)+vec2(95.0*cos(a),54.0*sin(a));
	vec2 m=(p-moon)/10.5;
	float r=length(m);
	ink+=vec3(0.60,0.20,0.06)*exp(-1.35*max(0.0,r-1.0));
	if (r<=1.0) {
		ink=mix(vec3(0.53,0.13,0.04),vec3(1.0,0.67,0.19),smoothstep(-0.28,0.4,haze(m*2.8)-0.5-0.48*m.y));
		if(abs(haze(m*2.0)-0.5)<0.08)ink=vec3(1.0,0.8,0.4);
	}
	// Night drops away below the cliff.
	ink+=vec3(0.11,0.05,0.20)*clear*arms;
	ink=mix(vec3(0.0588,0.0863,0.149),ink,smoothstep(0.0,54.0,p.x)*(1.0-smoothstep(516.0,803.0,p.y)));
	vec3 scene=mix(vec3(0.040,0.069,0.125),ink,smoothstep(0.39,0.96,amount));
	// A sparse dither softens the last bands of haze below the east span.
	vec3 stepped=floor(scene*48.0+0.5)/48.0;
	float low=smoothstep(594.0,744.0,p.y);
	vec3 dusk=scene+vec3((rnd(p)-0.5)*0.0055);
	COLOR=vec4(mix(stepped,dusk,low),fade);
}
