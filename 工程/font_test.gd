extends SceneTree
func _initialize():
 var font=load("res://NotoSerifSC.ttf")
 var missing=""
 var found={}
 for file in DirAccess.get_files_at("res://"):
  if file.get_extension()!="gd" or file.contains("test"): continue
  var s=FileAccess.get_file_as_string("res://"+file)
  for i in s.length():
   var cp=s.unicode_at(i)
   if cp<0x4e00 or cp>0x9fff or found.has(cp): continue
   found[cp]=true
   if not font.has_char(cp): missing+=s[i]
 print("GLYPHS ",found.size()," missing ",missing.length()," ",missing)
 quit(0 if missing=="" else 1)
