extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 for mode in 3:
  var game=load("res://main.tscn").instantiate()
  root.add_child(game)
  game.set_process(false)
  if mode==0:
   game.chosen=0
   game.action(6)
  else:
   game.build(1,mode)
   game.build(2,2 if mode==1 else 0)
   game.chosen=4
   game.action(3)
   assert(not game.towers.has(4))
  for wave in 3:
   game.begin()
   for i in 6000:
    game.step(1./60)
    if game.state!="交战": break
   print([mode,wave+1,game.gold,game.gate,game.state])
   if game.state=="城门失守": break
  game.free()
 quit()
