extends SceneTree
var issues=[]
func _initialize(): call_deferred("run")
func run():
 var variant=int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() else -1
 for test in 5:
  if variant!=-1 and test!=variant: continue
  var stage=[0,0,1,2,0][test]
  var g=load("res://world.gd").new()
  g.realm=stage
  g.endless=test==4
  root.add_child(g)
  g.create_world()
  g.gold=[360,420,500][stage]
  g.build(0,0)
  g.setup_hero()
  var order=[
   [[1,1],[2,2],[7,0],[3,2],[2,2,1],[2,2,2,1],[7,0,1],[7,0,2,1],[6,3],[6,3,1],[6,3,2,2],[3,2,1],[3,2,2,1],[8,2],[9,0],[4,0],[5,0]],
   [[2,2],[7,0],[3,0],[2,2,1],[2,2,2,1],[7,0,1],[7,0,2,1],[6,3],[6,3,1],[6,3,2,2],[1,2],[9,0],[3,0,1],[3,0,2,1],[8,0],[4,2],[5,0]],
   [[2,2],[6,1],[1,0],[9,0],[0,0,1],[0,0,2,1],[2,2,1],[2,2,2,1],[10,2],[4,3],[8,2],[10,2,1],[10,2,2,2],[1,0,1],[1,0,2,1],[7,0],[5,2],[3,0]],
   [[5,2],[7,2],[3,0],[1,0],[9,0],[10,2],[6,3],[8,0],[5,2,1],[5,2,2,1],[7,2,1],[7,2,2,1],[2,0],[3,0,1],[3,0,2,1],[0,0,1],[0,0,2,1],[10,2,1],[10,2,2,2],[4,0],[11,0]]
  ][test if test<4 else 1]
  for w in (14 if g.endless else 12):
   if g.state=="祝福":
    for value in [0,5,4,8,3,1,2,6,7]:
     if value in g.offering:
      g.choose_blessing(value)
      break
   while order.size() and g.callv("build",order.front()): order.pop_front()
   g.begin()
   for i in 6500:
    if i==620: g.call_guards(16 if stage==2 and w%2 else 15)
    if i==790: g.shield()
    g.step(1./60)
    if g.state!="交战": break
   if g.stats.is_empty(): break
   print("RUN ",test," ",g.wave," ",g.gold," ",g.gate," ",g.stats.back().leaks," ",g.stats.back().damage," ",g.stats.back().kills," ",g.stats.back().bonus," ",g.state)
   await process_frame
   if g.state not in ["布阵","祝福"]: break
  if not ((g.state=="守城成功" and g.wave==12 and g.stats.size()==12) or (g.endless and g.wave==14 and g.stats.size()==14)): issues.append(test)
  g.free()
  await process_frame
 print("CAMPAIGN ",issues)
 quit(0 if issues.is_empty() else 1)
