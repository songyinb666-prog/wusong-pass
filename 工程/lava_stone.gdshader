shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D cells : repeat_enable, filter_linear_mipmap;
uniform sampler2D albedo_map:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D normal_map:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D arm_map:repeat_enable,filter_linear_mipmap;
uniform bool mapped;
uniform bool road;
uniform float clock;
uniform vec4 tint:source_color;
varying vec3 pos;
varying float weather;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 weather=.78+.38*fract(sin(dot(MODEL_MATRIX[3].xz,vec2(15.5,97.8)))*3465.);
}
void fragment(){
 vec2 q=pos.xz+pos.y*vec2(.44,.84);
 vec3 N=abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
 vec2 uv=pos.xz;
 if(N.x>N.y && N.x>N.z)uv=pos.zy;
 else if(N.z>N.y)uv=pos.xy;
 uv*=.42;
 if(road)uv=vec2(UV.x*.61,UV.y*.41);
 vec3 arm=texture(arm_map,uv).rgb;
 vec3 n=texture(normal_map,uv).rgb*2.-1.;
 float stone=dot(texture(albedo_map,uv).rgb,vec3(.24,.65,.11));
 float broad=texture(grain,q*.054).r;
 float chip=texture(grain,q*.69).r;
 float dust=texture(grain,q*2.3).r;
 float split=texture(cells,q*.124+chip*.005).r;
 float pore=smoothstep(.006,.042,split);
 vec3 base=tint.rgb*(.16+4.15*stone)*(.54+.48*chip+.41*broad)*(.46+.51*dust+.32*pore)*weather;
 float pulse=.88+.11*sin(clock*2.+pos.x+4.*chip)+.09*sin(clock*1.7+pos.z*2.);
 float glow=smoothstep(.15,.91,-pos.y+.14*chip)*pulse;
 if(road){
  float edge=abs(UV.x-.5)*2.;
  base*=1.21-.41*smoothstep(.55,.99,edge);
  base+=vec3(.13,.084,.036)*(1.-smoothstep(.008,.037,abs(edge-.86)))*smoothstep(.14,.68,chip);
 }
 ALBEDO=base;
 EMISSION=vec3(.49,.065,.009)*glow*(.64+chip)+vec3(.47,.043,.003)*(1.-pore)*glow;
 ROUGHNESS=clamp(arm.g*.85+.12,.42,.96);
 SPECULAR=.43;
 AO=arm.r;
 vec3 a=cross(dFdy(VERTEX),NORMAL), b=cross(NORMAL,dFdx(VERTEX));
 vec3 T=a*dFdx(uv).x+b*dFdy(uv).x;
 vec3 B=a*dFdx(uv).y+b*dFdy(uv).y;
 float inv=inversesqrt(max(1e-13,max(dot(T,T),dot(B,B))));
 NORMAL=normalize(NORMAL+(T*n.x-B*n.y)*inv*1.16);
}
