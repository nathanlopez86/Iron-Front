shader_type spatial;
render_mode cull_disabled, unshaded;
uniform float sunlight = 1.;
uniform float electricity = 1.;
varying vec3 at;
void vertex() {
    at=(MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
    float t=fract((at.y-3.15)*.25);
    float top=clamp(t+.29*VIEW.y,0.,1.);
    vec3 pane=mix(vec3(.052,.081,.105),vec3(.34,.429,.534),smoothstep(.08,.93,top));
    float angle=sin((at.x+at.z)*9.+VIEW.x*1.2+VIEW.z*1.3);
    float irregular=.96+.04*cos(60.*at.y+angle*1.5)+.03*sin(147.*at.y+angle*3.);
    vec3 amber=mix(vec3(.89,.53,.21),vec3(1.,.925,.69),smoothstep(.08,.72,t));
    float pattern=.945+.055*cos(19.*(at.x+at.z));
    vec3 result=irregular*mix(amber*pattern*(.34+.66*electricity),pane,sunlight);
    if(!OUTPUT_IS_SRGB)result=pow(result,vec3(2.2));
    ALBEDO=result;
}
