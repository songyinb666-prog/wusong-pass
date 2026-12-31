extends "res://land.gd"
func group(p,parent=self):
 var n=Node3D.new()
 parent.add_child(n)
 n.position=p
 return n
func tower(p,k,l):
 var n=group(p)

 for i in 6+l:
  bricks(Vector3.UP*(.48+i*.22),.553,.22,11,i)
 for y in [.46,1.51+l*.22,1.72+l*.22]:
  part(Vector3.UP*y,Vector3(1.52,.11,1.52),"4a433e",4)
  part(Vector3.UP*(y+.065),Vector3(1.55,.035,1.55),"ab793f",4)
 for i in 8:
  var a=i*PI/4
  part(Vector3(.666*sin(a),1.14,.666*cos(a)),Vector3(.116,1.2,.12),"53362a",0,a)
  for y in [.78,1.41]:
   part(Vector3(.666*sin(a),y,.666*cos(a)),Vector3(.13,.079,.14),"ab793f",0,a)
  a+=PI/8
  part(Vector3(.67*sin(a),1.13,.67*cos(a)),Vector3(.215,.47,.08),"332922",0,a)
  part(Vector3(.72*sin(a),1.13,.72*cos(a)),Vector3(.103,.32,.02),"ffad43",0,a)
  for y in [.969,1.081,1.296]:
   part(Vector3(.741*sin(a),y,.741*cos(a)),Vector3(.165,.027,.043),"413540",0,a)
  for side in [-1,1]:
   var t=a+.106*side
   part(Vector3(.74*sin(t),1.13,.74*cos(t)),Vector3(.036,.381,.062),"776351",0,t)
 bake(n)
 var top=group(Vector3.UP*(1.74+.26*l),n)
 part(Vector3.ZERO,Vector3(1.81,.16,1.81),"776351",4,0,top)
 for y in [-.075,.075]:
  part(Vector3.UP*y,Vector3(1.838,.03,1.838),"ab793f",4)
 for i in 32:
  var a=i*PI/16
  part(Vector3(sin(a)*.904,0,cos(a)*.904),Vector3(.041,.043,.036),"cf9953",8,a)
 bake(top)
 if k in [0,3]:
  var pivot=group(Vector3.UP*(2.34+.26*l),n)
  pivot.name="Launcher"
  var length=1.38 if k==3 else 1.04
  part(Vector3(0,0,-length*.5),Vector3(.104,.11,length),"52392c",0,0,pivot)
  part(Vector3(0,.045,-length),Vector3(.16,.13,.18),"ab793f",0,0,pivot)
  for side in [-1,1]:
   for i in 3:
    part(Vector3(side*(i+.45)*.119,.01,-length+.035*i*i),Vector3(.159,.062,.056),"cf9953",0,-side*(.16+.27*i),pivot)
 if k==2:
  var glow=OmniLight3D.new()
  top.add_child(glow)
  glow.position=Vector3.UP*1.16
  glow.light_color=Color("56d2ff")
  glow.light_energy=.69
  glow.omni_range=2.43
  for i in 12:
   var a=i*PI/6
   part(Vector3(.71*sin(a),.18,.71*cos(a)),Vector3(.34,.38,.23),"524756",0,a)
   part(Vector3(.71*sin(a),.38,.71*cos(a)),Vector3(.35,.06,.24),"cf9953",0,a)
   part(Vector3(.836*sin(a),.19,.836*cos(a)),Vector3(.055,.18,.06),"74fff1",0,a)
   for j in [-1,1]:
    var v=a+j*.166
    part(Vector3(.829*sin(v),.23,.829*cos(v)),Vector3(.046,.49,.074),"776351",0,v)
    part(Vector3(.815*sin(v),.503,.815*cos(v)),Vector3(.067,.14,.072),"ab793f",2,v)
  bake(top)
  for i in 6:
   part(Vector3(.64*sin(i*PI/3),.36,.64*cos(i*PI/3)),Vector3(.32,.77,.32),"524661",2,0,top)
  for j in 8:
   var a=j*PI/4
   part(Vector3(.48*sin(a),.61,.48*cos(a)),Vector3(.12,.86,.12),"ab793f",2,0,top)
  for i in 12:
   var a=i*PI/6
   part(Vector3(.426*sin(a),.385,.426*cos(a)),Vector3(.219,.121,.095),"2f354d",0,a)
   part(Vector3(.43*sin(a),.464,.43*cos(a)),Vector3(.219,.031,.096),"cf9953",0,a)
   part(Vector3(.47*sin(a),.624,.47*cos(a)),Vector3(.084,.167,.103),"gem",3,a)
  bake(top)
  for i in 24:
   var a=i*PI/12
   var r=.387
   part(Vector3(r*sin(a),.986,r*cos(a)),Vector3(.105,.028,.033),"ab793f",0,a)
   if i%3==0:
    part(Vector3(r*sin(a),.986,r*cos(a)),Vector3(.059,.11,.06),"776351",3,a)
  bake(top)
  for i in 2:
   var gem=part(Vector3.UP*(.71+i*.55),Vector3(.705,.56,.705),"gem",2,0,top)
   gem.rotation.x=PI*(1-i)
 elif k==3:
  var launcher=n.get_node("Launcher")
  for side in [-1,1]:
   part(Vector3(side*.24,-.14,0),Vector3(.14,.33,1.2),"65362b",0,0,launcher)
   for i in 5:
    part(Vector3(side*.24,.05,i*.22-.44),Vector3(.16,.052,.07),"776351",0,0,launcher)
  part(Vector3.ZERO,Vector3(.35,.46,1.75),"52392c",0,0,launcher)
  for y in [.13,.36,.48]:
   part(Vector3.UP*y,Vector3(.93 if y!=.36 else .68,.16,.93 if y!=.36 else .68),"776351" if y!=.36 else "52392c",4,0,top)
  for side in [-1,1]:
   for j in 5:
    var q=Vector3(side*(.12+j*.185),.017,-.73+j*j*.025)
    part(q,Vector3(.237,.129,.108),"65362b",0,-side*j*.2,launcher)
    part(q+Vector3.UP*.073,Vector3(.227,.018,.11),"ab793f",0,-side*j*.2,launcher)
   part(Vector3(side*.445,.112,.138),Vector3(.023,.023,1.32),"bc9863",0,-side*.74,launcher)
   part(Vector3(side*.287,0,-.43),Vector3(.293,.112,.224),"413540",1,0,launcher).rotation.z=PI/2.
  part(Vector3(0,.203,-.225),Vector3(.067,.067,1.74),"b99a67",0,0,launcher)
 else:
  for a in [0,1.57,3.14,4.71]:
   part(Vector3(sin(a)*.58,.38,cos(a)*.58),Vector3(.15,.79,.15),"553328",0,a,top)
  shingles(Vector3.UP*.83,1.09,1.13+.31*l,7+l,k==1)
  for i in 12:
   var a=i*PI/6
   part(Vector3(sin(a)*.75,.22,cos(a)*.75),Vector3(.385,.36,.107),"65362b",0,a)
   part(Vector3(sin(a)*.75,.43,cos(a)*.75),Vector3(.4,.069,.132),"ab793f",0,a)
  for i in 16:
   var a=i*PI/8
   part(Vector3(sin(a)*.81,.04,cos(a)*.81),Vector3(.082,.31,.083),"53362a",0,a)
   part(Vector3(sin(a)*.81,.209,cos(a)*.81),Vector3(.093,.06,.093),"cf9953",0,a)
  bake(top)
  part(Vector3.UP*(1.83+.33*l),Vector3(.13,.83,.13),"daaa53",0,0,top)
  part(Vector3(.33,2+.33*l,0),Vector3(.62,.32,.045),"8c2731",0,0,top)
  for i in [-1,1]:
   part(Vector3(.22,2+.33*l,i*.027),Vector3(.052,.31,.012),"cf9953",0,0,top)
   part(Vector3(.43,2+.33*l,i*.027),Vector3(.126,.13,.014),"e2b861",0,0,top)
 return n
var monsters={}
var enemy_material=ShaderMaterial.new()
var soldiers=[]
var armor=ShaderMaterial.new()
func piece(st,k,p,size,c,angle=0.):
 var a=shapes[k].surface_get_arrays(0)
 var basis=Basis(Vector3.UP,angle).scaled_local(size)
 var normal=basis.inverse().transposed()
 var color=Color(c).srgb_to_linear()
 color.a=1. if c in ["cf9953","776351","445169","413540","ccd3d2","ab793f","8d969a","454653"] else .04
 var indices=a[Mesh.ARRAY_INDEX]
 if indices==null: indices=range(a[Mesh.ARRAY_VERTEX].size())
 for i in indices:
  st.set_color(color)
  st.set_normal((normal*a[Mesh.ARRAY_NORMAL][i]).normalized())
  st.add_vertex(p+basis*a[Mesh.ARRAY_VERTEX][i])
func unit(p,good=false,kind=0):
 if not good:
  if not enemy_material.shader:
   enemy_material.shader=preload("res://relic.gdshader")
   enemy_material.set_shader_parameter("grit",grain)
  var enemy=preload("res://enemy.gd").new()
  add_child(enemy)
  enemy.position=p
  enemy.setup(kind,shapes,monsters,enemy_material)
  return enemy
 var n=group(p)
 if soldiers.is_empty():
  armor.shader=preload("res://armor.gdshader")
  armor.set_shader_parameter("grain",grain)
  for i in 5:
   var st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   if i>=2:
    soldier(st,i)
   else:
    piece(st,8,Vector3(0,-.036,0),Vector3(.117,.304,.128),"342938")
    piece(st,8,Vector3(0,-.12,-.017),Vector3(.12,.223,.138),"454653")
    piece(st,8,Vector3(0,.013,-.058),Vector3(.127,.124,.07),"776351")
    piece(st,8,Vector3(0,-.236,-.039),Vector3(.12,.108,.204),"38291e")
    piece(st,1,Vector3(0,-.083,0),Vector3(.157,.05,.17),"776351")
   st.index()
   soldiers.append(st.commit())
 for i in soldiers.size():
  var body=MeshInstance3D.new()
  body.mesh=soldiers[i]
  body.material_override=armor
  if i<=2: n.add_child(body)
  else: n.get_child(2).add_child(body)
  if i<2: body.position=Vector3((i-.5)*.152,.305,0)
 return n
func soldier(st,section):
 var cloth="12324d"
 var plate="445169"
 var trim="ab793f"
 var steel="8d969a"
 var mail="343943"
 var shadow="13131a"
 if section==3:
  piece(st,1,Vector3(.222,.441,-.149),Vector3(.039,.242,.039),"452d1d")
  piece(st,8,Vector3(.222,.534,-.149),Vector3(.196,.036,.061),trim)
  piece(st,0,Vector3(.222,.79,-.149),Vector3(.043,.491,.021),steel)
  piece(st,0,Vector3(.222,.794,-.165),Vector3(.012,.476,.009),"ccd3d2")
  piece(st,2,Vector3(.222,1.069,-.149),Vector3(.048,.078,.024),steel)
  return
 if section==4:
  # Domed shield and boss
  var r=.208
  for z in [0.,-.024]:
   piece(st,8,Vector3(-.22,.489,-.199+z),Vector3(2*r+z*1.82,2*r+z*1.82,.097),trim if z==0 else cloth)
  for i in 14:
   var a=TAU*i/14
   piece(st,8,Vector3(-.22+sin(a)*r*.85,.489+cos(a)*r*.85,-.25),Vector3.ONE*.022,"cf9953")
  piece(st,8,Vector3(-.22,.489,-.272),Vector3(.14,.14,.07),trim)
  piece(st,8,Vector3(-.22,.489,-.293),Vector3(.095,.095,.08),steel)
  for i in 8:
   var a=TAU*i/8
   for j in 4:
    var r0=.088+.017*j
    piece(st,8,Vector3(-.22+sin(a)*r0,.489+cos(a)*r0,-.272+.005*j),Vector3.ONE*(.021-.003*j),trim)
  return
 # Curved cuirass, belt and overlapping faulds
 piece(st,8,Vector3(0,.587,0),Vector3(.335,.429,.222),mail)
 piece(st,8,Vector3(0,.664,-.018),Vector3(.372,.281,.249),plate)
 piece(st,1,Vector3(0,.487,0),Vector3(.33,.053,.24),"35211b")
 piece(st,0,Vector3(0,.487,-.118),Vector3(.077,.056,.026),trim)
 for i in 3:
  piece(st,3,Vector3(0,.36+.039*i,0),Vector3(.371-.013*i,.075,.277),plate)
  for j in [-1,1]:
   piece(st,3,Vector3(j*.094,.311+.038*i,0.),Vector3(.142,.078,.253),mail)
   piece(st,8,Vector3(j*.1,.306+.038*i,-.124),Vector3.ONE*.012,trim)
  piece(st,1,Vector3(0,.343+.039*i,0),Vector3(.348-.013*i,.012,.254),trim)
 # Bascinet with a slotted, folded steel visor and a mail collar.
 piece(st,1,Vector3(0,.795,0),Vector3(.174,.189,.165),mail)
 piece(st,3,Vector3(0,.827,-.007),Vector3(.22,.134,.213),shadow)
 piece(st,8,Vector3(0,.942,.004),Vector3(.241,.236,.253),plate)
 piece(st,3,Vector3(0,1.004,.018),Vector3(.161,.132,.162),plate)
 piece(st,1,Vector3(0,.918,0),Vector3(.251,.021,.263),trim)
 piece(st,1,Vector3(0,.883,0),Vector3(.226,.045,.236),shadow)
 for i in 12:
  var a=TAU*i/12
  piece(st,8,Vector3(.127*sin(a),.919,.129*cos(a)),Vector3.ONE*.012,steel)
 for j in [-1,1]:
  piece(st,0,Vector3(j*.053,.897,-.122),Vector3(.128,.017,.022),plate,-j*.52)
  piece(st,0,Vector3(j*.053,.833,-.122),Vector3(.132,.081,.024),plate,-j*.52)
  for i in 4:
   piece(st,0,Vector3(j*(.024+.017*i),.834,-.157+.01*i),Vector3(.007,.039,.011),shadow,-j*.52)
  piece(st,8,Vector3(j*.104,.859,-.043),Vector3(.044,.153,.134),plate)
  piece(st,8,Vector3(j*.127,.88,-.069),Vector3.ONE*.035,trim)
  piece(st,8,Vector3(j*.193,.641,0),Vector3(.112,.226,.136),mail)
  for i in 4:
   piece(st,3,Vector3(j*.194,.575+i*.037,0),Vector3(.146,.053,.17),plate if i%2 else mail)
  for k in 3:
   var q=Vector3(j*(.195-.009*k),.662+k*.044,0)
   piece(st,8,q,Vector3(.166,.103,.214),plate)
   piece(st,1,q-Vector3.UP*.009,Vector3(.168,.009,.216),trim)
  piece(st,8,Vector3(j*.215,.535,-.052),Vector3(.113,.192,.141),plate)
  piece(st,1,Vector3(j*.215,.5,-.081),Vector3(.116,.033,.132),trim)
  piece(st,8,Vector3(j*.213,.463,-.124),Vector3(.118,.127,.103),"3b2c24")
 # Pleated mantle
 for i in 13:
  var x=i/12.-.5
  var p=Vector3(x*.338,.551,.132-.126*x*x+.012*cos(i*2.8))
  piece(st,8,p,Vector3(.065,.473+.041*sin(i*2.),.053),cloth if i not in [0,12] else trim)
 piece(st,8,Vector3(0,.751,.053),Vector3(.417,.111,.248),cloth)
 for j in [-1,1]: piece(st,8,Vector3(.14*j,.739,-.086),Vector3(.044,.046,.035),trim)
func guard_pose(u,dt,melee,t):
 var body=u.n.get_child(2)
 var sword=body.get_child(0)
 var shield=body.get_child(1)
 u.brace=move_toward(u.brace,1. if melee else 0.,dt*6.)
 u.hurt=maxf(0.,u.hurt-dt)
 var flinch=sin(PI*u.hurt/.32)
 var beat=clampf(1.-u.cd,0.,1.)
 var wind=smoothstep(.6,.84,beat)-smoothstep(.84,.99,beat)
 var cut=smoothstep(.84,1.,beat)+1.-smoothstep(.045,.32,beat)
 cut*=u.brace
 var pitch=flinch*.124-cut*.086-.039*u.brace+.012*sin(t*4.+u.d)
 var base=Basis.from_euler(Vector3(pitch,.33*cut-.19*wind*u.brace,flinch*.093))
 var hip=Vector3(0,.35,0)
 body.transform=Transform3D(base,hip-base*hip)
 var grip=Vector3(.222,.467,-.149)
 var turn=Basis.from_euler(Vector3(.48*wind*u.brace-1.35*cut-.19*u.brace,-.17*cut,-.24*cut))
 sword.transform=Transform3D(turn,grip-turn*grip)
 shield.position=Vector3(.047,.096,-.051)*u.brace+Vector3(0,.032,.048)*flinch
func march(n,d,t,route=0):
 var road=routes[route]
 var p=road.sample_baked(d)
 var floor_y=.192 if realm==0 and abs(p.x+4)<1.96 and abs(p.z-3.6)<1.5 else .079
 n.position=p+Vector3.UP*floor_y
 var dir=road.sample_baked(min(d+.09,road.get_baked_length()))-road.sample_baked(max(0.,d-.022))
 n.rotation.y=Vector3.FORWARD.signed_angle_to(dir.normalized(),Vector3.UP)
 if n.has_method("pose"):
  n.position+=n.basis.x.normalized()*n.lateral
  n.pose(d,t)
  return
 # Guards hold a split stance. Their feet stay level during the lunge.
 for i in 2:
  var foot=n.get_child(i)
  foot.position.y=.291
  foot.position.z=.043 if i else -.043
  foot.rotation.y=-.13 if i else .13
