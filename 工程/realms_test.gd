extends SceneTree
var problems=[]
func check(ok,note):
 if not ok: problems.append(note)
func _initialize(): call_deferred("run")
func run():
 var scene=load("res://main.tscn")
 for stage in [1,2]:
  var g=scene.instantiate()
  if g.get("realm")==null:
   problems.append("缺少关卡选择和双路")
   g.free()
   break
  g.realm=stage
  root.add_child(g)
  g.set_process(false)
  check(g.routes.size()==2 and g.pads.size()>=10,"双路及地基")
  check(g.wave_count()==12,"新关卡波次")
  var a=g.routes[0]
  var b=g.routes[1]
  var end_a=a.sample_baked(a.get_baked_length())
  var end_b=b.sample_baked(b.get_baked_length())
  check((end_a.distance_to(end_b)<.02)==(stage==1),"终点数量")
  check(a.sample_baked(3.).distance_to(b.sample_baked(3.))>4,"独立入口")
  for p in g.pads:
   for route in g.routes:
    check(route.get_closest_point(p).distance_to(p)>1.58,str(stage," 塔基压路 ",p))
  g.begin()
  g.left=0
  g.towers[0].cd=99.
  var post=20. if stage==1 else 9.
  g.deploy(g.guards,post)
  g.cooldown=8.
  g.spawn_enemy(1,1)
  var foe=g.mobs.back()
  var offset=b.get_baked_length()-a.get_baked_length() if stage==1 else 0.
  foe.d=post-1.3+offset
  g.march(foe.n,foe.d,g.elapsed,1)
  var start=foe.d
  for i in 20: g.step(1./60.)
  check(g.guards[0].hp==60,"挥击未接触提前扣血")
  var now=g.elapsed
  var swing=foe.n.attack
  g.frozen=true
  g._process(.1)
  check(g.elapsed==now and foe.n.attack==swing,"暂停中攻击推进")
  g.frozen=false
  for i in 20: g.step(1./60.)
  if stage==1:
   check(is_equal_approx(foe.d,start) and g.guards[0].hp==45,"汇流后拦截或接触伤害")
  else:
   check(foe.d>start+.6 and g.guards[0].hp==60,"北路士兵跨线拦截")
  foe.n.free()
  g.mobs.clear()
  g.spawn_enemy(1,0)
  var m=g.mobs.back()
  m.d=b.get_baked_length()-.001
  g.step(.0167)
  if stage==2:
   check(g.doors==[10,9],"南门漏怪只扣南门")
   g.doors[0]=1
  else: check(g.gate==19,"汇流共用城防")
  g.state="交战"
  g.wave=12
  g.spawn_enemy(0,0)
  g.mobs.back().d=a.get_baked_length()-.001
  g.step(.0167)
  check(g.state==("城门失守" if stage==2 else "守城成功"),"末波胜负优先级")
  g.free()
 print("REALMS ",problems)
 quit(0 if problems.is_empty() else 1)
