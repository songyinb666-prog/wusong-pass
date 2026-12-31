extends Node3D
# Mesh coordinates in metres, with -Z forward. All identical creatures share the same meshes.
const BONE="917f66"
const DARK="251e20"
const STEEL="565658"
const BLACK="393638"
const BRASS="715c43"
const IVORY="ab9c7f"
const RUBY="da481b"
const CLOAK="631f1e"
const FUR="40373a"
var kind
var rig
var limbs=[]
var upper
var skull
var blade
var guard
var rag
var elbow
var wrist
var jaw
var contact=false
var target=null
var last_time=-1.
var attack=0.
var brace=0.
var shock=Vector3.ZERO
var fatal=[]
var swing_sign=1.
var lane=0.
var lateral=0.
var phase=0.
var seed_phase=0.
var st
var shapes
var material
var library
var part_id=0
var sockets=[]
var last_distance=-1.
var stagger=0.
func setup(model,primitives,cache,shader):
 kind=model
 shapes=primitives
 library=cache
 material=shader
 rig=pivot(self,Vector3.ZERO)
 rig.name="Rig"
 if kind==2: hound()
 else: skeleton()
 st=null
func pivot(parent,p):
 var n=Node3D.new()
 parent.add_child(n)
 n.position=p
 return n
func start(parent,p):
 var n=MeshInstance3D.new()
 parent.add_child(n)
 n.position=p
 sockets.append(n)
 n.material_override=material
 var key=kind*100+part_id
 part_id+=1
 if library.has(key):
  n.mesh=library[key]
  st=null
 else:
  st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
 return n
func finish():
 if st==null: return
 st.index()
 var mesh=st.commit()
 library[kind*100+part_id-1]=mesh
 sockets.back().mesh=mesh
 st=null
func pigment(c):
 var color=Color(c).srgb_to_linear()
 color.a=.24
 if c==RUBY: color.a=0.
 elif c in [STEEL,BRASS,BLACK,"bfcad3","786651","545059"]: color.a=.91
 elif c in [BONE,IVORY]: color.a=.43
 elif kind==2: color.a=.11
 st.set_color(color)
func mesh_at(k,p,s,c,basis=Basis.IDENTITY):
 if st==null: return
 var data=shapes[k].surface_get_arrays(0)
 var b=basis.scaled_local(s)
 var nb=b.inverse().transposed()
 var vs=data[Mesh.ARRAY_VERTEX]
 var ns=data[Mesh.ARRAY_NORMAL]
 pigment(c)
 for i in data[Mesh.ARRAY_INDEX]:
  st.set_normal((nb*ns[i]).normalized())
  st.add_vertex(p+b*vs[i])
func oval(p,s,c):
 mesh_at(8,p,s,c)
func rod(a,b,w,c,k=1):
 if st==null: return
 var d=b-a
 var basis=Basis(Quaternion(Vector3.UP,d.normalized()))
 mesh_at(k,(a+b)*.5,Vector3(w,d.length(),w),c,basis)
func tri(a,b,c,color):
 if st==null: return
 pigment(color)
 st.set_normal((b-a).cross(c-a).normalized())
 for v in [a,b,c]: st.add_vertex(v)
func facet(a,b,c,d,color):
 tri(a,b,c,color)
 tri(a,c,d,color)
func spike(a,b,w,c):
 rod(a,b,w,c,2)
func bone(a,b,w):
 var waist=a.lerp(b,.57)+Vector3.BACK*w*.17
 rod(a,waist,w*.86,BONE,3)
 rod(b,waist,w*.81,BONE,3)
 for joint in [a,b]:
  for s in [-1,1]:
   oval(joint+Vector3.RIGHT*w*s*.245,Vector3(.62,.8,.77)*w,IVORY)
# Irregular cross-sections preserve hard ridges at the jaw, temple and cheek.
func skull_shell():
 var rings=[
  [-.025,.056,-.111,.046],[.004,.081,-.114,.089],
  [.036,.088,-.099,.115],[.067,.096,-.122,.121],
  [.105,.093,-.102,.112],[.14,.071,-.071,.09],
  [.159,.037,-.024,.056],[.164,.002,.011,.014]]
 var prev=[]
 for row in rings:
  var section=[]
  for i in 18:
   var a=TAU*i/18
   var y=row[0]+.0022*sin(3.*a)
   var x=row[1]*sin(a)
   var z=lerpf(row[2],row[3],.5-.5*cos(a))
   if row[0]<.06 and cos(a)>.3: z+=.017*abs(sin(a*2.))
   section.append(Vector3(x,y,z))
  if not prev.is_empty():
   for i in 18: facet(prev[i-1],prev[i],section[i],section[i-1],BONE)
  prev=section
 for j in [-1,1]:
  # The orbital rim projects beyond the recessed socket and nasal cleft.
  var center=Vector3(j*.043,.032,-.116)
  var orbit=[Vector3(.012,.049,-.129),Vector3(.026,.063,-.124),Vector3(.056,.064,-.119),Vector3(.079,.046,-.099),Vector3(.074,.019,-.109),Vector3(.047,.003,-.122),Vector3(.025,.011,-.128),Vector3(.016,.024,-.129)]
  for i in orbit.size():
   var p=orbit[i]*Vector3(j,1.,1.)
   var q=orbit[i-1]*Vector3(j,1.,1.)
   var lo=p.lerp(center,-.297)+Vector3.BACK*.009
   var hi=q.lerp(center,-.297)+Vector3.BACK*.009
   facet(lo,hi,q,p,IVORY if i in [1,2,5] else BONE)
   tri(p,q,center,"191514")
   rod(p,q,.007,BONE)
  oval(center+Vector3.FORWARD*.007,Vector3(.014,.01,.007),RUBY)
  var cheek=Vector3(j*.073,.002,-.109)
  var arch=Vector3(.087*j,.008,-.024)
  var molar=Vector3(.044*j,-.032,-.095)
  facet(cheek,arch,arch+Vector3.DOWN*.012,molar,BONE)
  rod(cheek,arch,.016,IVORY,3)
  rod(cheek,molar,.014,BONE)
  var hinge=Vector3(j*.069,-.056,-.052)
  var chin=Vector3(.027*j,-.073,-.112)
  var corner=Vector3(j*.073,.012,-.052)
  facet(corner,hinge,hinge+Vector3.FORWARD*.024,molar,"88775e")
  facet(hinge,chin,chin+Vector3.UP*.015,hinge+Vector3.UP*.018,BONE)
  rod(hinge,chin,.014,BONE)
  facet(chin,Vector3(0.,-.078,-.116),Vector3(0.,-.063,-.122),chin+Vector3.UP*.012,IVORY)
  tri(Vector3(.002*j,.038,-.116),Vector3(.019*j,-.011,-.132),Vector3(.003*j,-.005,-.131),"201916")
  rod(Vector3(.009*j,.036,-.127),Vector3(.022*j,-.015,-.121),.009,BONE)
  for i in 5:
   var x=j*(.006+i*.0097)
   var z=-.123+x*x*8.
   mesh_at(0,Vector3(x,-.026+.004*sin(i*2.),z),Vector3(.008,.017+.005*sin(i*6.2),.013),IVORY)
   if i+j!=2: mesh_at(0,Vector3(x,-.053,z+.004),Vector3(.008,.012,.011),BONE)
  for i in 6:
   var p=Vector3(.035*j,.0,-.09)
   var q=Vector3(.055*j,-.009,-.06+i*.007)
   rod(p,q,.006,BONE)
 oval(Vector3(0,-.014,-.103),Vector3(.082,.029,.041),BONE)
 oval(Vector3(0,-.038,-.091),Vector3(.097,.051,.042),DARK)
func horn(j):
 var prev=Vector3(j*.092,.131,.014)
 for i in 10:
  var u=(i+1.)*.1
  var p=Vector3(j*(.092+.163*sin(1.72*u)),.131+.173*pow(u,2.34),.014+.034*sin(u*PI*1.65))
  var w=.073*pow(1.08-u,.77)
  var c="675541" if i<3 else ("8b7757" if i<7 else BONE)
  rod(prev,p,w,c,3 if i<9 else 2)
  if i<7: rod(prev,prev.lerp(p,.19),w*1.05,"574733")
  prev=p
func lamellae(j):
 for i in 3:
  var c=Vector3(j*.023,-.193-.029*i,-.052+.004*i)
  var w=.064-.007*i
  var peak=c+Vector3(0,-.026,-.039)
  var tail=c+Vector3(0,-.085,-.028)
  for side in [-1,1]:
   var lip=c+Vector3(w*side,.004,.028)
   var heel=c+Vector3(w*.78*side,-.055,.034)
   facet(lip,peak,tail,heel,STEEL if i%2==0 else BLACK)
   rod(heel,tail,.006,BLACK if i==2 else "786651")
   rod(lip,peak,.004,"786651")
   oval(heel+Vector3(0,.008,-.003),Vector3.ONE*.009,"786651")
func skeleton():
 var heavy=kind==1
 for j in [-1,1]:
  var thigh=start(rig,Vector3(j*.092,.566,0))
  if st:
   bone(Vector3.ZERO,Vector3(j*.021,-.248,-.022),.066)
   mesh_at(3,Vector3(.01*j,-.075,0),Vector3(.127,.126,.123),BLACK)
   lamellae(j)
  finish()
  var shin=start(thigh,Vector3(j*.021,-.248,-.022))
  if st:
   bone(Vector3.ZERO,Vector3(0,-.254,.024),.058)
   bone(Vector3(.026*j,0,0),Vector3(.03*j,-.24,.04),.021)
   if heavy: mesh_at(3,Vector3(0,-.135,.009),Vector3(.105,.214,.1),STEEL)
   for h in [-.061,-.201]:
    mesh_at(1,Vector3(0,h,.021),Vector3(.099,.031,.097),BRASS if heavy else "563c30")
  finish()
  var foot=start(shin,Vector3(0,-.254,.024))
  if st:
   oval(Vector3(0,-.004,-.028),Vector3(.094,.084,.167),"42332a")
   for i in 5:
    var toe=Vector3((i-2)*.018,-.029,-.122+.007*i*j)
    rod(Vector3(toe.x*.77,-.016,-.042),toe,.018,BONE,3)
    oval(toe,Vector3(.019,.025,.042),IVORY)
   for i in 3: mesh_at(3,Vector3(0,.01+i*.018,0),Vector3(.094,.023,.102),"4c392b")
  finish()
  limbs.append([thigh,shin,j,foot])
 upper=start(rig,Vector3(0,.555,0))
 if st:
  for i in 9:
   oval(Vector3(0,.043+i*.045,.056),Vector3(.09,.054,.097),BONE)
  for side in [-1,1]:
   oval(Vector3(side*.069,.023,0),Vector3(.153,.109,.166),BONE)
   for i in 6:
    var y=.118+.038*i
    var r=.122+.034*sin(i*.55)
    var last=Vector3(0,y+.021,.064)
    for k in 1+6:
     var a=PI*float(k+1)/7
     var q=Vector3(side*r*sin(a),y-.041*sin(a),.094*cos(a))
     rod(last,q,.021,IVORY)
     last=q
   bone(Vector3(0,.337,0),Vector3(.189*side,.354,0),.046)
   for i in 3:
    oval(Vector3(side*(.214-i*.015),.299+i*.037,0),Vector3(.162,.102,.216),BLACK if i%2==0 else STEEL)
    mesh_at(1,Vector3(side*(.214-i*.015),.291+i*.037,0),Vector3(.171,.014,.214),BRASS)
   for i in 7:
    var a=.11+i*.47
    var p=Vector3(side*(.213+.087*sin(a)),.307,.108*cos(a))
    oval(p,Vector3.ONE*.014,"786651")
   for i in 5:
    var p=Vector3(.221*side,.359,.078-.036*i)
    var q=p+Vector3(.058*side,.047+.019*sin(1.18*i),.008)
    facet(p,q,q+Vector3.FORWARD*.023,p+Vector3.FORWARD*.032,STEEL)
    rod(p,q,.009,"786651")
  mesh_at(1,Vector3(0,.042,0),Vector3(.325,.065,.229),"553125")
  mesh_at(0,Vector3(0,.045,-.12),Vector3(.092,.057,.018),BRASS)
  for j in [-1,1]:
   rod(Vector3(.155*j,.353,-.054),Vector3(-.113*j,.073,-.096),.039,"633727")
  oval(Vector3(0,.228,-.114),Vector3(.082,.082,.029),BRASS)
  oval(Vector3(0,.228,-.13),Vector3(.034,.044,.016),RUBY)
  if heavy:
   for j in 4:
    mesh_at(3,Vector3(0,.126+.06*j,0),Vector3(.36+.022*j,.129,.253+.022*j),STEEL if j%2==0 else BLACK)
    mesh_at(1,Vector3(0,.071+.06*j,0),Vector3(.352+.022*j,.018,.251+.022*j),BRASS)
   oval(Vector3(0,.267,-.161),Vector3(.097,.13,.044),BRASS)
  # Split lamellar skirt. Lacing and ragged edges vary from plate to plate.
  for j in 15:
   var a=(j-7)*.313
   var p=Vector3(.154*sin(a),.046,-.117*cos(a))
   oval(p,Vector3.ONE*.014,BRASS)
   if abs(j-7)<3: continue
   var u=Vector3(cos(a),0,sin(a))*.029
   var q=p+Vector3(.058*sin(a),-.106-.039*sin(4.7*j),-.039*cos(a))
   facet(p-u,p+u,q+u*1.2,q-u*1.2,BLACK if heavy else "462f22")
   rod(q-u*1.2,q+u*1.2,.008,STEEL if heavy else "786651")
  for i in 9:
   var x=(i-4)*.033
   var p=Vector3(x,.023,-.121+.021*abs(i-4))
   var end=p+Vector3(x*.24,-.136-.058*sin(i*2.2),-.037)
   facet(p,p+Vector3.RIGHT*.036,end+Vector3.RIGHT*.031,end,CLOAK if i%2 else "531821")
 finish()
 skull=start(upper,Vector3(0,.434,-.022))
 if st:
  skull_shell()
  # Hairline fissures crossing the brow and the temporal ridge.
  for j in [-1,1]:
   var prev=Vector3(.009*j,.058,-.102)
   for i in 7:
    var p=Vector3((.014+.007*i+.007*sin(i*5.3))*j,.065+.007*i,-.104+.004*i)
    rod(prev,p,.003,"4c3f34")
    prev=p
  if heavy:
   oval(Vector3(0,.127,0),Vector3(.278,.177,.269),BLACK)
   for y in [.102,.138]:
    mesh_at(1,Vector3(0,y,0),Vector3(.286,.014,.285),BRASS)
   for j in [-1,1]:
    horn(j)
    for i in 4:
     var p=Vector3(j*.116,.061-i*.041,-.052+i*.005)
     var q=p+Vector3(.008*j,-.022,.131)
     var t=p+Vector3(-.021*j,-.062,-.016)
     facet(p,q,q+Vector3.DOWN*.049,t,STEEL if i%2 else BLACK)
     rod(t,q+Vector3.DOWN*.049,.006,"786651")
   rod(Vector3(0,.212,0),Vector3(0,.074,-.135),.029,STEEL)
   for i in 14:
    var a=TAU*i/14
    oval(Vector3(.142*cos(a),.114,.142*sin(a)),Vector3.ONE*.015,"786651")
  else:
   # Cracked circlet with an uneven silhouette.
   for j in 19:
    var a=TAU*j/19
    var b=TAU*(j+1)/19
    var p=Vector3(.11*sin(a),.089,.112*cos(a))
    var q=Vector3(.11*sin(b),.089,.112*cos(b))
    var v=Vector3(.016*sin(a),.027+.052*abs(sin(j*2.1)),.014*cos(a))
    tri(p,q,(p+q)*.5+v,BLACK)
    rod(p,q,.017,"786651")
    oval(p,Vector3.ONE*.012,BRASS)
 finish()
 rag=start(upper,Vector3(0,.366,.074))
 if st:
  for i in 17:
   var x=(i-8)*.023
   var w=x+.023
   var tone="721728" if i not in [1,15] else "9e6a40"
   for j in 6:
    var a=float(j)/6.
    var b=float(j+1)/6.
    facet(fold(x,a),fold(w,a),fold(w,b),fold(x,b),tone)
   if i%3==1: tri(fold(x,1.),fold(w,1.),fold(x,1.13),tone)
 finish()
 blade=start(upper,Vector3(.214,.321,0))
 if st:
  bone(Vector3.ZERO,Vector3(.041,-.154,.037),.048)
  rod(Vector3(.016,-.055,.018),Vector3(.034,-.12,.032),.083,"523c2b",3)
 finish()
 elbow=start(blade,Vector3(.041,-.154,.037))
 if st: forearm(Vector3.ZERO,Vector3(.014,-.08,-.205))
 finish()
 wrist=start(elbow,Vector3(.014,-.08,-.205))
 if st:
  var grip=Vector3.ZERO
  knuckles(grip)
  rod(grip-Vector3.UP*.113,grip+Vector3.UP*.1,.035,"633e2a")
  oval(grip-Vector3.UP*.113,Vector3.ONE*.05,BRASS)
  var crossguard=grip+Vector3.UP*.09
  rod(crossguard-Vector3.RIGHT*.116,crossguard+Vector3.RIGHT*.116,.039,BRASS)
  for j in [-1,1]:
   var edge=crossguard+Vector3.RIGHT*(.032*j)
   var end=edge+Vector3(.047,.447,-.154)
   var tip=crossguard+Vector3(.066,.576,-.253)
   for k in [-1,1]:
    var spine=crossguard+Vector3.BACK*(k*.017)
    var high=spine+Vector3(.047,.447,-.154)
    facet(edge,spine,high,end,"bfcad3" if j==k else STEEL)
    tri(high,end,tip,STEEL)
   for i in 3:
    var q=edge.lerp(end,.21+i*.217)
    rod(q,q+Vector3(-.014*j,.033,-.011),.003,"545059")
 finish()
 guard=start(upper,Vector3(-.214,.297,0))
 if st:
  var joint=Vector3(-.041,-.154,.037)
  bone(Vector3.ZERO,joint,.048)
  forearm(joint,Vector3(-.055,-.234,-.168))
  knuckles(Vector3(-.055,-.234,-.168))
  var c=Vector3(-.067,-.181,-.219)
  var radius=.229 if heavy else .158
  var height=.359 if heavy else .211
  for i in 20:
   var a=TAU*i/20
   var b=TAU*(i+1)/20
   var q=c+Vector3(radius*sin(a)*(1.+.32*cos(a)),height*cos(a),.013*abs(sin(a)))
   var v=c+Vector3(radius*sin(b)*(1.+.32*cos(b)),height*cos(b),.013*abs(sin(b)))
   tri(v,q,c+Vector3.FORWARD*.074,STEEL if heavy else ("48211d" if i%2 else "53231e"))
   rod(q,v,.013,BLACK)
   oval(q.lerp(c,.124)+Vector3.FORWARD*.011,Vector3.ONE*.013,"786651")
   var edge=q.lerp(c,.087)+Vector3.FORWARD*.007
   rod(edge,v.lerp(c,.087)+Vector3.FORWARD*.007,.008,BLACK)
   if i%3==1:
    var gouge=q.lerp(c,.24)+Vector3.FORWARD*.021
    for k in 3:
     var cut=gouge+Vector3.RIGHT*k*.007
     rod(cut,cut.lerp(c,.29-.04*k)+Vector3.FORWARD*.017,.003,"bfcad3")
  # Folded reinforcing spine, chipped dark metal plates and recessed rivets.
  for j in [-1,1]:
   var spine=c+Vector3.FORWARD*.109
   var shoulder=c+Vector3(radius*.58*j,height*.49,-.031)
   var tip=c+Vector3(0,-height*.812,-.022)
   var corner=c+Vector3(radius*.28*j,height*.241,-.067)
   tri(shoulder,corner,spine,"786651")
   tri(tip,corner,spine,BLACK)
   rod(shoulder,spine,.009,BRASS)
   rod(corner,tip,.007,STEEL)
   for i in 3:
    var p=corner.lerp(tip,.21+i*.174)
    oval(p+Vector3.FORWARD*.005,Vector3.ONE*.011,BRASS)
  rod(c+Vector3.FORWARD*.097,c+Vector3.FORWARD*.116,.098,"786651",3)
  spike(c+Vector3.FORWARD*.112,c+Vector3.FORWARD*.154,.057,STEEL)
 finish()
func fold(x,t):
 var wave=sin(119.*x+t*1.6)
 return Vector3(x*(1.+t*.23),-t*(.499+.063*cos(x*79.)),.012+wave*.016+.173*sin(t*1.975))
func knuckles(hand):
 oval(hand,Vector3(.067,.078,.059),BONE)
 for i in 4:
  var knuckle=hand+Vector3(.022,.029-i*.018,-.024)
  rod(knuckle,knuckle-Vector3.RIGHT*.048,.013,IVORY)
  rod(knuckle,knuckle+Vector3.BACK*.036,.013,BONE)
func forearm(joint,hand):
 bone(joint,hand,.037)
 bone(joint+Vector3.RIGHT*.019,hand+Vector3.RIGHT*.017,.021)
 rod(joint.lerp(hand,.21),hand,.081,BLACK,3)
 for t in [.26,.81]: rod(joint.lerp(hand,t),joint.lerp(hand,t+.066),.088,BRASS)

func coat(center,radii,count,flow=Vector3(0,-.6,1.),length=.085):
 # Golden-angle roots with a tangent comb, undercoat, and longer guard hairs.
 for i in count:
  var y=1.-(i+.5)*2./count
  var r=sqrt(1.-y*y)
  var u=Vector3(cos(i*2.39996)*r,y,sin(i*2.39996)*r)
  var normal=(u/radii).normalized()
  if center==Vector3.ZERO and radii.x>.1 and normal.z<-.35: continue
  var axis=flow.cross(normal).normalized()
  var dir=(flow.slide(normal)+normal*.28+axis*(.14*cos(i*75.34))).normalized()
  var p=center+u*radii*.986
  var size=length*(.55+.63*abs(sin(i*72.763)))
  var width=axis*length*(.07+.073*abs(cos(i*86.41)))
  var tip=p+dir*size+Vector3.DOWN*size*.132
  var crest=p+normal*size*.173+dir*size*.38
  var tone=["594a40","463b35","393534","6b5b4b","4a403a"][i%5]
  if normal.y<-.32: tone="756659"
  if normal.y>.6: tone="35302d"
  pigment(tone)
  st.set_normal((normal-axis*.38).normalized())
  for v in [p-width,tip,crest]: st.add_vertex(v)
  st.set_normal((normal+axis*.38).normalized())
  for v in [p+width,crest,tip]: st.add_vertex(v)
  if i%3==1:
   pigment("786757")
   st.set_normal(normal)
   for v in [p-width*.35,crest+dir*size*.89,p+width*.31]: st.add_vertex(v)
func hound():
 upper=start(rig,Vector3(0,.51,0))
 if st:
  # Separate rib cage, tapered waist, rump and sloping neck.
  oval(Vector3(0,.038,-.028),Vector3(.346,.377,.913),FUR)
  oval(Vector3(0,.027,-.266),Vector3(.393,.489,.581),"4d423b")
  oval(Vector3(0,.026,.311),Vector3(.368,.378,.441),FUR)
  rod(Vector3(0,.061,-.265),Vector3(0,.149,-.579),.388,FUR,3)
  coat(Vector3(0,.027,-.266),Vector3(.198,.246,.293),1344)
  coat(Vector3(0,.038,-.028),Vector3(.175,.191,.459),947)
  coat(Vector3(0,.026,.311),Vector3(.189,.194,.229),612)
  coat(Vector3(0,.125,-.413),Vector3(.199,.209,.196),1597,Vector3(0,-.4,1.),.111)
  # Iron collar around the withers with separate fastening rivets.
  for i in 26:
   var a=TAU*i/26
   var b=TAU*(i+1)/26
   var p=Vector3(.216*sin(a),.102+.226*cos(a),-.436+.071*cos(a))
   var q=Vector3(.216*sin(b),.102+.226*cos(b),-.436+.071*cos(b))
   var w=Vector3(0,.009,.034)
   facet(p-w,q-w,q+w,p+w,"3e3025")
   rod(p-w,q-w,.009,STEEL)
   rod(p+w,q+w,.009,STEEL)
   if i%2==0: oval(p,Vector3.ONE*.023,"786651")
 finish()
 skull=start(upper,Vector3(0,.14,-.566))
 if st:
  oval(Vector3.ZERO,Vector3(.297,.287,.345),FUR)
  coat(Vector3.ZERO,Vector3(.151,.147,.175),744,Vector3(0,-.7,.85),.059)
  oval(Vector3(0,-.029,-.161),Vector3(.157,.115,.278),"756355")
  oval(Vector3(0,-.079,-.202),Vector3(.154,.055,.209),"312627")
  oval(Vector3(0,-.035,-.293),Vector3(.106,.071,.061),"1e1918")
  for j in [-1,1]:
   var cheek=Vector3(j*.101,-.036,-.064)
   oval(cheek,Vector3(.11,.126,.178),"806e5c")
   coat(cheek,Vector3(.058,.066,.092),221,Vector3(j*.25,-.66,1.),.057)
   oval(Vector3(.031*j,-.029,-.316),Vector3(.028,.016,.014),"0e0d0c")
   var socket=Vector3(j*.086,.024,-.127)
   oval(socket,Vector3(.056,.036,.034),"1f1b1a")
   oval(socket+Vector3.FORWARD*.014,Vector3(.031,.017,.014),RUBY)
   oval(socket+Vector3.FORWARD*.019,Vector3(.008,.015,.009),"130f15")
   for i in 17:
    var q=Vector3(j*(.047+i*.0045),.039+i*.0017,-.143+i*.0036)
    spike(q,q+Vector3(.028*j,.004,.028),.012,"66564a")
   # Folded triangular ears with a dark, recessed inner surface.
   var tip=Vector3(.153*j,.246,.068)
   var outer=Vector3(.157*j,.068,.061)
   var inner=Vector3(.036*j,.107,.024)
   var ridge=Vector3(.112*j,.112,.109)
   tri(outer,tip,inner,"57493d")
   tri(outer,tip,ridge,FUR)
   tri(inner,tip,ridge,"342e29")
   tri(outer.lerp(inner,.161)+Vector3.FORWARD*.008,tip.lerp(ridge,.19)+Vector3.FORWARD*.017,inner.lerp(outer,.177)+Vector3.FORWARD*.008,"332425")
   rod(outer,tip,.022,FUR,3)
   rod(inner,tip,.019,"746353",3)
   for i in 5:
    var p=Vector3(j*.061,-.083,-.251+i*.028)
    spike(p,p+Vector3(.006*j,-.028-(.042 if i==0 else 0.),.011),.018,IVORY)
    var whisker=Vector3(j*.072,-.044-.004*i,-.225+.015*i)
    rod(whisker,whisker+Vector3(j*.071,-.026,.042),.002,"99846d")
 finish()
 jaw=start(skull,Vector3(0,-.077,-.067))
 if st:
  oval(Vector3(0,-.021,-.105),Vector3(.113,.054,.231),"66564c")
  oval(Vector3(0,-.005,-.111),Vector3(.106,.027,.203),"462527")
  for j in [-1,1]:
   for i in 4:
    var p=Vector3(.051*j,-.009,-.2+i*.039)
    spike(p,p+Vector3(0,.036 if i==0 else .021,-.008),.014,IVORY)
 finish()
 rag=start(upper,Vector3(0,.069,.452))
 if st:
  rod(Vector3.ZERO,Vector3(0,-.055,.251),.107,FUR)
  spike(Vector3(0,-.055,.221),Vector3(0,-.27,.514),.136,FUR)
  for i in 5:
   var t=i/5.
   coat(Vector3(0,-.265*t*t,.504*t),Vector3(.065,.067,.078)*(1.-t*.29),132,Vector3(0,-.23-t,1.),.079)
 finish()
 for z in [-.291,.317]:
  for j in [-1,1]:
   var thigh=start(rig,Vector3(j*.138,.503,z))
   var knee=Vector3(0,-.221,.081 if z<0 else -.119)
   if st:
    rod(Vector3.UP*.069,knee,.144,FUR,3)
    oval(knee*.41,Vector3(.143,.293,.186),"53443b")
    coat(knee*.41,Vector3(.074,.149,.096),266,Vector3(0,-1.,.4),.042)
    oval(knee,Vector3.ONE*.089,"655550")
   finish()
   var shin=start(thigh,knee)
   var ankle=Vector3(0,-.227,-knee.z)
   if st:
    var hock=ankle*.56+Vector3.BACK*(.056 if z>0 else .018)
    rod(Vector3.ZERO,hock,.084,"59493e",3)
    oval(hock,Vector3(.065,.076,.079),"554940")
    rod(hock,ankle,.064,"786855",3)
    rod(hock+Vector3.RIGHT*.018,ankle,.021,"46382f")
   finish()
   var paw=start(shin,ankle)
   if st:
    oval(Vector3(0,-.009,-.014),Vector3(.092,.087,.106),FUR)
    for toe in [-1,0,1]:
     var p=Vector3(toe*.029,-.027,-.057+.008*abs(toe))
     oval(p,Vector3(.036,.049,.069),"635445")
     spike(p,p+Vector3(0,-.024,-.059),.017,"382c26")
   finish()
   limbs.append([thigh,shin,j if z<0 else -j,paw])
# Every channel is sampled on the battle clock. Advancing the attack also
# emits its contact edge, even when a simulation step skips over that frame.
func engage(point):
 target=point
func pose(d,t):
 var dt=0. if last_time<0. else maxf(0.,t-last_time)
 last_time=t
 var wolf=kind==2
 var heavy=kind==1
 if last_distance<0.: seed_phase=d*1.51+lane*3.74
 last_distance=d
 var stride=.904 if wolf else (.884 if heavy else .862)
 phase=TAU*d/(scale.y*stride)+seed_phase
 var beat=t*4.2+seed_phase
 var fighting=target!=null
 contact=false
 var facing=0.
 if fighting:
  var delta=(target-global_position).slide(Vector3.UP)
  if delta.length_squared()>.0025:
   facing=Vector3.FORWARD.signed_angle_to((global_basis.inverse()*delta).normalized(),Vector3.UP)
  else: facing=rig.rotation.y
  var old=attack
  attack+=dt
  if attack>=1.:
   attack=fmod(attack,1.)
   swing_sign*=-1.
  var impact=.405 if wolf else (.477 if heavy else .422)
  contact=old<impact and old+dt>=impact
 elif brace>0.:
  attack=minf(1.,attack+dt)
 else:
  attack=0.
 brace=move_toward(brace,1. if fighting else 0.,dt*(5.5 if fighting else 4.8))
 rig.rotation.y=lerp_angle(rig.rotation.y,facing,1.-exp(-dt*12.))
 var cycle=attack*(.422/.477 if heavy else 1.)
 var draw=smoothstep(.0,.257,cycle)-smoothstep(.253,.402,cycle)
 var cut=smoothstep(.265,.469,cycle)-smoothstep(.496,.882,cycle)
 var follow=smoothstep(.368,.508,cycle)-smoothstep(.526,.86,cycle)
 # The torso takes the force before the neck. A small counter-swing
 # absorbs momentum before returning to the stance.
 draw*=brace
 cut*=brace
 follow*=brace
 var age=.37-stagger
 var push=Basis(Vector3.UP,-rig.rotation.y)*shock
 var load_in=smoothstep(0.,.055,age)*(1.-smoothstep(.061,.266,age))
 var spring=sin(PI*smoothstep(.205,.37,age))*.158
 var hurt=push*(load_in-spring)
 var head_hurt=push*smoothstep(.024,.095,age)*(1.-smoothstep(.106,.346,age))
 var sway=sin(phase)*(1.-brace)
 var step_load=sway*sway
 var breath=sin(beat)*.004
 var thrust=.105*cut-.059*draw
 var hip=(.459+.041*step_load if wolf else .492+.026*step_load)-.021*brace-.024*cut-.027*hurt.length()
 var shift=.027*sway+.048*hurt.x
 var lean=-thrust*.49+.043*hurt.z
 for pair in limbs:
  var u=fposmod(phase/TAU+(.5 if pair[2]<0 else 0.),1.)
  var swing=clampf((u-.5)*2.,0.,1.)
  var stride_z=stride*(u-.25-smoothstep(0.,1.,swing))
  var lift=(.104 if wolf else .088)*sin(PI*swing)*(1.-brace)
  var plant=(.08 if wolf else .125)*pair[2]
  var z=lerpf(stride_z,plant,brace)
  var rise=hip
  if wolf: rise+=.018*pair[0].position.z*sin(phase*2.+.24)*(1.-brace)
  pair[0].position.y=rise
  # A short lunge can extend the leading paw, but the planted foot stays level.
  solve_leg(pair,rise-(.057 if wolf else .052)-lift,z,lift)
 upper.position=Vector3(shift,hip-.008+breath,lean)
 var twist=(.462*cut-.32*draw)*swing_sign
 upper.rotation.y=-.122*cos(phase)*(1.-brace)+twist+.151*hurt.x
 upper.rotation.z=-.057*sway-.283*hurt.x-.084*follow*swing_sign
 upper.rotation.x=-.103+(.041*sin(2.*phase-.33))*(1.-brace)+.116*draw-.209*cut+.29*hurt.z
 skull.rotation.y=-upper.rotation.y*.63+.052*sin(beat*.76)-.17*head_hurt.x
 skull.rotation.z=-upper.rotation.z*.49-.206*head_hurt.x
 skull.rotation.x=.073+.041*sin(2.*phase+.92)*(1.-brace)+.25*head_hurt.z
 if wolf:
  upper.rotation.x=.058*sin(2.*phase-.68)*(1.-brace)+.138*draw-.124*cut+.21*hurt.z
  upper.rotation.y*=.45
  upper.position.z-=thrust*.83
  upper.position.y+=.058*cut-.048*draw
  skull.rotation.x+=.21*draw-.251*follow
  skull.position.z=-.566-.109*cut+.041*draw
  jaw.rotation.x=-.133-.046*sin(beat)-.622*(smoothstep(.1,.33,cycle)-smoothstep(.332,.411,cycle))+.095*cut
  rag.rotation.y=.251*sin(phase-.773)*(1.-brace)+.169*sin(beat*.85)
  rag.rotation.x=.074*cos(2.*phase-.87)+.4*cut-.24*draw
 else:
  # Shoulder opens first, then elbow, then wrist. The blade trails on recovery.
  blade.rotation.x=.079+.248*sway+.36*brace+.214*draw+.667*cut-.161*follow+.19*hurt.z
  blade.rotation.z=.102+.303*draw+.195*cut*swing_sign
  blade.rotation.y=-.089-.316*draw+.37*cut*swing_sign
  elbow.rotation.x=.041+.13*brace+.83*draw-.27*cut+.12*cos(phase)*(1.-brace)
  wrist.rotation.x=-.441-.21*brace-.251*draw-1.247*cut-.526*follow
  wrist.rotation.z=.128+.49*draw-.45*cut*swing_sign
  wrist.rotation.y=-.22-.107*cut
  guard.rotation.x=.092-.179*sway+.33*brace+.144*draw-.123*follow+.211*hurt.z
  guard.rotation.y=.161-.312*cut
  rag.rotation.x=-.195-.092*sin(2.*phase-.94)*(1.-brace)+.054*sin(beat)-.238*follow+.109*hurt.z
  rag.rotation.y=.127*sin(phase-1.01)*(1.-brace)-twist*.59
  rag.rotation.z=-.131*hurt.x
func solve_leg(pair,height,z,lift):
 var thigh=pair[0]
 var shin=pair[1]
 var foot=pair[3]
 var a=shin.position
 var b=foot.position
 var l1=Vector2(a.y,a.z).length()
 var l2=Vector2(b.y,b.z).length()
 var hip=atan2(-z,height)
 var bend=acos(clampf((height*height+z*z-l1*l1-l2*l2)/(2.*l1*l2),-1.,1.))
 if a.z<0.: bend=-bend
 var thigh_a=hip-atan2(l2*sin(bend),l1+l2*cos(bend))
 var shin_a=thigh_a+bend
 thigh.rotation.x=thigh_a-atan2(-a.z,-a.y)
 shin.rotation.x=shin_a-atan2(-b.z,-b.y)-thigh.rotation.x
 foot.rotation.x=-thigh.rotation.x-shin.rotation.x-lift*2.21
func hit(direction,magic):
 var incoming=(global_basis.inverse()*direction).slide(Vector3.UP).normalized()
 if incoming.length_squared()<.01: incoming=Vector3.BACK
 shock=(shock*stagger+.98*incoming).limit_length(1.0)*(.66 if kind==1 else 1.)
 stagger=.37
 for node in sockets:
  node.set_instance_shader_parameter("hit_hue",Vector3(.12,.56,.87) if magic else Vector3(.76,.294,.073))
  node.set_instance_shader_parameter("strike",.417)
func recover(dt):
 if stagger<=0.: return
 stagger=max(0.,stagger-dt)
 for node in sockets: node.set_instance_shader_parameter("strike",.417*pow(stagger/.37,6.))
func break_apart():
 # Retain the instant of impact, including a raised foot or a half-finished cut.
 contact=false
 fatal.clear()
 for node in sockets: fatal.append(node.transform)
func collapse(t,impulse):
 if fatal.is_empty(): break_apart()
 var wolf=kind==2
 var direction=(rig.global_basis.inverse()*impulse).slide(Vector3.UP).normalized()
 var side=1. if direction.x>=0. else -1.
 if direction.length_squared()<.25: direction=Vector3.RIGHT
 var buckle=smoothstep(.028,.397 if kind==1 else .295,t)
 var landing=[.621,.709,.566][kind]
 var fall=smoothstep(.096,landing,t)
 var settle=smoothstep(.59,.98,t)
 var bounce=maxf(0.,t-landing)
 var rebound=abs(sin(20.*bounce))*exp(-bounce*9.)
 var roll=Vector3(side,0.,direction.z*.227).normalized() if wolf else direction
 var axis=Vector3.UP.cross(roll).normalized()
 var angle=(1.525 if wolf else 1.53)*fall-.167*rebound
 var floor_h=(.201 if wolf else .129)*fall+.091*rebound
 var slide=direction*(.103*smoothstep(.0,.287,t)+.155*settle)
 var base=Basis(axis,angle)
 # Fold from the hips before the chest lands. Upper body and head settle later.
 for i in sockets.size():
  var node=sockets[i]
  node.transform=fatal[i]
  node.set_instance_shader_parameter("ash",smoothstep(1.04,1.84,t))
  node.set_instance_shader_parameter("strike",.42*maxf(0.,1.-11.*t))
 for pair in limbs:
  var bend=pair[2]*.39 if wolf else .723+.147*pair[2]
  pair[0].rotation.x=lerpf(pair[0].rotation.x,bend,buckle)
  pair[1].rotation.x=lerpf(pair[1].rotation.x,(-.721 if pair[0].position.z>=0. else .768) if wolf else -1.652,buckle)
  pair[3].rotation.x=lerpf(pair[3].rotation.x,-.39,fall)
  pair[0].position.y-=(.096 if wolf else .172)*buckle
  pair[0].rotation.z+=.187*pair[2]*settle
 upper.position.y-=(.096 if wolf else .172)*buckle
 upper.rotation.x+=.213*direction.z*sin(PI*buckle)-.162*buckle+.094*rebound
 skull.rotation.x+=.367*sin(PI*buckle)-.243*settle+.108*rebound
 skull.rotation.y+=side*.403*smoothstep(.38,.813,t)
 rag.rotation.y+=side*.283*sin(PI*fall)
 if wolf:
  jaw.rotation.x=lerpf(jaw.rotation.x,-.108,settle)
 else:
  blade.rotation.x=lerpf(blade.rotation.x,.233,fall)
  elbow.rotation.x=lerpf(elbow.rotation.x,-.344,fall)
  blade.rotation.z+=.545*sin(PI*fall)
  guard.rotation.x=lerpf(guard.rotation.x,.173,fall)
  guard.rotation.z-=.42*sin(PI*fall)
  wrist.rotation.x=lerpf(wrist.rotation.x,-1.022,settle)
  rag.rotation.x=lerpf(rag.rotation.x,.27,settle)
 for node in rig.get_children():
  node.transform=Transform3D(base,slide+Vector3.UP*floor_h)*node.transform
