shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D panorama:filter_linear_mipmap;
void fragment(){
	vec2 uv=vec2(.69,.49)+(UV-.5)*vec2(.31,.59);
	vec3 light=textureLod(panorama,uv,1.2).rgb;
	ALBEDO=light/(.18+light)*vec3(.24,.31,.39)+vec3(.018,.022,.03);
}
