extends RefCounted
# The same ids drive models, forecasts, pathing, attack, income and leak penalties.
const ENEMIES=[
 {title="骷髅步兵",model=0,hp=52,speed=1.35,armor=0.,gold=5,hit=11,leak=1,size=1.},
 {title="重甲盾卫",model=1,hp=130,speed=1.,armor=.45,gold=8,hit=15,leak=1,size=1.25},
 {title="疾行狼",model=2,hp=34,speed=2.45,armor=0.,gold=4,hit=9,leak=1,size=.97},
 {title="石翼兽",model=0,hp=66,speed=1.95,armor=.1,gold=7,hit=0,leak=1,size=.91},
 {title="石肤巨魔",model=1,hp=465,speed=.79,armor=.38,gold=24,hit=29,leak=3,size=1.56},
 {title="亡灵祭司",model=0,hp=94,speed=1.13,armor=.12,gold=10,hit=12,leak=1,size=1.10},
 {title="灰烬领主",model=1,hp=1280,speed=.79,armor=.28,gold=80,hit=36,leak=10,size=1.78}
]
const HEAL_RADIUS=3.4
const HEAL_INTERVAL=3.5
const HEAL_FRACTION=.12
const BARRIER_SECONDS=15.
const HINTS=[
 "骷髅步兵沿路来袭，先在弯道附近布防",
 "疾行狼穿插，留一座箭塔瞄准最快敌人",
 "盾卫抵挡物理攻击，法师可以穿透重甲",
 "狼群先至，下一波将有空军，记得部署防空",
 "石翼兽飞越士兵，箭塔与法师塔可对空",
 "巨魔冲城扣三点城防，用盾墙支援前线",
 "祭司每隔数秒治疗附近伤兵，尽早集火",
 "空地齐袭，防空塔可优先打击快速敌人",
 "步兵军团逼近，弩炮直线穿透密集纵队",
 "两批巨魔领军，预留援军应对第二批",
 "祭司掩护狼群与空军，城门前补足防空",
 "领主半血召唤祭司，击败两名祭司破盾"
]
# Each squad is [type, size]. Capitals are not used to encode routes.
const CANYON=[
 [[0,10]],
 [[0,12],[2,4]],
 [[0,18],[1,3]],
 [[2,12],[0,10]],
 [[3,6],[1,6]],
 [[4,1],[0,20]],
 [[5,1],[1,4],[5,1],[1,4],[5,1],[1,4]],
 [[3,6],[2,8],[3,6],[2,8]],
 [[0,9],[5,1],[0,9],[5,1],[0,9],[5,1],[0,8],[5,1]],
 [[4,1],[1,7],[4,1],[1,7]],
 [[5,2],[2,12],[3,5],[5,2],[2,12],[3,5]],
 [[0,12],[1,8],[6,1],[1,8],[0,12]]
]
const ICE=[
 [[0,12],[2,2]],
 [[0,8],[2,6],[0,5]],
 [[1,2],[0,16],[1,3]],
 [[2,8],[0,7],[2,8]],
 [[1,4],[3,8],[1,4]],
 [[0,10],[4,1],[2,10]],
 [[1,4],[5,2],[1,7],[5,2],[2,4]],
 [[3,8],[2,9],[3,6],[2,8]],
 [[5,1],[0,13],[5,2],[0,16],[5,2],[2,8]],
 [[4,1],[1,8],[4,1],[1,8]],
 [[3,6],[5,2],[2,12],[5,2],[3,6],[2,10]],
 [[1,6],[0,10],[6,1],[3,6],[0,12],[1,8]]
]
const LAVA=[
 [[0,14],[2,2]],
 [[2,6],[0,14]],
 [[1,4],[0,15],[1,3]],
 [[2,9],[0,10],[2,8]],
 [[3,4],[1,10],[3,4]],
 [[4,2],[0,22]],
 [[1,6],[5,2],[1,8],[5,2],[0,4]],
 [[3,8],[2,10],[3,8],[2,8]],
 [[0,10],[5,2],[0,14],[5,2],[0,10],[1,4]],
 [[4,2],[1,8],[4,1],[1,8]],
 [[2,10],[3,6],[5,2],[2,12],[3,6],[5,2]],
 [[0,12],[4,1],[1,8],[6,1],[1,8],[0,12],[3,4]]
]
static func round_index(number):
 return number-1 if number<=12 else 6+(number-13)%6
static func manifest(stage,number,endless,run_seed):
 var line=[]
 var idx=round_index(number)
 var groups=[CANYON,ICE,LAVA][stage][idx]
 var ri=(run_seed+number)%2 if stage>0 else 0
 var base_gap=[.9,.78,.76][stage]
 var intensity=max(0,number-12) if endless else 0
 for group in groups:
  var k=group[0]
  var count=group[1]
  if intensity>0 and k in [0,1,2,3]:
   count+=mini(6,ceili(intensity*.22))
  if idx==9 and k==4 and not line.is_empty(): line.back().gap=4.
  for j in count:
   line.append({type=k,route=ri,gap=maxf(.39,base_gap-.012*intensity)})
   if stage>0: ri=1-ri
 return line
static func strength(stage,number,endless):
 var current=maxi(1,number)
 var curve=1.+.082*(mini(current,12)-1)
 if endless: curve+=.036*current+.22*maxi(0,current-12)
 return curve*[1.,1.025,1.055][stage]
