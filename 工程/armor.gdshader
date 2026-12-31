shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 at;
void vertex(){at=VERTEX;}
void fragment(){
 vec2 q=at.xy+vec2(.37,.71)*at.z;
 float gouge=texture(grain,q*1.61).r;
 float streak=texture(grain,q*vec2(.48,5.37)).r;
 float dirt=smoothstep(.33,.75,texture(grain,q*.58).r*.73+.27*gouge);
 float nick=smoothstep(.59,.86,streak)*smoothstep(.42,.71,gouge);
 float metal=step(.6,COLOR.a);
 vec3 base=COLOR.rgb;
 base=mix(base,base*vec3(.62,.57,.49),metal);
 base=mix(base,vec3(.071,.042,.028),metal*dirt*.57);
 base+=(.123*nick)*metal;
 ALBEDO=base*(.57+.51*gouge+.31*streak);
 ROUGHNESS=mix(.86,.395+.31*dirt+.12*gouge,metal);
 METALLIC=metal*(.79-.32*dirt);
 vec3 s=cross(dFdy(VERTEX),NORMAL),t=cross(NORMAL,dFdx(VERTEX));
 float det=dot(dFdx(VERTEX),s);
 float h=(.7*gouge+.28*streak)*.00043;
 NORMAL=normalize(NORMAL-sign(det)*(dFdx(h)*s+dFdy(h)*t)/max(abs(det),.00000001));
}
