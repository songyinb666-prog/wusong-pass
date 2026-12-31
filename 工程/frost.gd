extends RefCounted

# 川床、植被和两条道路共用净空遮罩。距离按米计算，避免随机植被挡住塔基。
class Valley:
 var clearance=Image.create(257,257,false,Image.FORMAT_RF)
 var noise=FastNoiseLite.new()
 var rng=RandomNumberGenerator.new()
 func keep_open(p,r):
  var x=roundi(6.*p.x)+128
  var z=roundi(6.*p.z)+128
  var k=ceili(6.*(r+1.5))
  for j in range(maxi(0,z-k),mini(z+k+1,257)):
   for i in range(maxi(0,x-k),mini(x+k+1,257)):
    var d=Vector2(i-x,j-z).length()/6.-r
    if d<clearance.get_pixel(i,j).r:
     clearance.set_pixel(i,j,Color(d,0,0))
 func init(g):
  rng.seed=13081
  noise.seed=519
  noise.fractal_octaves=5
  noise.frequency=.52
  clearance.fill(Color(1.5,0,0))
  for c in g.routes:
   for i in ceili(c.get_baked_length()/.29)+1:
    keep_open(c.sample_baked(i*.29),.86)
  for p in g.pads: keep_open(p,1.04)
  keep_open(Vector3(10.96,0,0),3.1)
  keep_open(Vector3(.08,0,-6.7),2.17)
 func room(x,z):
  return clearance.get_pixel(clampi(roundi(x*6.)+128,0,256),clampi(roundi(z*6.)+128,0,256)).r
 func center(z):
  return 1.58+1.13*sin(z*.57)+.42*sin(z*1.04+.2)
 func width(z):
  return 1.03+.24*sin(z*1.37-.35)+.088*sin(z*4.21)+.039*sin(z*9.1)
 func shore(x,z):
  return abs(x-center(z))-width(z)
 func altitude(x,z):
  var n=noise.get_noise_2d(x,z)
  var f=smoothstep(-.32,1.42,room(x,z))
  var edge=smoothstep(-.1,.49,shore(x,z))
  var ridge=smoothstep(7.45,13.,-z)+smoothstep(12.3,17.,abs(x))+.3*smoothstep(8.,12.,z)
  return -.038+edge*(.045+f*(.23+.34*n+.10*sin(.87*x+z*.44)+ridge*(2.15+abs(n)*5.4)))
 func surface(g,section,material):
  var b=SurfaceTool.new()
  b.begin(Mesh.PRIMITIVE_TRIANGLES)
  var cols=22 if section==0 else 141
  for i in 289:
   var z=-22.+i*44./288.
   var c=center(z)
   var r=width(z)
   for j in cols+1:
    var u=float(j)/cols
    var x=c+r*(2.*u-1.)
    var y=-.013
    if section!=0:
     x=lerpf(-23.,c-r,u) if section<0 else lerpf(c+r,23.,u)
     y=altitude(x,z)
    else:
     x=c+(r+.05)*(2.*u-1.)
    b.set_uv(Vector2(2.*u-1.,z))
    b.add_vertex(Vector3(x,y,z))
    if i and j:
     var k=i*(cols+1)+j
     for index in [k-cols-2,k-cols-1,k,k-cols-2,k,k-1]: b.add_index(index)
  b.generate_normals()
  var n=MeshInstance3D.new()
  n.mesh=b.commit()
  n.material_override=material
  g.add_child(n)

static func material(g,id,layer,texture=""):
 var m=ShaderMaterial.new()
 m.shader=preload("res://frost.gdshader")
 m.set_shader_parameter("grain",g.grain)
 m.set_shader_parameter("cells",g.cells)
 m.set_shader_parameter("layer",layer)
 if not texture.is_empty(): g.physical(m,texture)
 g.mats[id]=m
 return m

static func tilted(g,p,size,c,axes,k=0):
 var key=c+"_"+str(k)
 if not g.batches.has(key): g.batches[key]=[k,c,[]]
 g.batches[key][2].append(Transform3D(axes.scaled_local(size),p))

static func beam(g,a,b,wide,depth,c,axis=Vector3.BACK):
 var up=(b-a).normalized()
 var side=up.cross(axis).normalized()
 tilted(g,(a+b)*.5,Vector3(wide,a.distance_to(b),depth),c,Basis(side,up,side.cross(up)))

static func shard_mesh():
 var b=SurfaceTool.new()
 b.begin(Mesh.PRIMITIVE_TRIANGLES)
 var bottom=[]
 var top=[]
 for i in 7:
  var a=TAU*(i%6)/6.
  var u=Vector3(cos(a),0,sin(a))
  bottom.append(u*.5-Vector3.UP*.5)
  top.append(u*(.34+.07*sin(a*3.+.54))+Vector3.UP*(.29+.12*sin(a)))
 for i in 6:
  for v in [bottom[i],bottom[i+1],top[i+1],bottom[i],top[i+1],top[i],top[i],top[i+1],Vector3(.12,.5,.09)]:
   b.set_smooth_group(-1)
   b.add_vertex(v)
 b.generate_normals()
 return b.commit()

# 成组的风裂冰柱，靠近河岸处降低高度。
static func plates(g,v,p,h,k,count):
 for j in count:
  var a=j*2.399
  var s=h*v.rng.randf_range(.32,1.23)
  var axis=Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,v.rng.randf_range(.07,.72))
  var off=Vector3(sin(a),0,cos(a))*h*.23*v.rng.randf()
  tilted(g,p+off+axis.y*s*.32,Vector3(.22*s,s,.43*s),"fr_ice",axis,k)

static func wilds(g,v,k):
 var r=v.rng
 # Stepped, tilted rock strata beneath the snow line.
 for i in 180:
  var x=r.randf_range(-16.,16.)
  var z=r.randf_range(-12.,-6.4)
  if v.room(x,z)<.98 or v.shore(x,z)<.74: continue
  var h=r.randf_range(.58,2.26)*smoothstep(6.,9.,-z)+.45
  var axis=Basis(Vector3.UP,r.randf()*TAU)*Basis(Vector3.RIGHT,r.randf_range(-.36,.24))
  var p=Vector3(x,v.altitude(x,z),z)
  tilted(g,p,Vector3(2.75,h*1.67,2.03),"fr_rock",axis,6)
  if i%5==0: plates(g,v,p+Vector3.UP*h*.47,h*.68,k,8)
 for i in 165:
  var z=r.randf_range(-12.,13.)
  var x=v.center(z)+v.width(z)*r.randf_range(.73,1.22)*(-1 if i%2 else 1)
  if v.room(x,z)<.12: continue
  var p=Vector3(x,-.03,z)
  var h=r.randf_range(.14,.59)
  if i%8==0 and v.room(x,z)>.68:
   plates(g,v,p,h*2.66,k,6)
  else:
   g.part(p,Vector3(h,h*.51,h*1.24),"fr_ice" if i%3 else "fr_rock",6,r.randf()*TAU)
 for i in 1970:
  var x=r.randf_range(-15.,15.)
  var z=r.randf_range(-10.,11.)
  var d=minf(v.room(x,z),v.shore(x,z))
  if d<.04: continue
  var p=Vector3(x,v.altitude(x,z)-.047,z)
  var s=r.randf_range(.12,.93)*minf(d,1.)
  if i%4==0 and d>.52 and v.room(x,z-.57)>.34:
   var h=r.randf_range(1.18,3.43)
   if z>-.6 and z<7.25: h*=.65
   if abs(x)<9. and abs(z)<5.2: h*=.7
   if r.randf()<.21: plates(g,v,p,h*.54,k,7)
   else:
    g.part(p+Vector3.UP*.27*h,Vector3(.054*h,.59*h,.054*h),"512e26",1)
    g.part(p,Vector3.ONE*h,"fr_spruce",5,r.randf()*TAU)
  elif i%3==0:
   g.part(p,Vector3(s*1.9,s*.53,s*1.34),"fr_snow",8,r.randf()*TAU)
  else:
   g.part(p,Vector3(s,s*r.randf_range(.3,.89),s*1.29),"fr_rock",6,r.randf()*TAU)

# The arch is cut from two circular arcs. Each voussoir has its own radial orientation.
static func arch(g,p,yaw,w,rise,thick,depth,c,segments=9):
 var basis=Basis(Vector3.UP,yaw)
 var radius=.25*w+rise*rise/w
 var spread=atan2(rise,radius-.5*w)
 for side in [-1,1]:
  var last=p+basis.x*(side*.5*w)
  for i in range(1,segments+1):
   var t=i*spread/segments
   var q=p+basis*Vector3(side*(.5*w-radius+radius*cos(t)),radius*sin(t),0)
   beam(g,last,q,thick,depth,c,basis.z)
   last=q

static func lancet(g,p,yaw,w,h):
 var basis=Basis(Vector3.UP,yaw)
 var shaft=h-w*.62
 var light="ffac43"
 g.part(p+Vector3.UP*shaft*.5,Vector3(w,shaft,.064),"131e2b",0,yaw)
 g.part(p+basis*Vector3(0,shaft*.5,.034),Vector3(.69*w,.92*shaft,.024),light,0,yaw)
 for side in [-1,1]:
  var rail=p+basis*Vector3(.45*side*w,.5*shaft,.044)
  g.part(rail,Vector3(.12*w,shaft,.076),"fr_brick",0,yaw)
  for i in 5:
   var t=(i+.5)/5.
   g.part(p+basis*Vector3(0,shaft+t*.545*w,.005),Vector3((1.-t*t)*w*.77,.12*w,.045),"131e2b",0,yaw)
   g.part(p+basis*Vector3(0,shaft+t*.467*w,.034),Vector3((1.-t*t)*w*.61,.1*w,.024),light,0,yaw)
  beam(g,p+basis*Vector3(0,shaft-.07*w,.055),p+basis*Vector3(side*.21*w,shaft+.24*w,.055),.046*w,.036,"171923",basis.z)
 arch(g,p+Vector3.UP*shaft+basis.z*.049,yaw,w*.91,w*.62,w*.13,.088,"fr_brick",5)
 g.part(p+basis*Vector3(0,shaft*.5,.063),Vector3(.07*w,shaft,.037),"15212b",0,yaw)
 for y in [.33,.67]:
  g.part(p+basis*Vector3(0,shaft*y,.061),Vector3(.82*w,.06*w,.047),"15212b",0,yaw)
 g.part(p+basis*Vector3(0,0,.055),Vector3(w*1.17,w*.17,.17),"fr_brick",0,yaw)

static func rose(g,p,yaw,r):
 var b=Basis(Vector3.UP,yaw)
 var face=b*Basis(Vector3.RIGHT,PI*.5)
 for row in [[1.13,.01,"fr_brick"],[1.01,.055,"182334"],[.93,.078,"ff9837"]]:
  tilted(g,p+b.z*row[1],Vector3(2*r*row[0],.074,2*r*row[0]),row[2],face,4)
 for j in 12:
  var a=j*TAU/12.
  var u=b*Vector3(sin(a),cos(a),0)
  var v=b*Vector3(cos(a),-sin(a),0)
  var q=p+b.z*.137
  beam(g,q+u*r*.16,q+u*r*.92,.063*r,.048,"172434",b.z)
  for signum in [-1,1]:
   beam(g,q+u*r*.46,q+(u*.78+v*signum*.21)*r,.049*r,.049,"1d2f3b",b.z)
  tilted(g,q+u*r*.96,Vector3(.492*r,.155*r,.086),"fr_brick",b*Basis(Vector3.BACK,-a))
 tilted(g,p+b.z*.143,Vector3(.51*r,.058,.51*r),"776351",face,1)
 tilted(g,p+b.z*.179,Vector3(.38*r,.046,.38*r),"ffd281",face,1)

static func cross_finial(g,p,s):
 g.part(p+Vector3.UP*.16*s,Vector3(.022,.42,.025)*s,"bf843d")
 g.part(p+Vector3.UP*.278*s,Vector3(.225,.032,.032)*s,"cf9953")
 g.part(p+Vector3.UP*.044*s,Vector3(.112,.146,.112)*s,"776351",8)

static func pinnacle(g,p,w,h):
 g.part(p+Vector3.UP*h*.18,Vector3(w*.81,h*.36,w*.81),"fr_brick")
 g.part(p+Vector3.UP*h*.36,Vector3(w,h*.061,w),"fr_snow")
 g.part(p+Vector3.UP*h*.665,Vector3(w,h*.635,w),"354958",2)
 g.part(p+Vector3.UP*h*.962,Vector3(.15*w,.128*h,.15*w),"cf9953",1)

static func steeple(g,p,w,h,spire):
 # Alternate bonding at the corners breaks the regular grid of mortar.
 for i in 13:
  var band=p+Vector3.UP*h*(i+.5)/13.
  var a=(i%2)*PI*.5
  for j in 3:
   var off=Vector3(w*(j-1)/3.,0.,0.).rotated(Vector3.UP,a)
   g.part(band+off,Vector3(w*.334,h*.077,w),"fr_brick",0,a)
 for t in [.065,.46,.57,.935,1.]:
  g.part(p+Vector3.UP*h*t,Vector3(w*1.12,.105,w*1.12),"fr_brick")
  g.part(p+Vector3.UP*(h*t+.057),Vector3(w*1.14,.027,w*1.14),"fr_snow")
 for i in 4:
  var a=i*PI*.5
  var b=Basis(Vector3.UP,a)
  var q=p+b.z*.513*w
  var corner=p+(b.x+b.z)*(.46*w)
  g.part(corner+Vector3.UP*h*.5,Vector3(.171*w,h,.174*w),"fr_brick")
  pinnacle(g,corner+Vector3.UP*h,.217*w,w*.81)
  for signum in [-1,1]:
   lancet(g,q+b.x*signum*.17*w+Vector3.UP*.605*h,a,.305*w,h*.314)
  lancet(g,q+Vector3.UP*h*.154,a,w*.26,h*.263)
  for j in 6:
   var icicle=q+b.x*(j-2.5)*.132*w+b.z*.043*w
   var s=.074+.18*abs(sin(j*7.45+a))
   tilted(g,icicle+Vector3.UP*(h-s*.5),Vector3(.04,s,.04),"fr_ice",Basis(Vector3.RIGHT,PI),2)
 var roof=p+Vector3.UP*(h+.068)
 g.part(roof+Vector3.UP*spire*.48,Vector3(w*1.29,spire,w*1.29),"364551",2)
 for i in 10:
  var radius=.66*w*(1.-i*.094)
  var q=roof+Vector3.UP*spire*i*.095
  g.part(q,Vector3(2.*radius,.043,2.*radius),"fr_brick",1)
  g.part(q+Vector3.UP*.021,Vector3(radius*1.996,.025,radius*1.996),"fr_snow",1)
  for j in 9:
   var a=j*TAU/9.+(i%2)*.29
   var pos=q+Vector3(sin(a)*radius*.951,.011,cos(a)*radius*.951)
   g.part(pos,Vector3(.064,.065,.068),"fr_snow",6)
 for j in 8:
  var u=Vector3(sin(j*PI*.25),0,cos(j*PI*.25))
  beam(g,roof+u*.654*w,roof+Vector3.UP*spire,.034,.039,"776351",u)
 cross_finial(g,roof+Vector3.UP*spire,1.23)

static func nave(g,p,w,h,length):
 # Narthex, rose tracery, buttresses, 17 overlapping courses of slate per slope.
 var front=p+Vector3.BACK*.5*length
 for i in 9:
  for j in 5:
   var q=p+Vector3((j-2)*.2*w,(i+.5)*h/9.,0)
   g.part(q,Vector3(w*.201,h*.1113,length),"fr_brick")
 for side in [-1,1]:
  for i in 5:
   var q=p+Vector3(side*w*.535,0,(.5-.25*i)*length)
   g.part(q+Vector3.UP*h*.45,Vector3(.23,.91*h,.25),"fr_brick")
   var foot=q+Vector3(side*w*.187,0,0)
   g.part(foot+Vector3.UP*h*.24,Vector3(.199,h*.49,.278),"fr_brick")
   pinnacle(g,foot+Vector3.UP*h*.49,.254,.763)
   beam(g,foot+Vector3.UP*h*.42,q+Vector3.UP*h*.814,.147,.213,"fr_brick")
   beam(g,foot+Vector3.UP*h*.48,q+Vector3.UP*h*.874,.035,.228,"fr_snow")
   if i<4:
    lancet(g,p+Vector3(side*w*.504,h*.306,(.375-.25*i)*length),side*PI*.5,.369,h*.526)
  for i in 17:
   var t=i/17.
   var x=(1.-t)*w*.56*side
   var a=p+Vector3(x,h+w*.656*t,0.)
   var b=p+Vector3(x-w*.56*side/17.,h+w*.656*(t+1./17.),0.)
   beam(g,a,b,.143,length+.38,"34404c")
   beam(g,a+Vector3.UP*.121,b+Vector3.UP*.108,.072,length+.392,"fr_snow")
  lancet(g,front+Vector3(side*w*.297,.38,0.),0,.30,h*.57)
 for i in 17:
  var t=(i+.5)/17.
  g.part(front+Vector3.UP*(h+w*.65*t),Vector3(w*(1.-t),.04*w,.17),"fr_brick")
 rose(g,front+Vector3.UP*h*.939,0,w*.215)
 var door=w*.265
 g.part(front+Vector3(0,.47,.028),Vector3(door,.95,.135),"512e26")
 arch(g,front+Vector3(0,.89,.09),0,door,.52,.107,.18,"fr_brick")
 for i in 3:
  g.part(front+Vector3(0,.05+.096*i,.53-.157*i),Vector3(door+.68-.08*i,.103,.372),"fr_brick")
 for i in 6:
  cross_finial(g,p+Vector3(0,h+w*.655,length*(.5-i*.2)),1.38 if i==0 else .62)
 g.lamp(front+Vector3(0,h*.889,.67),Color("ff9139"),.46,2.17)

static func abbey(g):
 var gate=Vector3(10.72,0.,0.)
 for side in [-1,1]:
  var q=gate+Vector3(.36,0,side*1.69)
  steeple(g,q,1.36,3.89 if side==-1 else 3.18,2.27 if side==-1 else 1.85)
  for j in 7:
   g.part(gate+Vector3(.063,.118+j*.235,side*1.05),Vector3(1.27,.235,.216),"fr_brick")
  g.lamp(gate+Vector3(-.83,1.21,side*.816),Color("ff8e31"),1.28,2.19)
  for j in 9:
   var h=.23+.054*sin(j*2.1)
   g.part(gate+Vector3(-.24,1.98-h*.5,side*j*.102),Vector3(.058,h,.053),"445169")
   tilted(g,gate+Vector3(-.24,1.96-h,side*j*.102),Vector3(.09,.14,.09),"445169",Basis(Vector3.RIGHT,PI),2)
 arch(g,gate+Vector3(-.27,1.56,0),-PI*.5,2.12,1.31,.278,.818,"fr_brick",14)
 arch(g,gate+Vector3(-.72,1.56,0),-PI*.5,2.13,1.33,.062,.066,"cf9953",17)
 g.part(gate+Vector3(.37,2.57,0),Vector3(1.091,1.26,2.151),"fr_brick")
 g.part(gate+Vector3(.41,3.23,0),Vector3(1.36,.142,2.386),"fr_snow")
 rose(g,gate+Vector3(-.195,2.715,0),-PI*.5,.334)
 nave(g,Vector3(13.21,0,-.56),2.54,2.98,5.99)
 nave(g,Vector3(-.276,.008,-7.11),2.23,1.975,3.52)
 steeple(g,Vector3(-1.96,0,-6.54),.965,2.69,1.54)

static func torch(g,p):
 g.part(p+Vector3.UP*.155,Vector3(.232,.39,.232),"fr_brick",3)
 g.part(p+Vector3.UP*.512,Vector3(.082,.53,.082),"445169",1)
 g.part(p+Vector3.UP*.732,Vector3(.31,.081,.31),"776351",3)
 g.part(p+Vector3.UP*.899,Vector3(.197,.265,.197),"ff9837",1)
 for i in 4:
  var a=i*PI*.5
  g.part(p+Vector3(.096*sin(a),.91,.096*cos(a)),Vector3(.029,.319,.03),"445169")
 g.part(p+Vector3.UP*1.123,Vector3(.326,.217,.326),"364551",2)
 g.part(p+Vector3.UP*1.178,Vector3(.244,.155,.244),"fr_snow",2)
 g.lamp(p+Vector3.UP*.925,Color("ff852b"),1.1,2.38)

static func causeway(g,v):
 var route=g.routes[0]
 var start=route.get_closest_offset(Vector3(.25,0,0.))
 var end=route.get_closest_offset(Vector3(2.92,0,-1.87))
 var steps=ceili((end-start)/.29)
 for i in steps:
  var frame=route.sample_baked_with_rotation(lerpf(start,end,(i+.5)/steps),true)
  tilted(g,frame.origin-Vector3.UP*.098,Vector3(1.89,.315,.44),"fr_brick",frame.basis)
  for side in [-1,1]:
   var q=frame.origin+frame.basis.x*side*.854
   tilted(g,q+Vector3.UP*.092,Vector3(.153,.17,.269),"fr_brick",frame.basis)
   tilted(g,q+Vector3.UP*.192,Vector3(.162,.043,.261),"fr_snow",frame.basis)
   if i==0 or i==steps-1: torch(g,q)
 for q in [Vector2(-10.38,-1.77),Vector2(-10.01,2.04),Vector2(-4.13,-5.55),Vector2(-4.55,4.69),Vector2(-2.27,.36),Vector2(5.67,-3.73),Vector2(7.48,3.18),Vector2(9.28,-.862),Vector2(-.95,-4.94)]:
  if v.room(q.x,q.y)>.1: torch(g,Vector3(q.x,v.altitude(q.x,q.y),q.y))

static func terrain(g):
 var v=Valley.new()
 v.init(g)
 var snow=material(g,"fr_snow",0,"rocky_terrain_02")
 var road=material(g,"fr_road",1,"cobblestone_floor_03")
 material(g,"fr_spruce",2)
 material(g,"fr_rock",3,"mossy_rock")
 material(g,"fr_brick",4,"mossy_rock")
 var glacier=material(g,"fr_glacier",5)
 material(g,"fr_ice",6)
 var k=g.shapes.size()
 g.shapes.append(shard_mesh())
 for side in [-1,1]: v.surface(g,side,snow)
 v.surface(g,0,glacier)
 for route in g.routes: g.pave(route,road,1.68)
 causeway(g,v)
 wilds(g,v,k)
 abbey(g)

static func atmosphere(g,env,sun,fill,drifting):
 sun.rotation_degrees=Vector3(-29.,-132.,0)
 sun.light_color=Color("ffe6cc")
 sun.light_energy=1.38
 sun.light_angular_distance=1.08
 fill.light_color=Color("91bfff")
 fill.light_energy=.32
 env.sky.sky_material.sky_top_color=Color("315987")
 env.sky.sky_material.sky_horizon_color=Color("c0ddef")
 env.sky.sky_material.ground_horizon_color=Color("93b7d1")
 env.ambient_light_color=Color("a7b9d3")
 env.ambient_light_energy=.785
 env.fog_light_color=Color("a7cbf2")
 env.fog_density=.0015
 env.volumetric_fog_albedo=Color("739eca")
 env.volumetric_fog_density=.0088
 env.volumetric_fog_anisotropy=.48
 env.glow_intensity=.48
 env.adjustment_contrast=1.038
 env.adjustment_saturation=.935
 env.tonemap_exposure=.712
 for n in g.get_children():
  if n is FogVolume:
   n.material.albedo=Color("aecff0")
   n.material.density=.074
 var mat=drifting.mesh.material
 var flake=GradientTexture2D.new()
 flake.width=32
 flake.height=32
 flake.fill=GradientTexture2D.FILL_RADIAL
 flake.fill_from=Vector2(.5,.5)
 flake.fill_to=Vector2(.5,.995)
 flake.gradient=Gradient.new()
 flake.gradient.offsets=PackedFloat32Array([0.,.28,1.])
 flake.gradient.colors=PackedColorArray([Color.WHITE,Color(.95,.97,1.,.85),Color(1.,1.,1.,0.)])
 mat.albedo_texture=flake
 mat.albedo_color=Color(1.46,1.64,1.91)
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 drifting.amount=2250
 drifting.lifetime=9.
 drifting.preprocess=8.
 drifting.emission_box_extents=Vector3(17.,1.3,14.)
 drifting.position=Vector3(-2.8,8.2,0.)
 drifting.direction=Vector3(.47,-1.,.11)
 drifting.spread=21.
 drifting.gravity=Vector3(.026,-.102,.019)
 drifting.initial_velocity_min=.89
 drifting.initial_velocity_max=1.67
 drifting.scale_amount_min=.017
 drifting.scale_amount_max=.062
 drifting.restart()

static func tick(_g,_t):
 pass

