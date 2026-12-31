extends "res://world.gd"

const GOLD="ffda8b"
const INK="0b1a20f7"
const IVORY="fff2d4"
const PALE="c0d6d3"
const STORIES=["扼住渡口，守住通往山关的旧商道。","南北敌军将在冰河汇合，守住修道院。","南北两门各有十点城防，失去任一门即败。"]
const GUIDES=[
 ["守住山关","每波结束获得 30 金币。准备期内提前迎战，每剩一整秒多得 1 金。","点金色地基建塔，点已有塔升级或出售。二级塔可再选择一条分支。"],
 ["调动防线","点「骑士岚」后点路面，或直接右键路面下令。盾墙保护附近友军。","点兵营再选「集结旗」可调整驻地。交战时「烽火」可调三名援军，每波一次。"],
 ["亡灵来袭","箭塔和法师塔能对空。第 3、6、9 波后选择祝福。同一祝福不重复。","领主半血召唤两名祭司。击败祭司可破盾。巨魔漏过扣 3 点，领主扣 10 点。"],
 ["镜头与存档","滚轮缩放，中键拖动旋转，方向键移动，空格暂停。按 F 隐藏界面，F11 全屏。","按 Tab 选关，按 Esc 打开菜单。按地图和模式分别自动保存，交战中退出回到本波准备期。"]]
const THREATS=["数量多，适合在弯道拦截后用弩炮贯穿。","物理抗性很高，法术可以穿透护甲。","脚程极快，优先使用锁定最快目标的箭塔。","飞越盾兵和骑士，只有箭塔、法师塔能够对空。","冲击城门造成三点损失，在兵营附近开启盾墙。","持续治疗附近的伤兵，尽量提前集火。","半血召唤两名祭司，击败祭司可提前解除护盾。"]
const TROOPS=preload("res://waves.gd")
func screen(p): return cam.unproject_position(p)
func box(r,c=INK,edge="887755"):
 hud.draw_rect(r,Color(c))
 hud.draw_rect(r,Color(edge),false,1.)
func rule(x,y,w,color="a38a5b83"):
 hud.draw_line(Vector2(x,y),Vector2(x+w,y),Color(color),1.)
func gem(x,y,r,col=GOLD):
 var pts=PackedVector2Array()
 for d in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
  pts.append(Vector2(x,y)+d*r)
 hud.draw_colored_polygon(pts,Color(col))
func label(p,s,size=18,c=IVORY,w=-1,align=HORIZONTAL_ALIGNMENT_CENTER,headline=false):
 var f=serif if headline else font
 var px=int(round(size*(1.25 if profile.large and size<=22 else 1.)))
 if w>0:
  while px>13 and f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w: px-=1
  if f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x>w+1. and not s in debug_overflows: debug_overflows.append(s)
 hud.draw_string(f,p,s,align if w>0 else HORIZONTAL_ALIGNMENT_LEFT,w,px,Color(c))
func center_text(x,y,w,s,size=18,col=IVORY,title=false):
 label(Vector2(x,y),s,size,col,w,HORIZONTAL_ALIGNMENT_CENTER,title)
func left_text(x,y,w,s,size=18,col=IVORY,title=false):
 label(Vector2(x,y),s,size,col,w,HORIZONTAL_ALIGNMENT_LEFT,title)
func hover(r,id):
 return focus_id==id or r.has_point(hud.get_local_mouse_position())
func btn(x,y,w,s,id,active=false,h=44,enabled=true):
 var r=Rect2(x,y,w,h)
 var hot=hover(r,id) and enabled
 var fill="162931fc" if enabled else "102025ef"
 if active: fill="7c421f" if not hot else "955326"
 elif hot: fill="28454afc"
 box(r,fill,"ffe29d" if hot or active else ("96805c" if enabled else "45595b"))
 if hot: hud.draw_rect(r.grow(-4.),Color("eed2a277"),false,1.)
 center_text(x+6,y+h*.5+7,w-12,s,18,IVORY if enabled else "aec2c1")
 if enabled: buttons.append([r,id])
func crest(x,y,scale_factor):
 var off=Vector2(x,y)
 var lines=[[-27,-25],[0,-32],[27,-25],[26,1],[19,15],[0,30],[-19,15],[-26,1],[-27,-25]]
 var outline=PackedVector2Array()
 for q in lines: outline.append(off+Vector2(q[0],q[1])*scale_factor)
 hud.draw_polyline(outline,Color(GOLD),1.6,true)
 for k in 3:
  var h=y+(-19+10*k)*scale_factor
  var edge=(8+4*k)*scale_factor
  hud.draw_polyline(PackedVector2Array([Vector2(x-edge,h+edge),Vector2(x,h),Vector2(x+edge,h+edge)]),Color(GOLD),2.,true)
 hud.draw_line(Vector2(x,y-12*scale_factor),Vector2(x,y+19*scale_factor),Color(GOLD),2.)
func shade():
 hud.draw_rect(Rect2(0,0,1280,720),Color("040e14d9"))
func heading(text,subtitle=""):
 center_text(0,91,1280,text,36,GOLD,true)
 rule(390,114,235)
 gem(640,114,5)
 rule(655,114,235)
 if subtitle!="": center_text(80,151,1120,subtitle,17,PALE)
func show_stars(x,y,n):
 for i in 3:
  var points=PackedVector2Array()
  for j in 10:
   points.append(Vector2(x+i*30,y)+Vector2.UP.rotated(j*PI/5.)*(11 if j%2==0 else 5.1))
  hud.draw_colored_polygon(points,Color(GOLD if i<n else "607075"))
func home_page():
 for i in 86:
  var a=1.-smoothstep(.35,1.,i/85.)
  hud.draw_rect(Rect2(i*9,0,9,720),Color(.016,.053,.066,.93*a))
 hud.draw_rect(Rect2(30,31,1220,658),Color("e2c47e55"),false,1.)
 crest(221,107,.85)
 center_text(54,220,334,"雾 松 关",75,"ffe7b1",true)
 rule(99,246,107)
 gem(221,246,5)
 rule(236,246,107)
 var has=profile.runs.has(profile.last)
 var choices=[[41,"继续守城"],[42,"战役地图"],[43,"无尽挑战"],[44,"战地图鉴"],[45,"游戏设置"],[46,"退出游戏"]]
 if not has: choices.pop_front()
 for j in choices.size():
  var item=choices[j]
  var y=280+j*54
  var r=Rect2(86,y,270,46)
  var hot=hover(r,item[0])
  if hot or j==0:
   box(r,"864a24f2" if hot else "293733e8","e5c183")
   gem(113,y+23,4)
   gem(329,y+23,4)
  else: rule(110,y+45,222,"b2a47b4a")
  center_text(99,y+31,244,item[1],21,GOLD if hot else IVORY,true)
  buttons.append([r,item[0]])
 if has:
  var key=profile.last
  center_text(53,636,336,Maps.TITLES[key%3]+(" · 无尽" if key>=3 else "")+"   第 %d 波"%resume_wave(key),16,PALE)
 else: center_text(40,610,364,"亡灵越过北境，旧商道告急。",16,PALE)
 btn(1082,618,138,"守关指南",47)
func resume_wave(slot):
 var item=profile.runs[slot]
 return item.wave+(1 if item.state=="布阵" else 0)
func map_page():
 shade()
 heading("无尽挑战" if list_endless else "战役地图","每轮提高敌军强度，记录本机最高守住的波次" if list_endless else "每关十二波   ·   城防剩余 16 点获三星，8 点获二星，守住关门获一星")
 var tones=["f7cb83","b6e4ff","ffae82"]
 for i in 3:
  var x=76+380*i
  var r=Rect2(x,182,368,317)
  var chosen_map=selected_map==i
  var hot=hover(r,30+i)
  var edge=GOLD if chosen_map or hot else "67634e"
  box(r,"20383c" if chosen_map or hot else INK,edge)
  hud.draw_texture_rect(covers[i],Rect2(x+2,184,364,182),false)
  if chosen_map: hud.draw_rect(Rect2(x,495,368,4),Color(edge))
  left_text(x+20,408,205,Maps.TITLES[i],24,tones[i],true)
  if not list_endless: show_stars(x+261,400,profile.stars[i])
  else: center_text(x+231,405,128,"最高 %d 波"%profile.records[i],16,GOLD)
  left_text(x+20,441,332,STORIES[i],16,IVORY)
  var slot=i+(3 if list_endless else 0)
  left_text(x+20,476,325,"已存至第 %d 波"%resume_wave(slot) if profile.runs.has(slot) else ["单路渡口","双路合流","双门防守"][i],16,PALE)
  buttons.append([r,30+i])
 var has=profile.runs.has(selected_map+(3 if list_endless else 0))
 center_text(40,550,1200,"进入其他地图会保留目前战局的备战存档。" if not at_title else "每张地图分别保存战役与无尽进度。",17,PALE)
 btn(367,590,164,"返回",49)
 btn(552,590,176,"重新挑战" if has else "进入关卡",33,not has)
 if has: btn(749,590,164,"继续本关",50,true)
 else: btn(749,590,164,"守关指南",47)
func codex_page():
 shade()
 heading("战地图鉴")
 for i in 3: btn(384+i*174,136,164,["亡灵军团","防御工事","骑士与祝福"][i],60+i,codex_tab==i)
 box(Rect2(106,207,1068,380))
 if codex_tab==0:
  for i in TROOPS.ENEMIES.size():
   var e=TROOPS.ENEMIES[i]
   var y=247+50*i
   left_text(134,y,132,e.title,19,GOLD,true)
   left_text(275,y,310,"生命 %d   护甲 %d%%   漏过扣 %d"%( [e.hp,roundi(100*e.armor),e.leak] ),16,PALE)
   left_text(609,y,540,THREATS[i],17)
   if i<6: rule(132,y+16,1008,"9a966333")
  center_text(140,616,1000,"表中为基础值。生命随波次增长，护甲只抵挡物理伤害。",16,PALE)
 elif codex_tab==1:
  for i in 4:
   var y=244+i*91
   left_text(133,y,162,names[i]+"  %d 金"%costs[i],19,GOLD,true)
   left_text(133,y+30,170,["物理 · 对空","盾兵 · 阻挡","法术 · 对空","物理 · 贯穿"][i],16,PALE)
   for j in 2:
    var b=BRANCHES[i][j]
    var x=337+403*j
    left_text(x,y,372,b[0],18,GOLD)
    left_text(x,y+30,372,b[1],16)
   if i!=3: rule(132,y+53,1008,"9a966340")
  center_text(100,616,1080,"二级费用等于造价，攻击或驻军生命增加 50%。三级分支二选一，费用为造价的 1.5 倍。",16,PALE)
 else:
  left_text(134,250,1015,"骑士岚    盾墙在 6 秒内减免附近友军一半伤害，冷却 30 秒。阵亡后 20 秒在城门复归。",18,IVORY)
  for i in BOONS.size():
   var x=137+346*(i%3)
   var y=320+88*floori(i/3.)
   left_text(x,y,316,BOONS[i][0],18,GOLD,true)
   left_text(x,y+31,316,BOONS[i][1],16,PALE)
  center_text(90,616,1100,"第三、六、九波结束后选择。本局生效，同一祝福不能叠加。",16,PALE)
 btn(554,642,172,"返回",49)
func guide_page():
 shade()
 heading("守关指南")
 for i in GUIDES.size():
  var row=GUIDES[i]
  var y=176+109*i
  left_text(126,y+18,188,row[0],23,GOLD,true)
  left_text(309,y,856,row[1],17,IVORY)
  left_text(309,y+37,856,row[2],17,PALE)
  rule(124,y+68,1032)
 btn(548,619,184,"知道了",49,true)
func settings_page():
 shade()
 heading("游戏设置","即时生效，自动保存在本机")
 box(Rect2(322,188,636,360))
 for i in 4: left_text(363,250+81*i,132,["音量","画面质量","受击震动","界面字号"][i],19,GOLD,true)
 btn(527,219,80,"－",70)
 center_text(611,250,214,"%d%%"%roundi(profile.volume*100),20)
 btn(830,219,80,"＋",71)
 for j in 3: btn(527+j*131,300,121,["流畅","均衡","精细"][j],72+j,profile.quality==j)
 for i in 2:
  btn(527+i*196,381,186,["关闭","开启"][i],75+i,int(profile.shake)==i)
  btn(527+i*196,462,186,["标准","放大 125%"][i],77+i,int(profile.large)==i)
 center_text(100,589,1080,["降低阴影、粒子与三维分辨率，保留中文界面和技能提示。","保留阴影和环境遮蔽，减少雾与粒子。","开启体积雾、软阴影和抗锯齿，优先画面细节。"][profile.quality],17,PALE)
 btn(554,625,172,"返回",49)
func blessing_page():
 shade()
 heading("选择祝福","已守住第 %d 波，时间暂停。选择一项，本局生效，同名祝福不叠加。"%wave)
 for i in offering.size():
  var x=88+373*i
  var boon=BOONS[offering[i]]
  box(Rect2(x,217,358,266),"11272d","c69f62")
  gem(x+179,259,10)
  center_text(x+10,320,338,boon[0],27,GOLD,true)
  center_text(x+18,371,322,boon[1],18)
  btn(x+81,403,196,"选择此项",80+i,true)
 var taken=[]
 for i in blessings: taken.append(BOONS[i][0])
 center_text(0,550,1280,"已获祝福    "+"   ·   ".join(taken) if taken.size() else "这是本局的第一道祝福",17,PALE)
func outcome_page():
 shade()
 var won=state=="守城成功"
 heading(state if not endless else "无尽战报",Maps.TITLES[realm]+"    ·    "+("守住 %d 波"%max(0,wave-1) if endless else "第 %d 波"%wave))
 if won:
  show_stars(610,191,stars())
  center_text(50,239,1180,["商道重开，寒鸦修道院送来求援信。","钟声越过冰河，南方的熔火王庭仍在苦战。","双门未破，灰烬军团撤出了山关。"][realm],21,GOLD,true)
 elif endless: center_text(80,223,1120,"本关最高纪录   %d 波"%profile.records[realm],24,GOLD,true)
 else: center_text(80,223,1120,"援军已撤回营地。调整防线，再守一次。",21,GOLD,true)
 var kills=0
 var damage=0.
 var leaks=0
 for row in stats:
  kills+=row.kills
  damage+=row.damage
  leaks+=row.leaks
 box(Rect2(255,287,770,151))
 for j in 4:
  var x=265+j*188
  center_text(x,340,184,["击败敌军","造成伤害","漏过敌军","剩余金币"][j],17,PALE)
  center_text(x,402,184,str([kills,int(damage),leaks,gold][j]),32,GOLD,true)
 var text="战役星级已记录" if won else "本次战斗结束"
 if won and not 0 in profile.stars: text="三地守卫成功   ·   战役通关"
 center_text(120,495,1040,text,21,IVORY)
 btn(356,548,174,"返回地图",21)
 btn(552,548,176,"再战一次",20,not won or realm==2)
 btn(750,548,174,"下一关" if won and realm<2 else "主菜单",54 if won and realm<2 else 48,won and realm<2)
func modal():
 shade()
 if sheet=="menu":
  heading("守城暂停",Maps.TITLES[realm]+"   ·   战斗中退出将返回本波准备阶段")
  for i in 7:
   btn(488,181+i*65,304,["继续战斗","战场地图","守关指南","战地图鉴","游戏设置","返回主菜单","退出游戏"][i],[49,21,47,44,45,48,46][i],i==0,49)
 elif sheet=="confirm":
  box(Rect2(287,230,706,266))
  var heads={"quit":"退出游戏","reset":"重新挑战","home":"返回主菜单","broken":"存档读取失败","recover":"发现可恢复的备份"}
  var body={"quit":"退出后可从最近的准备阶段继续。","reset":"新战局将替换本关本模式的备战存档，最高纪录保留。","home":"已保存备战进度。交战中的操作将在下次载入时重置。","broken":"存档与备份均不可用。可以开始临时游戏，本次不会覆盖原存档。","recover":"主存档读取失败，是否恢复上一份备份？"}
  center_text(315,306,650,heads[ask],28,GOLD,true)
  center_text(311,361,658,body[ask],17)
  btn(442,412,184,"退出" if ask in ["recover","broken"] else "取消",49)
  btn(654,412,184,{"quit":"确认退出","reset":"重新挑战","home":"返回主菜单","broken":"临时游戏","recover":"恢复备份"}[ask],53,true)
func draw_page():
 match sheet:
  "home": home_page()
  "maps": map_page()
  "codex": codex_page()
  "guide": guide_page()
  "settings": settings_page()
  "menu","confirm": modal()
  _:
   if state=="祝福": blessing_page()
   elif state in ["守城成功","城门失守"]: outcome_page()
 if opening:
  shade()
  center_text(0,373,1280,"正在整备守军…",28,GOLD,true)
