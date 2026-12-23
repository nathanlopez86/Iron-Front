shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D cloud;
uniform vec4 shade : source_color;
uniform float opacity;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
	MODELVIEW_MATRIX[0].xyz*=length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX[1].xyz*=length(MODEL_MATRIX[1].xyz);
}
void fragment(){
	vec4 tex=texture(cloud,UV);
	ALBEDO=shade.rgb*(0.43+tex.r);
	ALPHA=tex.r*tex.a*opacity;
}
