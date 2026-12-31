extends RefCounted
const TITLES=["雾松峡谷","寒鸦修道院","熔火王庭"]
const ICE_JOIN=[[-1.2,0],[1,0],[2.4,-1.1],[3.4,-2.35],[5.2,-2.25],[6.1,0],[6.65,1.6],[8,1.95],[9,.5],[10.6,0]]
const ICE_NORTH=[[-15,-3],[-9.5,-3],[-7.3,-4.7],[-5.1,-4.7],[-3.25,-3],[-2.8,-1.4]]
const ICE_SOUTH=[[-15,3.4],[-9.6,3.4],[-8,1.7],[-6.2,1.65],[-4.9,3.45],[-3.15,3.48],[-2.2,1.65]]
const FIRE_NORTH=[[-15,-3.7],[-10,-3.7],[-8,-1.5],[-5.75,-1.42],[-4.2,-3.45],[-2.8,-4.85],[-.4,-4.7],[1,-2.8],[2.6,-1.6],[4.4,-1.75],[6.1,-4.3],[7.9,-4.5],[9.1,-3.2],[10.6,-3.2]]
const FIRE_SOUTH=[[-15,3.3],[-10,3.3],[-8.15,4.9],[-5.7,4.8],[-4,2.35],[-2.2,1.48],[-.45,1.65],[1,3.8],[2.8,4.7],[4.4,4.4],[6.2,2.1],[7.85,1.74],[9.1,3.2],[10.6,3.2]]
const ICE_PADS=[[.4,2.15],[-.9,-2.35],[4,.18],[-9,-.62],[-6.15,-2.16],[-6.83,4.39],[-4.03,.09],[-2.1,5.35],[2.7,-4.93],[7.47,-2.16],[5,3.93]]
const FIRE_PADS=[[-6.6,.65],[-6.65,-3.84],[-9.32,1.09],[-6.4,2.56],[-3.72,-.84],[-1.82,-2.43],[.26,-.46],[2.72,1.55],[3.9,-4.0],[6.79,-1.13],[6.63,4.65],[.43,5.96]]
static func vec(p):
 return Vector3(p[0],0,p[1])
static func curve(points,join=-1):
 var c=Curve3D.new()
 c.bake_interval=.085
 for i in points.size():
  var tangent=Vector3.ZERO
  if i>0 and i<points.size()-1:
   tangent=(vec(points[i+1])-vec(points[i-1])).normalized()*.82
  if i==join: tangent=Vector3.RIGHT*.79
  c.add_point(vec(points[i]),-tangent,tangent)
 return c
static func layout(stage):
 var paths=[]
 var spots=[]
 if stage==1:
  for points in [ICE_NORTH,ICE_SOUTH]:
   paths.append(curve(points+ICE_JOIN,points.size()))
 else:
  paths=[curve(FIRE_NORTH),curve(FIRE_SOUTH)]
 for p in (ICE_PADS if stage==1 else FIRE_PADS): spots.append(vec(p))
 return [paths,spots]
static func ribbon(c,material,width,branch=false):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var length=c.get_baked_length()
 if branch: length=c.get_closest_offset(vec(ICE_JOIN[0]))+.11
 var steps=ceili(length/.118)
 for i in steps+1:
  var d=i*length/steps
  var frame=c.sample_baked_with_rotation(d,true)
  var tangent=frame.basis.x.normalized()
  for j in 2:
   st.set_normal(Vector3.UP)
   st.set_tangent(Plane(tangent,1.))
   st.set_uv(Vector2(j,d))
   st.add_vertex(frame.origin+tangent*((float(j)-.5)*width)+Vector3.UP*(.082 if branch else .075))
  if i:
   var k=2*i
   for idx in [k-2,k,k-1,k,k+1,k-1]: st.add_index(idx)
 var n=MeshInstance3D.new()
 n.mesh=st.commit()
 n.material_override=material
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return n
