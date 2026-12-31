extends "res://battle.gd"
var cam=Camera3D.new()
var lens=CameraAttributesPractical.new()
var scenic=false
var hud=Control.new()
var font=SystemFont.new()
var zoom=1.
var yaw=0.
var center=Vector3.ZERO
var buttons=[]
var message=""
var sunlight
var ambient_count
var serif=preload("res://NotoSerifSC.ttf")
var ledger=preload("res://ledger.gd").new()
var profile={}
var sound
var sheet=""
var ask=""
var at_title=false
var list_endless=false
var pointing=-1
var focus_id=-1
var toast_time=0.
var codex_tab=0
var loaded=false
var saving_error=false
var shaking=0.
var last_defense=20
var opening=false
var outcome_saved=false
var home_clock=0.
var title_focus=Vector3(-4.55,.96,2.32)
var build_hover=0
var debug_overflows=[]
@export var live=false
var selected_map=0
var covers=[]
var frame=0
var acc=0.
func camera():
 var close=1.-smoothstep(.24,.65,zoom)
 var focus=center+Vector3.UP*close*.84
 cam.position=focus+Vector3(0,26.5,21.3).rotated(Vector3.RIGHT,close*(.443 if scenic else .36)).rotated(Vector3.UP,yaw)*zoom
 cam.look_at(focus)
 lens.dof_blur_far_enabled=close>.05 and profile.get("quality",2)>0
 lens.dof_blur_far_distance=cam.position.distance_to(focus)+1.85
 lens.dof_blur_far_transition=6.5
 lens.dof_blur_amount=.062*close
func lamp(p,c,e,r,parent=self):
 var l=OmniLight3D.new()
 l.light_color=c
 l.light_energy=e
 l.omni_range=r
 l.omni_attenuation=1.45
 l.light_volumetric_fog_energy=1.18
 parent.add_child(l)
 l.position=p
 return l
func create_world():
 landscape()
 get_tree().call_group("markers","set_visible",not scenic)
 add_child(cam)
 cam.attributes=lens
 cam.fov=28.8
 camera()
 var sun=DirectionalLight3D.new()
 add_child(sun)
 sun.rotation_degrees=Vector3(-33,-143,0)
 sun.light_color=Color("ffdaaf")
 sun.light_energy=1.67
 sun.light_angular_distance=1.37
 sun.shadow_enabled=true
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
 sun.directional_shadow_max_distance=52
 sun.shadow_bias=.035
 sun.shadow_normal_bias=.65
 var env=Environment.new()
 env.sky=Sky.new()
 var sky=ProceduralSkyMaterial.new()
 sky.sky_top_color=Color("627c9f")
 sky.sky_horizon_color=Color("ffe2bb")
 sky.ground_horizon_color=Color("c1b29d")
 env.sky.sky_material=sky
 env.background_mode=Environment.BG_SKY
 env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("9fbbdc")
 env.ambient_light_energy=.68
 env.fog_enabled=true
 env.fog_light_color=Color("74929a")
 env.fog_density=.001
 env.fog_sky_affect=0.
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.volumetric_fog_enabled=true
 env.volumetric_fog_density=.008
 env.volumetric_fog_length=50
 env.volumetric_fog_albedo=Color("a4b7c9")
 env.volumetric_fog_anisotropy=.42
 env.volumetric_fog_ambient_inject=.3
 env.ssao_enabled=true
 env.ssao_radius=.72
 env.ssao_intensity=3.3
 env.ssao_power=1.7
 env.ssao_detail=1.1
 env.ssao_light_affect=.46
 env.glow_enabled=true
 env.glow_intensity=.61
 env.glow_bloom=.055
 env.glow_hdr_threshold=1.3
 env.glow_blend_mode=Environment.GLOW_BLEND_MODE_ADDITIVE
 env.adjustment_enabled=true
 env.adjustment_contrast=1.043
 env.adjustment_saturation=.91
 env.tonemap_exposure=.89
 cam.environment=env
 for p in [Vector3(-9,.43,-6),Vector3(6,.21,-5),Vector3(-4,.18,-2),Vector3(8,.15,6)]:
  var bank=FogVolume.new()
  bank.shape=RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
  bank.size=Vector3(11,2.75,5.3)
  var mist=FogMaterial.new()
  mist.density=.061
  mist.edge_fade=1.4
  mist.albedo=Color("91a7ba")
  bank.material=mist
  add_child(bank)
  bank.position=p
 var drifting=CPUParticles3D.new()
 drifting.amount=280
 drifting.lifetime=9.
 drifting.preprocess=8.
 drifting.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
 drifting.emission_box_extents=Vector3(10,2.1,7)
 drifting.direction=Vector3(1,.23,0)
 drifting.initial_velocity_min=.11
 drifting.initial_velocity_max=.32
 drifting.gravity=Vector3(0,-.019,.023)
 drifting.scale_amount_min=.003
 drifting.scale_amount_max=.017
 var mote=QuadMesh.new()
 var glint=StandardMaterial3D.new()
 glint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 glint.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
 glint.billboard_keep_scale=true
 glint.albedo_color=Color(1.2,1.1,.83)
 mote.material=glint
 drifting.mesh=mote
 drifting.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(drifting)
 drifting.position=Vector3(-2,1.79,0)
 drifting.name="Pollen"
 var fill=DirectionalLight3D.new()
 add_child(fill)
 fill.rotation_degrees=Vector3(-48,24,0)
 fill.light_color=Color("b8daff")
 fill.light_energy=.41
 fill.light_volumetric_fog_energy=0.
 if realm!=0:
  art.atmosphere(self,env,sun,fill,drifting)
 else:
  for x in [-5.78,-4.,-2.22]:
   for z in [2.54,4.66]: lamp(Vector3(x,1.01,z),Color("ff9039"),.47,1.52)
  for p in [Vector3(-9.44,1.38,.68),Vector3(-6.44,1.38,5.01),Vector3(-1.48,1.38,2.33),Vector3(2.99,1.38,.13),Vector3(7.31,1.38,1.37),Vector3(9.62,1.38,2.59)]:
   lamp(p,Color("ff9d45"),1.36,2.36)
 sunlight=sun
 ambient_count=drifting.amount
 font.font_names=PackedStringArray(["Microsoft YaHei","SimHei","Noto Sans CJK SC"])
 font.fallbacks=[serif]
 add_child(hud)
 hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func quality():
 var level=profile.quality
 var env=cam.environment
 env.volumetric_fog_enabled=level==2
 env.ssao_enabled=level>=1
 env.glow_enabled=level>=1
 sunlight.shadow_enabled=level>0
 get_viewport().msaa_3d=Viewport.MSAA_2X if level==2 else Viewport.MSAA_DISABLED
 get_viewport().scaling_3d_scale=[.72,.89,1.][level]
 var drifting=get_node("Pollen")
 var amount=maxi(15,int(ambient_count*[.12,.54,1.][level]))
 if drifting.amount!=amount: drifting.amount=amount
func panorama_camera():
 var t=home_clock
 var focus=title_focus+Vector3(.19*sin(t*.09),0,.19*cos(t*.09))
 cam.position=focus+Vector3(2.1+sin(t*.127)*1.32,4.71+sin(t*.096)*.35,8.65)
 cam.fov=38.
 cam.look_at(focus)
 lens.dof_blur_far_enabled=profile.quality>0
 lens.dof_blur_far_distance=12.
 lens.dof_blur_far_transition=5.
 lens.dof_blur_amount=.065
func demo_camera():
 var glide=smoothstep(0,450,frame)
 zoom=1.-.708*smoothstep(1,161,frame)+.708*smoothstep(344,449,frame)
 center=Vector3(-4.78+.84*glide,0,-1.28+4.96*smoothstep(88,263,frame))*(1.-zoom)/.708
 yaw=(-.43+.77*glide)*(1.-zoom)
 if realm>0:
  var pan=smoothstep(66,364,frame)
  var dest=Vector3(-3.+6.*pan,0,-.8+2.*pan) if realm==1 else Vector3(-4.+8.*pan,0,-3.+1.65*pan)
  center=dest*(1.-zoom)/.708
