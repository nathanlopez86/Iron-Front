shader_type spatial;
render_mode cull_disabled;
uniform sampler2D base : source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D grain : hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec3 dye;
uniform float relief;
void fragment(){
	vec3 nrm=texture(grain,UV).xyz;
	NORMAL_MAP=nrm;
	NORMAL_MAP_DEPTH=relief;
	vec3 raw=texture(base,UV).rgb * dye * COLOR.rgb;
	if(!FRONT_FACING) NORMAL=-NORMAL;
	if (OUTPUT_IS_SRGB) ALBEDO=raw;
	else ALBEDO=pow(raw,vec3(2.2));
	ROUGHNESS=.87;
	SPECULAR=.18;
}
