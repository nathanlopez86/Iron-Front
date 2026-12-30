shader_type spatial;
render_mode unshaded, depth_draw_never;
void fragment(){
	float r = length(UV - .5);
	ALBEDO=vec3(.044,.026,.018);
	ALPHA=.59*(1.0-smoothstep(.10,.50,r));
}
