extends "res://actors.gd"
signal sound_event(key)
signal checkpoint()
const Waves=preload("res://waves.gd")
const Regalia=preload("res://regalia.gd")
const Fx=preload("res://ordnance.gd")
const names=["箭塔","兵营","法师塔","弩炮塔"]
const costs=[80,100,120,150]
const reach=[4.5,2.8,4.7,5.1]
const power=[12,6,42,75]
const delay=[.6,1.,1.5,2.8]
const BRANCHES=[
 [["连弩楼","同时射击两个目标"],["鹰眼楼","射程增加 2.5 米"]],
 [["铁卫营","盾兵基础生命 150"],["长枪营","受击反击 18 点"]],
 [["雷鸣塔","连锁两人，各受 55% 伤害"],["霜语塔","减速 45%，持续 3 秒"]],
 [["破甲弩","移除护甲，持续 5 秒"],["火油弩","每秒灼伤 18 点，持续 4 秒"]]
]
const BOONS=[
 ["疾风","远程塔攻速提高 20%"],
 ["贯日","弩炮多贯穿 2 人"],
 ["烽烟","援军驻守延长 6 秒"],
 ["回春","岚每秒恢复 4 点生命"],
 ["破风","箭塔伤害提高 25%"],
 ["星火","法师塔伤害提高 25%"],
 ["铁壁","士兵生命提高 40%"],
 ["重弩","弩炮伤害提高 25%"],
 ["丰收","此后每波额外获得 20 金"]
]
const WALL_RADIUS=3.6
const PREPARATION=20.
const HERO_HEALTH=220.
const HERO_DAMAGE=23.
const HERO_SPEED=4.5
const HERO_RESPAWN=20.
const HERO_WALL=[6.,30.]
const GUARD_LIFE=60
const GUARD_REVIVE=10.
const FLAG_RADIUS=3.8
var endless=false
var run_seed=256
var blessings=[]
var offering=[]
var stats=[]
var prep=0.
var hero={}
var wall=0.
var wall_cd=0.
var towers={}
var mobs=[]
var shots=[]
var sparks=[]
var fallen=[]
var links=[]
var sequence=0
var gold=360
var gate=20
var doors=[10,10]
var wave=0
var left=0
var timer=0.
var elapsed=0.
var state="布阵"
var speed=1
var frozen=false
var chosen=-1
var demo=false
var guards=[]
var cooldown=0.
var pending=false
var schedule=[]
var wave_record={}
var notice=""
var notice_time=0.

func wave_count():
 return 12
func wave_hint(next_wave):
 return Waves.HINTS[Waves.round_index(maxi(1,next_wave))]
func stars():
 if state!="守城成功" or endless: return 0
 return 3 if gate>=16 else (2 if gate>=8 else 1)
func range_of(b):
 if b.kind==1: return FLAG_RADIUS
 return reach[b.kind]+(2.5 if b.kind==0 and b.branch==2 else 0.)
func wave_cue(s):
 notice=s
 notice_time=3.

func begin():
 if state!="布阵": return
 checkpoint.emit()
 var bonus=floori(prep) if wave>0 else 0
 prep=0.
 wave+=1
 gold+=bonus
 wave_record={wave=wave,gold=gold,leaks=0,damage=0.,kills=0,bonus=bonus}
 schedule=Waves.manifest(realm,wave,endless,run_seed)
 left=schedule.size()
 state="交战"
 timer=0.
 cooldown=0.
 pending=false
 sound_event.emit("wave")
 if bonus>0: wave_cue("提前迎战  +%d 金"%bonus)

func clear_wave():
 gold+=50 if 8 in blessings else 30
 prep=PREPARATION
 state="布阵"
 if not endless and wave==wave_count():
  state="守城成功"
  prep=0.
  sound_event.emit("win")
 elif wave>0 and wave%3==0 and BOONS.size()-blessings.size()>=3:
  var pool=[]
  for id in BOONS.size():
   if id not in blessings: pool.append(id)
  var rng=RandomNumberGenerator.new()
  rng.seed=run_seed+wave*761+realm*563
  offering.clear()
  for j in 3: offering.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))
  state="祝福"
  sound_event.emit("blessing")
 else: wave_cue("清场奖励  +%d 金"%(50 if 8 in blessings else 30))
 for u in guards: u.n.queue_free()
 guards.clear()
 pending=false
 cooldown=0.
 if chosen==-2: chosen=-1
 finish_record()
 checkpoint.emit()
func finish_record():
 if wave_record.is_empty(): return
 wave_record.gold=gold
 wave_record.damage=roundi(wave_record.damage)
 stats.append(wave_record)
 wave_record={}
func choose_blessing(id):
 if state!="祝福" or id not in offering or id in blessings: return false
 blessings.append(id)
 if id==6:
  for b in towers.values():
   for u in b.troop:
    u.hp*=1.4
    u.maxhp*=1.4
 state="布阵"
 offering.clear()
 sound_event.emit("blessing")
 checkpoint.emit()
 return true

func build(i,k,l=0,branch=0,restoring=false):
 if i<0 or i>=pads.size() or k<0 or k>3: return false
 if l not in [0,1,2] or (branch not in [1,2] if l==2 else branch!=0): return false
 var old=towers.get(i)
 if old and (old.level>=l or old.kind!=k or l>old.level+1): return false
 var spent=int(costs[k]*[1.,2.,3.5][l])
 var price=spent-(old.spent if old else 0)
 if not restoring and gold<price: return false
 if old: remove_tower(i)
 if not restoring: gold-=price
 var b={works=null,node=tower(pads[i],k,l),kind=k,level=l,cd=0.,mode=old.mode if old else 0, troop=[],spent=spent,branch=branch,flag=[]}
 towers[i]=b
 if branch>0: Regalia.tower(self,b.node,k,branch)
 if k==0 and not restoring and (not demo or i!=0):
  b.works=preload("res://assembly.gd").new(b.node)
 if k==1:
  var flag=old.flag if old else nearest_path(pads[i])
  set_flag(i,flag[0],flag[1])
 if not restoring: sound_event.emit("build")
 return true
func remove_tower(i):
 var b=towers[i]
 b.node.queue_free()
 for u in b.troop: u.n.queue_free()
 towers.erase(i)
func sell(i):
 if not towers.has(i): return false
 gold+=floori(towers[i].spent*.7)
 remove_tower(i)
 if chosen==i: chosen=-1
 return true
func nearest_path(p):
 var ri=0
 if routes.size()>1 and routes[1].get_closest_point(p).distance_squared_to(p)<path.get_closest_point(p).distance_squared_to(p): ri=1
 return [ri,routes[ri].get_closest_offset(p)]
func set_flag(i,ri,d,instant=false):
 if not towers.has(i) or towers[i].kind!=1 or ri<0 or ri>=routes.size(): return false
 var road=routes[ri]
 d=clampf(d,.9,road.get_baked_length()-.9)
 if road.sample_baked(d).distance_to(pads[i])>FLAG_RADIUS: return false
 var b=towers[i]
 b.flag=[ri,d]
 if b.troop.is_empty(): deploy(b.troop,d,b.level,ri,b.branch)
 else:
  for j in 3:
   var u=b.troop[j]
   u.goal=[ri,d+(j-1)*.68]
   if instant:
    u.d=u.goal[1]
    u.route=ri
    u.moving=false
    place_friend(u)
 return true
func rally(id):
 var ri=1 if realm==2 and id==16 else 0
 var d=routes[ri].get_baked_length()-2.
 if realm==2: d-=4.
 elif id==15:
  d=16. if realm==0 else path.get_closest_offset(Vector3(.2,0,0))
 return [ri,d]
func call_guards(id):
 if state!="交战" or pending or id not in [15,16]: return false
 var spot=rally(id)
 deploy(guards,spot[1],0,spot[0])
 pending=true
 cooldown=18. if 2 in blessings else 12.
 chosen=-1
 sound_event.emit("shield")
 return true
func place_friend(u):
 march(u.n,u.d,elapsed,u.route)
 u.n.position+=u.n.basis.x.normalized()*.235
 u.n.rotation.y+=PI
func soldier_at(route,d,hp,branch=0):
 var n=unit(routes[route].sample_baked(d),true)
 var u={n=n,d=d,route=route,hp=hp,maxhp=hp,revive=0.,cd=.26,brace=0.,hurt=0.,goal=[route,d],moving=false,knight=false,branch=branch}
 place_friend(u)
 return u
func deploy(arr,d,l=0,route=0,branch=0):
 var road=routes[route]
 var hp=150 if branch==1 else GUARD_LIFE+30*mini(1,l)
 if 6 in blessings: hp*=1.4
 for j in 3:
  var pos=clampf(d+(j-1)*.68,.1,road.get_baked_length()-.12)
  arr.append(soldier_at(route,pos,hp,branch))
func setup_hero(route=0,d=-1.):
 if not hero.is_empty(): hero.n.queue_free()
 var place=d if d>=0. else routes[route].get_baked_length()-2.85
 hero=soldier_at(route,place,HERO_HEALTH)
 hero.knight=true
 hero.n.scale*=1.23
 Regalia.knight(self,hero.n)
func move_hero(route,d):
 if hero.is_empty() or hero.hp<=0 or route<0 or route>=routes.size(): return false
 hero.goal=[route,clampf(d,.2,routes[route].get_baked_length()-.2)]
 return true
func shield():
 if state!="交战" or hero.is_empty() or hero.hp<=0 or wall_cd>0: return false
 wall=HERO_WALL[0]
 wall_cd=HERO_WALL[1]
 sound_event.emit("shield")
 return true
func advance_friend(u,dt):
 u.cd-=dt
 if u.hp<=0:
  u.revive=maxf(0.,u.revive-dt)
  if u.revive>0.: return
  u.hp=u.maxhp
  u.n.show()
  if u.knight:
   u.d=routes[u.route].get_baked_length()-.75
   u.goal=[u.route,u.d]
   u.moving=false
   place_friend(u)
 if u.knight and 3 in blessings: u.hp=minf(u.maxhp,u.hp+dt*4.)
 var ri=u.goal[0]
 var dest=u.goal[1]
 if ri==u.route and is_equal_approx(u.d,dest):
  if u.moving:
   u.moving=false
   place_friend(u)
  return
 var rate=(HERO_SPEED if u.knight else 3.2)*dt
 var n=u.n
 var old=n.position
 var point=routes[ri].sample_baked(dest)+Vector3.UP*.079
 if ri!=u.route and old.slide(Vector3.UP).distance_to(point.slide(Vector3.UP))>rate:
  n.position=old.move_toward(point,rate)
  if realm==2: n.position.y=.19
 else:
  if ri!=u.route: u.d=dest
  u.route=ri
  u.d=move_toward(u.d,dest,rate)
  place_friend(u)
 u.moving=ri!=u.route or not is_equal_approx(u.d,dest)
 if u.moving:
  var stride=(n.position-old).slide(Vector3.UP)
  if stride.length_squared()>.000001: n.rotation.y=Vector3.FORWARD.signed_angle_to(stride.normalized(),Vector3.UP)
  for leg in 2: n.get_child(leg).rotation.x=sin(elapsed*15.)*(.51 if leg else -.51)

func spawn_enemy(route,kind,d=0.):
 var spec=Waves.ENEMIES[kind]
 var hp=roundi(spec.hp*Waves.strength(realm,wave,endless))
 var n=unit(routes[route].sample_baked(d),false,spec.model)
 n.lane=[.0,-.34,.32][sequence%3]
 n.lateral=n.lane
 sequence+=1
 n.scale*=spec.size
 if kind>=3: Regalia.enemy(self,n,kind)
 var m={n=n,d=d,route=route,hp=hp,maxhp=hp,armored=spec.armor>0,v=spec.speed,type=kind,fly=kind==3,
  shielded=false,shield=0.,summoned=false,helpers=[],heal=Waves.HEAL_INTERVAL,ice=0.,burn=0.,exposed=0.,recoil=0.,incoming=0.}
 mobs.append(m)
 move_model(m,route)
 return m
func move_model(m,ri):
 march(m.n,m.d,elapsed,ri)
 var kind=m.get("type",0)
 if kind==3: m.n.position.y+=1.15+.082*sin(elapsed*4.+m.d)
 if kind>=3: Regalia.pose(m.n,kind,elapsed)

func valid_target(m,k):
 if m.hp<=0 or m.get("shielded",false): return false
 return not (k==3 and m.get("fly",false))
func find_target(b,skip=null):
 var target=null
 var best=-1.
 var radius=range_of(b)
 for m in mobs:
  if not valid_target(m,b.kind) or m.hp<=m.get("incoming",0.) or (skip!=null and m.n==skip.n): continue
  if (m.n.position-b.node.position).slide(Vector3.UP).length_squared()>radius*radius: continue
  var score=m.d/routes[m.get("route",0)].get_baked_length()
  if b.mode==1: score=m.hp
  elif b.mode==2: score=m.v
  if score>best:
   best=score
   target=m
 return target
func tower_attack(b):
 var first=find_target(b)
 if not first: return
 shoot(b,first)
 if b.kind==0 and b.branch==1:
  var second=find_target(b,first)
  if second: shoot(b,second)
 if b.branch: Regalia.launch(b.node)
 sound_event.emit(["arrow","","magic","bolt"][b.kind])

func armor_factor(m,k):
 if k==2 or m.get("exposed",0.)>0.: return 1.
 if not m.has("type"): return .55 if m.armored else 1.
 return 1.-Waves.ENEMIES[m.type].armor
func shoot(b,e):
 var k=b.kind
 var start=b.node.position+Vector3.UP*2.34
 var end=e.n.position+Vector3.UP*.45
 if b.node.has_node("Launcher"):
  var launcher=b.node.get_node("Launcher")
  launcher.rotation.y=atan2(start.x-end.x,start.z-end.z)
  var distance=min(.96,start.slide(Vector3.UP).distance_to(end.slide(Vector3.UP))*.64)
  start=launcher.global_position-launcher.global_basis.z*distance
 if k==2: start.y=2.87+.26*b.level
 var hits=[e]
 if k==3:
  var dir=(end-b.node.position).slide(Vector3.UP).normalized()
  var limit=6 if 1 in blessings else 4
  for m in mobs:
   if m.n==e.n or not valid_target(m,k): continue
   var v=(m.n.position-b.node.position).slide(Vector3.UP)
   if v.dot(dir)>0 and v.length()<range_of(b) and abs(v.cross(dir).y)<.55:
    hits.append(m)
    if hits.size()>=limit: break
  hits.sort_custom(func(x,y):return x.n.position.distance_squared_to(start)<y.n.position.distance_squared_to(start))
 var s=Fx.fire(self,k,start,hits)
 s.damage=power[k]*(1.+.5*mini(1,b.level))
 if [4,-1,5,7][k] in blessings: s.damage*=1.25
 s.next=0
 s.branch=b.branch
 s.times=[]
 s.reserved=[]
 for m in hits:
  var dmg=s.damage*armor_factor(m,k)
  m.incoming=m.get("incoming",0.)+dmg
  s.reserved.append(dmg)
  var fraction=clamp(start.distance_to(m.n.position)/max(.01,start.distance_to(hits.back().n.position)),.1,1.)
  s.times.append(fraction)
 shots.append(s)
 b.cd=delay[k]/(1.2 if 0 in blessings else 1.)
func impact(m,damage,kind,dir,feedback=true):
 if m.hp<=0 or m.get("shielded",false): return
 var before=m.hp
 m.hp-=damage
 if m.get("type",-1)==6 and not m.summoned and m.hp<=m.maxhp*.5:
  m.hp=m.maxhp*.5
  m.summoned=true
  m.shielded=true
  m.shield=Waves.BARRIER_SECONDS
  for j in [-1,1]:
   var d=clampf(m.d+j*1.08,0.,routes[m.route].get_baked_length()-.28)
   var assistant=spawn_enemy(m.route,5,d)
   m.helpers.append(assistant)
   beam(m,assistant,"ff742f")
  wave_cue("领主召唤祭司！击败两名随从可提前破盾")
  sound_event.emit("shield")
 if not wave_record.is_empty(): wave_record.damage+=before-maxf(0.,m.hp)
 if not feedback and m.hp>0: return
 m.before_hit=before
 m.recoil=.31
 m.impulse=dir
 m.n.hit(dir,kind==2)
 var chest=m.n.position+Vector3.UP*(.64 if m.n.kind==2 else .8)*m.n.scale.y
 sparks.append(Fx.burst(self,chest,dir,kind,m.hp<=0))
 sound_event.emit("kill" if m.hp<=0 else "hit")
func beam(a,b,tint):
 var p=a.n.position+Vector3.UP*.8*a.n.scale.y
 var q=b.n.position+Vector3.UP*.8*b.n.scale.y
 var line=part((p+q)*.5,Vector3(.042,.042,maxf(.01,p.distance_to(q))),tint,0,0,self)
 if p.distance_squared_to(q)>.0001: line.look_at(q,Vector3.UP if p.slide(Vector3.UP).distance_to(q.slide(Vector3.UP))>.001 else Vector3.RIGHT)
 links.append({n=line,time=.24})
func chain_lightning(victim,damage):
 var hit=[victim.n]
 var last=victim
 for i in 2:
  var target=null
  var nearest=2.9*2.9
  for m in mobs:
   if not valid_target(m,2) or m.n in hit: continue
   var dist=last.n.position.distance_squared_to(m.n.position)
   if dist<nearest:
    target=m
    nearest=dist
  if not target: break
  beam(last,target,"74fff1")
  hit.append(target.n)
  impact(target,damage*.55,2,(target.n.position-last.n.position).normalized())
  last=target
func advance_effects(dt):
 for l in links.duplicate():
  l.time-=dt
  if l.time<=0.:
   l.n.queue_free()
   links.erase(l)
 for s in sparks.duplicate():
  if Fx.flicker(s,dt): sparks.erase(s)
 for dead in fallen.duplicate():
  dead.time+=dt
  if dead.time<1.85:
   if dead.drop>0.: dead.n.position.y=dead.ground+dead.drop*(1.-smoothstep(.025,.63,dead.time))
   dead.n.collapse(dead.time,dead.dir)
  else:
   dead.n.queue_free()
   fallen.erase(dead)
func advance_shots(dt):
 for s in shots.duplicate():
  var dir=Fx.advance(s,dt)
  while s.next<s.hits.size() and s.t>=s.times[s.next]:
   var m=s.hits[s.next]
   var reserved=s.reserved[s.next]
   s.next+=1
   if m.hp<=0 or not is_instance_valid(m.n): continue
   m.incoming=max(0.,m.incoming-reserved)
   if m.get("shielded",false): continue
   if s.kind==3 and s.branch==1: m.exposed=5.
   if s.kind==3 and s.branch==2: m.burn=4.
   if s.kind==2 and s.branch==2: m.ice=3.
   var damage=s.damage*armor_factor(m,s.kind)
   impact(m,damage,s.kind,dir.slide(Vector3.UP).normalized())
   if s.kind==2 and s.branch==1: chain_lightning(m,s.damage)
  if s.t>=1.:
   s.n.queue_free()
   s.trail.queue_free()
   shots.erase(s)

func priest_heal(m):
 var target=null
 var wounded=1.
 for other in mobs:
  if other.n==m.n or other.hp<=0 or other.get("shielded",false): continue
  if other.n.position.distance_squared_to(m.n.position)>Waves.HEAL_RADIUS*Waves.HEAL_RADIUS: continue
  var ratio=float(other.hp)/other.maxhp
  if ratio<wounded:
   target=other
   wounded=ratio
 if target:
  target.hp=minf(target.maxhp,target.hp+ceilf(target.maxhp*Waves.HEAL_FRACTION))
  target.recoil=0.
  target.healed=.55
  beam(m,target,"74fff1")
  if notice_time<=0.: wave_cue("祭司正在治疗附近的敌军")
func advance_enemy_skills(dt):
 for m in mobs:
  if m.hp<=0: continue
  if m.get("burn",0.)>0.:
   var amount=minf(dt,m.burn)
   m.burn-=amount
   impact(m,amount*18.,3,Vector3.RIGHT,false)
  if m.hp<=0: continue
  if m.get("ice",0.)>0.: m.ice=maxf(0.,m.ice-dt)
  if m.get("healed",0.)>0.: m.healed=maxf(0.,m.healed-dt)
  if m.get("exposed",0.)>0.: m.exposed=maxf(0.,m.exposed-dt)
  if m.get("type",-1)==5:
   m.heal-=dt
   if m.heal<=0.:
    priest_heal(m)
    m.heal=Waves.HEAL_INTERVAL
  elif m.get("shielded",false):
   m.shield-=dt
   if m.shield<=.00001 or (m.helpers[0].hp<=0 and m.helpers[1].hp<=0):
    m.shield=0.
    m.shielded=false
    wave_cue("护盾已碎，集火灰烬领主")
    sound_event.emit("shield")

func melee_blocks(army,dt):
 var blocked={}
 for u in army:
  if u.hp<=0 or u.moving: continue
  var melee=false
  for m in mobs:
   if m.hp<=0 or blocked.has(m.n) or m.get("fly",false): continue
   if u.route!=m.get("route",0) and realm!=1: continue
   var separation=m.n.position-u.n.position
   if separation.length_squared()>.75 or separation.dot(u.n.basis.z.normalized())>.17: continue
   blocked[m.n]=u
   melee=true
   if u.cd<=0:
    var damage=HERO_DAMAGE if u.knight else power[1]
    impact(m,damage,1,separation.slide(Vector3.UP).normalized())
    u.cd=.82 if u.knight else delay[1]
   break
  if not melee: u.cd=maxf(.26,u.cd)
  guard_pose(u,dt,melee,elapsed)
 return blocked
func strike_guard(m,u):
 var point=u.n.position+Vector3.UP*.628-u.n.basis.z*.24
 var direction=(point-m.n.position).slide(Vector3.UP).normalized()
 sparks.append(Fx.burst(self,point,direction,1,false))
 u.hurt=.32
 var damage=float(Waves.ENEMIES[m.get("type",0)].hit)
 if wall>0. and hero.n.position.distance_to(u.n.position)<=WALL_RADIUS: damage*=.5
 u.hp=maxf(0.,u.hp-damage)
 if u.branch==2: impact(m,18.,1,-direction)
 if u.hp<=0:
  u.n.hide()
  u.revive=HERO_RESPAWN if u.knight else GUARD_REVIVE
  if u.knight: wall=0.
func retire(m):
 gold+=Waves.ENEMIES[m.get("type",0)].gold
 if not wave_record.is_empty(): wave_record.kills+=1
 mobs.erase(m)
 m.n.break_apart()
 var drop=m.n.position.y-.08 if m.get("fly",false) else 0.
 fallen.append({n=m.n,time=0.,dir=m.get("impulse",Vector3.RIGHT),drop=drop,ground=.08})
func leak(m,ri):
 var damage=Waves.ENEMIES[m.get("type",0)].leak
 if not wave_record.is_empty(): wave_record.leaks+=1
 if realm==2:
  doors[ri]=maxi(0,doors[ri]-damage)
  gate=doors[0]+doors[1]
 else: gate=maxi(0,gate-damage)
 mobs.erase(m)
 m.hp=0
 m.n.queue_free()
 sound_event.emit("hit")
func advance_enemy(m,blocked,dt):
 var ri=m.get("route",0)
 var u=blocked.get(m.n)
 m.n.engage(u.n.global_position if u else null)
 var lane=-.18
 if not u:
  var stagger=smoothstep(.04,.31,m.get("recoil",0.))
  var rate=m.v*(.55 if m.get("ice",0.)>0. else 1.)
  m.d+=dt*rate*(1.-stagger*(.18 if m.armored else .39))
  lane=m.n.lane
  for front in mobs:
   if front.n==m.n or front.hp<=0 or front.get("route",0)!=ri: continue
   var gap=front.d-m.d
   if gap<-.32 or gap>1.45 or m.v<=front.v and not blocked.has(front.n): continue
   if abs(lane-front.n.lateral)<.47:
    lane=.405 if front.n.lateral<=0. else -.405
    break
 m.n.lateral=move_toward(m.n.lateral,lane,dt*1.6)
 move_model(m,ri)
 if u and m.n.contact: strike_guard(m,u)
 m.recoil=maxf(0.,m.get("recoil",0.)-dt)
 m.n.recover(dt)
 if m.hp<=0: retire(m)
 elif m.d>=routes[ri].get_baked_length(): leak(m,ri)
func step(dt):
 if frozen or state=="祝福": return
 elapsed+=dt
 notice_time=maxf(0.,notice_time-dt)
 advance_effects(dt)
 advance_shots(dt)
 if realm==0: water.set_shader_parameter("clock",elapsed*.53)
 else: art.tick(self,elapsed)
 wall=maxf(0.,wall-dt)
 wall_cd=maxf(0.,wall_cd-dt)
 if cooldown>0.:
  cooldown=maxf(0.,cooldown-dt)
  if cooldown<=.00001:
   for u in guards: u.n.queue_free()
   guards.clear()
 var army=guards.duplicate()
 for b in towers.values():
  if b.works!=null and b.works.advance(dt): b.works=null
  if b.branch>0: Regalia.update_tower(b.node,dt)
  if b.kind==1: army.append_array(b.troop)
  b.cd=maxf(0.,b.cd-dt)
 if not hero.is_empty(): army.append(hero)
 for u in army: advance_friend(u,dt)
 if state=="布阵" and wave>0:
  prep=maxf(0.,prep-dt)
  if prep<=.00001: begin()
 if state!="交战": return
 timer-=dt
 if left>0 and timer<=.00001:
  var next=schedule[-left]
  spawn_enemy(next.route,next.type)
  left-=1
  timer=next.gap
 advance_enemy_skills(dt)
 for b in towers.values():
  if b.works==null and b.kind!=1 and b.cd<=.00001: tower_attack(b)
 var blocked=melee_blocks(army,dt)
 for m in mobs.duplicate():
  if m.hp<=0: retire(m)
  else: advance_enemy(m,blocked,dt)
 if gate<=0 or (realm==2 and 0 in doors):
  gate=0
  state="城门失守"
  for s in shots:
   s.n.queue_free()
   s.trail.queue_free()
  shots.clear()
  sound_event.emit("loss")
  finish_record()
  checkpoint.emit()
 elif left==0 and mobs.is_empty():
  clear_wave()

