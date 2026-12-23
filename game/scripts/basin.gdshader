shader_type spatial;
uniform sampler2D aerial:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D grit:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D bumps:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
void fragment(){
	vec3 soil=texture(aerial,UV).rgb;
	vec2 detail=UV*vec2(9.,5.6);
	float grain=texture(grit,detail).r;
	float wet=smoothstep(.045,.18,soil.b)*smoothstep(-.04,.01,soil.b-soil.r);
	float fade=1.-.54*smoothstep(.35,.55,length((UV-.5)*vec2(.9,.8)));
	ALBEDO=soil*vec3(.88,.93,1.0)*fade*(.82+grain*1.25);
	ROUGHNESS=mix(.91,.28,wet);
	SPECULAR=.22+.24*wet;
	NORMAL_MAP=texture(bumps,detail).rgb;
	NORMAL_MAP_DEPTH=.50-.36*wet;
}
