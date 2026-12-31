extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var results=[]
 for speed in [1,2,1]:
  var g=load("res://main.tscn").instantiate()
  root.add_child(g)
  g.set_process(false)
  g.chosen=1
  g.action(1)
  g.chosen=1
  g.action(6)
  assert(g.gold==250 and not g.towers.has(1))
  g.action(14)
  g.action(14)
  assert(g.wave==1)
  g.speed=speed
  for i in int(3600/speed):
   if i==50 and results.size()==2:
    g.action(11)
    var old=g.elapsed
    for j in 90: g._process(1./60)
    assert(g.elapsed==old)
    g.action(11)
   g._process(1./60)
  results.append([g.gold,g.gate,g.state])
  g.free()
 print(results)
 assert(results[0]==results[1] and results[1]==results[2])
 quit()
