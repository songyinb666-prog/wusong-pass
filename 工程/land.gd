extends "res://river.gd"
var path=Curve3D.new()
var batches={}
var mats={}
var shapes=[]

const Maps=preload("res://routes.gd")
var realm=0
var art
var routes=[]
var pads=[Vector3(-6,0,1.5),Vector3(-2.3,0,5.5),Vector3(-1.9,0,.3),Vector3(2,0,-1.2),Vector3(1.8,0,-6),Vector3(5.6,0,-3.3),Vector3(5.9,0,.3),Vector3(2,0,2),Vector3(8,0,5),Vector3(9,0,-.9)]
var grain
var cells
var library={}
func physical(m,name):
 if not library.has(name):
  var textures=[]
  for suffix in ["diff","nor_gl","arm"]:
   textures.append(load("res://maps/"+name+"_"+suffix+"_2k.jpg"))
  library[name]=textures
 var maps=library[name]
 m.set_shader_parameter("albedo_map",maps[0])
 m.set_shader_parameter("normal_map",maps[1])
 m.set_shader_parameter("arm_map",maps[2])
 m.set_shader_parameter("mapped",true)
func mat(c):
 if mats.has(c): return mats[c]
 if c=="gem":
  var m=ShaderMaterial.new()
  m.shader=preload("res://crystal.gdshader")
  mats[c]=m
 elif c=="pine":
  var m=StandardMaterial3D.new()
  m.vertex_color_use_as_albedo=true
  m.vertex_color_is_srgb=true
  m.albedo_texture=grain
  m.albedo_color=Color(1.08,1.16,1.01)
  m.uv1_triplanar=true
  m.uv1_scale=Vector3(2.4,1.1,2.4)
  m.roughness=.93
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
  mats[c]=m
 elif c.begins_with("ff") or c=="74fff1":
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.emission_enabled=true
  m.emission=Color(c)
  m.emission_energy_multiplier=1.9 if c!="ffda78" else .035
  mats[c]=m
 else:
  var m=ShaderMaterial.new()
  m.shader=preload("res://surface.gdshader")
  m.set_shader_parameter("grain",grain)
  m.set_shader_parameter("tint",Color(c))
  m.set_shader_parameter("rock",c in ["81705a","988363","af936e","746849","707365","60645a","515553","76796a","888576","535b51","9b927b"])
  m.set_shader_parameter("road",c=="ac8c65")
  m.set_shader_parameter("slate",c in ["364551","425463","34404c","48525b","354958","753f34","824639","8b5144"])
  m.set_shader_parameter("masonry",c in ["656261","82786b","8b8175","77736e","9b8f79","b6a17e","a38c74","82787a"])
  m.set_shader_parameter("meadow",c in ["465832","526338","41532b","5e7138"])
  m.set_shader_parameter("cells",cells)
  m.set_shader_parameter("timber",c in ["864629","a35931","bd7542","65362b","512e26","553328","53362a"])
  if m.get_shader_parameter("road"): physical(m,"forest_ground_04")
  elif m.get_shader_parameter("meadow"): physical(m,"rocky_terrain_02")
  elif m.get_shader_parameter("rock") or m.get_shader_parameter("masonry"): physical(m,"mossy_rock")
  elif m.get_shader_parameter("timber"): physical(m,"weathered_planks")
  elif c in ["494447","a48f75","af9475","ab9071"]: physical(m,"cobblestone_floor_03")
  m.set_shader_parameter("metal",c in ["bf843d","ab793f","cf9953","445169","413540","ccd3d2","776351"])
  mats[c]=m
 return mats[c]
func part(p,s,c,k=0,a=0.,parent=null):
 var tr=Transform3D(Basis(Vector3.UP,a).scaled_local(s),p)
 if parent:
  var n=MeshInstance3D.new()
  n.mesh=shapes[k]
  n.material_override=mat(c)
  parent.add_child(n)
  n.transform=tr
  return n
 var key=c+str(k)
 if k in [5,6,7,10] and (k!=6 or c=="707365" or c=="60645a"):
  key+="_%d_%d"%[floori(p.x/5.),floori(p.z/5.)]
 if not batches.has(key): batches[key]=[k,c,[]]
 batches[key][2].append(tr)
func bake(parent=self):
 for b in batches.values():
  var n=MultiMeshInstance3D.new()
  var m=MultiMesh.new()
  m.transform_format=MultiMesh.TRANSFORM_3D
  m.mesh=shapes[b[0]]
  m.instance_count=b[2].size()
  for i in m.instance_count: m.set_instance_transform(i,b[2][i])
  n.multimesh=m
  if b[0] in [7,10] or b[1] in ["526338","41532b","5e7138","a17a51","ac8c65","ad906b","a88560","c2a37d","9b927b","81914b","8e9958","536835"]:
   n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  n.material_override=mat(b[1])
  parent.add_child(n)
 batches.clear()
func fern():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 10:
  var a=j*2.4
  var dir=Vector3(sin(a),0,cos(a))
  var side=dir.cross(Vector3.UP)
  for k in 8:
   var t=.105*k
   var v=dir*t*.62+Vector3.UP*(.55*sin(t*2.58)+.06*j/10.)
   var extent=.136*(1.-t*t)
   for signum in [-1,1]:
    var tip=v+side*signum*extent+dir*.181-Vector3.UP*.036
    for q in [v,tip,v+dir*.097+Vector3.UP*.038]:
     st.set_normal((Vector3.UP+dir*.36).normalized())
     st.add_vertex(q)
 return st.commit()
func tree(p,h):
 if p.z>5.7 and abs(p.x+4)<4.5: h*=.53
 part(p+Vector3.UP*h*.29,Vector3(.138,h*.58,.138),"583931",1)
 part(p,Vector3.ONE*h,"pine",5,randf()*6)
func bricks(p,r,h,count,row):
 for j in count:
  var a=(j+row*.5)*TAU/count
  part(p+Vector3(sin(a)*r,0,cos(a)*r),Vector3(2*r*tan(PI/count)*.99,h*.955,.19),["656261","82786b","8b8175","77736e","9b8f79"].pick_random(),0,a)
func slate_tile():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var v=[Vector3(-.5,0,.5),Vector3(.5,0,.5),Vector3(.36,1,-.5),Vector3(-.36,1,-.5)]
 for i in 4: v.append(v[i]-Vector3.UP*.155)
 for j in [0,1,2,0,2,3,4,0,5,5,0,1,4,0,3,3,7,4,1,5,6,1,6,2]:
  st.set_smooth_group(-1)
  st.add_vertex(v[j])
 st.generate_normals()
 return st.commit()
func shingles(p,r,h,count,red=false):
 for i in count:
  var w=r*(1.-float(i)/count)
  var y=p+Vector3.UP*h*i/count
  var step_h=h/count
  var step_r=r/count
  var num=max(9,roundi(39*w/r))
  part(y,Vector3(w*1.91,step_h*1.9,w*1.91),"172b38",3)
  for j in num:
   var a=TAU*(j+.5*(i%2))/num
   var pos=y+Vector3(sin(a)*(w-.41*step_r),-.55*step_h+.009*sin(j*7.13),cos(a)*(w-.41*step_r))
   var shades=["753f34","824639","8b5144"] if red else ["364551","425463","34404c","48525b","354958"]
   part(pos,Vector3(2*w*tan(PI/num)*1.033,step_h*1.26,step_r*1.32),shades[(i*5+j*7+int(sin(j)*3))%shades.size()],9,a)
  if i==count-1: part(y+Vector3.UP*.09,Vector3(.36,.42,.36),"776351",2)
func fort(p):
 for z in [-1.65,1.65]:
  var q=p+Vector3(0,0,z)
  for i in 11:
   bricks(q+Vector3.UP*(.14+i*.28),.88,.28,14,i)
  shingles(q+Vector3.UP*3.15,1.38,1.8,7)
  for y in [.29,1.87,2.93]:
   part(q+Vector3.UP*y,Vector3(2.09,.117,2.09),"494447",4)
   part(q+Vector3.UP*(y+.07),Vector3(2.11,.028,2.11),"ab793f",4)
  for i in 10:
   var a=i*TAU/10
   part(q+Vector3(1.038*sin(a),2.51,1.038*cos(a)),Vector3(.074,.32,.062),"ffb349",0,a)
   part(q+Vector3(.98*sin(a),2.55,.98*cos(a)),Vector3(.13,.55,.08),"332d2b",0,a)
  part(q+Vector3.UP*4.92,Vector3(.16,.48,.16),"ebaf56",2)
  part(q+Vector3(0,2.1,.94),Vector3(.59,1.44,.09),"952e38")
  part(q+Vector3(0,2.22,1),Vector3(.27,.34,.06),"ffbd47")
 for j in [-1,1]:
  for i in 5:
   part(p+Vector3(-.69,.23+i*.45,j*1.034),Vector3(.41,.417,.32),"8b8175")
  for i in 6:
   var a=(i+.5)*PI/12
   part(p+Vector3(-.668,1.18+1.01*sin(a),j*1.02*cos(a)),Vector3(.371,.31,.31),"9b8f79")
  part(p+Vector3(-1.04,2.05,j*1.65),Vector3(.059,1.61,.677),"8c2731")
  for offset in [-.288,.288]:
   part(p+Vector3(-1.087,2.05,j*1.65+offset),Vector3(.042,1.61,.048),"cf9953")
  part(p+Vector3(-1.086,2.08,j*1.65),Vector3(.082,.77,.294),"cf9953",2)
 part(p+Vector3.UP*1.1,Vector3(1,2.2,2.2),"432e30")
 part(p+Vector3.UP*2.3,Vector3(1.6,.5,3.3),"a38c74")
 for i in 11:
  part(p+Vector3(-.54,1.11,i*.18-.9),Vector3(.115,2.24,.16),"65362b")
 for y in [.36,1.44,2.1]:
  part(p+Vector3(-.638,y,0),Vector3(.081,.12,2.21),"413540")
 for j in [-1,1]:
  for i in 3:
   part(p+Vector3(-.87,.96+i*.14,1.08*j),Vector3(.24,.14,.24),"ff9b25",3)
 for i in 6: part(p+Vector3(0,2.7,i*.54-1.35),Vector3(1.5,.4,.33),"82787a")
func landscape():
 seed(256)
 var noise=FastNoiseLite.new()
 noise.frequency=.055
 noise.fractal_octaves=5
 var img=noise.get_seamless_image(512,512)
 img.generate_mipmaps()
 grain=ImageTexture.create_from_image(img)
 noise.noise_type=FastNoiseLite.TYPE_CELLULAR
 noise.fractal_type=FastNoiseLite.FRACTAL_NONE
 noise.frequency=.025
 noise.cellular_return_type=FastNoiseLite.RETURN_DISTANCE2_SUB
 noise.cellular_distance_function=FastNoiseLite.DISTANCE_EUCLIDEAN
 var tile=noise.get_seamless_image(1024,1024)
 tile.generate_mipmaps()
 cells=ImageTexture.create_from_image(tile)
 shapes=[BoxMesh.new()]
 for k in [1,2,3,4]:
  var m=CylinderMesh.new()
  m.height=1
  m.bottom_radius=.5
  m.top_radius=[0,.5,0,.29,.5][k]
  m.radial_segments=16 if k!=4 else 40
  m.rings=0
  shapes.append(m)
 var points=[[-16,-2],[-10,-2],[-8.3,-.6],[-7.9,2.4],[-6.5,3.6],[-1.7,3.6],[.1,2.1],[.1,-2.3],[1.8,-3.7],[3.2,-3.3],[4,-1.5],[4,1.6],[5.6,3],[7,3],[8.6,1.25],[11,1.25]]
 for i in points.size():
  var v=Vector3(points[i][0],0,points[i][1])
  var t=Vector3.ZERO
  if i>0 and i<points.size()-1: t=Vector3(points[i+1][0]-points[i-1][0],0,points[i+1][1]-points[i-1][1]).normalized()*.78
  path.add_point(v,-t,t)
 shapes.append(preload("res://pine.gd").mesh())
 seed(256)
 shapes.append(boulder())
 var blades=SurfaceTool.new()
 blades.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 9:
  var axis=Vector3(sin(j*2.4),0,cos(j*2.4))
  var root=axis*(.27+.04*j)
  var side=axis.cross(Vector3.UP)*.146
  var bend=root+axis*.54+Vector3.UP*(.17+.03*(j%3))
  for v in [root-side,root+side,bend+side,bend+side,bend-side,root-side,bend-side,bend+side,bend+axis*.81+Vector3.UP*(.13+.067*(j%4))]:
   blades.set_normal(Vector3.UP)
   blades.add_vertex(v)
 shapes.append(blades.commit())
 var sphere=SphereMesh.new()
 sphere.height=1.
 sphere.radius=.5
 sphere.radial_segments=16
 sphere.rings=8
 shapes.append(sphere)
 shapes.append(slate_tile())
 shapes.append(fern())
 if realm==0:
  routes=[path]
  canyon()
 else:
  var setup=Maps.layout(realm)
  routes=setup[0]
  pads=setup[1]
  path=routes[0]
  art=load("res://frost.gd" if realm==1 else "res://lava.gd")
  art.terrain(self)
 for p in pads:
  part(p+Vector3.UP*.12,Vector3(1.82,.32,1.82),"494447",4)
  for r in [1.37,1.23,.98]:
   part(p+Vector3.UP*(.294-r*.009),Vector3(r,.017,r),"ab793f" if r!=1.23 else "3e3939",4)
  part(p+Vector3.UP*.288,Vector3(.91,.012,.91),"353133",4)
  for i in 12:
   var a=i*PI/6
   part(p+Vector3(sin(a)*.76,.32,cos(a)*.76),Vector3(.39,.22,.25),"b6a17e",0,a)
  for a in [0,PI/2]:
   var marker=part(p+Vector3.UP*.323,Vector3(.74,.05,.17),"ffda78",0,a,self)
   marker.add_to_group("markers")
 bake()
func pave(route,material,road_width):
 add_child(Maps.ribbon(route,material,road_width,realm==1 and route!=path))
func canyon():
 river_mesh(grain,mat("465832"))
 for rock in obstacles:
  if rock.x==0: continue
  var p=Vector3(channel(rock.y)+rock.x*width(rock.y),-.164,rock.y)
  part(p,Vector3(2,1.53,2.21)*rock.z,"60645a",6,randf()*6)
 for side in [-1,1]:
  for i in 193:
   var z=-14.+i*.147
   var p=Vector3(channel(z)+side*(width(z)+randf_range(-.09,.19)),-.153,z)
   var h=randf_range(.18,.62)
   part(p,Vector3(h*1.16,h*.87,h*1.42),["515553","76796a","888576","535b51"].pick_random(),6,randf()*6)
   if h>.42:
    part(p+Vector3(.04,h*.32,0),Vector3(h*.89,h*.27,h*.95),"596331",6,randf()*6)
   for j in 3:
    var pebble=p+Vector3(side*randf_range(-.21,.32),.011,randf_range(-.14,.14))
    part(pebble,Vector3(1,.83,1.3)*randf_range(.09,.26),"9b927b",6,randf()*5)
   if randf()<.45 and abs(z-3.6)>1.2:
    for j in 9:
     var a=p+Vector3(side*randf_range(.11,.37),0,randf_range(-.21,.21))
     part(a,Vector3(.053,randf_range(.45,1.26),.071),["6b833c","9c9f55","52692d"].pick_random(),2,randf()*5)
     if j==0: part(a+Vector3.UP*.58,Vector3(.042,.19,.044),"834e28",1)
 for i in int(path.get_baked_length()*4):
  var tr=path.sample_baked_with_rotation(i/4.)
  var p=tr.origin
  if abs(p.x+4)<1.64: continue
  part(p,Vector3(2.18,.09,2.18),"a17a51",1)
  part(p+Vector3.UP*.024,Vector3(1.97,.09,1.97),"ac8c65",1)
  for j in 1:
   var q=p+tr.basis.x*randf_range(-1,1)
   part(q+Vector3.UP*.074,Vector3(randf_range(.04,.125),.016,.073),["ad906b","a88560","c2a37d"].pick_random(),1,randf())
 for i in int(path.get_baked_length()*4):
  var t=path.sample_baked_with_rotation(i*.25)
  if abs(t.origin.x+4)<1.93: continue
  for side in [-1,1]:
   var q=t.origin+t.basis.x*side*randf_range(.91,1.13)
   part(q+Vector3.UP*.023,Vector3(randf_range(.16,.39),randf_range(.05,.15),randf_range(.17,.37)),["81705a","988363","af936e","746849"].pick_random(),6,randf()*6)
   if randf()<.54:
    part(q+t.basis.x*side*.18,Vector3(.13,.32,.13),"86954a",2)
 for i in int(path.get_baked_length()*2):
  var t=path.sample_baked_with_rotation(i*.5)
  if abs(t.origin.x+4)<1.95: continue
  if i%27<7 and abs(t.origin.x+4)>2.33:
   for j in 5:
    var pos=t.origin+t.basis.x*(.36*(j-2)+.083*sin(i*7+j))
    part(pos+Vector3.UP*.063,Vector3(.369+.04*sin(i+j),.046,.466),["a48f75","af9475","ab9071"][(i+j)%3],0,atan2(t.basis.z.x,t.basis.z.z)+sin(i+j)*.14)
 for i in 16:
  part(Vector3(-5.8+i*.24,.09,3.6),Vector3(.23,.18,2.26),["864629","a35931","bd7542"].pick_random())
  for z in [2.73,4.47]:
   part(Vector3(-5.8+i*.24,.19,z),Vector3(.055,.025,.055),"413540",1)
 for z in [2.54,4.66]:
  for i in 11:
   part(Vector3(-5.7+i*.34,.32,z),Vector3(.055,.34,.055),"512e26")
   part(Vector3(-5.7+i*.34,.474,z),Vector3(.079,.096,.164),"413540")
   for j in [-1,1]: part(Vector3(-5.7+i*.34,.474,z+j*.084),Vector3(.032,.032,.018),"ab793f",8)
  part(Vector3(-4,.23,z),Vector3(3.9,.08,.1),"65362b")
  part(Vector3(-4,.48,z),Vector3(4,.13,.14),"65362b")
  for x in [-5.78,-4,-2.22]:
   part(Vector3(x,.22,z),Vector3(.22,1.1,.22),"512e26")
   for y in [.32,.47,.64]:
    part(Vector3(x,y,z),Vector3(.25,.06,.25),"776351")
   part(Vector3(x,.79,z),Vector3(.215,.247,.215),"ffb648")
 for z in [2.54,4.66]:
  for i in 5:
   var x=-5.37+i*.69
   for j in 4:
    part(Vector3(x+.17*j,.42-.085*sin(j*PI/3),z),Vector3(.19,.034,.042),"bf945d",0)
  for x in [-5.78,-4,-2.22]:
   part(Vector3(x,.74,z),Vector3(.29,.051,.29),"413540")
   part(Vector3(x,1.01,z),Vector3(.37,.19,.37),"413540",2)
   for j in [-1,1]:
    part(Vector3(x+j*.109,.82,z),Vector3(.031,.24,.031),"776351")
 for i in 3700:
  var p=Vector3(randf_range(-16,16),0,randf_range(-12,11))
  if bank_distance(p)<.32 or path.get_closest_point(p).distance_to(p)<1.15: continue
  var clear=true
  for q in pads:
   if p.distance_to(q)<1.22: clear=false
  if not clear: continue
  if i<540 and (abs(p.x)>10 or p.z < -5.1 or p.z>7 or (p.x< -5.8 and p.z<.3) or (p.x>6 and p.z< -2.5)):
   if path.get_closest_point(p).distance_to(p)>2.25 and p.distance_to(Vector3(11,0,1.25))>3: tree(p,randf_range(1.35,3.5))
  elif i<680:
   part(p,Vector3(.7,randf_range(.25,.9),.65),"707365",6,randf())
  elif i<1700:
   part(p-Vector3.UP*.05,Vector3(.85,.035,.83),["526338","41532b","5e7138"].pick_random(),1,randf())
  else:
   part(p,Vector3(.13,randf_range(.12,.47),.15),["778c44","366040","8ba04b","96934b"].pick_random(),7)
 for i in 340:
  var p=Vector3(randf_range(-13,13),0,randf_range(-9,9))
  if bank_distance(p)<.19 or path.get_closest_point(p).distance_to(p)<1.12: continue
  for j in 12:
   var t=p+Vector3(randf_range(-.43,.43),0,randf_range(-.43,.43))
   part(t,Vector3(.06,randf_range(.16,.51),.075),["687c42","89994e","536835"].pick_random(),7,randf())
 for p in [Vector3(-9.44,0,.68),Vector3(-6.44,0,5.01),Vector3(-1.48,0,2.33),Vector3(2.99,0,.13),Vector3(7.31,0,1.37),Vector3(9.62,0,2.59)]:
  part(p+Vector3.UP*.54,Vector3(.112,1.19,.112),"53362a")
  part(p+Vector3.UP*.19,Vector3(.26,.38,.26),"656261",3)
  part(p+Vector3.UP*1.15,Vector3(.311,.063,.311),"413540")
  part(p+Vector3.UP*1.34,Vector3(.205,.32,.205),"ffae48",1)
  for j in 4:
   var a=j*PI/2+.785
   part(p+Vector3(.13*sin(a),1.34,.13*cos(a)),Vector3(.041,.341,.041),"413540")
  part(p+Vector3.UP*1.593,Vector3(.423,.237,.423),"413540",2)
  part(p+Vector3.UP*1.72,Vector3(.106,.115,.106),"cf9953",3)
 for i in 850:
  var q=Vector3(randf_range(-16,16),0,randf_range(-12,9))
  if bank_distance(q)<.12 or path.get_closest_point(q).distance_to(q)<1.25: continue
  var clear=true
  for a in pads:
   if q.distance_to(a)<1.15: clear=false
  if clear: part(q,Vector3.ONE*randf_range(.24,.77),["647033","536832","34502a"].pick_random(),10,randf()*TAU)
 for i in 160:
  var p=Vector3(randf_range(-22,22),0,randf_range(-17,-9.9))
  if bank_distance(p)<1.5: continue
  var h=randf_range(1.2,5.1)
  part(p,Vector3(randf_range(1.5,4.6),h*1.5,randf_range(1.,3.1)),"707365",6,randf()*TAU)
  if i%2==0: tree(p+Vector3.UP*(h*.43),randf_range(1.71,4.43))
 for side in [-1,1]:
  for i in 34:
   var q=Vector3(side*randf_range(13.7,18.),0,randf_range(-11,8))
   if path.get_closest_point(q).distance_to(q)<2.5: continue
   part(q,Vector3(3.81,randf_range(1.,6.),2.7),"60645a",6,randf()*6)
 # Continue the gorge beyond the playable banks for the low camera.
 for i in 26:
  var x=i*1.71-21.
  var h=8.3+3.55*sin(i*.817)+1.38*cos(i*1.3)
  part(Vector3(x,-1,-19.-sin(i)*2.),Vector3(6.6,h*2.,7.6),"60645a",6,i*1.4)
 fort(Vector3(11,0,1.25))
