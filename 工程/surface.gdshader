shader_type spatial;
render_mode cull_disabled;
uniform vec4 tint : source_color;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D albedo_map:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D normal_map:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D arm_map:repeat_enable,filter_linear_mipmap;
uniform bool mapped;
uniform bool timber;
uniform bool rock;
uniform bool masonry;
uniform bool slate;
uniform bool road;
uniform bool meadow;
uniform sampler2D cells : repeat_enable,filter_linear_mipmap;
uniform bool metal;
varying vec3 pos;
varying vec3 local_pos;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 local_pos=VERTEX;
}
void fragment(){
 vec2 uv=pos.xz+pos.y*vec2(.47,.82);
 if(timber) uv=local_pos.xz*vec2(1.,.12)+local_pos.y*vec2(.17,.01);
 float broad=texture(grain,uv*.031).r;
 float fine=texture(grain,uv*.73).r;
 float grit=texture(grain,uv*2.7).r;
 float shade=.98+(broad-.5)*.32+(fine-.5)*.32+(grit-.5)*.16;
 vec3 col=tint.rgb;
 float relief=.21;
 if(timber){
  float ring=sin(uv.x*135.+fine*5.+broad*17.);
  shade*=.93+.12*ring+.05*sin(uv.x*367.+fine*12.);
  shade*=1.-.29*smoothstep(.425,.5,abs(local_pos.x));
 }
 if(rock){
  float fissure=texture(cells,uv*.115+.006*fine).r;
  shade*=.81+.21*smoothstep(.002,.045,fissure)+.32*(fine-.5);
  float moss=smoothstep(.43,.72,fine*.58+broad*.42+.19*local_pos.y);
  col=mix(col,vec3(.262,.317,.151),moss*.79);
  relief=.49;
 }
 if(masonry){
  vec3 rim=smoothstep(vec3(.37),vec3(.49),abs(local_pos));
  float seam=rim.x*rim.y+rim.y*rim.z+rim.z*rim.x;
  shade*=1.-.32*seam+.19*smoothstep(.25,.47,local_pos.y);
  col=mix(col,vec3(.26,.295,.16),.33*smoothstep(.49,.69,broad)*smoothstep(.07,.42,-local_pos.y));
  relief=.43;
 }
 if(slate){
  shade*=.82+.32*smoothstep(-.32,.41,local_pos.z);
  shade*=1.-.29*smoothstep(.405,.5,abs(local_pos.x));
  shade+=.19*smoothstep(.452,.5,local_pos.z);
  relief=.31;
 }
 if(road){
  vec2 q=pos.xz*vec2(.079,.109)+.0017*vec2(fine,grit);
  float stone=texture(cells,q).r;
  float lip=smoothstep(.008,.063,stone);
  float wear=smoothstep(.31,.63,broad);
  shade*=mix(.56+.44*lip+.087*stone,1.,wear*.82);
  col=mix(vec3(.528,.431,.332),vec3(.69,.562,.421),.15+.76*broad);
  shade+=.23*grit-.105;
  relief=.39;
 }
 if(meadow){
  col=mix(col*.84,vec3(.351,.413,.204),smoothstep(.29,.78,broad+.16*(fine-.5)));
  shade+=.29*(grit-.5);
 }
 if(metal){
  shade*=.83+.26*grit+.18*(fine-.5);
  col=mix(col,vec3(.052,.094,.071),smoothstep(.585,.764,fine)*.41);
 }
 ALBEDO=col*shade;
 ROUGHNESS=metal?.27+.27*grit:.79+.15*fine;
 METALLIC=metal?.57:0.;
 if(mapped){
  vec2 tc=uv*.29;
  if(road||meadow) tc=pos.xz*(road?.31:.149);
  if(timber) tc=local_pos.xz*vec2(.096,.84)+local_pos.y*vec2(.019,.75)+floor(pos.x*0.+.5);
  if(masonry||rock)tc=uv*(rock?.56:.78);
  vec3 albedo=texture(albedo_map,tc).rgb;
  vec3 arm=texture(arm_map,tc).rgb;
  vec3 n=texture(normal_map,tc).rgb*2.-1.;
  vec3 dp1=dFdx(VERTEX),dp2=dFdy(VERTEX);
  vec2 duv1=dFdx(tc),duv2=dFdy(tc);
  vec3 a=cross(dp2,NORMAL),b=cross(NORMAL,dp1);
  vec3 T=a*duv1.x+b*duv2.x;
  vec3 B=a*duv1.y+b*duv2.y;
  float inv=inversesqrt(max(1e-13,max(dot(T,T),dot(B,B))));
  NORMAL=normalize(NORMAL+(T*n.x-B*n.y)*inv*(road?1.37:1.05));
  ROUGHNESS=clamp(arm.g,.29,.96);
  AO=arm.r;
  if(road) ALBEDO=albedo*vec3(1.12,1.15,1.14)*mix(.88,1.1,shade);
  else if(meadow) ALBEDO=mix(albedo*vec3(.86,1.,.92),col,.26)*shade;
  else if(timber) ALBEDO=albedo*vec3(1.21,1.03,.89)*shade;
  else ALBEDO=mix(col*shade,albedo*(rock?.66:.96),rock?.79:.55);
 }else{
  NORMAL=normalize(NORMAL+vec3(fine-.5,grit-.5,broad-.5)*relief);
 }
}
