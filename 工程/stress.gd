extends SceneTree
var g
var count=0
var timestamps=[]
var min_count=60
func _initialize(): call_deferred("run")
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.profile.quality=0
 g.quality()
 g.sell(0)
 g.hero.n.hide()
 g.hero.clear()
 var combat="combat" in OS.get_cmdline_user_args()
 if combat:
  for i in g.pads.size():
   g.build(i,[0,2,3][i%3],2,1,true)
 g.begin()
 g.left=0
 for i in 60:
  var m=g.spawn_enemy(0,[0,1,2,3,0,4,0,5,0,1][i%10],6.+i*.495)
  m.v=.56
  if combat:
   m.hp=10000
   m.maxhp=m.hp
 print("VIEWPORT ",root.get_texture().get_size()," enemies ",g.mobs.size())
 RenderingServer.frame_post_draw.connect(measure)
func measure():
 count+=1
 min_count=mini(min_count,g.mobs.size())
 if count>30: timestamps.append(Time.get_ticks_usec())
 if count==24 and OS.get_cmdline_user_args().size():
  root.get_texture().get_image().save_png(OS.get_cmdline_user_args()[-1]+"/stress.png")
 if count>=210:
  var frame_times=[]
  for i in range(1,timestamps.size()): frame_times.append(timestamps[i]-timestamps[i-1])
  frame_times.sort()
  print("minimum count ",min_count," P95 ms ",frame_times[169]/1000.)
  print("RESULT fps ",1e6*(timestamps.size()-1)/(timestamps.back()-timestamps[0])," enemies ",g.mobs.size()," primitives ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
  RenderingServer.frame_post_draw.disconnect(measure)
  quit()
 else: g._process(1./30.)
