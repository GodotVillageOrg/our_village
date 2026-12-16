shader_type canvas_item;
render_mode unshaded;
uniform vec2 receiver = vec2(-900.0);
uniform float lights_out = 0.0;
uniform float breath = 0.0;
uniform vec2 player = vec2(-900.0,-900.0);
uniform vec2 facing = vec2(0.0,0.0);
varying vec2 at;
void vertex() {
	at=VERTEX;
}
float pool(vec2 p,vec2 center,vec2 extent) {
	return 1.0-smoothstep(0.08,1.0,length((p-center)/extent));
}
void fragment() {
	vec2 p=floor(at*0.5)*2.0;
	float darkness=lights_out;
	float solid=smoothstep(481.0,550.0,p.y)*(1.0-smoothstep(772.0,838.0,p.y));
	solid*=smoothstep(0.0,42.0,p.x)*(1.0-smoothstep(538.0,576.0,p.x));
	float coal=pool(p,vec2(144,631),vec2(159.0,108.0)+vec2(breath*4.7));
	float fire=pool(p,vec2(144,631),vec2(76.0,65.0));
	float stars=pool(p,vec2(106,529),vec2(85.0,60.0));
	float screen=pool(p,vec2(379,544),vec2(65,62));
	float beam=pool(p,vec2(494,519),vec2(72,60));
	float kit=pool(p,vec2(457,696),vec2(94,79));
	float canvas=pool(p,vec2(301,728),vec2(96,81));
	float keep=max(max(fire,coal*0.74),max(stars,screen));
	keep=max(keep,max(0.41*beam,0.5*kit));
	// The upper facets and their thin inlay remain legible with the tent lights out.
	keep=max(keep,0.95*pool(p,receiver-vec2(0.,6.),vec2(83.,58.)));
	keep=max(keep,(1.0-darkness)*canvas);
	// Preserve exposure around the player and let the suit's warm headlamp
	// reveal the texture of the ground immediately ahead.
	vec2 dir=facing;
	vec2 d=p-player;
	float suit=step(0.5,length(dir));
	float head=pool(p,player-vec2(0,36),vec2(59,68));
	float side=abs(dot(d,vec2(-dir.y,dir.x)));
	float progress=dot(d,dir);
	float cone=(1.0-smoothstep(8.0,54.0,side-0.19*progress))*
		smoothstep(-16.0,17.0,progress)*(1.0-smoothstep(32.0,126.0,progress))*suit;
	keep=max(keep,max(head*0.8,cone));
	float cover=(0.17+0.52*darkness)*solid*(1.0-clamp(1.22*keep,0.0,1.0));
	vec3 tint=mix(vec3(0.049,0.073,0.153),vec3(0.016,0.048,0.148),darkness);
	if (cone>0.15) {
		tint=mix(tint,vec3(1.0,0.79,0.37),smoothstep(0.15,0.65,cone));
		cover=max(cover,0.14*cone*solid);
	}
	COLOR=vec4(tint,cover);
}
