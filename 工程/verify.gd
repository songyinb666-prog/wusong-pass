extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.gold=370 # Combined four-tower fixture.
 game.build(1,2)
 game.build(2,3)
 game.build(4,1)
 var n=game.towers[0].node
 var initial=n.transform
 var launcher=n.get_node("Launcher")
 var last=launcher.rotation.y
 var aims=0
 for i in 3:
  game.begin()
  for j in 5400:
   game.step(1./60)
   assert(n.transform==initial)
   if launcher.rotation.y!=last:
    last=launcher.rotation.y
    aims+=1
   if game.state!="交战": break
  print("wave ",i+1," gate ",game.gate," aims ",aims)
  if game.gate<=0: break
 assert(aims>4)
 assert(abs(game.water.get_shader_parameter("clock")-game.elapsed*.53)<.001)
 print("PASS base, aim, water")
 game.free()
 quit()
