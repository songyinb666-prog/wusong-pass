extends SceneTree
# Generate the bank offline with Godot 4.5: --headless --script sfx/forge.gd
# Every layer starts as filtered noise or a damped oscillator. No sample inputs.
const RATE=32000
const LOOP=18.
const OVERLAP=1.
var buf=PackedFloat32Array()
var rng=RandomNumberGenerator.new()
var failed=false

func start(seconds):
 buf=PackedFloat32Array()
 buf.resize(roundi(seconds*RATE))

func tone(at,duration,amp,freq,end_freq,attack=.002,fall=5.):
 var offset=roundi(at*RATE)
 var n=roundi(duration*RATE)
 var phase=rng.randf()*TAU
 for j in mini(n,buf.size()-offset):
  if j+offset<0: continue
  var u=float(j)/n
  phase+=TAU/RATE*lerpf(freq,end_freq,smoothstep(0.,.78,u))
  var env=minf(1.,j/(RATE*attack))*exp(-u*fall)*smoothstep(0.,.19,1.-u)
  buf[j+offset]+=sin(phase)*amp*env

# Cascaded low passes isolate narrow bands from white noise.
func air(at,duration,amp,low,high,attack=.002,fall=4.):
 var offset=roundi(at*RATE)
 var n=roundi(duration*RATE)
 var a=1.-exp(-TAU*low/RATE)
 var b=1.-exp(-TAU*high/RATE)
 var gain=amp*sqrt(2./b)
 var lo=0.
 var hi=0.
 var smoothed=0.
 for j in mini(n,buf.size()-offset):
  var w=rng.randf_range(-1.,1.)
  lo+=a*(w-lo)
  hi+=b*(w-hi)
  smoothed+=b*(hi-lo-smoothed)
  if j+offset<0: continue
  var u=float(j)/n
  var env=minf(1.,j/(RATE*attack))*exp(-u*fall)*smoothstep(0.,.25,1.-u)
  buf[j+offset]+=smoothed*gain*env

func knock(at,gain,pitch):
 air(at,.044,gain*.59,870.,6070.)
 air(at,.114,gain*.57,151.,1370.)
 for r in [1.,1.64,2.71,4.16]:
  tone(at,.14/r,gain*.69/r,pitch*r,pitch*r*.82,.001,5.)

func clang(at,gain,pitch,decay):
 air(at,.076,gain*.55,920.,5140.)
 for r in [1.,1.87,2.69,3.13,4.72]:
  tone(at,decay/sqrt(r),gain*.61/r,pitch*r,pitch*r*.996,.001,5.)

func shards(at,gain,count,span):
 for i in count:
  var t=at+span*pow(rng.randf(),1.6)
  knock(t,gain*rng.randf_range(.29,.91),rng.randf_range(448.,1137.))

func horn(at,gain,freq):
 # A rough brass pressure swell followed by a reflected tail.
 air(at,1.16,.34*gain,220.,1280.,.097,1.8)
 for r in range(1,10):
  var root=freq*r
  var phase=rng.randf()*TAU
  var amp=gain*(.52 if r==1 else 1.24/r)
  for j in int(RATE*1.31):
   var t=float(j)/RATE
   var p=roundi(at*RATE)+j
   phase+=TAU/RATE*root*(.89+.11*smoothstep(0.,.113,t)+.003*sin(23.*t)-.076*smoothstep(.81,1.31,t))
   var env=smoothstep(0.,.096,t)*(1.-smoothstep(.46,1.31,t))*(.88+.064*sin(19.*t)+.044*sin(41.*t))
   buf[p]+=amp*sin(phase)*env

func echo(strength):
 for delay in [.078,.16,.237,.351]:
  var lag=roundi(delay*RATE)
  for i in range(buf.size()-1,lag,-1): buf[i]+=buf[i-lag]*strength
  strength*=.77

func write_clip(tag,right=PackedFloat32Array()):
 var stereo=not right.is_empty()
 var frames=roundi(LOOP*RATE) if stereo else buf.size()
 var channels=[buf,right] if stereo else [buf]
 var pcm=PackedByteArray()
 pcm.resize(frames*channels.size()*2)
 var peak=0.
 # Soft saturation keeps isolated transients from masking the quieter layers.
 for samples in channels:
  for i in frames:
   if stereo and i<int(OVERLAP*RATE):
    var a=smoothstep(0.,1.,i/(OVERLAP*RATE))*PI*.5
    samples[i]=cos(a)*samples[i+frames]+sin(a)*samples[i]
   if not stereo:
    samples[i]*=smoothstep(0.,62.,i)*smoothstep(0.,480.,frames-i-1)
   samples[i]=tanh(samples[i]*1.45)
   peak=maxf(peak,absf(samples[i]))
 # Flatten just 0.5 ms around the join after the one-second crossfade.
 if stereo:
  for samples in channels:
   var center=(samples[0]+samples[frames-1])*.5
   for i in 16:
    var k=smoothstep(0.,16.,i)
    samples[i]=lerpf(center,samples[i],k)
    samples[frames-1-i]=lerpf(center,samples[frames-1-i],k)
 for ch in channels.size():
  for i in frames:
   pcm.encode_s16(2*(i*channels.size()+ch),roundi(channels[ch][i]*29100./peak))
 var stream=AudioStreamWAV.new()
 stream.mix_rate=RATE
 stream.format=AudioStreamWAV.FORMAT_16_BITS
 stream.stereo=stereo
 if stereo:
  stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
  stream.loop_end=frames
 stream.data=pcm
 if ResourceSaver.save(stream,"res://sfx/"+tag+".res")!=OK: failed=true
 print("made ",tag)

func events():
 start(.132)
 knock(0.,.78,463.)
 clang(.014,.19,1510.,.092)
 write_clip("click")
 start(1.23)
 for i in 3:
  var t=[.014,.311,.752][i]
  knock(t,1.12,143.+i*40.)
  air(t,.412,.6,44.,226.)
  shards(t+.02,.29,10,.26)
 clang(.757,.32,768.,.437)
 echo(.13)
 write_clip("build")
 start(.49)
 air(.006,.26,.64,670.,5290.,.042,2.18)
 tone(.016,.159,.43,526.,178.)
 tone(.031,.288,.115,1790.,550.,.039)
 knock(.005,.45,331.)
 write_clip("arrow")
 start(.73)
 knock(0.,.61,284.)
 clang(.012,.42,669.,.3)
 knock(.072,.98,133.)
 air(.076,.356,.92,56.,314.)
 air(.071,.36,.82,291.,2321.,.051,2.64)
 tone(.085,.323,.36,369.,85.)
 echo(.104)
 write_clip("bolt")
 start(.91)
 air(.0,.532,.68,146.,1590.,.119,2.7)
 tone(.012,.53,.42,173.,641.,.111,2.67)
 tone(.04,.58,.19,536.,1703.,.082,3.45)
 clang(.118,.39,957.,.663)
 air(.12,.5,.57,980.,3800.)
 echo(.167)
 write_clip("magic")
 start(.285)
 knock(.007,.96,146.)
 air(.012,.16,.84,88.,594.)
 clang(.012,.38,762.,.246)
 write_clip("hit")
 start(.724)
 air(.024,.436,1.43,49.,274.)
 knock(.015,.83,128.)
 knock(.143,.52,220.)
 shards(.038,.59,16,.349)
 write_clip("kill")
 start(2.56)
 horn(.031,.63,128.)
 echo(.195)
 write_clip("wave")
 start(2.73)
 clang(.01,.89,427.,2.4)
 air(.003,1.21,.53,54.,190.)
 for i in 39:
  var t=rng.randf_range(.1,.58)
  var f=rng.randf_range(194.,469.)
  tone(t,rng.randf_range(.91,1.71),.083,f,f*rng.randf_range(1.,1.62),.23,1.38)
 air(.104,2.16,.58,328.,1670.,.395,.84)
 echo(.144)
 write_clip("win")
 start(2.57)
 air(.0,1.08,.43,68.,687.,.34,1.73)
 for i in 8: clang(i*.046,.114,476.-i*26.,.158)
 air(.382,1.86,1.81,32.,136.)
 knock(.381,.93,109.)
 shards(.391,.69,14,.48)
 tone(.395,1.61,.54,86.,36.)
 echo(.154)
 write_clip("loss")
 start(1.47)
 air(.023,.53,.81,45.,230.)
 clang(.014,.91,353.,1.18)
 clang(.111,.73,458.,1.23)
 air(.106,.86,.43,514.,2011.,.04,3.)
 echo(.133)
 write_clip("shield")
 start(1.692)
 air(.003,1.26,.31,473.,2893.,.16,2.2)
 for i in 18:
  clang(rng.randf_range(.023,.375),.195,rng.randf_range(792.,1830.),rng.randf_range(.69,1.28))
 echo(.21)
 write_clip("blessing")

func landscape(id):
 start(LOOP+OVERLAP)
 # One centered wind/rumble bed under offset stereo detail.
 air(-3.,31.,.29,49.,221.,.39,.037)
 for i in 8:
  var t=i*3.11-2.71
  air(t,rng.randf_range(3.1,5.3),.49,83.,363.,1.89,.88)
 if id==0:
  air(-1.,29.,.22,627.,4190.,.21,.056)
  air(-2.,34.,.41,117.,1042.,.61,.044)
  for i in 690:
   var f=rng.randf_range(340.,1990.)
   tone(rng.randf_range(-.11,19.),rng.randf_range(.022,.145),rng.randf_range(.013,.139),f,f*1.42,.007)
  for t in [2.6,2.79,8.31,13.3,13.65]:
   var f=rng.randf_range(2180.,3050.)
   tone(t,.186,.086,f,f*1.23,.044,2.16)
   tone(t+.113,.135,.073,f*1.22,f*.87,.023,2.1)
 elif id==1:
  air(-2.,30.,.16,581.,2520.,.51,.19)
  for t in [-1.,2.44,7.1,11.8,16.4]:
   air(t,4.8,.69,170.,973.,1.68,1.38)
   var f=rng.randf_range(269.,414.)
   tone(t,3.2,.114,f,f*1.21,1.02,1.93)
   tone(t+.4,2.9,.093,f*1.12,f*.86,1.15,2.1)
  for t in [5.8,14.17]:
   tone(t,.83,.198,147.,68.)
   shards(t,.16,7,.38)
   air(t,.72,.51,108.,810.)
 else:
  air(-1.,29.,.7,31.,163.,.25,.09)
  air(-1.,29.,.19,466.,2391.,.25,.07)
  for i in 116:
   var t=rng.randf_range(-.22,19.)
   tone(t,rng.randf_range(.063,.27),.24,149.,49.)
   air(t,.23,.42,79.,496.)
  for i in 288:
   var t=rng.randf_range(-.023,19.)
   air(t,rng.randf_range(.012,.13),rng.randf_range(.046,.42),1163.,5292.,.001)
  for t in [.21,8.19,14.31]:
   air(t,2.94,1.17,39.,215.,.29,2.84)
   air(t+.21,1.75,.63,87.,589.,.4,2.37)
 var left=buf.duplicate()
 for ch in 2:
  if ch==0: buf=buf.duplicate()
  else:
   var right=buf
   buf=left
   left=right
  air(-2.,30.,.164,189.,1280.,.36,.062)
  air(-2.,30.,.095,702.,4110.,.18,.037)
  for i in 105:
   air(rng.randf_range(-.18,19.),.19,.107,410.,2580.,.041)
 write_clip(["brook","frost","lava"][id],left)

func _initialize():
 rng.seed=9182274
 events()
 for id in 3: landscape(id)
 quit(1 if failed else 0)
