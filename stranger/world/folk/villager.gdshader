shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 start;
uniform vec2 extent;
uniform float sunlight=1.0;
uniform float phase;
uniform bool mirror=false;
uniform float dye=0.0;

void vertex() {
	// Cylindrical billboarding keeps the soles on the ground when approached.
	vec3 up=vec3(0.,1.,0.);
	vec3 forward=normalize(vec3(MAIN_CAM_INV_VIEW_MATRIX[2].x,0.,MAIN_CAM_INV_VIEW_MATRIX[2].z));
	vec3 side=normalize(cross(up,forward));
	MODELVIEW_MATRIX=VIEW_MATRIX * mat4(vec4(side,0.),vec4(up,0.),vec4(forward,0.),MODEL_MATRIX[3]);
	float lean = sin(TIME*.92 + phase)*.006;
	VERTEX.xy=mat2(vec2(cos(lean),sin(lean)),vec2(-sin(lean),cos(lean))) * VERTEX.xy;
}
void fragment(){
	vec2 uv = UV;
	if(mirror){ uv.x=1.-uv.x; }
	vec4 texel=texture(atlas,start+extent*uv);
	vec3 tint=mix(vec3(.29,.37,.56),vec3(1.0,.99,.96),sunlight);
	tint*=1.-smoothstep(.89,1.,uv.y)*.24;
	tint*=1.+smoothstep(.20,.34,uv.y)*dye*vec3(-.74,.31,.96);
	ALBEDO=texel.rgb*tint;
	ALPHA=texel.a;
	ALPHA_SCISSOR_THRESHOLD=.42;
}
