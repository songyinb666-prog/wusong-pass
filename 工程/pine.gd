extends RefCounted
static func mesh():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for layer in 11:
  var r=.3*(1.-layer*.084)
  var h=.2+layer*.071
  for j in 11:
   var a=j*TAU/11+layer*1.79
   var u=Vector3(sin(a),0,cos(a))
   var v=u.cross(Vector3.UP)
   var root=Vector3.UP*(h+.095)
   var tip=u*r*randf_range(.72,1.19)+Vector3.UP*(h+randf_range(-.063,.021))
   var mid=tip.lerp(root,.49)+Vector3.UP*.045
   var tone=Color("143633").lerp(Color("65844a"),layer*.09)*randf_range(.7,1.18)
   tone.a=1
   for k in 7:
    var b=root.lerp(tip,.1*k)
    var outer=tip.lerp(root,.065*k)+v*r*(k-3)*.106+Vector3.UP*.016*sin(13.7*k+j)
    var wing=outer.lerp(b,.38)+v*r*.104-Vector3.UP*.038
    for vert in [b,outer,mid,mid,outer,wing]:
     st.set_color(tone.lightened(.041) if vert==mid else (tone.darkened(.24) if vert==b else tone))
     st.add_vertex(vert)
 st.generate_normals()
 st.index()
 return st.commit()
