extends RefCounted
# Each design is baked once per map. Replace meshes on the existing skeleton
# so impacts, attack contacts, pose capture and ash all share the same joints.
const IRON="464455"
const EDGE="9fa8b1"
const BRONZE="967149"
const GOLD="d6af65"
const LEATHER="4f3129"
const BONE="baa483"
const COAL="292334"
const EMBER="ff5319"
const SOUL="2dfcbd"
const FROST="78eaff"
const ARC="dfa3ff"
const RUBY="9c2a2e"
const UP=Vector3.UP
const FRONT=Vector3.FORWARD
const V=Vector3.ZERO

class Forge:
 var bank
 var material
 var st
 var colors={}
 func _init(g):
  bank=g.monsters
  material=g.enemy_material
  if not material.shader:
   material.shader=preload("res://relic.gdshader")
   material.set_shader_parameter("grit",g.grain)

 func fit(n,key,build):
  if not bank.has(key):
   st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   build.call()
   st.index()
   bank[key]=st.commit()
  n.material_override=material
  n.mesh=bank[key]

 func attach(parent,point,key,build,actor=null):
  var n=MeshInstance3D.new()
  parent.add_child(n)
  n.position=point
  fit(n,key,build)
  if actor: actor.sockets.append(n)
  return n

 func tint(c):
  if colors.has(c): return colors[c]
  var col=Color(c).srgb_to_linear()
  col.a=.21
  if c in [EDGE,IRON,BRONZE,GOLD]: col.a=.89
  elif c in [SOUL,EMBER,FROST,ARC]: col.a=0.
  elif c==BONE: col.a=.43
  colors[c]=col
  return col

 func face(a,b,c,hue,away=V):
  var normal=(b-a).cross(c-a)
  if normal.length_squared()<1e-16: return
  if normal.dot(away)<0.: normal=-normal
  st.set_normal(normal.normalized())
  st.set_color(tint(hue))
  st.add_vertex(a)
  st.add_vertex(b)
  st.add_vertex(c)

 func panel(a,b,c,d,hue,away=V):
  face(a,b,c,hue,away)
  face(a,c,d,hue,away)

 func rod(a,b,w,hue,end=-1.,count=7):
  var d=(b-a).normalized()
  var r=d.cross(UP if abs(d.y)<.95 else FRONT).normalized()
  var u=d.cross(r)
  var e=w if end<0. else end
  var prev=r
  for i in range(1,count+1):
   var t=TAU*i/count
   var side=r*cos(t)+u*sin(t)
   panel(a+prev*w,b+prev*e,b+side*e,a+side*w,hue,side)
   if e>0.: face(b,b+side*e,b+prev*e,hue,d)
   prev=side

 func stone(p,s,hue,rough=0.,segments=9):
  var last=p+UP*s.y
  var row=[]
  for j in range(1,5):
   var a=j*PI*.2
   var ring=[]
   for i in segments:
    var t=TAU*i/segments+j*.13
    var ragged=1.+rough*sin(7.3*i+12.7*j+p.x*53.+p.y*31.)
    ring.append(p+s*Vector3(cos(t)*sin(a),cos(a),sin(t)*sin(a))*ragged)
   for i in segments:
    var away=ring[i]-p
    if j==1: face(last,ring[i-1],ring[i],hue,away)
    else: panel(row[i-1],row[i],ring[i],ring[i-1],hue,away)
    if j==4: face(p-UP*s.y,ring[i],ring[i-1],hue,away)
   row=ring

 func halo(p,r,w,hue,axis=V,count=22):
  var x=Vector3.RIGHT
  var y=UP if axis==V else Vector3.BACK
  var a=p+x*r
  for i in range(1,count+1):
   var angle=TAU*i/count
   var b=p+(x*cos(angle)+y*sin(angle))*r
   rod(a,b,w,hue,-1.,5)
   a=b

 func shard(a,b,r,hue):
  var hub=a.lerp(b,.42)
  rod(hub,a,r,hue,0.,6)
  rod(hub,b,r,hue,0.,6)

 func wing_arm():
  var elbow=Vector3(.215,.081,.056)
  var end=Vector3(.438,.272,.021)
  rod(V,elbow,.052,"494459",.034)
  rod(elbow,end,.041,"5d5666",.026)
  rod(end,end+Vector3(.045,.126,-.022),.023,BONE,0.)
  stone(elbow,Vector3(.045,.043,.051),IRON,.06)
  var root=Vector3(0,-.193,.174)
  var edge=Vector3(.412,-.299,.331)
  panel(V,elbow,edge,root,"475069",UP)
  face(elbow,end,edge,"343b51",UP)
  rod(end,edge,.019,IRON,.004)
  rod(elbow,root.lerp(edge,.27),.014,IRON,.003)

 func sail():
  # Curved membranes between articulated fingers. The outer tips lag the arm.
  var tips=[Vector3(-.026,-.571,.31),Vector3(.184,-.576,.349),Vector3(.415,-.497,.342),Vector3(.646,-.347,.259),Vector3(.819,.024,.175)]
  for i in range(1,tips.size()):
   var end=tips[i]
   var joint=end*.49+Vector3(.019,.093,-.02)
   rod(V,joint,.023 if i==4 else .014,"746780",.012)
   rod(joint,end,.012,IRON,.003)
   rod(end,end+(end-joint)*.146,.008,BONE,0.)
   var prev=tips[i-1]
   for k in 7:
    var u=k/7.
    var v=(k+1)/7.
    var a=prev.lerp(end,u)+Vector3(.0,.077,-.042)*sin(u*PI)
    var b=prev.lerp(end,v)+Vector3(.0,.077,-.042)*sin(v*PI)
    var ar=a*.49+Vector3(.019,.093,-.02)
    var br=b*.49+Vector3(.019,.093,-.02)
    var hue=["4c536c","444c65","414d67","414764"][i-1]
    panel(ar,a,b,br,hue,UP)
    face(V,ar,br,"353c56",UP)
    if k==4:
     rod(ar*.31,a*.81,.0038,"766581",.0014,4)
     rod(ar,a*.5+b*.23,.0024,"74677b",.0011,4)
    rod(a,b,.004,IRON,-1.,4)
  rod(V,Vector3(.475,.119,.037),.03,IRON,.018)
  rod(Vector3(.475,.119,.037),tips[-1],.019,IRON,.004)

 func beast_body():
  stone(Vector3(0,.18,0),Vector3(.168,.273,.14),"393e50",.076)
  for j in [-1,1]:
   for i in 5:
    var h=.098+i*.054
    var p=Vector3(j*(.071+.014*i),h,-.072)
    stone(p,Vector3(.095,.061,.091),"55566b",.17,7)
    rod(p+FRONT*.087,p+Vector3(-.048*j,-.022,-.087),.005,FROST,.002)
   for i in 3:
    var p=Vector3(.17*j,.31+i*.024,.054)
    rod(p,p+Vector3(j*(.1+.042*i),.067,.071),.041,"555267",0.)
  for i in 7:
   var p=Vector3(0,.344-i*.021,.065+i*.036)
   rod(p,p+Vector3(0,.16-.015*i,.054),.041,IRON,0.)
  var p=V
  for i in 10:
   var q=Vector3(.082*sin(i*.44),-.045*i,.054*i)
   rod(p,q,.042-.003*i,IRON,.039-.003*i)
   p=q
  shard(p,p+Vector3(0,-.109,.069),.034,BONE)

 func beast_head():
  stone(Vector3(0,0,-.039),Vector3(.131,.132,.147),"5c5963",.1)
  stone(Vector3(0,-.057,-.154),Vector3(.096,.058,.134),"393e50",.11)
  stone(Vector3(0,-.113,-.157),Vector3(.074,.031,.104),"474457",.15)
  for j in [-1,1]:
   var base=Vector3(.079*j,.065,.015)
   var horn=base+Vector3(.076*j,.092,.072)
   rod(base,horn,.055,"554950",.029)
   rod(horn,horn+Vector3(.021*j,.132,.112),.031,BONE,0.)
   rod(Vector3(.029*j,.042,-.14),Vector3(.17*j,.082,-.079),.032,"817581",.019)
   stone(Vector3(.057*j,.017,-.153),Vector3(.034,.015,.024),FROST)
   for i in 4:
    var p=Vector3(.059*j,-.078,-.236+.024*i)
    rod(p,p+Vector3(.008*j,-.075+i*.011,0),.011,BONE,0.)

 func talons():
  stone(V,Vector3(.069,.064,.084),IRON)
  for j in [-1,0,1]:
   var p=Vector3(j*.042,-.047,-.071)
   rod(V,p,.019,"545469",.018)
   rod(p,p+Vector3(0,-.037,-.068),.019,BONE,0.)

 func fist():
  rod(V,Vector3(-.049,-.193,.02),.076,"53566b",.055)
  rod(Vector3(-.049,-.193,.02),Vector3(-.044,-.236,-.161),.057,"53566b",.038)
  stone(Vector3(-.044,-.236,-.161),Vector3(.067,.052,.084),IRON,.24)
  for i in 3:
   var p=Vector3(.035*i-.08,-.254,-.197)
   rod(p,p+Vector3(0,-.063,-.092),.021,BONE,0.)

 func troll_chest():
  stone(Vector3(0,.169,.023),Vector3(.277,.298,.238),"584e43",.13)
  for j in [-1,1]:
   for i in 7:
    var a=i*.86
    var p=Vector3(j*(.196+.064*sin(a)),.319+.056*cos(a),.11*sin(a))
    stone(p,Vector3(.129,.118,.135),"6f6855" if i%2==0 else "64594c",.2,7)
    if i<=3:
     rod(p,p+Vector3(.16*j,.131+.081*cos(a),.104),.053,"978568",0.,5)
   for i in 4:
    var p=Vector3(j*(.112+.014*i),.066+i*.066,-.142)
    stone(p,Vector3(.13,.07,.092),"4b493e" if i%2 else "7a705a",.185,7)
    rod(p+FRONT*.085,p+Vector3(-j*.063,.044,-.076),.005,"d39951",.003)
   rod(Vector3(.212*j,.376,-.11),Vector3(.061*j,.11,-.227),.039,LEATHER)
   rod(Vector3(.061*j,.11,-.227),Vector3(0,.135,-.258),.034,LEATHER)
  stone(Vector3(0,.102,-.238),Vector3(.093,.082,.036),BRONZE,.12)
  shard(Vector3(0,.191,-.271),Vector3(0,.041,-.271),.038,EMBER)
  for i in 12:
   var a=TAU*i/12
   stone(Vector3(.212*sin(a),-.019,.162*cos(a)),Vector3(.071,.111,.082),"594d40",.23,7)

 func tusks():
  stone(Vector3(0,.006,-.052),Vector3(.193,.176,.178),"665e50",.13)
  stone(Vector3(0,-.061,-.182),Vector3(.144,.084,.082),"70634f",.087)
  stone(Vector3(0,-.107,-.207),Vector3(.148,.068,.111),"574d44",.087)
  for j in [-1,1]:
   var cheek=Vector3(.12*j,.035,-.162)
   rod(cheek,Vector3(.012*j,.034,-.224),.051,"9d8767",.046)
   stone(Vector3(.076*j,.001,-.215),Vector3(.03,.014,.019),EMBER)
   var tusk=Vector3(.092*j,-.131,-.271)
   rod(tusk,tusk+Vector3(.036*j,.089,-.032),.034,BONE,.021)
   rod(tusk+Vector3(.036*j,.089,-.032),tusk+Vector3(.051*j,.195,-.027),.023,BONE,0.)
   for i in 4:
    var p=Vector3(.163*j,.071,.058*i-.069)
    rod(p,p+Vector3(.084*j,.121+.04*cos(i),.09),.061,"7e7052",0.)
  stone(Vector3(0,.008,-.234),Vector3(.058,.059,.041),"635448",.07)

 func maul():
  stone(V,Vector3(.083,.082,.095),"55493f",.16)
  rod(Vector3(0,-.245,0),Vector3(0,.579,0),.039,LEATHER)
  for i in 9:
   var y=.094+.031*i
   rod(UP*y,UP*(y+.017),.042,BRONZE if i%3==0 else COAL)
  stone(UP*.497,Vector3(.171,.158,.237),"726454",.15)
  for j in [-1,1]:
   var p=Vector3(0,.489,.166*j)
   rod(p,p+Vector3.BACK*.068*j,.153,IRON,.112,8)
   rod(p,p+Vector3.BACK*.014*j,.158,BRONZE,-1.,8)
   rod(p+Vector3.BACK*.063*j,p+Vector3.BACK*.125*j,.056,EDGE,0.)

 func robes():
  # Pleated hem, braided edge and embroidered vertical mantle.
  var rows=[]
  for level in 9:
   var y=[.367,.29,.093,.05,-.076,-.163,-.268,-.352,-.387][level]
   var radius=[.224,.245,.134,.177,.21,.23,.242,.265,.267][level]
   var ring=[]
   for i in 48:
    var t=i*TAU/48
    var r=radius+(.013+.001*level)*cos(t*12.+level*.142)
    var p=Vector3(r*sin(t),y+.018*sin(t*7.23+level*.3),-.81*r*cos(t))
    p.z+=.035*max(0,level-4)
    ring.append(p)
   rows.append(ring)
   if level==0: continue
   for i in 48:
    var hue=BRONZE if level in [3,8] else ("274439" if i%4==0 else "213932")
    if i>=45 or i<4: hue=GOLD if i in [3,45] else "483754"
    panel(rows[level-1][i-1],rows[level-1][i],ring[i],ring[i-1],hue,ring[i].slide(UP))
  for j in [-1,1]:
   for i in 4:
    var a=Vector3(.046*j,.033-i*.079,-.171)
    var b=Vector3(0,-.022-i*.079,-.189)
    rod(a,b,.007,GOLD)
    rod(b,b+Vector3(-.039*j,.041,0),.008,BRONZE)
   rod(Vector3(.18*j,.341,-.109),Vector3(0,.186,-.187),.012,GOLD)
  stone(Vector3(0,.182,-.186),Vector3(.044,.051,.027),SOUL)

 func cowl():
  var row=[]
  for i in 18:
   var t=float(i)/17
   var a=PI*(t*1.37-.177)
   var x=cos(a)
   var y=sin(a)
   var hem=Vector3(.174*x,.021+.159*y,-.167+.073*abs(x))
   var rim=Vector3(.19*x,.03+.196*y,.012)
   var back=Vector3(.13*x,.03+.145*y,.114)
   var peak=Vector3(.009,.209,.174)
   if not row.is_empty():
    panel(row[0],hem,rim,row[1],"2a4a42",Vector3(x,y,0))
    panel(row[1],rim,back,row[2],"213a37",Vector3(x,y,0))
    face(row[2],back,peak,"385349",Vector3.BACK)
    rod(row[0],hem,.008,GOLD)
    if i%2==0: stone(hem,Vector3.ONE*.008,SOUL)
   row=[hem,rim,back]
  shard(Vector3(0,.218,-.146),Vector3(0,.12,-.176),.023,SOUL)
  for j in [-1,1]:
   var p=Vector3(.134*j,-.034,-.08)
   face(p,Vector3(.204*j,-.214,-.091),Vector3(.056*j,-.207,-.164),"214538",FRONT)
   rod(p,Vector3(.056*j,-.207,-.164),.008,BRONZE)

 func crook():
  stone(V,Vector3(.047,.055,.056),BONE)
  rod(UP*-.589,UP*.61,.021,"493934",.017)
  for i in range(-5,6):
   var p=UP*i*.101
   rod(p,p+UP*.023,.026,BRONZE)
  var orb=UP*.629
  halo(orb,.122,.008,GOLD)
  halo(orb,.098,.012,BRONZE)
  shard(UP*.538,UP*.731,.057,SOUL)
  for i in 8:
   var u=Vector3(sin(PI*i/4),cos(PI*i/4),0)
   rod(orb+u*.107,orb+u*(.184 if i%2==0 else .147),.021,GOLD,0.)
   stone(orb+u*.109,Vector3.ONE*.013,SOUL)

 func lantern():
  rod(V,Vector3(-.03,-.191,.016),.049,"314840",.036)
  rod(Vector3(-.03,-.191,.016),Vector3(-.064,-.152,-.164),.04,BRONZE,.031)
  stone(Vector3(-.064,-.152,-.164),Vector3(.042,.033,.059),BONE)
  var orb=Vector3(-.073,-.058,-.182)
  stone(orb,Vector3.ONE*.062,SOUL,.11)
  halo(orb,.078,.006,GOLD,UP)

 func diadem():
  for i in 12:
   var a=TAU*i/12
   var b=TAU*(i+1)/12
   var u=Vector3(sin(a),0,-cos(a))
   var v=Vector3(sin(b),0,-cos(b))
   var p=u*.15+UP*.129
   var q=v*.15+UP*.129
   var tip=u*(.219 if i%3==0 else .166)+UP*(.42 if i%3==0 else .273)
   var crest=p.lerp(tip,.43)+u*.026
   face(p,q,crest,BRONZE,u)
   face(crest,q,tip,IRON,u)
   rod(crest,tip,.014,GOLD,.003)
   rod(p,q,.013,BRONZE)
   shard(p+u*.01,tip+u*.01,.011,EMBER)
  for j in [-1,1]:
   var u=Vector3(j*.063,.077,-.156)
   rod(u,u+Vector3(.08*j,.013,.084),.026,GOLD)
   rod(u,u+Vector3(.023*j,-.156,.006),.018,IRON,.009)
   shard(u,u+Vector3(.038*j,-.173,.002),.007,EMBER)

 func furnace():
  for j in [-1,1]:
   for i in 4:
    var p=Vector3(j*(.213+.027*i),.391-.021*i,.027)
    var top=p+Vector3(j*(.069+.026*i),.197-.018*i,.019)
    stone(p,Vector3(.093,.081,.174),IRON,.145)
    rod(p,top,.068,BRONZE,0.,5)
    rod(p+FRONT*.046,top+FRONT*.006,.019,EMBER,0.,5)
    rod(p+FRONT*.14,p+Vector3(.051*j,-.034,.144),.013,GOLD)
   rod(Vector3(.202*j,.404,-.09),Vector3(0,.287,-.206),.022,GOLD)
   for i in 5:
    var q=Vector3(j*.165,.294-.034*i,-.139)
    var end=Vector3(0,.257-.034*i,-.199)
    rod(q,end,.016,BRONZE)
    rod(q+UP*.014,end+UP*.014,.006,EMBER)
  var p=Vector3(0,.224,-.218)
  halo(p,.085,.009,GOLD)
  halo(p,.061,.007,EMBER)
  shard(p-UP*.074,p+UP*.066,.033,EMBER)

 func greatsword():
  stone(V,Vector3(.067,.06,.053),IRON)
  rod(UP*-.184,UP*.169,.027,LEATHER)
  for i in 5: rod(UP*(-.133+.053*i),UP*(-.119+.053*i),.029,BRONZE)
  var cross=UP*.114
  var hilt=Vector3(0,.198,-.038)
  var center=Vector3(0,.618,-.168)
  var tip=Vector3(0,.879,-.29)
  for j in [-1,1]:
   var edge=cross+Vector3(.197*j,.061,-.032)
   rod(cross,edge,.038,GOLD,.013)
   rod(edge,edge+Vector3(.014*j,.094,-.063),.022,IRON,0.)
   var lower=hilt+Vector3(.094*j,0,0)
   var upper=center+Vector3(.057*j,0,0)
   for z in [-1,1]:
    var depth=Vector3.BACK*z*.029
    panel(lower,hilt+depth,center+depth,upper,IRON,depth)
    face(upper,center+depth,tip,IRON,depth)
    rod(hilt+depth,center+depth,.011,EMBER)
    rod(center+depth,tip,.011,EMBER,.003)
   rod(lower,upper,.009,EDGE)
   rod(upper,tip,.007,GOLD,0.)
   for i in 3:
    var a=lower.lerp(upper,.211+i*.147)
    rod(a,a+Vector3(.034*j,.057,-.022),.023,BRONZE,0.)
  stone(cross+FRONT*.012,Vector3(.055,.061,.044),EMBER,.086)

 func pennon():
  # The knight's crest curls rearwards above a blue-edged mantle.
  for i in 16:
   var x=(i-7.5)*.005
   var base=Vector3(x,1.032,.011)
   var last=base
   for j in range(1,9):
    var u=j/8.
    var p=base+Vector3(.014*sin(5.*u),.172*sin(PI*.91*u)-.061*u,.22*u+.021*cos(i*1.27)*u)
    rod(last,p,.012-i%3*.002,FROST if i in [0,15] else ("348893" if i%3 else "cee2ce"),.009*(1.-u*.82),5)
    last=p
  for j in [-1,1]:
   for i in 5:
    var a=Vector3(j*(.174+i*.018),.753-i*.018,-.013)
    var b=Vector3(j*(.302+i*.017),.841-i*.037,.022)
    shard(a,b,.051,BRONZE)
    rod(a+FRONT*.036,b,.008,GOLD)
   rod(Vector3(.201*j,.743,-.071),Vector3(0,.628,-.156),.012,GOLD)
  shard(Vector3(0,.716,-.148),Vector3(0,.558,-.163),.039,FROST)
  for i in 11:
   var x=(i-5)*.037
   var a=Vector3(x,.737,.105)
   var b=Vector3(x*1.19,.174+.104*abs(i-5)/5.,.278+.029*sin(i*2.4))
   panel(a,a+Vector3.RIGHT*.041,b+Vector3.RIGHT*.053,b,BRONZE if i in [0,10] else "205562",Vector3.BACK)

 func heraldry():
  var p=Vector3(-.22,.489,-.281)
  halo(p,.188,.008,GOLD)
  halo(p,.122,.007,BRONZE)
  for i in 8:
   var dir=Vector3(sin(i*PI/4),cos(i*PI/4),0)
   shard(p+dir*.062+FRONT*.013,p+dir*(.193 if i%2==0 else .124),.017,GOLD)
  stone(p+FRONT*.048,Vector3(.043,.043,.021),FROST)

 func trim(k,branch):
  var paired=branch==1
  for i in 8:
   var a=i*PI/4
   var out=Vector3(sin(a),0,cos(a))
   var right=Vector3(cos(a),0,-sin(a))
   var p=out*.781+UP*.049
   var width=right*.126
   var bottom=p-UP*(.48+.15*cos(i*PI))+out*.042
   if k==0 or k==1:
    var cloth=["513526","20565d","223751","823628"][k*2+branch-1]
    panel(p-width,p+width,bottom+width*.73,bottom-width*.73,cloth,out)
    face(bottom-width*.73,bottom+width*.73,bottom-UP*.14,cloth,out)
    rod(p-width,bottom-width*.73,.009,BRONZE)
    rod(p+width,bottom+width*.73,.009,BRONZE)
    var sigil=p.lerp(bottom,.59)+out*.016
    rod(sigil-UP*.108,sigil+UP*.088,.013,GOLD)
    for j in [-1,1]: rod(sigil,sigil+right*.071*j+UP*.073,.014,GOLD)
   if k==1:
    var rack=p+out*.124
    if paired:
     var c=rack+UP*.403
     var chin=rack-UP*.007
     for j in [-1,1]:
      var lip=c+right*.201*j+UP*.133
      var cheek=c+right*.19*j-UP*.151
      var boss=c+out*.108-UP*.041
      panel(lip,cheek,chin,boss,IRON,out)
      face(lip,boss,c+UP*.179,EDGE,out)
      rod(lip,cheek,.019,BRONZE)
      rod(cheek,chin,.019,BRONZE)
      rod(lip,c+UP*.179,.019,GOLD)
      stone(lip.lerp(cheek,.49)+out*.033,Vector3.ONE*.019,GOLD)
     rod(chin,c+UP*.167,.017,BRONZE)
     stone(c+out*.105-UP*.047,Vector3.ONE*.051,GOLD)
    else:
     for j in [-1,1]:
      var root=rack+right*j*.072
      var tip=root+out*.366+UP*(1.128+j*.107)+right*j*.107
      rod(root,tip,.026,LEATHER)
      rod(tip.lerp(root,.164),tip,.038,BRONZE)
      shard(tip.lerp(root,.06),tip+(tip-root)*.27,.068,EDGE)
   if k==2 and i%2==0:
    var stalk=p+UP*.33
    if paired:
     var elbow=stalk+out*.134+UP*.48
     var tip=stalk-out*.129+UP*1.137
     rod(stalk,elbow,.071,BRONZE,.042)
     rod(elbow,tip,.049,GOLD,.016)
     stone(tip,Vector3.ONE*.067,ARC)
     for j in 4:
      var band=elbow.lerp(tip,j*.149+.141)
      rod(band,band+UP*.033,.078,IRON)
      rod(band+UP*.023,band+UP*.038,.072,ARC)
    else:
     for j in range(-1,2):
      var tip=stalk+UP*(.894+.285*cos(j*2.1))+out*.296+right*.209*j
      shard(stalk,tip,.124,"4e9dbe")
      shard(stalk.lerp(tip,.148)+out*.095,tip,.039,FROST)
   if k==3 and i%2==1:
    var anchor=p+UP*.237
    if paired:
     rod(p,anchor,.123,IRON,.103)
     shard(anchor,anchor+UP*.35+out*.192,.114,EDGE)
     rod(anchor,anchor+UP*.057,.121,GOLD)
    else:
     rod(p,anchor,.141,LEATHER,.158)
     for j in 4: rod(p+UP*j*.073,p+UP*(.031+j*.073),.161,BRONZE)
     stone(anchor,Vector3(.145,.056,.145),EMBER)
  if k==0:
   for i in 4:
    var axis=Vector3(sin(i*PI/2),0,cos(i*PI/2))
    var side=axis.cross(UP)
    var base=axis*.718+UP*.716
    if paired:
     for j in range(-1,2):
      var end=base+UP*(.421+j*.093)+axis*.51+side*.116*j
      rod(base,end,.031,BRONZE)
      shard(end,end+(end-base)*.41,.064,EDGE)
    else:
     for j in range(6):
      var stem=base+axis*.07
      var tip=stem+axis*(.539-j*.052)+UP*(.416+.087*j)+side*.061*(j-3)
      shard(stem,tip,.072,GOLD if j%2 else BRONZE)

 func mechanism(k,branch):
  var first=branch==1
  if k==0:
   if first:
    for j in [-1,1]:
     var a=Vector3(j*.225,.074,.14)
     var b=Vector3(j*.225,.074,-1.21)
     rod(a,b,.044,LEATHER)
     rod(a+UP*.049,b+UP*.049,.018,EDGE)
     var fold=b+Vector3(.312*j,0,.077)
     var tip=b+Vector3(.548*j,0,.346)
     rod(b,fold,.046,BRONZE)
     rod(fold,tip,.043,BRONZE,.021)
     rod(tip,a,.009,EDGE)
     shard(b,b+FRONT*.231,.049,EDGE)
   else:
    rod(Vector3(0,.067,.031),Vector3(0,.067,-1.403),.071,BRONZE,.039)
    for x in [0.,-.89,-1.13,-1.34]:
     rod(Vector3(0,.067,x),Vector3(0,.067,x-.054),.081,GOLD)
    shard(Vector3(0,.067,-1.384),Vector3(0,.067,-1.776),.074,FROST)
    for j in [-1,1]:
     rod(Vector3(0,.061,-1.23),Vector3(.42*j,.061,-.57),.012,EDGE)
  elif k==2:
   var hue=ARC if first else FROST
   halo(V,.581,.016,GOLD if first else EDGE,UP,32)
   for i in 12:
    var a=i*PI/6
    var point=Vector3(.583*cos(a),.069*sin(a*4.),.583*sin(a))
    shard(point-UP*.093,point+UP*.093,.039,hue)
    if i%3==0:
     var tip=UP*.34+point*.23
     var mid=point.lerp(tip,.53)+UP*.056
     rod(point,mid,.014,hue,.008)
     rod(mid,tip,.009,hue,.004)
  elif k==3:
   for j in [-1,1]:
    var p=Vector3(.24*j,.163,-.11)
    var aim=p+Vector3(0,0,-.879)
    rod(p+Vector3.BACK*.288,aim,.113,IRON)
    for i in 6:
     var q=aim.lerp(p+Vector3.BACK*.288,.183*i)
     rod(q,q+FRONT*.043,.128,BRONZE)
    if first:
     shard(aim,aim+FRONT*.663,.13,EDGE)
     rod(aim,aim+FRONT*.218,.119,GOLD,.079)
    else:
     rod(aim,aim+FRONT*.37,.121,LEATHER,.149)
     for i in 4:
      var q=aim+FRONT*.096*i
      rod(q,q+FRONT*.022,.15,IRON)
     stone(aim+FRONT*.357,Vector3(.142,.142,.074),EMBER)
     shard(aim+FRONT*.35,aim+FRONT*.691,.066,EMBER)

static func enemy(g,n,type):
 if type<3: return
 var f=Forge.new(g)
 match type:
  3:
   n.rag.hide()
   f.fit(n.upper,"gargoyle",f.beast_body)
   f.fit(n.skull,"snout",f.beast_head)
   f.fit(n.wrist,"claw",f.talons)
   f.fit(n.guard,"talon",f.fist)
   var wings=[]
   for j in [-1,1]:
    var arm=f.attach(n.upper,Vector3(j*.123,.297,.061),"bat_arm",f.wing_arm,n)
    var tip=f.attach(arm,Vector3(.438,.272,.021),"bat_sail",f.sail,n)
    arm.scale.x=j
    wings.append([arm,tip])
   n.set_meta("pinions",wings)
  4:
   n.rag.hide()
   f.fit(n.upper,"golem",f.troll_chest)
   f.fit(n.skull,"tusk",f.tusks)
   f.fit(n.wrist,"hammer",f.maul)
   f.fit(n.guard,"talon",f.fist)
   n.guard.scale=Vector3(1.53,1.43,1.37)
   n.blade.scale=Vector3(1.14,1.109,1.17)
   for pair in n.limbs:
    pair[0].scale=Vector3(1.49,1.,1.12)
  5:
   n.rag.hide()
   f.fit(n.upper,"robe",f.robes)
   f.attach(n.skull,V,"hood",f.cowl,n)
   f.fit(n.wrist,"crook",f.crook)
   f.fit(n.guard,"lamp",f.lantern)
  6:
   f.attach(n.skull,V,"diadem",f.diadem,n)
   f.attach(n.upper,V,"furnace",f.furnace,n)
   f.fit(n.wrist,"greatsword",f.greatsword)
   n.rag.scale=Vector3(1.46,1.49,1.18)

static func pose(n,type,t):
 match type:
  3:
   var beat=t*9.57+n.seed_phase
   n.upper.position.y=.467-.081*sin(beat-.35)
   n.upper.rotation.x=-.56+.093*sin(beat)+n.shock.z*n.stagger*.64
   n.upper.rotation.y*=.29
   n.skull.rotation.x=.42+.056*sin(beat-.7)
   n.blade.rotation.x=-.56+.094*cos(beat-.51)
   n.guard.rotation.x=-.56-.085*cos(beat-.52)
   for pair in n.limbs:
    pair[0].position.y=n.upper.position.y
    pair[0].rotation.x=-.67+.086*cos(beat+.34*pair[2])
    pair[1].rotation.x=-.63+.18*sin(beat-.49)
    pair[3].rotation.x=.37+.09*sin(beat-.66)
   var wings=n.get_meta("pinions")
   for i in 2:
    var arm=wings[i][0]
    # Mirrored scale uses a basis rather than Euler decomposition.
    var angle=.66*sin(beat)-.403
    var side=1. if i==1 else -1.
    arm.basis=Basis(Vector3.FORWARD,-side*angle).scaled_local(Vector3(side,1.,1.))
    wings[i][1].rotation.z=.468*sin(beat-.71)-.23
    wings[i][1].rotation.y=.187*cos(beat-.45)
  4:
   n.skull.position=Vector3(0,.408,-.059)
   n.upper.rotation.x-=.157
   n.wrist.rotation.x+=.094
  5:
   var rest=1.-n.brace
   n.wrist.rotation.x=lerpf(n.wrist.rotation.x,-.077+.053*sin(t*3.1),rest)
   n.wrist.rotation.z=lerpf(n.wrist.rotation.z,-.041,rest)
   n.guard.rotation.x+=.284*rest*(1.+.69*sin(3.62*t))
  6:
   n.rag.rotation.y+=.19*sin(t*3.08)

static func knight(g,n):
 var f=Forge.new(g)
 var body=n.get_child(2)
 f.attach(body,V,"knight",f.pennon)
 f.attach(body.get_child(1),V,"insignia",f.heraldry)

static func tower(g,n,k,branch):
 if branch<1: return
 var f=Forge.new(g)
 var key=str("tower",k,branch)
 var top
 for child in n.get_children():
  if child.get_class()=="Node3D" and child.name!="Launcher":
   top=child
   break
 if not top: return
 f.attach(top,V,key+"trim",f.trim.bind(k,branch))
 if k==1: return
 var base=top if k==2 else n.get_node("Launcher")
 var attachment=f.attach(base,UP*1.19 if k==2 else V,key+"weapon",f.mechanism.bind(k,branch))
 n.set_meta("weapon",attachment)
 n.set_meta("recoil",0.)
 n.set_meta("mage",k==2)

static func launch(n):
 if n.has_meta("weapon"): n.set_meta("recoil",.32)

static func update_tower(n,dt):
 if not n.has_meta("weapon"): return
 var t=n.get_meta("recoil")
 var weapon=n.get_meta("weapon")
 var mage=n.get_meta("mage")
 if t<=0. and not mage: return
 var kick=sin(PI*t/.32)
 if mage:
  weapon.rotation.y+=dt*(.53+3.1*kick)
  weapon.scale=Vector3.ONE*(1.+kick*.28)
 else:
  weapon.position.z=.168*kick
 if t>0.: n.set_meta("recoil",maxf(0.,t-dt))

