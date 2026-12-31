extends Node
# Six action voices share the field. UI and announcements always have their own slot.
const GAPS={"click":55,"build":260,"arrow":175,"bolt":305,"magic":270,"hit":140,"kill":335,"wave":1650,"win":2000,"loss":2000,"shield":600,"blessing":600}
const CUES=["wave","win","loss","shield","blessing"]
const BEDS=["brook","frost","lava"]
var bank={}
var last={}
var voices=[]
var bed:AudioStreamPlayer
var ui:AudioStreamPlayer
var cue:AudioStreamPlayer
var effects_rng=RandomNumberGenerator.new()
var level=1.
var frozen=false

func _voice(gain):
 var node=AudioStreamPlayer.new()
 node.set_meta("gain",gain)
 node.volume_db=-80.
 add_child(node)
 return node

func setup(realm:int,value:float):
 if bed==null:
  effects_rng.randomize()
  bed=_voice(.06)
  ui=_voice(.085)
  cue=_voice(.198)
  for i in 6: voices.append(_voice(.109))
  for key in GAPS: bank[key]=load("res://sfx/"+key+".res")
 for node in get_children(): node.stop()
 last.clear()
 bed.stream=load("res://sfx/"+BEDS[realm]+".res")
 bed.play()
 volume(value)

func volume(value:float):
 level=clampf(value,0.,1.)
 for node in get_children():
  node.volume_db=linear_to_db(maxf(.00001,level*node.get_meta("gain")))
  if level==0. and node!=bed: node.stop()
 if bed: bed.stream_paused=frozen or level==0.

func set_paused(value:bool):
 if frozen==value: return
 frozen=value
 if bed: bed.stream_paused=frozen or level==0.
 for voice in voices:
  if voice.playing or voice.stream_paused: voice.stream_paused=frozen

func play_event(key:String) -> bool:
 if level==0. or not bank.has(key): return false
 var now=Time.get_ticks_msec()
 if now-last.get(key,-10000)<GAPS[key]: return false
 var node:AudioStreamPlayer
 if key=="click": node=ui
 elif key in CUES: node=cue
 else:
  if frozen: return false
  for voice in voices:
   if not voice.playing:
    node=voice
    break
  if not node: return false
  node.pitch_scale=effects_rng.randf_range(.915,1.075)
 node.stream=bank[key]
 node.play()
 last[key]=now
 return true
