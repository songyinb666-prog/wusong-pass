shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float clock;
uniform bool smoke;
varying float phase;
void vertex(){
 phase=MODEL_MATRIX[3].x*.5+MODEL_MATRIX[3].z;
 float h=1.-UV.y;
 float t=clock*(smoke?.48:4.)+phase;
 VERTEX.x+=h*h*(.21*sin(t+2.7*h)+.14*sin(2.16*t)+.13);
 VERTEX.z+=h*h*.17*cos(t+5.3*h);
}
void fragment(){
 float h=1.-UV.y;
 float t=clock*(smoke?.054:.35);
 vec2 q=vec2(UV.x,UV.y+t+phase);
 float f=texture(grain,q*vec2(.23,.14)).r;
 float n=texture(grain,q*.58).r;
 float w=clamp(1.03-h+.76*(f-.5)+.42*(n-.5),0.,1.);
 if(smoke){
  ALBEDO=mix(vec3(.035,.023,.036),vec3(.19,.14,.15),f);
  ALPHA=.39*w*smoothstep(0.,.36,h)*(1.-smoothstep(.6,1.,h));
 }else{
  ALBEDO=mix(vec3(2.5,.077,.003),vec3(6.4,2.6,.31),w*w);
  ALPHA=smoothstep(.25,.51,w)*(1.-smoothstep(.82,1.,h));
 }
}
