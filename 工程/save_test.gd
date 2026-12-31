extends SceneTree
func _initialize():
 if not ResourceLoader.exists("res://ledger.gd"):
  print("缺少准备阶段存档与备份")
  quit(1)
  return
 var store=load("res://ledger.gd").new()
 var base=OS.get_cmdline_user_args()[-1]+"/mock"+str(Time.get_ticks_usec())
 store.open(base)
 assert(store.data.records==[0,0,0] and store.data.runs.is_empty())
 store.data.records[0]=3
 assert(store.commit())
 store.data.records[0]=5
 assert(store.commit())
 var b=load("res://ledger.gd").new()
 b.open(base)
 assert(b.data.records[0]==5 and not b.recovered)
 var file=FileAccess.open(base+".sav",FileAccess.WRITE)
 file.store_string("断电导致的截断")
 file.close()
 var c=load("res://ledger.gd").new()
 c.open(base)
 assert(c.recovered and c.data.records[0]==3)
 assert(c.commit())
 b.open(base)
 assert(not b.recovered and b.data.records[0]==3)
 print("SAVE_OK")
 quit()
