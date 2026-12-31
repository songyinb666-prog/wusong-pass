extends SceneTree
var g
var folder
var seen={}
func _initialize(): call_deferred("run")
func snap(tag):
 g.hud.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(folder+"/"+tag+".png")
 print("SHOT ",tag," ",g.wave," ",g.state," ",g.debug_overflows)
func run():
 folder=OS.get_cmdline_user_args()[-1]
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.profile.large=true
 var order=[[1,1],[2,2],[7,0],[3,2],[2,2,1],[2,2,2,1],[7,0,1],[7,0,2,1],[6,3],[6,3,1],[6,3,2,2],[3,2,1],[3,2,2,1],[8,2],[9,0],[4,0],[5,0]]
 for w in 12:
  if g.state=="祝福":
   if w==3: await snap("blessing")
   for value in [0,5,4,8,3,1,2,6,7]:
    if value in g.offering:
     g.choose_blessing(value)
     break
  while order.size() and g.callv("build",order.front()): order.pop_front()
  g.begin()
  for i in 6500:
   if i==620: g.call_guards(15)
   if i==790: g.shield()
   g.step(1./60.)
   if i%330==0: await process_frame
   if g.wave==1 and i==580: await snap("one")
   for m in g.mobs:
    if m.type in [3,4,5,6] and m.d>9.3 and not seen.has(m.type):
     seen[m.type]=1
     if m.type==4: await snap("six")
     if m.type==6: await snap("twelve")
     g.hud.hide()
     call_group("markers","set_visible",false)
     var p=m.n.position+Vector3.UP*.82*m.n.scale.y
     g.cam.position=p+Vector3(1.04,1.76,4.68)
     g.cam.look_at(p)
     await snap("enemy"+str(m.type))
     g.camera()
     g.hud.show()
     call_group("markers","set_visible",true)
   if g.state!="交战": break
  print(g.wave," ",g.gate," ",g.state)
  if g.state not in ["布阵","祝福"]: break
 if g.state=="守城成功": await snap("victory")
 g.free()
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.sell(0)
 for j in 3:
  g.begin()
  for i in 4200:
   g.step(1./60.)
   if i%300==0: await process_frame
   if g.state!="交战": break
  if g.state=="城门失守": break
 await snap("defeat")
 g.free()
 quit()
