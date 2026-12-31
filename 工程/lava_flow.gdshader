shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform float clock;
uniform bool cascade;
varying vec3 world;

// The same lava runs down cliff faces and pools between the viaducts.
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(!cascade){
  float wave=textureLod(grain,world.xz*.053-vec2(.002,.004)*clock,1.).r;
  VERTEX.y+=.12*(wave-.5)+.021*sin(world.x*2.+world.z*2.3-clock*.83);
 }
}
float fb(vec2 p){return texture(grain,p).r-.5;}
void fragment(){
 vec2 p=world.xz;
 float t=clock;
 if(cascade){
  p=vec2(world.x+world.z*.21,-world.y*.31);
  t*=5.2;
 }
 vec2 current=vec2(.018,.062);
 if(cascade)current=vec2(0.,.12);
 float swell=fb(p*.029-current*t*.027);
 vec2 q=p-current*t;
 q+=vec2(.28*fb(p*.045-current*t*.036),swell*.42);
 q+=vec2(.065*fb(q*.31),.064*fb(q*.23+.73));
 q+=.017*fb(q*1.3);
 float vein=texture(cells,q*vec2(.071,.046)).r;
 float micro=texture(cells,q*.235).r;
 float coarse=fb(q*.125+fb(p*.056)*.016);
 float crust=fb(q*.64);
 float grains=fb(q*2.5);
 float heat=.321+swell*.83+coarse*.63+crust*.28+grains*.1-.53*vein;
 heat+=.33*(1.-smoothstep(.006,.09,vein))+.064*(1.-smoothstep(.016,.09,micro));
 heat+=.03*sin(clock*1.66+coarse*13.+p.x);
 if(cascade)heat=.47+coarse*.43+crust*.19+grains*.16+.78*fb(vec2(world.x*.34,world.y*.015+t*.003));
 float molt=smoothstep(.12,.52,heat);
 float blaze=smoothstep(.49,.86,heat);
 vec3 fire=vec3(.31,.008,.001)*smoothstep(.02,.29,heat)+vec3(1.54,.086,.001)*molt*molt+vec3(2.5,1.37,.156)*blaze*blaze;
 ALBEDO=vec3(.047,.038,.043)*(.96+crust*.82+grains*.68)*(1.-molt*.76);
 EMISSION=fire*(cascade?.57:.9);
 ROUGHNESS=.89-.59*molt;
 NORMAL=normalize(NORMAL+vec3(crust,grains,coarse)*.62);
}
