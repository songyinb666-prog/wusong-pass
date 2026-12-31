shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap;
uniform sampler2D cells:repeat_enable,filter_linear_mipmap;
uniform sampler2D albedo_map:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D normal_map:hint_normal,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D arm_map:repeat_enable,filter_linear_mipmap;
uniform bool mapped = false;
uniform int layer = 0;
varying vec3 ws;
varying vec3 local;
varying vec3 wn;
void vertex() {
 local=VERTEX;
 ws=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment() {
 vec2 q=ws.xz+vec2(.63,.82)*ws.y;
 float n=texture(grain,q*.058).r;
 float f=texture(grain,q*.44).r;
 float d=texture(grain,q*3.78).r;
 vec3 snow=mix(vec3(.39,.48,.57),vec3(.74,.81,.86),smoothstep(.2,.81,n*.67+f*.33))*(.87+.23*d);
 vec3 tint=snow;
 float rough=.76;
 float cover=1.;
 float bump=.19;
 if (dot(NORMAL,VIEW)<0.) { NORMAL=-NORMAL; }
 if (layer==1) {
  // Icy cobbles worn through the snow by two lines of cart wheels.
  float offset=abs(UV.x-.5);
  float track=1.-smoothstep(.02,.072,abs(offset-.209)+.043*(f-.5));
  cover=smoothstep(.325,.505,offset+.195*(f-.5)+.15*(n-.5)+.11*(d-.5));
  cover=max(cover,smoothstep(.46,.499,offset));
  cover+=smoothstep(.48,.8,n+.52*(f-.5))*(1.-.93*track)*.20*(1.-cover);
  tint=mix(vec3(.115,.132,.146),vec3(.052,.065,.083),track);
  rough=mix(.56-.24*track,.78,cover);
 }
 if (layer==2 || layer==3) {
  // Dry needles retain dark recesses below snow laden boughs.
  float up=layer==2?abs(wn.y):normalize(local).y;
  float lip=layer==2?.49-.29*local.y:.255;
  float depth=layer==2?.49+.53*local.y:1.;
  cover=smoothstep(lip-.13,lip+.18,up*.62+.8*(f-.52)+.34*(d-.5)+.36*(n-.5));
  tint=layer==2?vec3(.011,.048,.064)*(.48+local.y):vec3(.173,.219,.269);
  snow*=depth;
  bump=.36;
 }
 if (layer==4) {
  // Individual blocks, recessed joints and rime built up on stone ledges.
  vec3 rim=smoothstep(vec3(.39),vec3(.495),abs(local));
  float joint=clamp(rim.x*rim.y+rim.y*rim.z+rim.x*rim.z,0.,1.);
  tint=mix(vec3(.105,.128,.166),vec3(.275,.329,.356),n)*(.95-.47*joint);
  cover=smoothstep(.36,.81,wn.y+f-.48+.32*(d-.5));
 }
 if (mapped) {
  vec2 tc=q*(layer==1?.34:.51);
  vec3 base=texture(albedo_map,tc).rgb;
  vec3 arm=texture(arm_map,tc).rgb;
  vec2 mn=texture(normal_map,tc).rg*2.-1.;
  vec3 a=cross(dFdy(VERTEX),NORMAL), b=cross(NORMAL,dFdx(VERTEX));
  vec2 u=dFdx(tc),v=dFdy(tc);
  vec3 t=a*u.x+b*v.x, bit=a*u.y+b*v.y;
  float inv=inversesqrt(max(.000000000001,max(dot(t,t),dot(bit,bit))));
  NORMAL=normalize(NORMAL+(mn.x*t-mn.y*bit)*inv*mix(1.27,.26,cover));
  rough=clamp(rough+(.53-arm.g)*-.28*(1.-cover),.18,.96);
  AO=mix(arm.r,1.,cover*.79);
  tint*=clamp(.32+dot(base,vec3(1.53)),.37,1.56);
 }
 if (layer==5 || layer==6) {
  // Warped fractures at different apparent depths within the ice.
  vec2 warp=q+vec2(n-.5,f-.5)*vec2(.29,.085);
  float v=texture(cells,warp*.049).r;
  float micro=texture(cells,warp*.174+.003*f).r;
  float vein=(1.-smoothstep(.002,.043,v))*(.16+.51*n);
  float dust=(1.-smoothstep(.001,.034,micro))*.185;
  float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
  float edge=layer==5?abs(UV.x):max(0.,local.y+.45);
  float mist=smoothstep(.38,1.14,edge+.43*(n-.5)+.27*(f-.5));
  tint=mix(vec3(.012,.086,.153),vec3(.082,.435,.547),n*.83+edge*.35);
  tint=mix(tint,vec3(.52,.91,1.),vein+dust+rim*.38+mist*.41);
  EMISSION=vec3(.045,.46,.72)*(.095+.11*n+.32*vein+.17*rim);
  cover=smoothstep(.71,1.13,edge+.33*(f-.5)+.48*(n-.5)+.12*(d-.5));
  bump=.076;
  rough=mix(.126,.52,cover+.16*d);
  SPECULAR=.75;
 }
 NORMAL=normalize(NORMAL+vec3(f-.5,d-.5,n-.5)*bump);
 ALBEDO=mix(tint,snow,cover);
 ROUGHNESS=rough;
}

