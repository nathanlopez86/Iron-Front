shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform float seed_value;
uniform float heat;
uniform bool blood;
uniform float spread = 1.0;
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(41.21,77.17))+seed_value)*15437.48);
}
float noise(vec2 p) {
	vec2 cell=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),f.x),mix(hash(cell+vec2(0.,1.)),hash(cell+1.),f.x),f.y);
}
void fragment(){
	vec2 p=(UV-0.5)*2.0;
	float grain=noise(p*38.0);
	float rough=noise(p*5.)*.26+noise(p*14.)*.13+grain*.06;
	float distance_from_center=length(p);
	float angle=atan(p.y,p.x);
	float ray=noise(vec2(angle*21.,0.));
	float d=distance_from_center-rough;
	if(blood){
		float rim=(.30+.18*ray*ray)*spread;
		vec2 grid=p*12.;
		float spots=length(fract(grid)-.5)-pow(hash(floor(grid)),5.)*.36;
		if(d>rim && (spots>0. || distance_from_center>.93)) discard;
		float edge=smoothstep(rim-.14,rim,d);
		ALBEDO=mix(vec3(.087,.002,.004),vec3(.44,.007,.009),edge*.75+noise(p*6.)*.25);
		ROUGHNESS=.17+.15*grain;
		SPECULAR=.42;
		EMISSION=vec3(.027,.0003,.0004);
	}else{
		if(d>.48+.20*ray*ray) discard;
		float lip=1.-smoothstep(.0,.16,abs(d-.36));
		ALBEDO=vec3(.013,.011,.012)+vec3(.14,.113,.085)*lip*grain;
		float glow=smoothstep(.56,.73,grain)*lip+pow(ray,12.)*lip;
		EMISSION=vec3(1.8,.23,.024)*glow*heat;
		ROUGHNESS=.97;
	}
}
