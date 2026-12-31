extends SceneTree
var g
var errors=[]
func _initialize(): call_deferred("run")
func expect(ok,what):
 if not ok: errors.append(what)
func press(pos):
 var e=InputEventMouseButton.new()
 e.pressed=true
 e.position=pos
 e.button_index=MOUSE_BUTTON_LEFT
 root.push_input(e,true)
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 for j in 124: g.step(1./60)
 g._process(0.)
 await RenderingServer.frame_post_draw
 press(g.screen(g.pads[1]+Vector3.UP*.34))
 g._process(0.)
 await RenderingServer.frame_post_draw
 expect(g.chosen==1,"未选中地基")
 var option=Vector2.ZERO
 for pair in g.buttons:
  if pair[1]==0: option=pair[0].get_center()
 expect(option!=Vector2.ZERO,"没有箭塔选项")
 press(option)
 press(option)
 if not g.towers.has(1):
  print("FAIL ",errors," no tower ",g.buttons)
  quit(1)
  return
 var tower=g.towers[1]
 expect(g.gold==200 and tower.works!=null,"建造或重复扣款")
 var anchor=tower.node.transform
 for step in 108:
  g.step(1./60)
  expect(tower.node.transform==anchor,"地基偏移")
 expect(tower.works==null and tower.node.get_node("Launcher").visible,"未完工")
 print("PLACEMENT ",errors)
 g.free()
 quit(0 if errors.is_empty() else 1)
