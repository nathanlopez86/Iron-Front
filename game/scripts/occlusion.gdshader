shader_type spatial;
render_mode unshaded,depth_draw_never,cull_disabled;
void fragment(){
	float d=length((UV-.5)*2.);
	ALBEDO=vec3(.008,.005,.004);
	ALPHA=.74*(1.-smoothstep(.05,1.,d));
}
