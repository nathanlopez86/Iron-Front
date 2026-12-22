shader_type spatial;
uniform vec4 finish : source_color;
uniform sampler2D wear : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D relief : hint_normal, filter_linear_mipmap, repeat_enable;
varying vec3 local_pos;
varying vec3 facing;
void vertex(){
	local_pos=VERTEX;
	facing=NORMAL;
}
void fragment(){
	vec3 axis=pow(abs(facing),vec3(6.0));
	axis/=max(dot(axis,vec3(1.0)),0.001);
	vec3 p=local_pos*0.32;
	vec3 sample_color=texture(wear,p.xy).rgb*axis.z+texture(wear,p.xz).rgb*axis.y+texture(wear,p.zy).rgb*axis.x;
	float dirt=dot(sample_color,vec3(0.33));
	float rim=1.0-max(max(abs(facing.x),abs(facing.y)),abs(facing.z));
	ALBEDO=finish.rgb*(0.48+dirt*1.36)+vec3(0.22,0.18,0.13)*rim;
	METALLIC=0.46;
	ROUGHNESS=clamp(0.58-dirt*0.52,0.28,0.72);
	NORMAL_MAP=texture(relief,p.xy+p.z*vec2(0.57,0.37)).rgb;
	NORMAL_MAP_DEPTH=0.29;
}
