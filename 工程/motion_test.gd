extends SceneTree
var shapes=[BoxMesh.new()]
var cache={}
var mat=ShaderMaterial.new()
func _initialize():
 call_deferred("run")
func setup():
 for k in [1,2,3,4]:
  var m=CylinderMesh.new()
  m.height=1
  m.bottom_radius=.5
  m.top_radius=[0,.5,0,.29,.5][k]
  m.radial_segments=16 if k!=4 else 40
  m.rings=0
  shapes.append(m)
 shapes.resize(8)
 var ball=SphereMesh.new()
 ball.height=1.
 ball.radius=.5
 ball.radial_segments=16
 ball.rings=8
 shapes.append(ball)
 mat.shader=load("res://relic.gdshader")
func make(k):
 var n=load("res://enemy.gd").new()
 root.add_child(n)
 if k==1: n.scale*=1.25
 n.setup(k,shapes,cache,mat)
 return n
func run():
 setup()
 for k in 3:
  var n=make(k)
  if not n.has_method("engage"):
   print("MISSING engage")
   quit(1)
   return
  var worst=0.
  for i in 200:
   var d=i*.026
   n.position.z=-d
   n.engage(null)
   n.pose(d,i/50.)
   var min_h=3.
   for l in n.limbs: min_h=min(min_h,l[3].global_position.y/n.scale.y)
   worst=max(worst,abs(min_h-(.057 if k==2 else .052)))
  var contacts=[]
  for i in 240:
   n.engage(n.global_position+Vector3.FORWARD*.5)
   n.pose(199*.026,4.+i/60.)
   if n.contact: contacts.append(i)
   if i%32==0: n.hit(Vector3.RIGHT,i%64==0)
   n.recover(1./60.)
  print("kind ",k," contacts ",contacts," foot drift ",worst," sockets ",n.sockets.size())
  if contacts.size()!=4 or worst>.01:
   quit(1)
   return
  n.engage(null)
  n.pose(199*.026,8.)
  n.break_apart()
  for i in 112:
   n.collapse(i/60.,Vector3.RIGHT)
   for s in n.sockets:
    if not s.global_transform.is_finite():
     print("Nonfinite")
     quit(1)
     return
  n.free()
  make(k).free()
 print("MOTION_OK")
 quit()
