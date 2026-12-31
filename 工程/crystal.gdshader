shader_type spatial;
varying vec3 point;
void vertex(){point=VERTEX;}
void fragment(){
 float facet=.5+.5*sin(floor(atan(point.z,point.x)*1.27324)*13.37);
 float edge=pow(1.-abs(dot(NORMAL,VIEW)),2.);
 float core=1.-smoothstep(.02,.33,abs(point.x+point.z*.37));
 vec3 hue=mix(vec3(.004,.017,.062),vec3(.042,.254,.37),facet*.64+edge*.35);
 float vein=pow(max(0.,cos(point.x*53.+sin(point.z*14.)*3.+point.y*24.)),21.);
 hue*=.64+.48*facet+.23*vein;
 ALBEDO=hue;
 EMISSION=hue*(.18+core*.67)+vec3(.08,.23,.39)*edge;
 METALLIC=.28;
 ROUGHNESS=.16;
}
