shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grit : repeat_enable,filter_linear_mipmap;
instance uniform float strike=0.0;
instance uniform float ash=0.0;
instance uniform vec3 hit_hue=vec3(1.,.39,.09);
varying vec3 local;
varying vec3 axis;
void vertex(){
 local=VERTEX;
 axis=abs(NORMAL);
}
void fragment(){
 // Object space keeps the grain attached to the articulating pieces.
 vec3 weights=axis*axis;
 weights/=max(dot(weights,vec3(1.)),.0001);
 float patina=dot(weights,vec3(texture(grit,local.zy*.54).r,texture(grit,local.xz*.54).r,texture(grit,local.xy*.54).r));
 vec2 q=local.xy+local.z*vec2(.67,-.38);
 float pits=texture(grit,q*2.93).r;
 float scratch=texture(grit,q*vec2(.37,7.5)).r;
 float streak=texture(grit,q*vec2(5.72,.75)).r;
 float iron=step(.72,COLOR.a);
 float fire=1.-step(.02,COLOR.a);
 float hair=step(.06,COLOR.a)*(1.-step(.16,COLOR.a));
 float bone=step(.35,COLOR.a)*(1.-iron);
 float dust=clamp(.061+patina*.62+.26*pits,.02,.98);
 if(dust<ash) discard;
 float burn=step(.001,ash)*(1.-smoothstep(.0,.073,dust-ash));
 float rust=smoothstep(.48,.74,patina*.83+pits*.17);
 float nick=smoothstep(.67,.94,scratch)*smoothstep(.39,.62,pits);
 vec3 base=COLOR.rgb;
 base*=.334+.94*patina+.263*pits;
 base=mix(base,base*vec3(.674,.488,.331),bone*rust);
 base=mix(base,vec3(.109,.051,.029),iron*rust*.61);
 base+=iron*nick*vec3(.148,.129,.107);
 base*=1.+hair*(streak-.5)*1.16;
 ALBEDO=base;
 ROUGHNESS=mix(.87-.154*bone,.48+.25*pits+.178*rust-.109*nick,iron);
 METALLIC=iron*(.68-.314*rust);
 SPECULAR=.33;
 // Derivative-based bump stays stable as camera and joints rotate.
 vec3 n=normalize(NORMAL);
 vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX);
 vec3 s=cross(dy,n),t=cross(n,dx);
 float det=dot(dx,s);
 float grain=(pits+patina*.65+mix(scratch,streak,hair)*.45)*.00049;
 vec3 bump=sign(det)*(dFdx(grain)*s+dFdy(grain)*t);
 NORMAL=normalize(n-bump/max(abs(det),.00000001));
 float rim=1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.);
 EMISSION=fire*COLOR.rgb*1.52+hit_hue*strike*(.092+.798*rim*rim)+burn*vec3(1.57,.284,.038);
}
