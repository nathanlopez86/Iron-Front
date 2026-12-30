shader_type spatial;
render_mode cull_disabled;
uniform sampler2D ripples : filter_linear_mipmap, repeat_enable;
uniform sampler2D sky : source_color, filter_linear_mipmap, repeat_disable;
uniform float day = 1.;
varying vec3 world_pos;
void vertex(){
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=world_pos.xz;
	vec2 wave=texture(ripples,p*vec2(.013,.09)+vec2(TIME*.003,TIME*.026)).rg;
	wave+=texture(ripples,p*vec2(-.022,.15)+vec2(TIME*.005,-TIME*.019)).bg-.8;
	vec3 v=mat3(INV_VIEW_MATRIX)*VIEW;
	float f=pow(max(0.,1.-abs(v.y)),3.);
	vec3 r=reflect(-v,normalize(vec3(wave.x*.13,1.,wave.y*.13)));
	vec2 skyuv=vec2(.5+atan(r.x,-r.z)/6.28,.92-max(0.,r.y)*1.5)+wave*vec2(.055,.28);
	vec3 reflection=texture(sky,skyuv).rgb;
	vec3 dark=vec3(.029,.13,.135)*(1.+wave.x);
	ALBEDO=dark;
	EMISSION=reflection*(.04+.8*f)*mix(.09,.68,day);
	ROUGHNESS=.24;
	METALLIC=.56;
	NORMAL=mat3(VIEW_MATRIX)*normalize(vec3(wave.x*.15,1.,wave.y*.2));
}
