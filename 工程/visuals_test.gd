extends SceneTree
var errors=[]
func expect(ok,what):
 if not ok: errors.append(what)
func _initialize(): call_deferred("run")
func run():
 var game=load("res://main.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.chosen=1
 game.action(0)
 var t=game.towers[1]
 expect(t.has("works") and not t.node.get_node("Launcher").visible,"新建箭塔提前显示")
 game.build(1,0)
 expect(game.gold==200,"重复购买")
 if t.has("works"):
  for j in 36: game.step(1./60)
  var clock=t.works.time
  expect(clock>0 and not t.node.get_node("Launcher").visible,"施工分段错误")
  game.frozen=true
  for j in 30: game._process(1./60)
  expect(clock==t.works.time,"暂停施工")
  game.frozen=false
  game.chosen=1
  game.action(6)
  expect(not game.towers.has(1) and game.gold==256,"施工中出售")
  game.build(1,0)
  game.build(1,0,1)
  for j in 145: game.step(1./60)
  expect(game.towers[1].works==null and game.towers[1].node.get_node("Launcher").visible,"升级及竣工")
 for i in 3:
  var n=game.unit(Vector3.ZERO,false,i)
  expect(n.has_node("Rig"),"怪物缺少关节 "+str(i))
  n.free()
 game.towers[1].cd=99
 var victim=game.unit(Vector3.ZERO)
 game.march(victim,12.,0.)
 var m={n=victim,d=12.,hp=20.,maxhp=20.,armored=false,v=0.}
 game.mobs.append(m)
 game.state="交战"
 game.towers[0].cd=99
 game.shoot(game.towers[0],m)
 expect(m.hp==20 and game.shots[0].n.get_child_count()>1,"命中前扣血或无弹头")
 game.towers[0].cd=99
 for j in 26: game.step(1./60)
 expect(m.hp==8 and m.get("recoil",0.)>0.,"受击反馈")
 game.shoot(game.towers[0],m)
 for j in 26: game.step(1./60)
 expect(game.mobs.is_empty() and not victim.is_queued_for_deletion(),"死亡瞬间消失")
 for j in 180: game.step(1./60)
 expect(victim.is_queued_for_deletion(),"死亡残留")
 game.gold=270
 game.build(3,3)
 game.build(4,2)
 game.state="交战"
 game.towers[3].cd=99
 game.towers[4].cd=99
 for i in 5:
  var n=game.unit(game.pads[3]+Vector3.BACK*(1.34+i*.58),false,i%3)
  game.mobs.append({n=n,d=1.+i,hp=120.,maxhp=120.,armored=false,v=0.})
 game.shoot(game.towers[3],game.mobs[0])
 for j in 30: game.advance_shots(1./60)
 expect(game.mobs[0].hp==45 and game.mobs[3].hp==45 and game.mobs[4].hp==120,"弩炮贯穿数量")
 var first=game.mobs[0]
 game.shoot(game.towers[4],first)
 game.impact(first,100,1,Vector3.RIGHT)
 var saved=game.gold
 for j in 85: game.step(1./60)
 expect(first.hp==-55 and game.shots.is_empty() and game.gold==saved+5,"目标先死时重复命中或奖励")
 print("VISUALS ",errors)
 game.free()
 quit(0 if errors.is_empty() else 1)
