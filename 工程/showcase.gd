extends SceneTree
# Standalone capture. This demo changes the camera, troop mix and time scale only.
var game
var frame=0
var samples=[29,72,124,165,187,201,222,249,269,278,285,289,351,406,476,492,526,575,656]
var quick=false
var folder
func _initialize():
 call_deferred("start")
func start():
 game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.scenic=true
 game.hud.hide()
 call_group("markers","set_visible",false)
 game.chosen=0
 game.action(6)
 game.build(1,2)
 game.gold+=150 # Review scenario includes all three weapons.
 game.cam.fov=34.
 game.lens.dof_blur_far_enabled=true
 quick="preview" in OS.get_cmdline_user_args()
 if quick: folder=OS.get_cmdline_user_args()[-1]
 advance()
 RenderingServer.frame_post_draw.connect(capture)
func capture():
 if quick and frame in samples:
  var img=root.get_texture().get_image()
  img.resize(752,423,Image.INTERPOLATE_LANCZOS)
  img.save_jpg(folder+str(frame)+".jpg")
 if frame>=659:
  RenderingServer.frame_post_draw.disconnect(capture)
  quit()
  return
 frame+=1
 advance()
 if quick:
  while frame<659 and not frame in samples:
   frame+=1
   advance()
func add_enemy(d,kind,hp,v,lane):
 var n=game.unit(game.path.sample_baked(d),false,kind)
 n.lane=lane
 n.lateral=lane
 if kind==1: n.scale*=1.25
 game.march(n,d,game.elapsed)
 game.mobs.append({n=n,d=d,hp=hp,maxhp=hp,v=v,armored=kind==1})
func shot(focus,offset,blur=.067):
 game.cam.position=focus+offset
 game.cam.look_at(focus)
 game.lens.dof_blur_far_distance=offset.length()+.94
 game.lens.dof_blur_far_transition=4.4
 game.lens.dof_blur_amount=blur
func advance():
 var f=float(frame)
 if frame==10:
  game.chosen=0
  game.action(0)
 if frame==100:
  game.begin()
  game.left=8
  game.timer=2.8
  add_enemy(8.84,2,22.,2.45,.06)
  add_enemy(7.54,0,26.,1.35,-.31)
  add_enemy(6.24,1,104.,1.07,.1)
  add_enemy(4.91,2,27.,2.22,.39)
  add_enemy(4.04,0,27.,1.35,-.33)
  add_enemy(2.57,0,26.,1.35,.03)
  add_enemy(.93,1,83.,1.03,-.18)
 if frame==428: game.build(2,3)
 var scale=1.
 if frame<100: scale=.735
 elif frame<142: scale=.185
 elif frame<216: scale=.455
 elif frame<282: scale=.71
 elif frame<411: scale=.93
 elif frame<505: scale=.51
 elif frame<571: scale=1.
 else: scale=.83
 game.get_node("Pollen").speed_scale=scale
 for i in 2: game.step(scale/60.)
 if not game.fallen.is_empty() and game.fallen.back().time==0.:
  print("落幕 ",frame," ",game.fallen.back().n.kind," ",game.fallen.back().n.position)
 if not game.shots.is_empty() and game.shots.back().t==0.: print("发射 ",frame," ",game.shots.back().kind," ",game.shots.back().end)
 if f<100:
  var u=smoothstep(0.,100.,f)
  shot(Vector3(-6,.84+u*1.02,1.5),Vector3(0,3.8-u*.99,8.47-u*.56).rotated(Vector3.UP,-.47+u*.54))
 elif f<142:
  var u=(f-100.)/42.
  shot(Vector3(-7.38-.22*u,1.73-.48*u,.96),Vector3(-.44,1.21,4.79-.47*u))
 elif f<216:
  var u=(f-142.)/74.
  shot(Vector3(-8.08,.71,.69+u*1.29),Vector3(-.59+.92*u,.74,3.13+.55*u),.115)
 elif f<304:
  var u=(f-216.)/88.
  shot(Vector3(-8.02,.84,-.32+2.11*u),Vector3(-.78+u*.41,1.03+.49*u,4.54-u*.3),.11)
 elif f<418:
  var u=(f-304.)/114.
  shot(Vector3(-7.48+.39*u,1.02,1.48+.91*u),Vector3(-1.53+u*1.49,2.72,6.06))
 elif f<518:
  var u=(f-418.)/100.
  shot(Vector3(-5.15+.66*u,.99,3.4),Vector3(-1.1+u*1.83,1.79,5.92))
 else:
  var u=smoothstep(521,661,f)
  shot(Vector3(-4.58+1.13*u,1.09,2.67),Vector3(-1.19+u*2.5,3.+u*6.21,8.54+5.55*u))

