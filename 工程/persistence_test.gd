extends SceneTree
var errors=[]
var ledger_path
func _initialize(): call_deferred("run")
func verify(ok,msg):
 if not ok: errors.append(msg)
func start(slot,resume):
 set_meta("entry",[slot,resume])
 var g=load("res://game.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 if g.sheet=="guide": g.back()
 return g
func run():
 ledger_path=OS.get_cmdline_user_args()[-1]+"/stage"+str(Time.get_ticks_usec())
 set_meta("save_base",ledger_path)
 var g=start(0,false)
 var seed0=g.run_seed
 g.build(1,1)
 g.set_flag(1,0,g.path.get_closest_offset(g.pads[1])+.45)
 g.move_hero(0,12.)
 g.step(.015)
 var pos=g.hero.n.position
 var flag=g.towers[1].flag
 g.begin()
 g.left=0
 g.step(1./60.)
 g.step(.08)
 var before=g.gold
 g.begin()
 var after=g.gold
 verify(after-before==19,"提前奖励")
 g.free()
 g=start(0,true)
 verify(g.wave==1 and g.state=="布阵" and g.gold==before and g.run_seed==seed0,"重新加载准备期")
 verify(g.hero.goal[1]==12. and g.hero.n.position.distance_to(pos)<.7 and g.towers[1].flag==flag,"集结和骑士移动")
 g.begin()
 g.begin()
 verify(g.gold==after,"提前奖励未重复")
 g.left=0
 g.step(.016)
 g.begin()
 g.left=0
 g.step(.016)
 var offered=g.offering.duplicate()
 g.free()
 g=start(0,true)
 verify(g.offering==offered and g.state=="祝福","祝福重开无刷新")
 g.choose_blessing(offered[1])
 g.free()
 g=start(3,false)
 g.begin()
 g.left=0
 g.step(.016)
 verify(g.profile.records[0]==1 and g.profile.runs.size()==2,"无尽独立")
 g.free()
 g=start(0,true)
 verify(g.blessings==[offered[1]] and g.wave==3 and g.offering.is_empty(),"已领奖")
 g.wave=11
 g.begin()
 g.left=0
 g.step(.016)
 g.free()
 g=start(-1,false)
 verify(g.profile.stars[0]==3 and not g.profile.runs.has(0) and g.profile.last==3,"通关保留最高星级")
 g.free()
 var bad=FileAccess.open(ledger_path+".sav",FileAccess.WRITE)
 bad.store_string("意外中断")
 bad.close()
 g=start(-1,false)
 verify(g.ask=="recover" and g.sheet=="confirm","备份提醒")
 g.action(53)
 verify(not g.saving_error and g.sheet=="home","恢复操作")
 g.free()
 g=start(-1,false)
 verify(g.sheet=="home" and g.profile.records[0]==1,"备份可重载")
 g.free()
 print("RESTORE ",errors)
 quit(0 if errors.is_empty() else 1)
