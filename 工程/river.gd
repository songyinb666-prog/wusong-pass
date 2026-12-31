extends Node3D
var water=ShaderMaterial.new()
const obstacles=[Vector3(-.33,-5.7,.29),Vector3(.45,-3.1,.21),Vector3(-.49,-1.8,.25),Vector3(.31,.38,.27),Vector3(-.25,.95,.14),Vector3(0,2.54,.15),Vector3(0,4.66,.15),Vector3(.46,6.4,.31),Vector3(-.35,7.9,.21)]
func channel(z):
 var d=z-3.6
 var a=smoothstep(.95,2.8,abs(d))
 var x=-4.+a*(1.22*sin(d*.85)+.28*sin(d*1.58))
 if z>4.: x=-4.-a*(1.45*sin(d*.83)+.28*sin(d*1.44))
 x+=.61*exp(-pow((z-.8)/1.45,2))*(1.-smoothstep(.8,2.48,z))
 return x
func width(z):
 return 1.37+.2*sin(z*1.44)+.085*sin(z*3.11)+.05*sin(z*6.9)
func bank_distance(p):
 return abs(p.x-channel(p.z))-width(p.z)
func river_mesh(noise,soil):
 water.shader=preload("res://current.gdshader")
 water.set_shader_parameter("grain",noise)
 water.set_shader_parameter("rocks",PackedVector3Array(obstacles))
 for section in [-1,0,1]:
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  var cols=24 if section==0 else 3
  var distance=0.
  for i in 401:
   var z=i*.08-16.
   var c=channel(z)
   var r=width(z)
   distance+=Vector2(.08,c-channel(z-.08)).length()/r
   for j in cols+1:
    var u=2.*j/cols-1.
    var x=c+r*u
    var y=-.185
    if section:
     x=c+section*(r+[-.085,.08,.29,26.][j])
     y=[-.35,-.135,-.05,-.05][j]
    st.set_uv(Vector2(u,z))
    st.set_uv2(Vector2(distance,r))
    st.set_normal(Vector3.UP)
    st.add_vertex(Vector3(x,y,z))
    if j and i:
     var k=i*(cols+1)+j
     var tri=[k-cols-2,k-cols-1,k,k-cols-2,k,k-1]
     if section<0: tri.reverse()
     for index in tri: st.add_index(index)
  var n=MeshInstance3D.new()
  n.mesh=st.commit()
  n.material_override=soil if section else water
  add_child(n)
func boulder():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 7:
  for j in 12:
   for k in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
    var a=(j+k.x)*TAU/12
    var b=(i+k.y)*PI/7-PI/2
    var p=Vector3(sin(a)*cos(b),sin(b),cos(a)*cos(b))
    st.add_vertex(.5*p*(1.+.12*sin(p.x*5.+p.z*3.)+.08*cos(p.y*7.+p.x)))
 st.generate_normals()
 return st.commit()
