extends RefCounted
var base_path=""
var recovered=false
var damaged=false
var data={}
static func initial():
 return {version=8,records=[0,0,0],stars=[0,0,0],runs={},last=-1,volume=.64,quality=2,shake=true,large=false,tutorial=true}
func open(base):
 base_path=base
 recovered=false
 damaged=false
 data=read_valid(".sav")
 if data.is_empty():
  data=read_valid(".bak")
  recovered=not data.is_empty()
  damaged=not recovered and (FileAccess.file_exists(base+".sav") or FileAccess.file_exists(base+".bak"))
 if data.is_empty(): data=initial()
func read_valid(suffix):
 if not FileAccess.file_exists(base_path+suffix): return {}
 var file=FileAccess.open(base_path+suffix,FileAccess.READ)
 if not file or file.get_length()<65 or file.get_length()>8388608: return {}
 var digest=file.get_line()
 var payload=file.get_line()
 if digest!=payload.sha256_text(): return {}
 var obj=bytes_to_var(Marshalls.base64_to_raw(payload))
 if not obj is Dictionary or not obj.has_all(initial().keys()) or obj.version!=8: return {}
 if not obj.runs is Dictionary or not obj.stars is Array or not obj.records is Array or obj.stars.size()!=3 or obj.records.size()!=3: return {}
 return obj
func commit():
 if base_path.is_empty() or damaged: return false
 var tmp=base_path+".new"
 var file=FileAccess.open(tmp,FileAccess.WRITE)
 if not file: return false
 var payload=Marshalls.raw_to_base64(var_to_bytes(data))
 file.store_line(payload.sha256_text())
 file.store_line(payload)
 file.close()
 if read_valid(".new").is_empty(): return false
 var dest=base_path+".sav"
 if not read_valid(".sav").is_empty():
  if DirAccess.copy_absolute(dest,base_path+".bak")!=OK: return false
 if DirAccess.rename_absolute(tmp,dest)!=OK: return false
 recovered=false
 return true

# Only simulation data is saved. Never serialize nodes or script objects.
static func snapshot(g):
 var structures=[]
 for i in g.towers:
  var b=g.towers[i]
  var soldiers=[]
  for u in b.troop: soldiers.append([u.hp,u.revive,u.cd,u.route,u.d,u.goal,u.moving,u.n.transform])
  structures.append({pad=i,kind=b.kind,level=b.level,branch=b.branch,mode=b.mode,flag=b.get("flag",[]),troop=soldiers,cd=b.cd,construction=b.works.time if b.works!=null else -1.})
 var h=g.hero
 return {wave=g.wave,state=g.state,gold=g.gold,gate=g.gate,doors=g.doors,prep=g.prep,sequence=g.sequence,
  blessings=g.blessings,offering=g.offering,run_seed=g.run_seed,stats=g.stats,elapsed=g.elapsed,wall=g.wall,wall_cd=g.wall_cd,
  towers=structures,hero={route=h.route,d=h.d,goal=h.goal,hp=h.hp,revive=h.revive,cd=h.cd,moving=h.moving,pose=h.n.transform}}.duplicate(true)
static func restore(g,entry):
 var s=entry.duplicate(true)
 for key in ["wave","state","gold","gate","doors","prep","sequence","blessings","offering","run_seed","stats","elapsed","wall","wall_cd"]:
  g.set(key,s[key])
 for row in s.towers:
  g.build(row.pad,row.kind,row.level,row.branch,true)
  var b=g.towers[row.pad]
  b.mode=row.mode
  b.cd=row.cd
  if row.construction>=0.:
   b.works=preload("res://assembly.gd").new(b.node)
   b.works.advance(row.construction)
  if row.kind==1:
   if row.flag.size()==2: g.set_flag(row.pad,row.flag[0],row.flag[1])
   for j in mini(row.troop.size(),b.troop.size()):
    var unit=b.troop[j]
    unit.hp=row.troop[j][0]
    unit.revive=row.troop[j][1]
    unit.cd=row.troop[j][2]
    unit.route=row.troop[j][3]
    unit.d=row.troop[j][4]
    unit.goal=row.troop[j][5]
    unit.moving=row.troop[j][6]
    unit.n.transform=row.troop[j][7]
    unit.n.visible=unit.hp>0
 var h=s.hero
 g.setup_hero(h.route,h.d)
 for key in ["goal","hp","revive","cd"]: g.hero[key]=h[key]
 g.hero.moving=h.moving
 g.hero.n.transform=h.pose
 g.hero.n.visible=h.hp>0
 g.gold=s.gold
