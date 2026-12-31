shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float clock;
uniform vec3 rocks[9];
void vertex(){
 VERTEX.y+=.013*sin(UV2.x*5.-clock*6.+UV.x*2.)+.007*sin(UV.x*13.+UV2.x*7.-clock*8.);
}
void fragment(){
 float x=UV.x;
 float edge=abs(x);
 float d=UV2.x;
 float z=UV.y;
 float t=clock;
 float swirl=texture(grain,vec2(x*.48,d*.18-t*.23)).r-.5;
 float w=x+.115*swirl+.024*sin(d*3.-t*4.+x*6.);
 vec2 a=vec2(w,d-t*1.26+.32*x*x);
 vec2 b=vec2(w,d-t*.91+.37*x*x);
 float flow=texture(grain,a*vec2(1.17,.15)).r;
 float ripple=texture(grain,b*vec2(1.8,.86)+flow*.13).r;
 float fine=texture(grain,a*vec2(3.2,1.71)+ripple*.11).r;
 float shallow=smoothstep(.31,1.04,edge+swirl*.21);
 float foam=smoothstep(.69,.97,edge+swirl*.24)*.92;
 float wake=0.;
 for(int i=0;i<9;i++){
  vec2 q=vec2((x-rocks[i].x)*UV2.y,z-rocks[i].y);
  float r=rocks[i].z;
  float ring=length(q)-r;
  foam+=1.-smoothstep(.012,.16,abs(ring+swirl*.1));
  float trail=abs(abs(q.x+.15*swirl)-r*.79-q.y*.195);
  wake+=smoothstep(-.08,.12,q.y)*(1.-smoothstep(.04,1.48,q.y))*(1.-smoothstep(.008,.155,trail));
 }
 float glint=smoothstep(.57,.77,ripple*.59+fine*.41+swirl*.17);
 float streak=smoothstep(.555,.78,flow+.22*(fine-.5));
 vec3 base=mix(vec3(.027,.195,.216),vec3(.18,.54,.46),shallow);
 base+=vec3(.022,.13,.151)*(flow-.39)*1.6;
 base+=vec3(.17,.31,.34)*streak+vec3(.43,.53,.53)*glint;
 float bubbles=smoothstep(.35,.75,.26*flow+.47*ripple+.27*fine);
 float thread=texture(grain,vec2(w*2.3,(d-t*1.34)*.28)).r;
 float crest=smoothstep(.62,.8,thread+.23*(flow-.5));
 vec2 cells=vec2(w*14.,(d-t*1.34)*2.);
 vec2 cell=floor(cells);
 vec2 seed=fract(sin(vec2(dot(cell,vec2(27.31,42.71)),dot(cell,vec2(3.3,47.2))))*1437.44);
 vec2 dotpos=fract(cells)-(.23+seed*.54);
 float fleck=(1.-smoothstep(.035,.2,length(dotpos*vec2(1.,1.48))))*smoothstep(.38,.63,flow);
 float white=fleck*.81+.54*crest+clamp((foam+wake*.91)*bubbles*1.57,0.,.97);
 ALBEDO=mix(base,vec3(.81,.96,.91),min(white,1.));
 EMISSION=vec3(.002,.017,.022)+vec3(.81,.79,.69)*glint+.125*white;
 ALBEDO*=vec3(.38,.41,.42);
 NORMAL=normalize(NORMAL+vec3((flow-.5)*.46,(ripple-.5)*.56,(fine-.5)*.37));
 ROUGHNESS=.24;
 SPECULAR=.62;
}
