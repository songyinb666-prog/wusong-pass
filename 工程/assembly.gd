extends RefCounted
# Use the original mesh transforms as the final pose; no scaling of the tower root.
const DURATION=1.78
var time=0.
var pieces=[]
var dust
var light
var root
func _init(tower):
 root=tower
 collect(tower,0.)
 dust=MultiMeshInstance3D.new()
 var ball=SphereMesh.new()
 ball.radial_segments=8
 ball.rings=3
 var m=MultiMesh.new()
 m.transform_format=MultiMesh.TRANSFORM_3D
 m.use_colors=true
 m.mesh=ball
 m.instance_count=72
 dust.multimesh=m
 var mat=StandardMaterial3D.new()
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.vertex_color_use_as_albedo=true
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 dust.material_override=mat
 dust.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 tower.add_child(dust)
 light=OmniLight3D.new()
 light.light_color=Color("ffb352")
 light.omni_range=2.45
 tower.add_child(light)
 advance(0.)
func collect(n,h):
 for child in n.get_children():
  var y=h+child.position.y
  if child is MultiMeshInstance3D:
   var m=child.multimesh
   for i in m.instance_count:
    var tr=m.get_instance_transform(i)
    add_piece(m,i,tr,h+tr.origin.y)
  elif child is MeshInstance3D or child.name=="Launcher":
   add_piece(child,-1,child.transform,y)
  else: collect(child,y)
func add_piece(node,i,tr,y):
 var angle=(atan2(tr.origin.x,tr.origin.z)+PI)/TAU
 var start=clamp((y-.33)*.416,0.,1.43)+.115*angle
 if y>2.6: start=1.06+clamp((y-2.6)*.26,0.,.39)+.104*angle
 if i==-1 and node.name=="Launcher": start=1.39
 pieces.append([node,i,tr,start])
func advance(dt):
 time+=dt
 for piece in pieces:
  var u=clampf((time-piece[3])/.213,0.,1.)
  if time-dt>piece[3]+.213: continue
  var tr=piece[2]
  if u<1.:
   var k=1.-u
   tr.origin.y+=.44*k*k-.026*sin(u*PI*2.)
   tr.origin.x*=1.+.22*k
   tr.origin.z*=1.+.22*k
   tr.basis=tr.basis.scaled(Vector3.ONE*max(.0001,smoothstep(0.,.62,u)))
  if piece[1]==-1:
   piece[0].visible=u>0.
   piece[0].transform=tr
  else:
   piece[0].set_instance_transform(piece[1],tr)
 light.position.y=.45+time*1.92
 light.light_energy=1.65*sin(PI*clamp(time/DURATION,0.,1.))
 for i in dust.multimesh.instance_count:
  var u=clampf((time-float(i%18)*.069)/.52,0.,1.)
  var a=i*2.4
  var r=.6+.62*u
  var spark=i%3!=0
  var s=(.046 if spark else .19)*sin(PI*u)
  var pos=Vector3(cos(a)*r,.38+(i%18)*.143+u*(.31 if spark else .22)+sin(PI*u)*.18,sin(a)*r)
  dust.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3(s,s*(1.85 if spark else .77),s)),pos))
  dust.multimesh.set_instance_color(i,Color(1.,.66,.28,1.-u) if spark else Color(.57,.47,.34,.23*(1.-u)))
 if time<DURATION: return false
 dust.queue_free()
 light.queue_free()
 pieces.clear()
 return true
