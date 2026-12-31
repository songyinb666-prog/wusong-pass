extends "res://overlay.gd"
var slot=0
var history=[]
var temporary=false
func _ready():
 var args=OS.get_cmdline_user_args()
 demo="demo" in args
 scenic="scenic" in args
 var tree=get_tree()
 if demo or "frost" in args or "lava" in args or "quick" in args: live=false
 if live:
  tree.auto_accept_quit=false
  ledger.open(tree.get_meta("save_base","user://watch_v8"))
  temporary=tree.get_meta("temporary",false)
  var ticket=tree.get_meta("entry",[-1,false])
  at_title=ticket[0]<0
  slot=maxi(ticket[0],0)
  realm=slot%3
  endless=slot>=3
  loaded=ticket[1] and ledger.data.runs.has(slot)
 else:
  ledger.data=ledger.initial()
  if "frost" in args: realm=1
  if "lava" in args: realm=2
  endless="endless" in args
  slot=realm+(3 if endless else 0)
 profile=ledger.data
 selected_map=realm
 list_endless=endless
 gold=[360,420,500][realm]
 create_world()
 quality()
 for i in 3: covers.append(load("res://vista%d.jpg"%i))
 hud.draw.connect(paint)
 if loaded: ledger.restore(self,profile.runs[slot])
 else:
  if live: run_seed=randi_range(1,1000000)
  if at_title: build(0,0,0,0,true)
  else:
   build(0,0)
   setup_hero()
 last_defense=gate
 if DisplayServer.get_name()!="headless" and (live or demo):
  sound=preload("res://soundscape.gd").new()
  add_child(sound)
  sound.setup(realm,profile.volume)
  sound_event.connect(sound.play_event)
 checkpoint.connect(save_run)
 if at_title:
  title_focus.x=-7.18
  panorama_camera()
  sheet="home"
  if not temporary:
   if ledger.recovered: confirm("recover")
   elif ledger.damaged: confirm("broken")
 else:
  save_run()
  if live and profile.tutorial and not loaded:
   profile.tutorial=false
   commit()
   navigate("guide")
 if demo:
  build(1,2)
  begin()
  for i in 10:
   var ri=i%routes.size()
   var d=(14.-i*1.22) if realm==0 else (17.-floori(i*.5)*1.63)
   var m=spawn_enemy(ri,[0,1,2,0,1][i%5],d)
   m.hp*=2
   m.maxhp=m.hp
  call_guards(15)
 markers()
func markers():
 hud.visible=not scenic
 get_tree().call_group("markers","set_visible",not scenic and not at_title)
func commit():
 if live and not temporary: saving_error=not ledger.commit()
func save_run():
 if not live or at_title or opening or state=="交战": return
 if endless: profile.records[realm]=maxi(profile.records[realm],wave-(1 if state=="城门失守" else 0))
 if state in ["城门失守","守城成功"]:
  if outcome_saved: return
  outcome_saved=true
  if not endless: profile.stars[realm]=maxi(profile.stars[realm],stars())
  profile.runs.erase(slot)
  profile.last=-1 if profile.runs.is_empty() else profile.runs.keys().back()
 else:
  profile.last=slot
  profile.runs[slot]=ledger.snapshot(self)
 commit()
func enter(index,resume=false):
 if opening: return
 save_run()
 get_tree().set_meta("entry",[index,resume])
 opening=true
 buttons.clear()
 hud.queue_redraw()
 await get_tree().process_frame
 await get_tree().process_frame
 if get_tree().reload_current_scene()!=OK:
  opening=false
  toast("无法打开战场，请重新进入。")
func navigate(page):
 history.append(sheet)
 sheet=page
 pointing=-1
 focus_id=-1
 buttons.clear()
 hud.queue_redraw()
func back():
 if sheet=="confirm" and ask in ["recover","broken"]:
  get_tree().quit()
  return
 sheet=history.pop_back() if history.size() else ""
 if at_title and sheet=="": sheet="home"
 focus_id=-1
 buttons.clear()
 hud.queue_redraw()
func confirm(key):
 ask=key
 navigate("confirm")
func open_maps(infinite):
 selected_map=realm if not at_title else 0
 if at_title and not infinite:
  for i in 3:
   if profile.stars[i]==0:
    selected_map=i
    break
 list_endless=infinite
 navigate("maps")
func toast(s):
 message=s
 toast_time=2.45
func action(id):
 if opening: return
 if sound: sound.play_event("click")
 message=""
 toast_time=0.
 match id:
  0,1,2,3,4,8,9:
   if chosen<0: return
   var upgrading=id>=4
   if upgrading!=towers.has(chosen): return
   var k=towers[chosen].kind if upgrading else id
   var tier=2 if id>=8 else (1 if upgrading else 0)
   var price=int(costs[k]*(1.5 if tier==2 else 1.))
   if gold<price: toast("还差 %d 金币才能%s%s。"%[price-gold,"升级" if upgrading else "建造",names[k]])
   elif build(chosen,k,tier,id-7 if tier==2 else 0):
    if sheet=="branch": back()
    chosen=-1
    save_run()
  5:
   if towers.has(chosen):
    towers[chosen].mode=(towers[chosen].mode+1)%3
    save_run()
  6:
   sell(chosen)
   save_run()
  7: navigate("branch")
  10:
   zoom=1.
   yaw=0.
   center=Vector3.ZERO
  11: frozen=not frozen
  12: speed=3-speed
  13:
   if state=="交战" and not pending:
    pointing=-1
    chosen=-2
  14: begin()
  15,16: call_guards(id)
  17:
   chosen=-1
   pointing=-2 if pointing!=-2 else -1
  18: shield()
  19: pointing=chosen
  20: enter(slot)
  21: open_maps(endless)
  29: navigate("menu")
  30,31,32: selected_map=id-30
  33,50,54:
   if id==54:
    selected_map=realm+1
    list_endless=false
   var dest=selected_map+(3 if list_endless else 0)
   if id!=50 and profile.runs.has(dest): confirm("reset")
   else: enter(dest,id==50)
  41:
   if profile.runs.has(profile.last): enter(profile.last,true)
  42,43: open_maps(id==43)
  44: navigate("codex")
  45: navigate("settings")
  46: confirm("quit")
  47: navigate("guide")
  48:
   if outcome_saved: enter(-1)
   else: confirm("home")
  49: back()
  53:
   match ask:
    "reset": enter(selected_map+(3 if list_endless else 0))
    "home": enter(-1)
    "quit":
     save_run()
     get_tree().quit()
    "recover":
     commit()
     back_after_recovery()
    "broken":
     temporary=true
     get_tree().set_meta("temporary",true)
     back_after_recovery()
  60,61,62: codex_tab=id-60
  70,71,72,73,74,75,76,77,78:
   if id<=71:
    profile.volume=clampf(snappedf(profile.volume+(.1 if id==71 else -.1),.01),0.,1.)
    if sound: sound.volume(profile.volume)
   elif id<=74:
    profile.quality=id-72
    quality()
   elif id<=76: profile.shake=id==76
   else: profile.large=id==78
   commit()
  80,81,82:
   if state=="祝福" and offering.size()==3: choose_blessing(offering[id-80])
 hud.queue_redraw()
func back_after_recovery():
 ask=""
 back()
func _notification(what):
 if what==NOTIFICATION_WM_CLOSE_REQUEST and live and is_inside_tree():
  if sheet=="confirm" and ask in ["recover","broken"]: get_tree().quit()
  elif sheet!="confirm":
   scenic=false
   markers()
   confirm("quit")
func keyboard(e):
 if e.keycode==KEY_F11:
  var window=get_window()
  window.mode=Window.MODE_FULLSCREEN if window.mode==Window.MODE_WINDOWED else Window.MODE_WINDOWED
  return
 if e.keycode==KEY_ESCAPE:
  if sheet=="home": confirm("quit")
  elif sheet!="": back()
  elif scenic:
   scenic=false
   markers()
  elif pointing!=-1 or chosen!=-1: cancel_order()
  else: navigate("menu")
  return
 if e.keycode==KEY_TAB and not scenic and sheet in ["","maps"]:
  if sheet=="maps": back()
  else: open_maps(endless)
  return
 if sheet!="" or state in ["祝福","城门失守","守城成功"]:
  if buttons.is_empty(): return
  if e.keycode in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT,KEY_TAB]:
   var index=-1
   for i in buttons.size():
    if buttons[i][1]==focus_id: index=i
   var direction=-1 if e.keycode in [KEY_UP,KEY_LEFT] or e.shift_pressed else 1
   focus_id=buttons[posmod(index+direction,buttons.size())][1]
  elif e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
   for pair in buttons:
    if pair[1]==focus_id:
     action(focus_id)
     break
  return
 if e.keycode==KEY_F:
  scenic=not scenic
  markers()
  buttons.clear()
 if e.keycode==KEY_SPACE: action(11)
 if e.keycode==KEY_Q and not scenic: action(18)
 if e.keycode==KEY_H and not scenic: action(17)
func cancel_order():
 chosen=-1
 pointing=-1
 toast_time=0.
func order(pos):
 var point=Plane(Vector3.UP,.08).intersects_ray(cam.project_ray_origin(pos),cam.project_ray_normal(pos))
 if point==null: return
 var spot=nearest_path(point)
 if routes[spot[0]].sample_baked(spot[1]).distance_to(point)>1.35:
  toast("请点选行军道路。")
  return
 if pointing>=0:
  if not set_flag(pointing,spot[0],spot[1]):
   toast("集结旗须在兵营周围的金圈内。")
   return
 elif not move_hero(spot[0],spot[1]):
  toast("骑士尚未复归。")
  return
 cancel_order()
 save_run()
func _input(e):
 if opening: return
 if e is InputEventKey and e.pressed and not e.echo:
  keyboard(e)
  return
 if e is InputEventMouseMotion:
  focus_id=-1
  if sheet=="" and e.button_mask&MOUSE_BUTTON_MASK_MIDDLE: yaw-=e.relative.x*.006
 if not (e is InputEventMouseButton and e.pressed): return
 if e.button_index==1 and not scenic:
  for pair in buttons:
   if pair[0].has_point(e.position):
    var id=pair[1]
    buttons.clear()
    action(id)
    return
 if sheet!="":
  if e.button_index==2 and sheet!="home": back()
  return
 if state in ["祝福","城门失守","守城成功"]: return
 match e.button_index:
  4: zoom=max(.22,zoom-.055)
  5: zoom=min(1.21,zoom+.055)
  2:
   if chosen!=-1 or pointing!=-1: cancel_order()
   elif not scenic and e.position.y>70 and e.position.y<645: order(e.position)
  1:
   if scenic or e.position.y>=645 or e.position.y<70: return
   if pointing!=-1:
    order(e.position)
    return
   cancel_order()
   if not hero.is_empty() and hero.hp>0 and screen(hero.n.position+Vector3.UP*.65).distance_to(e.position)<21./zoom:
    pointing=-2
    return
   var best=39./zoom
   for i in pads.size():
    var d=screen(pads[i]+Vector3.UP*.34).distance_to(e.position)
    if d<best:
     best=d
     chosen=i
     build_hover=0
func _process(delta):
 if opening: return
 toast_time=maxf(0.,toast_time-delta)
 var stopped=sheet!="" or state in ["祝福","城门失守","守城成功"] or frozen
 if sound: sound.set_paused(stopped and not at_title and sheet!="settings")
 if at_title:
  home_clock+=minf(delta,.1)
  panorama_camera()
  water.set_shader_parameter("clock",home_clock*.53)
 else:
  if sheet=="":
   center+=Vector3(Input.get_axis("ui_left","ui_right"),0,Input.get_axis("ui_up","ui_down")).rotated(Vector3.UP,yaw)*delta*8.
   center.x=clampf(center.x,-13.,13.)
   center.z=clampf(center.z,-8.,8.)
  if demo: demo_camera()
  camera()
  get_node("Pollen").speed_scale=0. if stopped else float(speed)
  if not stopped:
   acc+=min(delta,.1)*speed
   while acc>=1./60:
    step(1./60)
    acc-=1./60
    if state in ["祝福","城门失守","守城成功"]:
     buttons.clear()
     cancel_order()
     scenic=false
     markers()
     break
   if gate<last_defense and profile.shake: shaking=.19
   last_defense=gate
   shaking=maxf(0.,shaking-delta)
   if shaking>0: cam.position+=cam.basis.x*sin(elapsed*94.)*shaking*.57
 hud.queue_redraw()
 frame+=1
