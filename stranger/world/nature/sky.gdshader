shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D vista : source_color, filter_linear_mipmap, repeat_disable;
uniform float day = 1.;
varying vec3 sightline;
void vertex(){
	sightline = (MODEL_MATRIX * vec4(VERTEX,0.)).xyz;
	POSITION=PROJECTION_MATRIX * vec4(mat3(VIEW_MATRIX) * sightline,1.);
}
void fragment(){
	vec3 v=normalize(sightline);
	float yaw = atan(v.x,-v.z);
	// Reverse at east and west so there are no joins across the horizon.
	float u=mix(1.,-1.,step(0.,yaw))*(abs(abs(yaw)-1.5708)-1.5708)/3.1416+.5;
	float elevation=asin(clamp(v.y,-1.,1.));
	vec2 uv=vec2(u, .822-elevation*1.37);
	uv.y+=.17*smoothstep(1.6,2.7,abs(yaw));
	vec3 col=texture(vista,uv).rgb;
	col=mix(col,vec3(.079,.24,.47),smoothstep(.35,.81,elevation));
	float facing=max(dot(v,normalize(vec3(.46,.231,-1.))),0.);
	col+=vec3(.7,.31,.084)*(pow(facing,50.)+.6*pow(facing,450.));
	col+=vec3(2.,1.45,.85)*smoothstep(.99990,.99995,facing);
	vec3 night=col*vec3(.072,.113,.18);
	float star=fract(sin(dot(floor(v*380.),vec3(4.033,17.521,103.5)))*34934.99);
	night+=.44*step(.999,star)*smoothstep(.24,.46,v.y);
	ALBEDO=mix(night,col,day);
}
