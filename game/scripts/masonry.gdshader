shader_type spatial;
uniform sampler2D rock:source_color,filter_linear_mipmap,repeat_enable;
uniform sampler2D grit:source_color,filter_linear_mipmap,repeat_enable;
varying vec3 p;
varying vec3 n;
void vertex(){
	p=VERTEX;
	n=NORMAL;
}
vec3 project_rock(sampler2D tex, vec3 v,vec3 w){
	return texture(tex,v.yz).rgb*w.x+texture(tex,v.zx).rgb*w.y+texture(tex,v.xy).rgb*w.z;
}
void fragment(){
	vec3 w=pow(abs(n),vec3(5.));
	w/=max(.001,w.x+w.y+w.z);
	vec3 stone=project_rock(rock,p*.55,w);
	vec3 dust=project_rock(grit,p*1.3,w);
	float rim=1.-max(w.x,max(w.y,w.z));
	ALBEDO=(stone*.57+dust*.48+.045*rim)*vec3(.32,.36,.41)*(.5+.62*smoothstep(.0,.9,p.y));
	ROUGHNESS=.87;
}
