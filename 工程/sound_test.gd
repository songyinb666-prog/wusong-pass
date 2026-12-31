extends SceneTree
var errors=[]
func check(value,what):
 if not value: errors.append(what)
func _initialize(): call_deferred("run")
func samples(clip,tag):
 var bytes=clip.data
 var peak=0
 var power=0.
 for i in range(0,bytes.size(),2):
  var v=bytes.decode_s16(i)
  peak=maxi(peak,absi(v))
  power+=v*v
 var rms=sqrt(power/(bytes.size()/2.))/32768.
 print("AUDIO ",tag," ",snappedf(clip.get_length(),.001),"s peak ",peak," RMS ",snappedf(rms,.0001))
 check(peak>10000 and peak<31200 and rms>.009,tag+" peak/RMS")
 var stride=4 if clip.stereo else 2
 for ch in range(0,stride,2):
  var edge=absi(bytes.decode_s16(ch)-bytes.decode_s16(bytes.size()-stride+ch))
  check(edge<2300,tag+" seam")
func window(capture,what):
 capture.clear_buffer()
 # Headless audio advances on its own thread, independent of frame time.
 var deadline=Time.get_ticks_msec()+2200
 while capture.get_frames_available()<8192 and Time.get_ticks_msec()<deadline:
  await process_frame
 var n=capture.get_frames_available()
 check(n>0,what+" no captured samples")
 if n==0: return 0.
 var peak=0.
 var power=0.
 var channels=capture.get_buffer(n)
 for stereo in channels:
  peak=maxf(peak,maxf(absf(stereo.x),absf(stereo.y)))
  power+=stereo.length_squared()
 print("AUDIO MIX ",what," samples ",n," peak ",snappedf(peak,.00001)," rms ",snappedf(sqrt(power/(2.*n)),.00001))
 return peak
func run():
 var module=load("res://soundscape.gd")
 if not module:
  print("MISSING soundscape")
  quit(1)
  return
 var capture=AudioEffectCapture.new()
 capture.buffer_length=1.
 var slot=AudioServer.get_bus_effect_count(0)
 AudioServer.add_bus_effect(0,capture)
 var s=module.new()
 root.add_child(s)
 for realm in 3:
  s.setup(realm,.72)
  var clip=s.bed.stream
  samples(clip,str(realm))
  check(clip.stereo and clip.get_length()>=12. and clip.loop_mode==AudioStreamWAV.LOOP_FORWARD,"region "+str(realm))
 for key in ["click","build","arrow","bolt","magic","hit","kill","wave","win","loss","shield","blessing"]:
  check(s.play_event(key),"event "+key)
  check(not s.play_event(key),"retrigger "+key)
  samples(s.bank[key],key)
  for voice in s.voices: voice.stop()
 s.set_paused(true)
 check(s.bed.stream_paused and not s.play_event("arrow"),"pause")
 s.set_paused(false)
 check(not s.bed.stream_paused,"resume")
 s.volume(0.)
 check(s.bed.stream_paused and not s.play_event("click"),"mute")
 s.volume(1.)
 check(not s.bed.stream_paused and not s.play_event("unknown"),"unknown")
 await process_frame
 await process_frame
 s.last.clear()
 for key in ["arrow","bolt","magic","hit","kill","build","wave","click"]: check(s.play_event(key),"burst "+key)
 var budget=0.
 for voice in s.get_children():
  if voice.playing: budget+=db_to_linear(voice.volume_db)
 check(budget>.4 and budget<=1.,"mix "+str(budget))
 var peak=await window(capture,"burst")
 check(peak>.03 and peak<1.,"peak")
 s.volume(0.)
 await create_timer(.21).timeout
 check((await window(capture,"muted"))<.00002,"mute not silent")
 s.volume(.82)
 await create_timer(.17).timeout
 check((await window(capture,"bed"))>.003,"missing bed")
 s.set_paused(true)
 await create_timer(.16).timeout
 check((await window(capture,"paused"))<.00002,"pause not silent")
 s.set_paused(false)
 await create_timer(.15).timeout
 check((await window(capture,"resume"))>.003,"resume not audible")
 AudioServer.remove_bus_effect(0,slot)
 print("AUDIO BUDGET ",budget," ERRORS ",errors)
 s.free()
 await create_timer(.18).timeout
 quit(0 if errors.is_empty() else 1)
