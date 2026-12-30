shader_type spatial;
render_mode cull_disabled;
uniform sampler2D plant : source_color, filter_linear_mipmap, repeat_disable;
uniform float cutoff=.46;
uniform float breeze=.12;
uniform float grass=0.;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float phase=dot(p.xz,vec2(.4,.73))+TIME*1.3;
	VERTEX.x+=breeze*(sin(phase)+.29*sin(phase*1.53))*(1.-UV.y);
	COLOR.rgb*=mix(.44+grass*.23,1.,1.-UV.y);
}
void fragment(){
	vec4 t=texture(plant,UV);
	ALPHA=t.a;
	if (grass > .5) {
		// Thin out the dense base to break up the edge of a tuft when viewed from above.
		float stems=sin(UV.x*201.+UV.y*9.)*sin(UV.x*152.+UV.y*15.);
		ALPHA*=smoothstep(-.67,.29,stems+(.76-UV.y)*.16);
	}
	ALPHA_SCISSOR_THRESHOLD=cutoff;
	if (!FRONT_FACING) NORMAL=-NORMAL;
	vec3 diffuse=t.rgb*COLOR.rgb;
	ALBEDO=mix(diffuse,vec3(dot(diffuse,vec3(.31,.58,.11))),.19);
	ROUGHNESS=.95;
	SPECULAR=.04;
}
