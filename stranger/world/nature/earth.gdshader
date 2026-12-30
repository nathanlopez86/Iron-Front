shader_type spatial;
uniform sampler2D soil : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D meadow : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
void fragment() {
	vec2 xz=UV;
	vec3 turf=texture(meadow,xz*.22).rgb;
	vec3 dirt=texture(soil,xz*.34).rgb;
	float path=smoothstep(.05,.91,COLOR.r+.3*(dirt.r-.28)+.18*sin(UV.y*4.2+cos(UV.x*3.)));
	vec3 coarse=texture(rock,xz*.10).rgb;
	vec3 soil_color=mix(turf*vec3(.94,1.01,.79),dirt*vec3(.95,.98,1.00),path);
	vec3 base=mix(soil_color,coarse*vec3(1.,.97,.95),COLOR.b);
	ALBEDO=base*mix(.74,1.14,COLOR.g)*mix(.79,1.12,coarse.r);
	ROUGHNESS=.96;
	SPECULAR=.12;
}
