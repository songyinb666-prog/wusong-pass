extends RefCounted

const FLOW=preload("res://lava_flow.gdshader")
const STONE=preload("res://lava_stone.gdshader")
const PLUME=preload("res://lava_plume.gdshader")
const BASALT="lavaBasalt"
const BLOCK="lavaAshlar"
const IRON="lavaIron"
const BRONZE="bf843d"
const EMBER="ff6720"
const SEA=-.88

static func _material(g,key,shader):
 var m=ShaderMaterial.new()
 m.shader=shader
 m.set_shader_parameter("grain",g.grain)
 g.mats[key]=m
 return m

static func _materials(g):
 for row in [[BASALT,"5d5d63","rocky_terrain_02"],[BLOCK,"807468","cobblestone_floor_03"],[IRON,"504e56","mossy_rock"],["lavaRoad","ac947b","cobblestone_floor_03"]]:
  var m=_material(g,row[0],STONE)
  m.set_shader_parameter("cells",g.cells)
  m.set_shader_parameter("tint",Color(row[1]))
  m.set_shader_parameter("road",row[0]=="lavaRoad")
  g.physical(m,row[2])
 for key in ["lavaFlow","lavaFalls"]:
  var m=_material(g,key,FLOW)
  m.set_shader_parameter("cells",g.cells)
  m.set_shader_parameter("cascade",key=="lavaFalls")
 for key in ["lavaFire","lavaSmoke"]:
  var m=_material(g,key,PLUME)
  m.set_shader_parameter("smoke",key=="lavaSmoke")

# Bevelled, fractured column with irregular joints between strata.
static func _column():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var last=[]
 for pair in [[-.5,.53],[-.02,.51],[.01,.472],[.021,.492],[.433,.484],[.488,.435],[.5,0.]]:
  var ring=[]
  for i in 6:
   var a=i*TAU/6.
   var r=pair[1]*(1.+.051*cos(3.*a+1.2))
   ring.append(Vector3(r*cos(a),pair[0]+.071*r*sin(2.*a+1.1)+.068*pair[0]*r*cos(a),r*sin(a)))
  if not last.is_empty():
   for i in 6:
    var j=(i+1)%6
    var face=[last[i],last[j],ring[j]]
    if pair[1]>0.: face.append_array([last[i],ring[j],ring[i]])
    for p in face:
     st.set_smooth_group(-1)
     st.add_vertex(p)
  last=ring
 st.generate_normals()
 return st.commit()

static func _basalt(g,p,w,top):
 var h=top-SEA+.38
 g.part(Vector3(p.x,top-h*.5,p.z),Vector3(w,h,w*1.08),BASALT,g.shapes.size()-1,randf()*TAU)

# Angled beams and voussoirs share the existing instancing batches.
static func _beam(g,a,b,w,d,c):
 var delta=b-a
 var y=delta.normalized()
 var x=y.cross(Vector3.RIGHT if abs(y.x)<.95 else Vector3.BACK).normalized()
 var basis=Basis(x,y,x.cross(y)).scaled_local(Vector3(w,delta.length(),d))
 var key=c+"0"
 if not g.batches.has(key): g.batches[key]=[0,c,[]]
 g.batches[key][2].append(Transform3D(basis,(a+b)*.5))

static func _flame(g,p,s,smoke=false):
 for i in 4:
  var a=i*2.4
  var h=s*(1.03-i*.145)
  var offset=Vector3(sin(a)*s*i*.052,h*.45,cos(a)*s*i*.052)
  g.part(p+offset,Vector3(.43*s,h,.43*s),"lavaFire",2,a)
 if smoke:
  g.part(p+Vector3.UP*1.39*s,Vector3(1.18,2.73,1.18)*s,"lavaSmoke",1)

static func _brazier(g,p,s):
 for row in [[.0,.34,.17,IRON],[.12,.25,.09,BRONZE],[.34,.14,.43,"413540"],[.55,.27,.09,BRONZE],[.64,.39,.14,IRON],[.72,.45,.05,BRONZE],[.754,.39,.045,EMBER]]:
  g.part(p+Vector3.UP*row[0]*s,Vector3(row[1],row[2],row[1])*s,row[3],1)
 for i in 6:
  var a=i*PI/3.
  g.part(p+Vector3(sin(a)*.204,.822,cos(a)*.204)*s,Vector3(.052,.31,.052)*s,"413540",2)
 _flame(g,p+Vector3.UP*.74*s,s*.63,true)

static func _bridge(g,route):
 var length=route.get_baked_length()
 g.pave(route,g.mats.lavaRoad,1.49)
 var count=ceili(length/.34)
 for i in count:
  var a=route.sample_baked(length*i/count)
  var b=route.sample_baked(length*(i+1)/count)
  var mid=(a+b)*.5
  mid.y=0.
  var axis=(b-a).normalized()
  var yaw=atan2(-axis.z,axis.x)
  var left=Vector3(-axis.z,0,axis.x)
  g.part(mid-Vector3.UP*.088,Vector3(.57,.298,1.64),IRON,0,yaw)
  for side in [-1,1]:
   var edge=mid+left*.79*side
   g.part(edge+Vector3.UP*.037,Vector3(.38,randf_range(.138,.205),.171),BLOCK,0,yaw)
   g.part(edge-Vector3.UP*.161,Vector3(.45,.032,.106),BRONZE,0,yaw)
   if i%6==2:
    g.part(edge+Vector3.UP*.086,Vector3(.127,.124,.207),BRONZE,0,yaw)
    g.part(edge+Vector3.UP*.151,Vector3(.054,.023,.055),"413540",1)
   if i%11==4:
    g.part(edge+Vector3.UP*.161,Vector3(.226,.32,.24),IRON,0,yaw)
    g.part(edge+Vector3.UP*.327,Vector3(.231,.038,.253),BRONZE,0,yaw)
    g.part(edge+Vector3.UP*.356,Vector3(.112,.026,.142),EMBER,0,yaw)
   if i%22==4 and side==-1:
    _flame(g,edge+Vector3.UP*.362,.33)
  if i%5==1:
   g.part(mid-Vector3.UP*.57,Vector3(.51,1.29,1.75),BLOCK,0,yaw)
   g.part(mid-Vector3.UP*.642,Vector3(.69,.185,1.95),IRON,0,yaw)
   for side in [-1,1]:
    var p=mid+left*.88*side
    _basalt(g,p,.53,-.27)
    _beam(g,p-Vector3.UP*.63,p+axis*.634-Vector3.UP*.202,.118,.118,IRON)
    _beam(g,p-Vector3.UP*.63,p-axis*.634-Vector3.UP*.202,.118,.118,IRON)
  if i%2==0:
   var p=mid+left*randf_range(-.58,.58)
   g.part(p+Vector3.UP*.078,Vector3(.065,.026,.051)*randf_range(.27,1.3),BLOCK,6,yaw)

static func _island(g,p):
 _basalt(g,p,2.12,-.028)
 for i in 14:
  var a=i*TAU/14.
  var q=p+Vector3(cos(a),0,sin(a))*randf_range(.86,1.)
  _basalt(g,q,randf_range(.44,.64),randf_range(-.34,-.025))
  g.part(q+Vector3.UP*randf_range(-.58,-.39),Vector3(.84,.68,.96),BASALT,6,a)
 g.part(p-Vector3.UP*.107,Vector3(2.09,.19,2.09),IRON,1)
 g.part(p-Vector3.UP*.177,Vector3(2.116,.032,2.116),BRONZE,1)

static func _cliffs(g):
 # The gaps in the northern rim line up with the spillways.
 for i in 57:
  var x=i*.72-20.
  for j in 4:
   var z=-7.11-j*.72+sin(x*.71)*.41+randf_range(-.29,.29)
   var h=.37+j*.92+.43*sin(x*.93)+randf_range(-.72,.89)
   if j<2 and (abs(x+8.95)<1.16 or abs(x-2.4)<1.42): h=-.59
   var p=Vector3(x,0,z)
   _basalt(g,p,randf_range(1.1,1.67),h)
   if j<3 and h>.43:
    g.part(p+Vector3(.12,h*.56,.21),Vector3(1.46,h*.85,1.34),BASALT,6,x+j)
   if j==0:
    for k in 3:
     var q=p+Vector3(randf_range(-.53,.53),-.56,randf_range(.42,1.01))
     g.part(q,Vector3(.89,randf_range(.6,1.3),1.02),BASALT,6,x+k)
 for row in [[-8.95,-7.28,2.41,1.09],[2.4,-7.17,2.98,1.37]]:
  var q=Vector3(row[0],0,row[1])
  for i in 9:
   var w=row[3]
   var t=float(i)/8.-.5
   var top=row[2]*(1.-.83*t*t)+randf_range(-.12,.15)
   var p=q+Vector3(t*w,0,.15*cos(t*5.)+randf_range(-.13,.13))
   g.part(p+Vector3.UP*(top*.5-.5),Vector3(.21*w,top+1.,.37),"lavaFalls",1)
   g.part(p+Vector3(0,top-.068,-.66),Vector3(.213*w,.125,1.39),"lavaFalls")
   g.part(p+Vector3(0,-.818,.135),Vector3(.39,.4,.53),"lavaFlow",8)
   if i%3==0: _flame(g,p+Vector3(0,-.76,.22),.67,true)
 for i in 96:
  var p=Vector3(randf_range(-22,22),-1.2,randf_range(-21,-10.9))
  var h=randf_range(4.1,9.2)+abs(p.z)*.53
  g.part(p,Vector3(randf_range(3.,7.),h,randf_range(2.7,6.1)),BASALT,6,randf()*TAU)
 for side in [-1,1]:
  for i in 84:
   var p=Vector3(randf_range(13.8,21.8)*side,0,randf_range(-11.,12.))
   if side<0 and min(abs(p.z-3.3),abs(p.z+3.7))<1.8 and p.x>-17.: continue
   _basalt(g,p,randf_range(2.4,4.55),randf_range(.39,3.74))
 for i in 99:
  var p=Vector3(randf_range(-21,21),0,randf_range(8.4,16.))
  _basalt(g,p,randf_range(1.14,2.98),minf(p.z-8.2,randf_range(.18,2.91)))
  g.part(p-Vector3.UP*.35,Vector3(2.37,randf_range(.6,2.18),2.88),BASALT,6,i)
 for i in 214:
  var p=Vector3(randf_range(-13.,11.),0,randf_range(-6.4,7.95))
  var dist=minf(g.routes[0].get_closest_point(p).distance_to(p),g.routes[1].get_closest_point(p).distance_to(p))
  for pad in g.pads: dist=minf(dist,p.distance_to(pad))
  if dist<1.27: continue
  var s=minf(dist-.91,randf_range(.19,.94))
  _basalt(g,p,s*1.43,-.86+s*.98)
  for k in 5:
   var q=p+Vector3(cos(k*2.4)*s*.73,-.76,sin(k*2.4)*s*.73)
   g.part(q,Vector3(s,.77*s,s)*randf_range(.49,1.24),BASALT,6,k)
  if randf()<.13: _flame(g,p+Vector3.UP*(-.89+s),s*.75,true)

static func _turret(g,p,s):
 var r=.71*s
 g.part(p+Vector3.UP*.71*s,Vector3(1.53,3.65,1.53)*s,IRON,1)
 for j in 8:
  var a=PI*j*.25
  var normal=Vector3(sin(a),0,cos(a))
  var q=p+normal*r
  # Recessed furnace slits behind the outer ribs.
  g.part(q+normal*.059*s+Vector3.UP*1.89*s,Vector3(.21,.98,.055)*s,"251f2c",0,a)
  g.part(q+normal*.091*s+Vector3.UP*1.89*s,Vector3(.073,.75,.025)*s,EMBER,0,a)
  g.part(q+normal*.092*s+Vector3.UP*2.26*s,Vector3(.073,.21,.038)*s,"ffbb51",2,a)
  var x=a+PI*.125
  var rib=Vector3(sin(x),0,cos(x))
  var b=p+rib*.82*s
  g.part(b+Vector3.UP*.25*s,Vector3(.24,2.05,.35)*s,BLOCK,3,x)
  g.part(b+Vector3.UP*1.95*s,Vector3(.124,1.75,.145)*s,BLOCK,0,x)
  for h in [1.2,2.51,2.89]:
   g.part(b+Vector3.UP*h*s,Vector3(.19,.073,.19)*s,BRONZE,0,x)
  _beam(g,b+Vector3.UP*2.91*s,p+rib*.37*s+Vector3.UP*3.48*s,.097*s,.117*s,IRON)
  g.part(b+Vector3.UP*3.36*s,Vector3(.224,1.05,.229)*s,IRON,2,x)
  g.part(b+Vector3.UP*3.78*s,Vector3(.071,.41,.071)*s,BRONZE,2,x)
 for row in [[.05,1.89,.19,IRON],[.22,1.82,.057,BRONZE],[1.12,1.76,.177,BLOCK],[1.22,1.84,.046,BRONZE],[2.5,1.73,.188,BLOCK],[2.62,1.86,.044,BRONZE],[2.73,1.92,.17,IRON],[2.84,1.85,.057,BRONZE],[2.91,1.23,.117,EMBER]]:
  g.part(p+Vector3.UP*row[0]*s,Vector3(row[1],row[2],row[1])*s,row[3],1)
 _flame(g,p+Vector3.UP*2.97*s,s*1.14,true)

static func _gate(g,z):
 var p=Vector3(10.78,0,z)
 g.part(p+Vector3(.37,.97,0),Vector3(1.25,3.92,3.12),IRON)
 g.part(p+Vector3(-.26,1.22,0),Vector3(.075,2.48,1.95),"231a22")
 for j in 13:
  var offset=(j-6)*.145
  var h=1.4+sqrt(1.-offset*offset)
  g.part(p+Vector3(-.34,h*.5,offset),Vector3(.129,h,.127),"413540")
  g.part(p+Vector3(-.324,h*.5,offset+.069),Vector3(.037,h,.023),EMBER)
 for h in [.21,1.42,1.62,2.]:
  g.part(p+Vector3(-.444,h,0),Vector3(.11,.098,1.93),BRONZE)
  for i in 9:
   g.part(p+Vector3(-.511,h,.203*i-.81),Vector3(.054,.057,.061),IRON,8)
 for side in [-1,1]:
  for j in 5:
   g.part(p+Vector3(-.39,j*.29+.145,side*1.06),Vector3(.69,.279,.34),BLOCK)
  _beam(g,p+Vector3(-.44,.27,.81*side),p+Vector3(-.44,1.42,.09*side),.095,.094,BRONZE)
  var q=p+Vector3(-1.08,0,side*1.07)
  g.part(q-Vector3.UP*.45,Vector3(.71,1.13,.71),BLOCK,1)
  _brazier(g,q+Vector3.UP*.09,.89)
  _turret(g,p+Vector3(.17,0,side*1.69),.843)
 for i in 15:
  var a=PI*i/15.+.004
  var b=PI*(i+1)/15.-.004
  var center=p+Vector3(-.409,1.43,0)
  var u=Vector3(0,sin(a),cos(a))
  var v=Vector3(0,sin(b),cos(b))
  _beam(g,center+u*1.064,center+v*1.064,.373,.61,BLOCK if i!=7 else BRONZE)
  _beam(g,center+u*.902-Vector3.RIGHT*.284,center+v*.902-Vector3.RIGHT*.284,.064,.12,BRONZE)
 for row in [[2.79,.18,IRON],[2.91,.054,BRONZE],[3.02,.163,BLOCK]]:
  g.part(p+Vector3(.08,row[0],0),Vector3(1.66,row[1],3.26),row[2])
 for i in 5:
  var q=p+Vector3(-.45,3.26,.41*(i-2))
  g.part(q,Vector3(.51,.37,.35),IRON)
  g.part(q+Vector3.UP*.21,Vector3(.53,.064,.39),BRONZE)
  g.part(q+Vector3.UP*.53,Vector3(.235,.81,.235),IRON,2)
 g.part(p+Vector3(-.81,2.74,0),Vector3(.268,.725,.394),BRONZE,3)
 g.part(p+Vector3(-.926,2.73,0),Vector3(.119,.37,.139),"ffbb55",8)

static func _fortress(g):
 for z in [-3.2,3.2]: _gate(g,z)
 g.part(Vector3(12.21,.53,0),Vector3(1.67,3.75,16.),IRON)
 for i in 21:
  var p=Vector3(11.75,2.52,(i-10)*.764)
  g.part(p,Vector3(1.12,.54,.61),BLOCK)
  g.part(p+Vector3.UP*.26,Vector3(1.17,.087,.643),BRONZE)
 for z in [-7.12,7.12]: _turret(g,Vector3(11.23,0,z),1.01)
 _turret(g,Vector3(11.24,0,0),1.23)
 for i in 16:
  var p=Vector3(13.+randf()*4.56,0,randf_range(-10.,10.))
  var h=randf_range(3.45,8.2)
  g.part(p+Vector3.UP*(h*.5-.5),Vector3(1.72,h,1.72),IRON,1)
  g.part(p+Vector3.UP*h,Vector3(1.89,1.82,1.89),IRON,2)
  g.part(p+Vector3.UP*(h-.82),Vector3(1.97,.087,1.97),BRONZE,1)
  for a in 8:
   var ang=a*PI*.25
   g.part(p+Vector3(sin(ang)*.86,h-1.88,cos(ang)*.86),Vector3(.081,1.37,.094),EMBER,0,ang)

static func terrain(g):
 _materials(g)
 g.shapes.append(_column())
 var pool=MeshInstance3D.new()
 pool.name="熔火深渊"
 var plane=PlaneMesh.new()
 plane.size=Vector2(52,48)
 plane.subdivide_width=207
 plane.subdivide_depth=191
 pool.mesh=plane
 pool.material_override=g.mats.lavaFlow
 pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 g.add_child(pool)
 pool.position.y=SEA
 _cliffs(g)
 for route in g.routes: _bridge(g,route)
 for p in g.pads: _island(g,p)
 _fortress(g)
 for z in [-3.7,3.3]:
  for side in [-1,1]:
   var p=Vector3(-10.98,0,z+side*1.19)
   _basalt(g,p,.97,.02)
   _brazier(g,p,1.21)

static func atmosphere(g,env,sun,fill,drifting):
 var sky=env.sky.sky_material
 sky.sky_top_color=Color("24223e")
 sky.sky_horizon_color=Color("ffa064")
 sky.ground_horizon_color=Color("bd562e")
 sky.ground_bottom_color=Color("5f1b1f")
 sun.rotation_degrees=Vector3(-31,-133,0)
 sun.light_color=Color("ffac73")
 sun.light_energy=1.84
 fill.rotation_degrees=Vector3(-57,21,0)
 fill.light_color=Color("b8d4f4")
 fill.light_energy=.48
 env.ambient_light_color=Color("bbcae7")
 env.ambient_light_energy=.47
 env.fog_light_color=Color("945550")
 env.fog_density=.0015
 env.volumetric_fog_albedo=Color("b5786c")
 env.volumetric_fog_density=.0061
 env.volumetric_fog_ambient_inject=.2
 env.glow_intensity=.51
 env.glow_bloom=.03
 env.glow_hdr_threshold=1.17
 env.tonemap_exposure=.76
 env.adjustment_saturation=.91
 for node in g.get_children():
  if node is FogVolume:
   node.material.albedo=Color("975442")
   node.material.density=.048
   node.position.y=-.38
 drifting.amount=552
 drifting.lifetime=6.4
 drifting.preprocess=5.3
 drifting.emission_box_extents=Vector3(13,.83,8.3)
 drifting.position=Vector3(-1,-.49,0)
 drifting.direction=Vector3(.31,1.,.12)
 drifting.spread=33.
 drifting.gravity=Vector3(.17,.13,.046)
 drifting.initial_velocity_min=.18
 drifting.initial_velocity_max=.63
 drifting.scale_amount_min=.005
 drifting.scale_amount_max=.019
 drifting.mesh.size=Vector2(.78,1.74)
 var glint=drifting.mesh.material
 glint.vertex_color_use_as_albedo=true
 glint.albedo_color=Color(3.5,1.11,.21)
 var fade=Gradient.new()
 fade.offsets=PackedFloat32Array([0.,.13,.59,1.])
 fade.colors=PackedColorArray([Color(.8,.21,.02,0.),Color(1.,.79,.35),Color(1.,.32,.05),Color(.23,.1,.08,0.)])
 drifting.color_ramp=fade
 glint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 var lights=[]
 for row in [[-8.95,.51,-6.88,3.9],[2.4,.79,-6.87,4.5],[-9.8,-.29,-.67,3.7],[-4.73,-.31,1.21,3.9],[-.26,-.27,-2.64,3.52],[3.61,-.21,.12,3.82],[8.52,-.19,0.,3.5],[-2.73,-.2,5.71,4.],[7.89,-.18,5.82,3.4],[9.51,1.43,-3.2,3.5],[9.51,1.43,3.2,3.5]]:
  g.lamp(Vector3(row[0],row[1],row[2]),Color("ff6522"),2.2,row[3])
  lights.append(g.get_child(-1))
 g.set_meta("lava_lights",lights)

static func tick(g,t):
 for key in [BASALT,BLOCK,IRON,"lavaRoad","lavaFlow","lavaFalls","lavaFire","lavaSmoke"]:
  g.mats[key].set_shader_parameter("clock",t)
 var lights=g.get_meta("lava_lights",[])
 for i in lights.size():
  var phase=t*3.7+i*8.6
  lights[i].light_energy=1.64+.22*sin(phase)+.14*sin(phase*2.89)+.076*sin(phase*4.17)

