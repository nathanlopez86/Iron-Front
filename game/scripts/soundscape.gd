extends Node

const BANK=["blade","bow","burst","cannon","clank1","crack","fire","hit","lightclunk2","mechanical1","rattle1","shield","step","stride","swing","wind","wreck"]
var clips={}
var voices=[]
var camera:Camera3D
var wind=AudioStreamPlayer.new()
var elapsed=0.
var ready_at={}
var level=0
var rng=RandomNumberGenerator.new()

func setup(cam):
	camera=cam
	for key in BANK:
		clips[key]=load("res://assets/audio/"+key+".ogg")
	for i in 20:
		var v=AudioStreamPlayer2D.new()
		v.max_distance=2400
		v.panning_strength=1.5
		add_child(v)
		voices.append(v)
	add_child(wind)
	wind.stream=clips.wind
	if AudioServer.get_bus_effect_count(0)==0:
		AudioServer.add_bus_effect(0,AudioEffectHardLimiter.new())

func _process(dt):
	elapsed+=dt

func battle():
	if level<2:
		wind.volume_db=-7-6*level
		wind.play()

func stop_all():
	for v in voices:
		v.stop()
	wind.stop()
	ready_at.clear()

func play(key,pos=null,gain=-14.,pitch=1.,gap=.11):
	if level==2 or elapsed<ready_at.get(key,0.):
		return
	var center=get_viewport().get_visible_rect().size*.5
	var screen=center if pos==null else camera.unproject_position(pos)
	var voice=null
	var count=0
	for v in voices:
		if not v.playing:
			voice=v
		elif v.stream==clips[key]:
			count+=1
	if not voice or count>=3:
		return
	ready_at[key]=elapsed+gap
	voice.position=screen
	voice.stream=clips[key]
	voice.pitch_scale=clampf(pitch*rng.randf_range(.93,1.06),.65,1.35)
	voice.volume_db=gain-6*level+rng.randf_range(-1.5,0.)
	voice.play()
