extends SceneTree
# Gameplay capture with a staged formation, slow motion and a free camera.
var g
var frame=0
var lead
var mark
var fast=false
var target
var samples=[0,56,94,117,143,158,167,178,190,198,210,218,228,251,286,320,354]
func _initialize(): call_deferred("run")
func run():
 var args=OS.get_cmdline_user_args()
 fast="preview" in args
 if fast: target=args[-1]
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.hud.hide()
 call_group("markers","set_visible",false)
 for i in 120: g.step(1./60.)
 g.cam.fov=34.
 if g.realm==0:
  mark=g.path.get_closest_offset(Vector3(-8,0,1.15))
  g.begin()
  g.left=0
  g.deploy(g.guards,mark+1.52)
  g.cooldown=12.
  lead=add(0,1,mark-2.37,-.19,53)
  add(0,0,mark-7.65,.29,46)
  add(0,0,mark-9.67,-.31,66)
 elif g.realm==1:
  g.build(9,2)
  g.build(5,0)
  g.begin()
  g.left=7
  mark=g.path.get_closest_offset(Vector3(-1.2,0,0))
  lead=add(0,2,mark-12.34,-.23,31)
  add(0,1,mark-11.27,.32,120)
  add(0,0,mark-13.25,-.3,52)
  add(1,1,mark-8.45,.28,152)
  add(1,0,mark-10.01,-.24,52)
  add(1,2,mark-13.98,.24,34)
 else:
  g.build(8,2)
  g.build(7,3)
  g.begin()
  g.left=10
  mark=g.path.get_closest_offset(Vector3(.2,0,-4.))
  lead=add(0,1,mark-5.,.1,113)
  for i in 5:
   add(0,[0,1,0][i%3],mark-7.-i*1.54,-.32+.31*(i%3),89)
   add(1,[1,0,2][i%3],mark-3.8-i*1.68,-.21+.21*(i%3),99)
 print("marker ",mark," ",g.path.sample_baked(mark))
 place()
 RenderingServer.frame_post_draw.connect(post)
func add(ri,k,d,lane,hp):
 g.spawn_enemy(ri,k)
 var m=g.mobs.back()
 m.d=d
 m.hp=hp
 m.maxhp=hp
 m.n.lane=lane
 m.n.lateral=lane
 g.march(m.n,m.d,g.elapsed,ri)
 return m
func aim(p,offset,blur=.067):
 g.cam.position=p+offset
 g.cam.look_at(p)
 g.lens.dof_blur_far_enabled=blur>.001
 g.lens.dof_blur_far_distance=offset.length()+.95
 g.lens.dof_blur_far_transition=4.7
 g.lens.dof_blur_amount=blur
func place():
 var f=float(frame)
 var u=f/360.
 if g.realm==0:
  var p=g.path.sample_baked(lead.d)+Vector3.UP*(.81-.31*smoothstep(209.,245.,f))
  var orbit=smoothstep(0.,172.,f)
  if f<103:
   aim(p,Vector3(.47-2.44*orbit,.68+.72*orbit,2.81))
  else:
   var fall=smoothstep(194.,232.,f)*(1.-smoothstep(245.,293.,f))
   var track=smoothstep(156.,266.,f)
   p.z-=.74*fall
   aim(p+Vector3.BACK*.32,Vector3(-3.41+1.93*track,1.14+1.45*u+1.14*track,1.04+1.16*track),.061)
 elif g.realm==1:
  if f<80:
   aim(Vector3(-.22,1.39,-5.83),Vector3(4.73-12.*u,3.39,8.45-3.*u),.04)
  elif f<174:
   var p=g.path.sample_baked(lead.d)+Vector3.UP*.48
   aim(p,Vector3(1.7-u,1.2+.74*u,2.66),.052)
  else:
   var k=smoothstep(174.,365.,f)
   aim(Vector3(.17,.73,-.08),Vector3(-5.5+4.*k,6.5+16.17*k,5.45+12.7*k),0.)
 else:
  if f<97:
   aim(Vector3(8.96,1.17,0.),Vector3(-10.12+5.*u,6.11,6.2-7.*u),.024)
  elif f<236:
   aim(g.path.sample_baked(lead.d)+Vector3.UP*.77,Vector3(2.32-2.*u,1.52+u,3.18),.06)
  else:
   var k=smoothstep(226.,373.,f)
   aim(Vector3(1.35-k,.28,-1.85+1.5*k),Vector3(2.,9.7+13.6*k,7.52+10.45*k),.0)
func post():
 if fast and frame in samples:
  var pic=root.get_texture().get_image()
  pic.resize(768,432,Image.INTERPOLATE_LANCZOS)
  pic.save_jpg(target+str(frame)+".jpg",.94)
  print("frame ",frame," hp ",lead.hp," d ",lead.d," contacts ",g.guards[0].hp if g.guards.size() else 0)
 if frame>=359:
  RenderingServer.frame_post_draw.disconnect(post)
  quit()
  return
 while frame<359:
  frame+=1
  var scale=.60 if g.realm==0 else (.76 if g.realm==1 else .84)
  for i in 2: g.step(scale/60.)
  if not fast or frame in samples: break
 place()
