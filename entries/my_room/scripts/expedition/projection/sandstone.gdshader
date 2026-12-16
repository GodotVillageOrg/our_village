shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
// In the local model space the UV channels store height weight and finish.
uniform vec2 pivot;
uniform vec2 slot;
uniform vec2 turns;
uniform vec2 shift_xz;
uniform vec3 travel;
uniform float tilt;
uniform float brightness;
uniform bool present;
varying vec3 p;
varying vec3 original;

vec2 rotate_point(vec2 v,float a){
	float c=cos(a),s=sin(a);
	return mat2(vec2(c,-s),vec2(s,c))*v;
}

void vertex(){
	original=VERTEX;
	if(UV.y>=3.5) {
		vec2 yz=VERTEX.yz-vec2(50.0,slot.y);
		VERTEX.yz=vec2(50.0,slot.y)+rotate_point(yz,tilt);
	}
	// The base and head carry separate rotations, blended at each section.
	vec2 base=rotate_point(VERTEX.xz-pivot,turns.x);
	vec2 cap=rotate_point(VERTEX.xz-pivot,turns.y);
	VERTEX.xz=pivot+mix(base,cap,UV.x)+shift_xz;
	if (UV.y>=3.5) VERTEX+=travel;
	p=VERTEX;
}
float fleck(vec3 pt){
	vec3 v=fract(pt*vec3(0.1031,0.11369,0.13787));
	v+=dot(v,v.yzx+19.19);
	return fract((v.x+v.y)*v.z);
}
void fragment(){
	if (UV.y>3.5 && !present) discard;
	vec3 n=normalize(cross(dFdx(p),dFdy(p)));
	if(dot(n,vec3(0.,0.4226,0.9063))<0.) n=-n;
	float diffuse=clamp(dot(n,normalize(vec3(-.49,.81,.28))),0.,1.);
	float tone=0.47+floor(diffuse*6.0+.5)*.093;
	float grain=(fleck(floor(original*.86))-.5)*.054+(fleck(floor(original*.36))-.5)*.043;
	vec3 ink=vec3(.736,.635,.478)*(tone+grain);
	if (UV.y>0.5) ink=vec3(.58,.365,.166)*(tone+grain*1.32);
	if (UV.y>1.5) ink=mix(vec3(.72,.70,1.0),vec3(.94,.92,1.0),brightness);
	if (UV.y>2.5) ink=vec3(.625,.429,.204)+vec3(grain);
	if (UV.y>3.5) ink=mix(vec3(.39,.24,.13),vec3(.73,.60,.42),max(0.,n.y))*(max(tone,.85)+grain);
	if (UV.y>4.5) ink=vec3(.51,.58,1.)+vec3(.26*brightness);
	if (UV.y>5.5) ink=vec3(1.,.62,.21)+vec3(0.,.20,.12)*brightness;
	ALBEDO=OUTPUT_IS_SRGB ? ink : pow(max(ink,vec3(.001)),vec3(2.2));
}
