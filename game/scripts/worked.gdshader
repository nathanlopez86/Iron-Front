shader_type spatial;
uniform vec4 tint:source_color;
uniform float metal;
uniform float rough;
uniform sampler2D grain:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D pores:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
void vertex(){
	p=VERTEX;
	n=NORMAL;
}
void fragment(){
	vec3 axis=abs(n);
	axis*=axis;
	axis*=axis;
	axis/=max(.001,axis.x+axis.y+axis.z);
	vec3 q=p*.78;
	vec3 sand=texture(pores,q.yz).rgb*axis.x+texture(pores,q.xz).rgb*axis.y+texture(pores,q.xy).rgb*axis.z;
	float dust=dot(sand,vec3(.333));
	float abrasion=texture(grain,p.xy*.55+p.z*vec2(.23,.66)).r;
	float patina=mix(dust,abrasion,metal);
	float rim=pow(1.-max(0.,dot(VIEW,NORMAL)),3.);
	ALBEDO=tint.rgb*clamp(.44+patina*.98+dust*.38,.48,1.14)+vec3(.038,.028,.021)*rim;
	METALLIC=metal;
	ROUGHNESS=clamp(rough+.22-.32*patina,.28,.76);
}
