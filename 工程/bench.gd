extends SceneTree
var game
var t=0
var samples=[]
var draws=0
var triangles=0
func _initialize():
 call_deferred("start")
func start():
 game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 RenderingServer.frame_post_draw.connect(done)
func done():
 var now=Time.get_ticks_usec()
 if game.frame>=40 and t>0:
  samples.append(now-t)
  draws+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
  triangles+=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
 t=now
 if game.frame>=399:
  samples.sort()
  print("RESULT frames ",samples.size()," fps ",1e6*samples.size()/samples.reduce(func(a,b):return a+b)," p95ms ",samples[341]/1000.," draws ",draws/samples.size()," triangles ",triangles/samples.size()," base ",game.towers[0].node.rotation.y)
  RenderingServer.frame_post_draw.disconnect(done)
  quit()
 else: game._process(1./30)
