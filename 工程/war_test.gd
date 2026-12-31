extends SceneTree
var errors=[]
func check(ok,what):
 if not ok: errors.append(what)
func _initialize(): call_deferred("run")
func run():
 var g=load("res://battle.gd").new()
 root.add_child(g)
 if g.wave_count()!=12:
  print("缺少十二波编队")
  g.free()
  quit(1)
  return
 g.landscape()
 g.setup_hero()
 g.gold=10000
 for k in 4:
  for side in 2:
   var i=2*k+side
   var old=g.gold
   g.build(i,k)
   g.build(i,k,1)
   g.build(i,k,2,side+1)
   var b=g.towers[i]
   var spent=int(g.costs[k]*3.5)
   check(g.gold==old-spent and b.branch==side+1,"分支费用")
   g.build(i,k,2,side+1)
   check(g.gold==old-spent,"重复购买")
   g.sell(i)
   check(g.gold==old-spent+floori(spent*.7),"出售返金")
 for number in 12:
  var manifest=g.Waves.manifest(0,number+1,false,256)
  check(manifest.size()==[10,16,21,22,12,21,15,28,39,16,38,41][number],"编队 "+str(number+1))
 for realm in [1,2]:
  for wave in 12:
   var order=g.Waves.manifest(realm,wave+1,false,185)
   check(order[0].route!=order[1].route,"双路进军")
 check(g.Waves.strength(0,19,true)>g.Waves.strength(0,18,true),"无尽成长")
 check(g.Waves.manifest(1,24,true,185).size()>g.Waves.manifest(1,12,true,185).size(),"无尽援兵")
 check(g.Waves.manifest(1,24,true,185)==g.Waves.manifest(1,24,true,185),"固定种子编队")
 g.begin()
 g.left=0
 g.spawn_enemy(0,6)
 var lord=g.mobs[0]
 g.impact(lord,lord.hp*.7,2,Vector3.RIGHT)
 check(g.mobs.size()==3 and lord.shield>0.,"半血召唤")
 var hp=lord.hp
 g.impact(lord,1000,2,Vector3.RIGHT)
 check(lord.hp==hp,"领主护盾")
 for helper in g.mobs.slice(1):
  g.impact(helper,100000,2,Vector3.RIGHT)
 g.step(1./60.)
 check(lord.shield<=0.,"击杀祭司破盾")
 g.impact(lord,100000,2,Vector3.RIGHT)
 g.step(1./60.)
 check(g.state=="布阵","波末布阵")
 var coins=g.gold
 g.begin()
 g.begin()
 check(g.gold==coins+20 and g.wave==2,"提前奖励")
 g.left=0
 var flyer=g.spawn_enemy(0,3,g.hero.d-.4)
 check(not g.valid_target(flyer,3) and g.valid_target(flyer,0) and g.valid_target(flyer,2),"对空限制")
 var start=flyer.d
 check(g.shield() and not g.shield(),"盾墙冷却")
 for j in 30: g.step(1./60.)
 check(flyer.d-start>.9 and g.hero.hp==g.hero.maxhp,"飞行绕过英雄")
 var hp_before=g.hero.hp
 var giant=g.spawn_enemy(0,4,1.)
 g.strike_guard(giant,g.hero)
 check(is_equal_approx(g.hero.hp,hp_before-g.Waves.ENEMIES[4].hit*.5),"盾墙减伤")
 var before=g.wall_cd
 g.frozen=true
 for j in 10: g.step(1./60.)
 check(g.wall_cd==before,"暂停技能冻结")
 g.frozen=false
 g.hero.hp=1
 g.strike_guard(giant,g.hero)
 check(g.hero.revive==20 and not g.hero.n.visible,"英雄死亡")
 for j in 1199: g.advance_friend(g.hero,1./60.)
 check(g.hero.hp<=0,"提前复活")
 g.advance_friend(g.hero,1./60.)
 check(g.hero.hp==g.hero.maxhp and g.hero.n.visible and g.hero.d>g.path.get_baked_length()-1,"英雄复归")
 g.move_hero(0,10.)
 for j in 600: g.advance_friend(g.hero,1./60.)
 check(g.hero.d==10. and not g.hero.moving,"英雄移动")
 g.impact(flyer,100000,2,Vector3.RIGHT)
 giant.d=g.path.get_baked_length()-.001
 g.step(1./60.)
 check(g.gate==17 and g.state=="布阵","巨魔漏怪")
 for j in 1200: g.step(1./60.)
 check(g.wave==3 and g.wave_record.bonus==0,"准备倒计时")
 g.left=0
 for m in g.mobs: g.impact(m,100000,2,Vector3.RIGHT)
 g.step(1./60.)
 check(g.state=="祝福" and g.offering.size()==3 and g.offering[0]!=g.offering[1] and g.offering[1]!=g.offering[2] and g.offering[0]!=g.offering[2],"三选一")
 var boon=g.offering[0]
 var t=g.elapsed
 g.step(1.)
 check(g.elapsed==t and g.choose_blessing(boon) and not g.choose_blessing(boon),"祝福停表与重复选择")
 g.blessings=[2]
 g.begin()
 check(g.call_guards(15) and not g.call_guards(16) and g.cooldown==18. and g.guards.size()==3,"单次调兵与驻守")
 g.left=0
 g.step(.01)
 check(g.guards.is_empty(),"援军清退")
 g.begin()
 g.left=0
 var priest=g.spawn_enemy(0,5,3.)
 var soldier=g.spawn_enemy(0,1,4.)
 soldier.hp=10
 g.priest_heal(priest)
 check(soldier.hp>10,"祭司治疗")
 var boss=g.spawn_enemy(0,6,9.)
 g.impact(boss,100000,0,Vector3.RIGHT)
 for i in 900: g.advance_enemy_skills(1./60.)
 check(not boss.shielded,"领主超时破盾")
 for m in g.mobs: g.impact(m,100000,2,Vector3.RIGHT)
 g.step(.01)
 check(g.mobs.is_empty(),"清场")
 g.state="交战"
 g.wave=12
 g.gate=10
 var end=g.spawn_enemy(0,6,g.path.get_baked_length()-.001)
 g.step(.0167)
 check(g.state=="城门失守" and g.stars()==0 and end.hp==0,"末波领主漏过失败优先")
 g.state="守城成功"
 for amount in [16,8,1]:
  g.gate=amount
  check(g.stars()==(3 if amount==16 else (2 if amount==8 else 1)),"星级")
 g.free()
 print("WAR ",errors)
 quit(0 if errors.is_empty() else 1)
