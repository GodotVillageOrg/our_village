shader_type canvas_item;
render_mode unshaded;
// The footpaths connect the same three openings as the navigation map.
// Sample at two world units so the moss boundary stays crisp as the camera moves.
float hash21(vec2 p) {
	vec3 v=fract(vec3(p.xyx)*vec3(0.1031,0.11369,0.13787));
	v+=dot(v,v.yzx+19.19);
	return fract((v.x+v.y)*v.z);
}
float n2(vec2 p) {
	vec2 u=floor(p), t=fract(p);
	t=t*t*(3.0-2.0*t);
	return mix(mix(hash21(u),hash21(u+vec2(1,0)),t.x),mix(hash21(u+vec2(0,1)),hash21(u+1.0),t.x),t.y);
}
float trail(vec2 p,vec2 a,vec2 b,float wa,float wb) {
	vec2 v=b-a;
	float t=clamp(dot(p-a,v)/dot(v,v),0.0,1.0);
	return length(p-mix(a,b,t))-mix(wa,wb,t);
}
void fragment() {
	vec2 p=floor(UV*vec2(240,120))*2.0+vec2(49,529);
	float clouds=n2(p/49.0);
	float patch=n2(p/vec2(14.5,9.0));
	float small=n2(p/4.5);
	float grit=hash21(p);
	float moss=clouds*0.46+patch*0.31+small*0.17+grit*0.06;
	vec2 q=p+vec2(n2(p/38.0),n2(p/34.0+31.0))*12.0-6.0;
	float path=trail(q,vec2(41,720),vec2(143,704),20.0,22.0);
	path=min(path,trail(q,vec2(143,704),vec2(273,665),21.0,26.0));
	path=min(path,trail(q,vec2(273,665),vec2(338,652),27.0,20.0));
	path=min(path,trail(q,vec2(338,652),vec2(458,673),20.0,17.0));
	path=min(path,trail(q,vec2(458,673),vec2(538,676),17.0,20.0));
	path=min(path,trail(q,vec2(276,664),vec2(268,582),25.0,19.0));
	path=min(path,trail(q,vec2(268,582),vec2(290,518),19.0,21.0));
	path=min(path,trail(q,vec2(256,671),vec2(236,729),17.0,12.0));
	path=min(path,trail(q,vec2(386,662),vec2(402,591),13.0,21.0));
	float ash=length((q-vec2(142,635))*vec2(0.89,1.28))-81.0;
	path=min(path,ash);
	float d=path+(clouds-0.5)*19.0+(patch-0.5)*15.0+(small-0.5)*10.0+(grit-0.5)*5.0;
	// Patches of short grass and dark wet soil at the edge.
	float light=floor(9.0*moss)/8.0;
	vec3 needles=mix(vec3(0.075,0.158,0.197),vec3(0.216,0.415,0.288),light);
	needles=mix(needles,vec3(0.201,0.318,0.240),smoothstep(0.3,0.83,patch)*0.60);
	float trampled=smoothstep(-25.0,-3.0,path);
	vec3 earth=mix(vec3(0.263,0.228,0.237),vec3(0.487,0.344,0.263),light);
	earth-=vec3(0.05,0.033,0.01)*trampled;
	earth=mix(earth,vec3(0.153,0.13,0.166),0.47*(1.0-smoothstep(-65.0,-19.0,ash)));
	vec3 col=mix(earth,needles,smoothstep(-3.0,2.0,d));
	if (d>2.0 && d<5.5) col+=vec3(0.043,0.049,0.009);
	if (d>0.0 && d<2.0) col*=0.72;
	if (d>4.0 && grit>0.95) col+=vec3(0.055,0.055,0.01);
	float warm=1.0-smoothstep(0.0,156.0,length((p-vec2(143,636))*vec2(0.94,1.23)));
	col+=vec3(0.21,0.069,0.0)*warm;
	col+=vec3(0.027,0.047,0.091)*(1.0-smoothstep(0.0,118.0,length(p-vec2(421,567))));
	COLOR=vec4(col,1);
}
