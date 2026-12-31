extends SceneTree
var folder
var issues=[]
func _initialize(): call_deferred("run")
func verify(ok,note):
 if not ok:
  issues.append(note)
  print("FAIL ",note)
func snap(tag=""):
 for i in 2:
  await process_frame
  await RenderingServer.frame_post_draw
 if tag!="":
  root.get_texture().get_image().save_png(folder+"/"+tag+".png")
  print(tag," ",current_scene.sheet," ",current_scene.debug_overflows)
 verify(current_scene.debug_overflows.is_empty(),"排版"+tag)
func click(id):
 var pos
 for b in current_scene.buttons:
  if b[1]==id: pos=b[0].get_center()
 if pos==null:
  verify(false,"没有按钮 "+str(id))
  return
 var e=InputEventMouseButton.new()
 e.position=pos
 e.button_index=1
 e.pressed=true
 root.push_input(e,true)
func run():
 folder=OS.get_cmdline_user_args()[-1]
 set_meta("save_base",folder+"/test"+str(Time.get_ticks_usec()))
 change_scene_to_file("res://game.tscn")
 await scene_changed
 await snap("home")
 click(45)
 await snap()
 click(78)
 await snap("settings")
 click(49)
 await snap()
 click(44)
 await snap("codex")
 click(61)
 await snap("towers")
 click(62)
 await snap("boons")
 click(49)
 await snap()
 click(42)
 await snap("map")
 click(31)
 await snap()
 click(33)
 await scene_changed
 await snap("guide")
 click(49)
 await snap("play")
 var g=current_scene
 verify(g.realm==1 and g.gold==340 and g.profile.large,"战役入口")
 g.chosen=1
 await snap()
 click(0)
 g.chosen=1
 await snap()
 click(4)
 g.chosen=1
 await snap()
 click(7)
 await snap("branch")
 click(8)
 await snap()
 verify(g.towers[1].branch==1 and g.gold==60,"升级")
 click(14)
 await snap()
 click(29)
 await snap("pause")
 var before=g.elapsed
 click(48)
 await snap()
 verify(g.elapsed==before,"暂停")
 click(53)
 await scene_changed
 await snap("resume")
 click(41)
 await scene_changed
 await snap("restored")
 g=current_scene
 verify(g.wave==0 and g.realm==1 and g.gold==60 and g.towers[1].branch==1,"继续存档")
 g.set_process(false)
 g.begin()
 for i in 600: g.step(1./60.)
 g.hud.queue_redraw()
 await snap("wave1")
 print("MENU ",issues)
 quit(0 if issues.is_empty() else 1)
