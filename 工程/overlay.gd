extends "res://pages.gd"
func circle_at(p,r,c):
 var arc=PackedVector2Array()
 for i in 81:
  var point=p+Vector3(sin(i*PI/40)*r,.16,cos(i*PI/40)*r)
  if cam.is_position_behind(point): return
  arc.append(screen(point))
 hud.draw_polyline(arc,Color(c),2.,true)
func bars():
 for m in mobs:
  var height=[1.39,1.46,1.09][m.n.kind]*m.n.scale.y
  var p=(screen(m.n.position+Vector3.UP*height)-Vector2(14,8)).round()
  var kind=m.get("type",0)
  var n=68 if kind==6 else 30
  if kind==6: p.x-=19
  hud.draw_rect(Rect2(p-Vector2.ONE,Vector2(n+2,7)),Color("201519"))
  if m.get("recoil",0.)>0.:
   var hp_left=lerp(float(m.hp),float(m.before_hit),m.recoil/.31)
   hud.draw_rect(Rect2(p,Vector2(n*hp_left/m.maxhp,5)),Color("ffdc91"))
  var color="ff6560"
  if m.get("shielded",false): color="c59bff"
  elif m.get("healed",0)>0: color="5affad"
  elif m.get("ice",0)>0: color="90dfff"
  elif m.get("burn",0)>0: color="ff9933"
  hud.draw_rect(Rect2(p,Vector2(n*maxf(m.hp,0.)/m.maxhp,5)),Color(color))
  if kind==6:
   var text="领主 · 护盾 %d 秒"%ceili(m.shield) if m.shielded else "灰烬领主"
   box(Rect2(p.x-40,p.y-31,148,28))
   center_text(p.x-39,p.y-10,146,text,15,GOLD)
 if not hero.is_empty() and hero.hp>0:
  var pos=screen(hero.n.position+Vector3.UP*1.54)
  gem(pos.x,pos.y-12,6,"83ffdc")
  box(Rect2(pos.x-21,pos.y-3,42,6),"173030","163037")
  hud.draw_rect(Rect2(pos.x-20,pos.y-2,40.*hero.hp/hero.maxhp,4),Color("75f5cd"))
  if wall>0 or pointing==-2: circle_at(hero.n.position,WALL_RADIUS,"77ffe4")
func draw_field():
 if state=="布阵":
  for road in routes:
   var length=road.get_baked_length()
   if realm==1 and road!=path: length=road.get_closest_offset(Vector3(-1.2,0,0))
   for i in roundi(length/2.75):
    var d=fmod(elapsed*1.4+i*2.75,length)
    var p=screen(road.sample_baked(d)+Vector3.UP*.24)
    var v=(screen(road.sample_baked(d+.2)+Vector3.UP*.24)-p).normalized()
    for j in [-1,1]: hud.draw_line(p,p-v*7+v.orthogonal()*j*5,Color("fff1bb"),2,true)
 if chosen>=0:
  var radius=range_of(towers[chosen]) if towers.has(chosen) else (FLAG_RADIUS if build_hover==1 else reach[build_hover])
  circle_at(pads[chosen],radius,GOLD)
  hud.draw_arc(screen(pads[chosen]+Vector3.UP*.34),34./zoom,0,TAU,48,Color(GOLD),2.,true)
  if towers.has(chosen) and towers[chosen].kind==1:
   var spot=towers[chosen].flag
   gem_at(routes[spot[0]].sample_baked(spot[1]))
 if chosen==-2:
  for id in [15,16]:
   var spot=rally(id)
   var p=routes[spot[0]].sample_baked(spot[1])
   circle_at(p,1.12,GOLD)
   gem_at(p)
 bars()
 var defense="北门 %d   南门 %d"%doors if realm==2 else "城防 %d"%gate
 var next=wave+1 if state=="布阵" else wave
 box(Rect2(16,15,434,51))
 var count="无尽 · 第 %d 波"%next if endless else "第 %d / %d 波"%[next,wave_count()]
 center_text(24,48,418,"金币 %d    %s    %s"%[gold,defense,count],19)
 box(Rect2(505,0,270,64))
 center_text(505,29,270,Maps.TITLES[realm],22,GOLD,true)
 var tag=state
 if state=="布阵" and wave>0: tag="准备   %d 秒"%ceili(prep)
 if frozen: tag="已暂停"
 center_text(505,53,270,tag,15,PALE)
 btn(818,18,122,"复位视角",10)
 btn(950,18,98,"继续" if frozen else "暂停",11,frozen)
 btn(1058,18,98,"二倍速",12,speed==2)
 btn(1166,18,96,"菜单",29)
 var alive=not hero.is_empty() and hero.hp>0
 var knight="骑士岚" if alive or hero.is_empty() else "复归 %d"%ceili(hero.revive)
 btn(16,653,108,knight,17,pointing==-2,48,alive)
 var shield_tag="盾墙" if wall_cd<=0 else ("护盾 %d"%ceili(wall) if wall>0 else "冷却 %d"%ceili(wall_cd))
 btn(132,653,108,shield_tag,18,wall>0,48,alive and state=="交战" and wall_cd<=0)
 var beacon="烽火" if not pending else ("驻守 %d"%ceili(cooldown) if cooldown>0 else "已调兵")
 btn(248,653,108,beacon,13,chosen==-2,48,not pending and state=="交战")
 if state=="布阵":
  btn(1078,653,184,"提前迎战 +%d 金"%floori(prep) if wave>0 else "迎战第 1 波",14,true,48)
 else:
  box(Rect2(1078,653,184,48))
  center_text(1083,685,174,"余敌  %d"%(left+mobs.size()),19)
 if pointing!=-1:
  panel_text("点击道路移动骑士，右键取消" if pointing==-2 else "在金圈内点选道路调整集结旗，右键取消")
 elif chosen==-2:
  btn(461,653,190,["驻守渡口","驻守汇流口","驻守北线"][realm],15,true,48)
  btn(667,653,190,"驻守南线" if realm==2 else "驻守城门",16,true,48)
 elif chosen>=0 and not towers.has(chosen):
  for i in 4:
   btn(377+i*171,653,163,names[i]+"  %d 金"%costs[i],i,false,48)
   if hover(buttons.back()[0],i): build_hover=i
 elif chosen>=0:
  var b=towers[chosen]
  var k=b.kind
  if b.level==0: btn(382,653,226,"升二级  %d 金"%costs[k],4,true,48)
  if b.level==1: btn(382,653,226,"选分支  %d 金"%int(costs[k]*1.5),7,true,48)
  if b.level==2:
   box(Rect2(382,653,226,48))
   center_text(387,685,216,BRANCHES[k][b.branch-1][0],20,GOLD,true)
  if k!=1: btn(620,653,190,"目标  "+["最前","最强","最快"][b.mode],5,false,48)
  else: btn(620,653,190,"集结旗",19,false,48)
  btn(822,653,220,"出售  %d 金"%floori(b.spent*.7),6,false,48)
 else:
  panel_text(wave_hint(wave+1) if state=="布阵" else ("点金色地基建塔   ·   右键道路调动骑士   ·   空格暂停" if wave==1 else wave_hint(wave)))
 if notice_time>0 and toast_time<=0: popup_line(notice)
func panel_text(text):
 box(Rect2(377,653,678,48))
 center_text(389,684,654,text,17,PALE)
func popup_line(text):
 box(Rect2(362,584,556,43))
 center_text(372,613,536,text,17,GOLD)
func gem_at(p):
 var q=screen(p+Vector3.UP*.23)
 gem(q.x,q.y,10,"75f5cd")
func branches():
 shade()
 var k=towers[chosen].kind
 heading(names[k]+" · 三级改造","选择一项立即建造    ·    费用 %d 金    ·    持有 %d 金"%[int(costs[k]*1.5),gold])
 for i in 2:
  var x=208+i*452
  box(Rect2(x,220,412,237))
  center_text(x,284,412,BRANCHES[k][i][0],29,GOLD,true)
  center_text(x+12,339,388,BRANCHES[k][i][1],18)
  btn(x+102,379,208,"确认改造",8+i,true)
 btn(558,516,164,"取消",49)
func paint():
 buttons.clear()
 if sheet=="branch": branches()
 elif sheet!="" or state in ["祝福","城门失守","守城成功"] or opening: draw_page()
 else: draw_field()
 if toast_time>0 and message!="": popup_line(message)
 if saving_error: center_text(0,710,1280,"无法保存进度，请检查磁盘可用空间。",15,"ffbe9f")
