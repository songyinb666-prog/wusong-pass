extends RefCounted
# Projectiles use local -Z. The origin is the point of impact.
static func projectile(game,kind,origin):
 var root=game.group(origin)
 var heavy=kind==3
 if kind==2:
  var core=game.part(Vector3.ZERO,Vector3(.138,.138,.284),"74fff1",8,0,root)
  core.name="Core"
  for j in 3:
   var ring=game.group(Vector3.ZERO,root)
   ring.rotation.z=TAU*j/3.
   for i in 8:
    var a=i*.57
    var p=Vector3(.102*cos(a),.102*sin(a),i*.046-.04)
    var shard=game.part(p,Vector3(.029,.029,.118),"74fff1" if i%3==0 else "gem",8,0,ring)
    shard.rotation=Vector3(-cos(a)*.83,-sin(a)*.83,0)
  var light=OmniLight3D.new()
  root.add_child(light)
  light.light_color=Color("66cfff")
  light.omni_range=1.79
  light.light_energy=1.49
  return root
 var width=.062 if heavy else .032
 var length=1.08 if heavy else .784
 var shaft=game.part(Vector3.BACK*length*.54,Vector3(width,length*.91,width),"65362b",1,0,root)
 shaft.rotation.x=PI/2.
 shaft.name="Shaft"
 var tip=game.part(Vector3.BACK*.098,Vector3(.086,.226,.086),"ccd3d2",2,0,root)
 tip.rotation.x=-PI/2.
 var steel=StandardMaterial3D.new()
 steel.albedo_color=Color("bfcbd7")
 steel.roughness=.26
 steel.metallic=.74
 steel.cull_mode=BaseMaterial3D.CULL_DISABLED
 var blades=ImmediateMesh.new()
 blades.surface_begin(Mesh.PRIMITIVE_TRIANGLES,steel)
 for i in 4:
  var axis=Vector3(cos(i*PI/2),sin(i*PI/2),0.)
  var edge=axis*(.105 if heavy else .058)+Vector3.BACK*(.295 if heavy else .214)
  var base=Vector3.BACK*.16
  blades.surface_set_normal(axis.cross(Vector3.BACK))
  for v in [Vector3.FORWARD*.022,base,edge]: blades.surface_add_vertex(v)
 blades.surface_end()
 var head=MeshInstance3D.new()
 root.add_child(head)
 head.mesh=blades
 head.name="Broadhead"
 for z in [.18,.215,length*.72,length*.97]:
  var wrap=game.part(Vector3.BACK*z,Vector3(width*1.44,.031,width*1.44),"ff8028" if heavy else "cf9953",1,0,root)
  wrap.rotation.x=PI/2.
 for j in 3:
  var holder=game.group(Vector3.ZERO,root)
  holder.rotation.z=j*TAU/3.
  var material=StandardMaterial3D.new()
  material.albedo_color=Color("aa3226" if j==0 else "edd2a0")
  material.roughness=.84
  material.cull_mode=BaseMaterial3D.CULL_DISABLED
  var vane=ImmediateMesh.new()
  vane.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,material)
  for k in 17:
   var t=k/16.
   var z=length*(.718+.243*t)
   var h=width*.45+.071*pow(t,.72)
   vane.surface_set_normal(Vector3.RIGHT)
   vane.surface_add_vertex(Vector3(0,.009,z))
   vane.surface_add_vertex(Vector3(0,h-.004*(k%2),z+.024*t))
  vane.surface_end()
  var feathers=MeshInstance3D.new()
  holder.add_child(feathers)
  feathers.mesh=vane
 for i in 4:
  var binding=game.part(Vector3.BACK*(.245+.016*i),Vector3(width*1.12,.008,width*1.12),"d6be86",1,0,root)
  binding.rotation.x=PI/2.
 var nock=game.part(Vector3.BACK*length,Vector3(width*1.27,width*1.27,.101),"ff9129" if heavy else "ffd883",8,0,root)
 nock.name="Nock"
 return root

static func fire(game,kind,origin,hits):
 var root=projectile(game,kind,origin)
 var target=hits.back().n.position+Vector3.UP*.77
 var duration=clamp(origin.distance_to(target)/14.,.205,.354)
 var trail=MeshInstance3D.new()
 game.add_child(trail)
 trail.mesh=ImmediateMesh.new()
 trail.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var glow=StandardMaterial3D.new()
 glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glow.cull_mode=BaseMaterial3D.CULL_DISABLED
 glow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glow.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 glow.vertex_color_use_as_albedo=true
 trail.material_override=glow
 return {n=root,kind=kind,start=origin,end=target,t=0.,duration=duration,trail=trail,hits=hits,history=[]}

static func advance(s,dt):
 s.t=min(1.,s.t+dt/s.duration)
 var u=s.t
 var target=s.hits.back()
 if target.hp>0 and is_instance_valid(target.n):
  s.end=target.n.position+Vector3.UP*(.65 if target.n.kind==2 else .81)*target.n.scale.y
 var height=[.39,0.,.51,.083][s.kind]
 var direction=s.end-s.start
 var side=direction.cross(Vector3.UP).normalized()
 var curve=Vector3.UP*height+side*(.27 if s.kind==2 else 0.)
 var pos=s.start+direction*u+curve*(4.*u*(1.-u))
 var tangent=direction+curve*4.*(1.-2.*u)
 s.n.position=pos
 s.n.look_at(pos+tangent,Vector3.RIGHT if abs(tangent.normalized().y)>.99 else Vector3.UP)
 if s.kind==2: s.n.rotate_object_local(Vector3.FORWARD,u*11.)
 var tail=pos-tangent.normalized()*[.74,0.,.09,1.04][s.kind]
 s.history.push_front(tail)
 if s.history.size()>(10 if s.kind==2 else 6): s.history.pop_back()
 var mesh=s.trail.mesh
 mesh.clear_surfaces()
 if s.history.size()>1:
  var tint=[Color(1.,.59,.14),Color.WHITE,Color(.11,.75,1.),Color(1.,.29,.05)][s.kind]
  mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
  for i in s.history.size():
   var fade=1.-float(i)/(s.history.size()-1)
   tint.a=fade*(.86 if s.kind==2 else .59)
   var point=s.history[i]
   var width=side*fade*(.073 if s.kind==2 else .022)
   mesh.surface_set_color(tint)
   mesh.surface_add_vertex(point-width)
   mesh.surface_add_vertex(point+width)
  mesh.surface_end()
 return tangent.normalized()

static func burst(game,p,dir,kind,lethal):
 var node=MultiMeshInstance3D.new()
 var mesh=MultiMesh.new()
 mesh.transform_format=MultiMesh.TRANSFORM_3D
 mesh.use_colors=true
 mesh.mesh=game.shapes[2]
 mesh.instance_count=39 if lethal else 16
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 node.material_override=m
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 node.multimesh=mesh
 game.add_child(node)
 node.position=p
 var light=OmniLight3D.new()
 node.add_child(light)
 light.light_color=Color("62dfff" if kind==2 else "ff9935")
 light.omni_range=1.67 if lethal else 1.17
 var velocities=[]
 for i in mesh.instance_count:
  var a=i*2.399
  var v=Vector3(cos(a),sin(i*7.41)+.58,sin(a))*(.59+abs(cos(i*6.84))*1.49)
  velocities.append(v+dir*.82)
 return {n=node,vel=velocities,light=light,time=0.,magic=kind==2,duration=.61 if lethal else .34}

static func flicker(s,dt):
 s.time+=dt
 var ratio=s.time/s.duration
 if ratio>=1.:
  s.n.queue_free()
  return true
 s.light.light_energy=2.14*pow(1.-ratio,8.)
 for i in s.vel.size():
  var v=s.vel[i]
  var offset=v*s.time-Vector3.UP*3.44*s.time*s.time
  var facing=(v-Vector3.UP*6.88*s.time).normalized()
  var width=(.027 if s.magic else .016)*(1.-ratio)
  var b=Basis(Quaternion(Vector3.UP,facing)).scaled_local(Vector3(width,width*(3.+i%9),width))
  s.n.multimesh.set_instance_transform(i,Transform3D(b,offset))
  var c=Color(.32,.86,1.,1.-ratio) if s.magic else Color(1.,.37+.12*(i%5),.087,1.-ratio)
  s.n.multimesh.set_instance_color(i,c)
 return false
