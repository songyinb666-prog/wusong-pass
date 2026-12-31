extends SceneTree
# Separate playable-engine showcase. Only the initial deployment and camera are scripted.
var g
var f=0
var boss
func _initialize(): call_deferred("start")
func start():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.sound=load("res://soundscape.gd").new()
 g.add_child(g.sound)
 g.sound.setup(0,.86)
 g.sound_event.connect(g.sound.play_event)
 g.at_title=true
 g.sheet="home"
 g.title_focus.x=-7.18
 g.markers()
 for i in 110: g.step(1./60.)
 advance()
 RenderingServer.frame_post_draw.connect(rendered)
func rendered():
 f+=1
 if f>=540:
  RenderingServer.frame_post_draw.disconnect(rendered)
  g.free()
  boss=null
  await create_timer(.28).timeout
  quit()
 else: advance()
func advance():
 if f==66: g.action(42)
 if f==128:
  g.sheet=""
  g.history.clear()
  g.at_title=false
  g.cam.fov=28.8
  g.markers()
  for row in [[0,0,2,1],[1,1,2,1],[2,2,2,1],[3,3,2,2],[6,2,1,0],[7,0,2,2]]:
   g.build(row[0],row[1],row[2],row[3],true)
  g.wave=11
  g.begin()
  g.left=0
  boss=g.spawn_enemy(0,6,5.12)
  for i in 8: g.spawn_enemy(0,[0,1,5,0][i%4],4.5-.58*i)
  g.move_hero(0,15.)
 if f==183: g.action(13)
 if f==207: g.action(15)
 if f==222:
  g.scenic=true
  g.markers()
 if f==410:
  g.scenic=false
  g.markers()
  g.shield()
 if f>=128:
  for i in 2: g.step((.71 if f in range(222,410) else 1.)/60.)
  if f>=222 and f<410:
   var p=g.path.sample_baked(boss.d)+Vector3.UP*1.18
   var u=(f-222.)/188.
   g.cam.position=p+Vector3(.83,1.55+.72*u,4.51+.67*u)
   g.cam.look_at(p)
   g.lens.dof_blur_far_enabled=true
   g.lens.dof_blur_far_distance=6.6
   g.lens.dof_blur_amount=.062
  elif f>=410:
   g.zoom=.53+.465*smoothstep(413.,540.,float(f))
   g.center=Vector3(-6.,0,2.9)*(1.-g.zoom)/.47
   g.camera()
  else: g.camera()
 else:
  g.home_clock=f/30.
  g.panorama_camera()
  g.water.set_shader_parameter("clock",g.home_clock*.53)
 g.hud.queue_redraw()
