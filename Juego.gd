extends Node2D
var art=preload("res://Taller.gd").new()
const NAMES=["Chispa","Órbita","Miga","Bruma","Coral","Rayo","Nieve","Brote","Tajo","Marea","Miel","Eco","Fuego","Jade","Sol","Trueno","Cañonero"]
const SPEC=["Dardos triples perforantes","Orbe arcano · marca vulnerable","Mortero de fragmentación","Estela de escarcha en área","Veneno persistente","Relámpago en cadena","Congelación profunda","Raíces, toxina y cepo","Hojas cortantes · hemorragia","Oleada que empuja invasores","Doblones extra por ronda","Eco sónico perforante","Bola de fuego · quemadura","Aura que potencia aliados","Lanza solar global","Prisma de tormenta en cadena","Cañón de asedio · explosión masiva"]
const COST=[100,155,185,120,110,220,165,190,145,210,230,170,260,195,330,390,300]
const DMG=[6,14,24,10,9,24,14,17,13,16,5,21,32,8,88,36,68]
const RATE=[0.58,0.87,1.35,0.95,0.48,1.1,1.27,1.1,0.73,1.4,1.0,0.85,1.36,0.66,1.75,1.3,1.8]
const COL=["fc6031","9660ef","ee4666","29ccfa","fc579b","ffd21a","5faaff","65d45f","e44837","3477ee","ffae24","cb75ff","ea3229","1ad49c","ffc01a","566beb","d58a48"]
const FOES=["Boca","Mosca","Yelmo","Aleta","Pinza","Avispa","Acero","Velo","Médico","Sprint","Basalto","Sirena","Rey Rubí","Reina Sal","Gran Roca","El Abismo"]
const FC=["ff455b","ffc01f","7586b8","46ddc7","fa712d","b8f338","544392","9c63ff","22db97","ff5da2","534c63","2b90eb","f52c52","4ae4ff","eb8e33","af58f3"]
const ISLES=["Bahía Mango","Nieve Azul","Cueva Iris","Caldera","Costa Lima","Paso Boreal","Lago Ópalo","Ceniza","Dos Palmas","Fiordo","La Espiral","Último Faro","Arrecife Espejo","Dunas de Cobre","Jardín Hundido","Atolón del Viento","Cráter Coral","Ruinas de Nácar","Delta Carmesí","Bosque de Medusa","Trono Abisal","Pilares de Sal","Mar de Cristal","Horizonte Azul"]
const PATHS=[
"15,123 197,123 197,305 92,305 92,582 342,582 342,196 529,196 529,493 704,493",
"15,552 156,552 156,165 339,165 339,532 555,532 555,248 704,248",
"15,195 245,195 245,538 504,538 504,337 391,337 391,119 616,119 616,568 704,568",
"15,360 158,360 158,132 537,132 537,315 311,315 311,574 704,574",
"15,136 613,136 613,311 130,311 130,549 704,549",
"15,320 178,138 369,329 178,536 523,536 523,153 704,339",
"15,558 248,558 248,138 105,138 105,351 567,351 567,537 704,537",
"15,136 183,136 315,524 500,524 500,144 704,144",
"15,558 190,558 190,165 546,165 546,377 340,377 340,580 704,580",
"15,174 192,174 192,537 540,537 540,320 341,320 341,128 704,128",
"15,591 601,591 601,123 128,123 128,441 449,441 449,270 704,270",
"15,330 150,330 283,139 424,554 570,330 704,330",
"15,150 100,150 100,520 270,520 270,210 440,210 440,580 704,580","15,470 165,470 165,140 350,140 350,480 525,480 525,180 704,180","15,210 210,210 210,390 90,390 90,570 390,570 390,150 590,150 590,530 704,530","15,540 135,540 135,280 300,280 300,550 470,550 470,120 620,120 704,270","15,350 180,350 180,130 540,130 540,300 320,300 320,580 704,580","15,130 260,130 260,330 100,330 100,560 500,560 500,210 704,210","15,550 190,550 190,170 360,170 360,550 540,550 540,170 704,170","15,170 150,170 300,310 150,460 300,600 470,450 620,300 704,440","15,400 180,400 180,170 370,170 370,540 560,540 560,320 704,320","15,540 110,540 110,190 290,190 290,540 480,540 480,180 640,180 704,350","15,220 160,220 160,500 340,500 340,180 520,180 520,500 704,500"]
const LAND=["89cc40","c5edf6","af80d9","aa5745"]
const EDGE=["348a48","669cc2","5e448d","693540"]
const ROAD=["ffce78","83ceec","fbd39c","ffac56"]
const BLUE="173057"
const CREAM="fff6d8"
const YELLOW="ffbe31"
const GREEN="32cb87"
const RED="f85260"
var stage=Node3D.new()
var font=FontVariation.new()
var rng=RandomNumberGenerator.new()
var screen="home"
var island=0
var difficulty=1
var tab=0
var page=0
var sides=[]
var route=Curve2D.new()
var wave=0
var remaining=0
var timer=0.0
var phase="prep"
var auto_waves=false
var auto_timer=0.0
var fast=1
var pick=-1
var chosen={}
var cd=[0.0,0.0,0.0]
var frenzy=0.0
var freeze=0.0
var fx=[]
var clock=0.0
var buttons=[]
var title=""
var note=""
var ttl=0.0
var sound=true
var progress=ConfigFile.new()
var tones=[]
var cap=12
var accumulator=0.0
var sequence=0
var drag=false
var pointer=Vector2.ZERO
var endless=false
var level_cleared=false
var blocks=[]
var active_test=false

func world(v,h=0.0):
	return Vector3(v.x,h,v.y/0.8)
func _ready():
	font.base_font=ThemeDB.fallback_font
	font.variation_embolden=0.75
	progress.load("user://mar.cfg")
	sound=progress.get_value("op","audio",true)
	var camera=Camera3D.new()
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=810
	camera.near=1
	camera.far=4000
	var center=world(Vector2(720,405))
	camera.position=center+Vector3(0,1600,1200)
	camera.look_at(center)
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-53,-32,0)
	sun.light_energy=0.76
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("16b4d6")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("fff9fa")
	env.ambient_light_energy=0.48
	camera.environment=env
	add_child(stage)
	art.scenery()
	for hz in [530,860,240,1120,120,670]:
		var stream=AudioStreamWAV.new()
		stream.mix_rate=22050
		stream.format=AudioStreamWAV.FORMAT_8_BITS
		var bytes=PackedByteArray()
		for j in 3308:
			var u=j/3308.0
			bytes.append(int(43*pow(1-u,3)*sin(TAU*u*hz*0.15*(1+0.22*u)))&255)
		stream.data=bytes
		var player=AudioStreamPlayer.new()
		add_child(player)
		player.stream=stream
		tones.append(player)
	menu("home")
func ping(i):
	if sound:tones[i].play()
func clear():
	for n in stage.get_children():
		stage.remove_child(n)
		n.queue_free()
	fx.clear()
	buttons.clear()
func unit(parent,i,pos,s=1.0,evil=false):
	var root=Node3D.new()
	parent.add_child(root)
	root.position=world(pos,4)
	root.scale=Vector3.ONE*s
	art.item("sombra",root,Vector3.ZERO)
	art.item(art.figure(i,FC[i] if evil else COL[i],evil),root,Vector3.ZERO)
	return root
func menu(to):
	clear()
	screen=to
	drag=false
	for i in 145:
		art.item("ola",stage,world(Vector2((i*379)%1440,(i*151)%810),-3),0.45+i%4*0.19)
	if to=="home":
		for i in 7:
			unit(stage,[4,2,0,9,6,1,7][i],Vector2(185+i*178,463-abs(i-3)*20),4.3 if i==3 else 3.35)
	elif to=="book":
		for i in 8:
			var k=page*8+i
			unit(stage,k,Vector2(210+i%4*340,268+i/4*270),2.36 if tab==0 else 2.58,tab==1)
	elif to=="maps":
		for i in 6:
			var j=page*6+i
			var pos=Vector2(260+i%3*460,225+i/3*250)
			tile(j,pos-Vector2(0,19),0.34)
func path(j):
	var curve=Curve2D.new()
	for pair in PATHS[j].split(" "):
		var a=pair.split(",")
		curve.add_point(Vector2(int(a[0]),int(a[1])))
	return curve
func tile(j,origin,s):
	var k=j%4
	var key="map"+str(j)
	if not art.library.has(key):
		var curve=path(j)
		art.p(EDGE[k],360,-21,450,704,35,750,1)
		art.p(LAND[k],360,-5,450,700,10,740,1)
		var r=RandomNumberGenerator.new()
		r.seed=1234+j
		for i in 260:
			var x=r.randf_range(24,696)
			var z=r.randf_range(95,625)
			var size=r.randf_range(4,32)
			art.p(Color(LAND[k]).lightened(r.randf_range(0.02,0.19)),x,0.2,z/0.8,size,0.32,size*0.59,2)
		for i in range(curve.point_count-1):
			var a=curve.get_point_position(i)/Vector2(1,0.8)
			var b=curve.get_point_position(i+1)/Vector2(1,0.8)
			var m=(a+b)/2
			for l in 2:
				var col=[EDGE[k],ROAD[k]][l]
				var w=54-9*l
				art.p(col,m.x,1+l,m.y,w,0.8,a.distance_to(b),1,0,atan2(b.x-a.x,b.y-a.y))
				art.p(col,b.x,1+l,b.y,w,0.8,w,2)
		for i in range(10,int(curve.get_baked_length()),18):
			var v=curve.sample_baked(i)
			art.p(Color(ROAD[k]).lightened(0.34),v.x+r.randf_range(-13,13),2.7,v.y/0.8,9,0.3,5,2)
		art.bake(key)
	var base=Node3D.new()
	stage.add_child(base)
	base.position=world(origin)-world(Vector2(360,360))*Vector3(s,1,s)
	base.scale=Vector3.ONE*s
	art.item(key,base,Vector3.ZERO)
	var curve=path(j)
	for i in 64:
		var v=Vector2(44+(i*137+j*29)%633,110+(i*97)%508)
		if v.distance_to(curve.get_closest_point(v))<51:continue
		if i%2==0 and (v.y<178 or v.y>541 or v.x<95 or v.x>620):
			art.item(["palma","pino","gema","lava"][k],base,world(v),0.85+i%4*0.13,i)
		else:art.item("flor",base,world(v),0.6+i%4*0.1,i)
	for i in 14:
		var v=Vector2(45+i*48,92 if i%2 else 628)
		if v.distance_to(curve.get_closest_point(v))>55:
			art.item(["palma","pino","gema","lava"][k],base,world(v),0.73+i%3*0.16,i)
	for v in [Vector2(55,165),Vector2(662,589),Vector2(665,156),Vector2(51,560)]:
		if v.distance_to(curve.get_closest_point(v))>75:
			art.item("faro" if v.x>360 else "cofre",base,world(v),0.91)
	art.item("puerta",base,world(curve.get_point_position(0),3))
	art.item("tesoro",base,world(curve.get_point_position(curve.point_count-1),3))
	return base
func start():
	if not active_test and island>unlocked_island():
		menu("maps")
		return
	clear()
	screen="play"
	route=path(island)
	blocks.clear()
	cap=[10,15,20][difficulty]
	sides=[]
	for j in 2:
		var base=tile(island,Vector2(360+j*720,360),1.0)
		if j==0:
			for prop in base.get_children():
				if prop.mesh in [art.library["faro"],art.library["cofre"],art.library["palma"],art.library["pino"],art.library["gema"],art.library["lava"]]:
					blocks.append(Vector2(prop.position.x,prop.position.z*0.8))
		sides.append({base=base,hp=[50,35,20][difficulty],cash=[700,565,490][difficulty],t=[],e=[],shots=[],kills=0,ai=0.1,points=0})
	phase="prep"
	pick=-1
	chosen={}
	sequence=0
	fast=1
	wave=0
	level_cleared=false
	ttl=0
	cd=[0.0,0.0,0.0]
	frenzy=0
	freeze=0
	drag=false
	shop=0
	ai(sides[1])
func unlocked_island():
	return clampi(int(progress.get_value("desbloqueo","isla",0)),0,23)
func begin():
	if phase!="prep":return
	auto_timer=0.0
	wave+=1
	remaining=8+wave*2
	timer=0.0
	phase="wave"
	ping(1)
func legal(b,v):
	if not Rect2(40,119,640,490).has_point(v) or v.distance_to(route.get_closest_point(v))<46:return false
	for obstacle in blocks:
		if v.distance_to(obstacle)<43:return false
	for t in b.t:
		if v.distance_to(t.v)<51:return false
	return true
func place(b,i,v):
	if b.cash<COST[i] or not legal(b,v):return false
	b.cash-=COST[i]
	var n=unit(b.base,i,v,1.22)
	b.t.append({n=n,v=v,i=i,l=[0,0,0],spent=COST[i],wait=0.0,focus=0,kills=0})
	return true
func price(t,k):
	return int(COST[t.i]*[0.63,0.58,0.42][k]*(1.0+t.l[k]*0.68))
func upgrade(b,t,k):
	var cost=price(t,k)
	if t.l[k]>=4 or b.cash<cost:return false
	b.cash-=cost
	t.spent+=cost
	t.l[k]+=1
	var level=t.l[0]+t.l[1]+t.l[2]
	t.n.scale=Vector3.ONE*(1.22+level*0.022)
	art.add_evolution(t.n,t.i,k,t.l[k],COL[t.i])
	if level in [2,5,9]:
		art.item("tesoro",t.n,Vector3(0,43+level*2,-7),0.32)
	return true
func ai(b):
	b.ai=rng.randf_range(0.65,3.8)
	if b.cash<40 or b.t.size()>=17 and b.cash<44:return
	if b.t.size()>0 and (rng.randf()<0.45 or b.t.size()>=17):
		for q in 12:
			if upgrade(b,b.t[rng.randi_range(0,b.t.size()-1)],rng.randi_range(0,2)):return
	for q in 42:
		if b.t.size()>=17:return
		var v=Vector2(rng.randf_range(42,676),rng.randf_range(125,606))
		if v.distance_to(route.get_closest_point(v))<132 and place(b,rng.randi_range(0,15),v):return
func spawn_pair():
	var i=rng.randi_range(0,mini(11,wave-1+island/4))
	if remaining==1 and (wave%5==0 or wave==cap):i=12+(island+wave/5-1)%4
	var surge=pow(1.075,maxi(0,wave-cap)) if endless else 1.0
	var hp=(19+wave*5.2+wave*wave*0.85)*surge*[0.78,1.0,1.26][difficulty]*(1+island*0.048)*[1.0,0.68,1.65,1.1,1.3,0.8,2.1,1.1,1.35,0.75,2.4,1.6,13,11,16,14][i]
	var speed=(82+wave*2.7)*(1.0+maxi(0,wave-cap)*0.008)*[1.0,1.58,0.77,1.1,0.95,1.48,0.68,1.18,0.9,1.82,0.65,1.1,0.68,0.82,0.59,0.73][i]
	sequence+=1
	for b in sides:
		var n=unit(b.base,i,route.sample_baked(0),1.83 if i>=12 else 0.96,true)
		b.e.append({id=sequence,i=i,n=n,hp=hp,maxhp=hp,v=route.sample_baked(0),speed=speed,d=0.0,slow=0.0,root=0.0,dot=0.0,poison=0.0,burn=0.0,burn_time=0.0,bleed=0.0,bleed_time=0.0,mark=0.0,shock=0.0,heal=2.5})
	remaining-=1
	timer=maxf(0.32,0.74-wave*0.023)
func reach(t):
	return (1100 if t.i==14 else 141+(t.i%4)*9)+t.l[2]*30
func shoot(b,t):
	var targets=[]
	for e in b.e:
		if t.v.distance_to(e.v)<=reach(t):targets.append(e)
	if targets.is_empty():return
	targets.sort_custom(func(x,y):return x.d>y.d if t.focus==0 else x.hp>y.hp)
	var delta_v=targets[0].v-t.v
	t.n.rotation.y=atan2(delta_v.x,delta_v.y/0.8)
	t.n.get_child(1).position.z=-5
	var boost=1.0
	for other in b.t:
		if other.i==13 and other!=t and other.v.distance_to(t.v)<reach(other):boost=1.32+t.l[0]*0.015
	t.wait=RATE[t.i]/((1+t.l[1]*0.23)*boost)
	var count=[3,2,1,1,1,3,1,1,3,1,1,2,1,1,1,4,1][t.i]
	for j in count:
		var model=art.shot_model(t.i)
		var n=art.item(model,b.base,world(t.v,34),0.72 if t.i in [0,3,4,6,7,8,11,14] else 0.88)
		b.shots.append({n=n,t=t,e=targets[j%targets.size()],delay=j*0.065,damage=DMG[t.i]*(1+t.l[0]*0.42+t.l[2]*0.08)*boost,spin=rng.randf_range(-4.5,4.5)})
		n.visible=false
func burst(b,v,c,size):
	fx.append([v+Vector2(720 if b==sides[1] else 0,-16),Color(c),size,0.0])
func impact(b,s):
	var i=s.t.i
	var radius=63+s.t.l[2]*8 if i in [2,3,7,9,12,14,16] else (58 if i in [5,11,15] else 0)
	burst(b,s.e.v,COL[i],maxi(17,radius))
	for e in b.e:
		if e!=s.e and (radius==0 or e.v.distance_to(s.e.v)>radius):continue
		var amount=s.damage if e==s.e else s.damage*0.55
		if i in [5,11,15] and e!=s.e:amount*=0.68
		if e.mark>0:amount*=1.32
		if e.i in [2,6,10] and i not in [2,5,12,14]:amount*=0.73
		e.hp-=amount
		match i:
			1: e.mark=maxf(e.mark,3.8) # Arcane vulnerability
			3: e.slow=maxf(e.slow,2.0) # Frost wake
			4: e.dot=maxf(e.dot,4.8);e.poison=maxf(e.poison,amount*0.34) # Poison
			5: e.shock=maxf(e.shock,0.32) # Chain lightning stun
			6: e.slow=maxf(e.slow,3.4) # Deep freeze
			7: e.root=maxf(e.root,1.35);e.dot=maxf(e.dot,3.2);e.poison=maxf(e.poison,amount*0.24) # Bramble snare
			8: e.bleed=maxf(e.bleed,amount*0.28);e.bleed_time=maxf(e.bleed_time,3.3) # Wound
			9:
				if e.i<12:e.d=maxf(0,e.d-38)
			12: e.burn=maxf(e.burn,amount*0.42);e.burn_time=maxf(e.burn_time,4.0) # Burn
			14: e.burn=maxf(e.burn,amount*0.26);e.burn_time=maxf(e.burn_time,3.0);e.mark=maxf(e.mark,1.5)
			15: e.shock=maxf(e.shock,0.62)
			16: e.burn=maxf(e.burn,amount*0.2);e.burn_time=maxf(e.burn_time,1.8)
		if i==11 and e!=s.e:e.slow=maxf(e.slow,0.45) # Sonic echo
		if e.hp<=0:s.t.kills+=1
func tick_side(b,dt,human):
	if not human:
		b.ai-=dt
		if b.ai<=0:ai(b)
	for e in b.e.duplicate():
		if e.dot>0:
			e.hp-=dt*e.poison
			e.dot-=dt
		if e.burn_time>0:
			e.hp-=dt*e.burn
			e.burn_time-=dt
		if e.bleed_time>0:
			e.hp-=dt*e.bleed
			e.bleed_time-=dt
		e.mark=maxf(0,e.mark-dt)
		e.root=maxf(0,e.root-dt)
		e.shock=maxf(0,e.shock-dt)
		if e.hp<=0:
			b.cash+=55 if e.i>=12 else 5
			b.kills+=1
			b.points+=int(100*(1.0-e.d/route.get_baked_length()))
			e.n.queue_free()
			b.e.erase(e)
			if human and sound and not tones[3].playing:ping(3)
			continue
		e.heal-=dt
		if e.heal<0 and e.i in [8,11,13]:
			e.heal=2.5
			for ally in b.e:
				if ally.hp>0 and ally.v.distance_to(e.v)<91:ally.hp=minf(ally.maxhp,ally.hp+ally.maxhp*0.08)
			burst(b,e.v,GREEN,79)
		var rate=0.0 if e.root>0 or e.shock>0 else (0.38 if e.slow>0 else 1.0)
		if e.i==7 and fmod(e.d,360)<90:rate*=1.6
		e.slow-=dt
		if human and freeze>0:rate=0
		e.d+=dt*e.speed*rate
		if e.d>=route.get_baked_length():
			b.hp=maxi(0,b.hp-(10 if e.i>=12 else 1+e.i/6))
			b.e.erase(e)
			e.n.queue_free()
			if human:ping(4)
			continue
		e.v=route.sample_baked(e.d)
		var tangent=route.sample_baked(e.d+4)-e.v
		e.n.position=world(e.v,5)
		e.n.rotation.y=atan2(tangent.x,tangent.y/0.8)
		e.n.get_child(1).position.y=2+2*sin(8*clock+e.id)
	for t in b.t:
		t.n.get_child(1).position.z=move_toward(t.n.get_child(1).position.z,0,dt*36)
		t.wait-=dt*(2 if human and frenzy>0 else 1)
		if t.wait<=0:shoot(b,t)
	for s in b.shots.duplicate():
		if not b.e.has(s.e) or s.e.hp<=0:
			s.n.queue_free()
			b.shots.erase(s)
			continue
		s.delay-=dt
		if s.delay>0:continue
		s.n.visible=true
		var dest=world(s.e.v,20)
		var dir=dest-s.n.position
		s.n.rotation.y=atan2(dir.x,dir.z)
		s.n.position=s.n.position.move_toward(dest,dt*480)
		s.n.rotate_y(dt*s.spin)
		if s.n.position.distance_to(dest)<3:
			impact(b,s)
			s.n.queue_free()
			b.shots.erase(s)
func power(i):
	if phase!="wave" or cd[i]>0:return
	if i==0 and sides[0].e.is_empty():return
	cd[i]=[54.0,26.0,32.0][i]
	ping(4)
	if i==0:
		for e in sides[0].e:e.hp-=e.maxhp*0.38 if e.i>=12 else e.maxhp
		burst(sides[0],Vector2(355,365),YELLOW,420)
	elif i==1:freeze=4.5
	else:frenzy=7.0
func step(dt):
	clock+=dt
	ttl-=dt
	if screen=="play" and phase=="prep" and auto_waves:
		auto_timer+=dt
		if auto_timer>=2.0:begin()
	else:
		auto_timer=0.0
	for f in fx.duplicate():
		f[3]+=dt
		if f[3]>0.31:fx.erase(f)
	if phase!="wave":return
	for i in 3:cd[i]=maxf(0,cd[i]-dt)
	frenzy-=dt
	freeze-=dt
	timer-=dt
	if timer<=0 and remaining>0:spawn_pair()
	tick_side(sides[0],dt,true)
	tick_side(sides[1],dt,false)
	if sides[0].hp<=0 or sides[1].hp<=0:
		finish()
	elif remaining==0 and sides[0].e.is_empty() and sides[1].e.is_empty():
		for b in sides:
			b.cash+=68+wave*3
			for t in b.t:
				if t.i==10:b.cash+=46+t.l[0]*12
		if wave>=cap and not endless:
			level_cleared=true
			finish()
		else:
			phase="prep"
			ping(5)
func finish():
	screen="end"
	var a=sides[0]
	var b=sides[1]
	var win=a.hp>b.hp or (a.hp==b.hp and a.points>b.points)
	title="¡Victoria!" if win else "Derrota"
	if a.hp==b.hp and a.points==b.points:title="Empate"
	ping(1 if win else 2)
	if win and level_cleared and not active_test:
		var key=str(island)
		progress.set_value("medallas",key,maxi(difficulty+1,progress.get_value("medallas",key,0)))
		progress.set_value("desbloqueo","isla",mini(23,maxi(unlocked_island(),island+1)))
		progress.save("user://mar.cfg")
var shop=0
var model=0
var yaw=0.0
var spin=true
var exhibit
var anim=0.0
func inspect_model(k):
	model=posmod(k,FOES.size() if tab==1 else NAMES.size())
	menu("inspect")
	yaw=0.0
	spin=true
	exhibit=unit(stage,model,Vector2(455,485),6.1 if tab==0 else 6.35,tab==1)
func _process(dt):
	anim+=dt
	if screen=="play":
		accumulator+=minf(dt,0.12)*fast
		while accumulator>=1.0/60 and screen=="play":
			step(1.0/60)
			accumulator-=1.0/60
	elif screen=="inspect":
		if spin:yaw+=dt*0.68
		exhibit.rotation.y=yaw
	elif screen in ["home","book"]:
		for n in stage.get_children():
			if n.get_child_count()>0:n.rotation.y=sin(anim*1.6+n.position.x*0.005)*0.46
	queue_redraw()
func box(x,y,w,h,c,r=18):
	var style=StyleBoxFlat.new()
	style.bg_color=Color(c)
	style.set_corner_radius_all(r)
	draw_style_box(style,Rect2(x,y,w,h))
func text(s,x,y,size=23,c=CREAM,line=0):
	s=str(s)
	var pos=Vector2(x-font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y+size*0.34)
	if line>0:draw_string_outline(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,line,Color(BLUE))
	draw_string(font,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(c))
func draw_icon(kind,center,r,col):
	var c=Color(col)
	var white=Color("fff8df")
	match kind:
		0:
			draw_circle(center,r*0.28,c.lightened(0.35))
			for j in 8:
				var a=j*TAU/8
				draw_line(center+Vector2(cos(a),sin(a))*r*0.38,center+Vector2(cos(a),sin(a))*r,c,2.4)
		1:
			for j in 3:
				var a=j*PI/3
				var d=Vector2(cos(a),sin(a))*r*0.78
				draw_line(center-d,center+d,c,2.2)
				for side in [-1,1]:
					var branch=Vector2(cos(a+0.8),sin(a+0.8))*r*0.27*side
					draw_line(center+d*side,center+d*side-branch,c,1.8)
		2:
			var pts=[Vector2(-0.2,-1),Vector2(0.12,-0.2),Vector2(-0.2,-0.12),Vector2(0.2,0.22),Vector2(-0.08,0.2),Vector2(0.12,1)]
			for j in pts.size()-1:draw_line(center+pts[j]*r,center+pts[j+1]*r,c,3.2,true)
		3:
			draw_circle(center,r*0.58,Color("172d50"))
			draw_circle(center,r*0.34,c)
			for j in 4:
				var a=j*PI/2
				draw_line(center+Vector2(cos(a),sin(a))*r*0.55,center+Vector2(cos(a),sin(a))*r,c,2.2)
		4:
			for j in 2:
				var y=center.y+(j-0.5)*r*0.48
				draw_line(Vector2(center.x-r*0.8,y+r*0.2),Vector2(center.x+r*0.15,y-r*0.2),c,2.4,true)
				draw_line(Vector2(center.x+r*0.15,y-r*0.2),Vector2(center.x+r*0.12,y+r*0.24),c,2.4,true)
		5:
			draw_arc(center,r*0.8,0,TAU,24,c,2)
			draw_arc(center,r*0.43,0,TAU,24,white,1.7)
			for j in 4:
				var a=j*PI/2
				draw_line(center+Vector2(cos(a),sin(a))*r*0.88,center+Vector2(cos(a),sin(a))*r*1.2,c,2)
		6:
			draw_circle(center,r*0.74,c.darkened(0.2))
			draw_arc(center,r*0.61,0,TAU,28,white,1.5)
			draw_circle(center,r*0.2,white)
		7:
			draw_arc(center,r*0.85,PI*0.1,PI*0.9,16,c,2.4)
			draw_arc(center,r*0.58,PI*0.12,PI*0.88,16,white,2)
			for j in 5:draw_circle(center+Vector2(-r*0.7+j*r*0.35,r*0.3+sin(j*1.3)*r*0.12),r*0.09,c)
		8:
			draw_colored_polygon(PackedVector2Array([center+Vector2(0,-r),center+Vector2(r*0.7,-r*0.05),center+Vector2(r*0.35,r*0.8),center+Vector2(0,r*0.35),center+Vector2(-r*0.48,r*0.85),center+Vector2(-r*0.75,-r*0.05)]),c)
			draw_circle(center+Vector2(0,r*0.22),r*0.22,white)
		9:
			draw_arc(center,r*0.82,0,TAU,24,c,2.4)
			draw_circle(center,r*0.24,white)
			for j in 4:
				var a=j*PI/2
				draw_line(center+Vector2(cos(a),sin(a))*r*0.36,center+Vector2(cos(a),sin(a))*r*0.65,c,2)
func button(x,y,w,h,s,id,c=YELLOW,size=21):
	box(x-3,y-3,w+6,h+10,BLUE)
	box(x,y,w,h,Color(c).darkened(0.24))
	box(x,y,w,h-6,c)
	box(x+8,y+3,w-16,6,"ffffff38",3)
	text(s,x+w/2,y+h/2-3,size,BLUE if c in [YELLOW,GREEN,CREAM] else CREAM)
	buttons.append([Rect2(x-2,y-2,w+4,h+5),id])
func _draw():
	buttons.clear()
	if screen=="home":
		text("MAREA BRAVA",720,112,98,YELLOW,25)
		text("DUELO DE ISLAS",720,205,36,CREAM,12)

		button(477,543,486,100,"¡JUGAR!","maps",YELLOW,46)
		button(262,688,291,68,"Tripulación","book",CREAM,26)
		button(577,688,286,68,"Cómo jugar","help",CREAM,26)
		button(887,688,291,68,"Sonido  "+("Sí" if sound else "No"),"audio",CREAM,26)
	elif screen=="inspect":
		button(32,22,201,60,"‹  Colección","back",CREAM)
		box(810,146,555,470,BLUE,40)
		text("INVASOR" if tab else "TRIPULACIÓN",1086,205,27,"55e0da")
		text(FOES[model] if tab else NAMES[model],1086,288,56,YELLOW)
		if tab:
			text(["Marcha en grupo","Explorador veloz","Resiste el daño directo","Nadador ágil","Caparazón reforzado","Ala rápida","Blindaje de acero","Acelera a intervalos","Cura a sus aliados","Velocidad extrema","Blindaje volcánico","Regenera al grupo","Jefe de las pinzas","Jefa sanadora","Jefe de gran resistencia","Jefe de las profundidades"][model],1086,383,26)
			text("Daño al pasar   "+str(10 if model>=12 else 1+model/6),1086,470,26)
		else:
			text(SPEC[model],1086,374,27)
			text("%d de daño   /   %.2f s"%[DMG[model],RATE[model]],1086,445,25)
			text("$ "+str(COST[model]),1086,533,36,YELLOW)
		button(100,668,189,76,"‹  Anterior","left",CREAM)
		button(315,668,280,76,"Detener giro" if spin else "Girar","rotate",YELLOW)
		button(620,668,185,76,"Siguiente  ›","right",CREAM)
		text("Arrastra para girar",1086,704,26,CREAM,6)
	elif screen in ["book","maps","help"]:
		button(32,22,157,60,"‹  Inicio","home",CREAM)
		if screen=="maps":
			text("ELIGE TU ISLA",720,51,43,CREAM,12)
			button(1157,22,246,60,"Más islas   "+str(page+1)+"/4","page")
			for i in 6:
				var j=page*6+i
				var x=260+i%3*460
				var y=223+i/3*245
				var locked=j>unlocked_island()
				if not locked:buttons.append([Rect2(x-128,y-125,256,223),"m"+str(j)])
				if island==j:draw_rect(Rect2(x-128,y-125,256,223),Color(YELLOW),false,7)
				if locked:
					draw_rect(Rect2(x-126,y-123,252,185),Color("101a3188"))
					draw_circle(Vector2(x,y-38),25,Color("ffc337"))
					draw_arc(Vector2(x,y-42),8,PI,TAU,16,Color(BLUE),4)
					draw_rect(Rect2(x-10,y-40,20,16),Color(BLUE))
				box(x-155,y+67,310,42,BLUE)
				text("%02d   %s"%[j+1,ISLES[j]]+ ("  · CERRADA" if locked else "  "+["","★","★★","★★★"][progress.get_value("medallas",str(j),0)]),x,y+87,21,YELLOW if island==j else CREAM)
			for i in 3:button(75+i*259,615,237,62,["Brisa · 10","Marea · 15","Ciclón · 20"][i],"d"+str(i),YELLOW if difficulty==i else CREAM)
			button(77,709,750,63,"Supervivencia infinita    "+("Sí" if endless else "No"),"inf",GREEN if endless else CREAM)
			button(890,621,465,143,"Zarpar   ›","start",GREEN,40)
		elif screen=="book":
			button(370,22,305,60,"Tripulación","crew",YELLOW if tab==0 else CREAM)
			button(694,22,305,60,"Invasores","enemy",YELLOW if tab==1 else CREAM)
			button(1174,22,235,60,"Página "+str(page+1)+"/3   ›","page")
			for i in 8:
				var j=page*8+i
				if j>= (NAMES.size() if tab==0 else FOES.size()):continue
				var x=210+340*(i%4)
				var y=304+270*(i/4)
				buttons.append([Rect2(x-162,y-171,324,268),"v"+str(j)])
				box(x-161,y+12,322,90,BLUE)
				text(FOES[j] if tab else NAMES[j]+"   $"+str(COST[j]),x,y+38,25,YELLOW)
				text(["Explorador","Vuela rápido","Coraza","Nadador","Gran resistencia","Muy veloz","Blindado","Aceleración","Cura al grupo","Velocidad extrema","Coraza pesada","Canto curativo","Jefe · tenacidad","Jefa · curación","Jefe · coloso","Jefe · embestida"][j] if tab else SPEC[j],x,y+76,19)
			text("Toca una figura para verla en 3D y girarla",720,744,23,CREAM,7)
		else:
			box(167,112,1106,620,BLUE,42)
			text("GUÍA DE CUBIERTA",720,177,44,YELLOW)
			for i in 7:
				text(["Defiende la isla izquierda. El rival recibe la misma oleada.","Toca una ficha y luego el terreno, o arrástrala fuera del camino.","Usa las flechas de la tienda para ver las 16 unidades.","Toca un aliado para mejorar, vender o cambiar su prioridad.","Nova arrasa la isla y daña un 38 % a los jefes.","Hielo detiene al rival invasor. Furia duplica tu cadencia.","Gana quien conserve más vidas. Desempata abatir antes."][i],720,263+63*i,25)
	else:
		hud()
		if screen in ["pause","end"]:
			buttons.clear()
			draw_rect(Rect2(0,0,1440,810),Color("0d143299"))
			box(322,150,796,508,BLUE,40)
			text("Pausa" if screen=="pause" else ("¡Isla superada!" if level_cleared and title=="¡Victoria!" else title),720,230,60,YELLOW)
			text(ISLES[island]+"   /   Oleada "+str(wave),720,309,28)
			for i in 2:
				var b=sides[i]
				text(("Tú" if i==0 else "Bot")+"     %d vidas    ·    %d bajas    ·    %d puntos"%[b.hp,b.kills,b.points],720,379+i*54,25)
			if screen=="end" and level_cleared and title=="¡Victoria!":
				button(242,518,200,75,"Islas","maps",CREAM)
				button(459,518,200,75,"Repetir","start",YELLOW)
				button(676,518,240,75,"Infinito  ∞","endless_continue",GREEN)
				button(933,518,265,75,"Siguiente isla  ›","next",YELLOW)
			else:
				button(367,518,210,75,"Islas","maps",CREAM)
				button(602,518,231,75,"Reiniciar","start",YELLOW)
				button(857,518,215,75,"Continuar" if screen=="pause" else "Reintentar","resume" if screen=="pause" else "start",GREEN)
func hud():
	draw_rect(Rect2(712,0,16,810),Color(BLUE))
	for j in 2:
		var b=sides[j]
		var x=j*720
		box(x+9,8,701,73,BLUE)
		text("TÚ" if j==0 else "BOT",x+63,44,28,GREEN if j==0 else "ff8991")
		text("♥ "+str(b.hp),x+174,44,26,"ff8491")
		text("$ "+str(b.cash),x+309,44,26,YELLOW)
		text("Bajas "+str(b.kills),x+471,44,21)
		text("%02d / %s"%[wave,"∞" if endless else str(cap)],x+615,44,23)
		for e in b.e:
			if e.hp>=e.maxhp and e.i<12:continue
			var pos=e.v+Vector2(x,-53 if e.i>=12 else -30)
			var w=68 if e.i>=12 else 33
			box(pos.x-w/2-2,pos.y,w+4,9,BLUE,4)
			box(pos.x-w/2,pos.y+2,maxf(1,w*e.hp/e.maxhp),5,RED if e.i>=12 else GREEN,2)
		for t in b.t:
			var l=t.l[0]+t.l[1]+t.l[2]
			if l>0:text(l,t.v.x+x+18,t.v.y+7,15,YELLOW,6)
	for f in fx:
		var u=f[3]/0.31
		var c=f[1]
		c.a=1-u
		draw_arc(f[0],f[2]*u+1,0,TAU,32,c,6)
		for i in 7:draw_circle(f[0]+Vector2.RIGHT.rotated(i*0.9)*f[2]*u,4*(1-u),c)
	for j in 2:
		for e in sides[j].e:
			if e.i>=12:
				box(156+j*720,84,407,36,BLUE)
				text(FOES[e.i]+"   "+str(ceili(100*e.hp/e.maxhp))+" %",360+j*720,101,19,YELLOW)
				break
	if pick>=0 and pointer.x<700 and pointer.y<646:
		draw_circle(pointer,141+(pick%4)*9,Color("31ffde42") if legal(sides[0],pointer) else Color("ff496065"))
		draw_circle(pointer,23,Color(COL[pick]))
	if not chosen.is_empty():
		draw_circle(chosen.v,reach(chosen),Color("ffffff22"))
		draw_arc(chosen.v,reach(chosen),0,TAU,80,Color(CREAM),2)
	box(8,651,1424,154,BLUE)
	if chosen.is_empty():
		button(22,672,55,108,"‹","prev",CREAM,38)
		for j in 4:
			var i=shop*4+j
			if i>=NAMES.size():continue
			var x=90+139*j
			button(x,671,128,108,"","u"+str(i),COL[i])
			text(NAMES[i],x+64,701,21,CREAM,6)
			text("$"+str(COST[i]),x+64,745,23,YELLOW if sides[0].cash>=COST[i] else "ff8b89",7)
		button(648,672,55,108,"›","more",CREAM,38)
	else:
		text(NAMES[chosen.i]+"  ·  "+SPEC[chosen.i],238,677,18)
		for i in 3:
			var lvl=chosen.l[i]
			var ux=20+i*151
			button(ux,705,140,75,"","b"+str(i),YELLOW,17)
			draw_icon(3+i,Vector2(ux+27,742),12,Color(BLUE))
			text(["Poder ","Ritmo ","Radio "][i]+str(lvl),ux+88,730,16,BLUE)
			text("MAX" if lvl==4 else "$"+str(price(chosen,i)),ux+88,763,15,BLUE)
		button(478,667,135,49,"Primero" if chosen.focus==0 else "Fuerte","focus",CREAM,18)
		button(478,732,135,51,"+$"+str(int(chosen.spent*0.7)),"sell",RED,18)
		button(629,667,72,115,"×","close",CREAM,34)
	for i in 3:
		var x=736+i*119
		button(x,672,106,108,"","p"+str(i),["e83e54","238ada","903fcb"][i] if cd[i]<=0 else "405777")
		draw_icon(i,Vector2(x+53,695),12,Color("fff8df") if cd[i]<=0 else Color("9daac0"))
		text(["NOVA","HIELO","FURIA"][i],x+53,727,18)
		text("Listo" if cd[i]<=0 else str(ceili(cd[i]))+" s",x+53,758,17)
	button(1100,671,103,108,"×"+str(fast),"speed",CREAM,29)
	button(1220,670,187,110,"Oleada ›" if phase=="prep" else "Pausa","go",GREEN,25)
	button(1085,603,322,42,"AUTO  ·  "+("ACTIVADO" if auto_waves else "DESACTIVADO"),"auto",GREEN if auto_waves else CREAM,18)
	if ttl>0 or pick>=0 or phase=="prep" or frenzy>0 or freeze>0:
		var msg=ISLES[island]+"   ·   Prepara tus defensas"
		if (wave+1)%5==0:msg="Jefe próximo  ·  "+FOES[12+(island+(wave+1)/5-1)%4]
		if frenzy>0:msg="¡Furia!"
		if freeze>0:msg="¡Congelados!"
		if pick>=0:msg=NAMES[pick]+"   ·   "+SPEC[pick]
		if ttl>0:msg=note
		box(147,603,428,42,BLUE)
		text(msg,361,624,19)
func action(id):
	ping(0)
	match id:
		"home","book","maps","help":
			page=island/6 if id=="maps" else 0
			tab=0
			menu(id)
		"back":menu("book")
		"left":inspect_model(model-1)
		"right":inspect_model(model+1)
		"rotate":spin=not spin
		"crew","enemy":
			tab=int(id=="enemy")
			page=0
			menu("book")
		"page":
			page=posmod(page+1,4 if screen=="maps" else 3)
			menu(screen)
		"audio":
			sound=not sound
			progress.set_value("op","audio",sound)
			if not active_test:progress.save("user://mar.cfg")
		"inf":endless=not endless
		"start":start()
		"next":
			if island<23:
			island=mini(island+1,unlocked_island())
				start()
			else:menu("maps")
		"endless_continue":
			endless=true
			level_cleared=false
			phase="prep"
			auto_timer=0.0
			screen="play"
			note="Supervivencia infinita · la marea se intensifica"
			ttl=2.4
		"resume":screen="play"
		"speed":fast=3 if fast==1 else 1
		"auto":
			auto_waves=not auto_waves
			auto_timer=0.0
			note="Avance automático activado" if auto_waves else "Avance automático desactivado"
			ttl=1.5
		"go":
			if phase=="prep":begin()
			else:screen="pause"
		"prev","more":
			shop=posmod(shop+(1 if id=="more" else -1),5)
			pick=-1
		"focus":chosen.focus=1-chosen.focus
		"sell":
			sides[0].cash+=int(chosen.spent*0.7)
			sides[0].t.erase(chosen)
			chosen.n.queue_free()
			chosen={}
		"close":chosen={}
		_:
			var i=int(id.substr(1))
			match id[0]:
				"v":inspect_model(i)
				"m":
					if i<=unlocked_island():island=i
				"d":difficulty=i
				"p":power(i)
				"u":
					pick=i if pick!=i else -1
					drag=pick>=0
				"b":
					if not upgrade(sides[0],chosen,i):
						note="Nivel máximo o faltan doblones"
						ttl=1
	buttons.clear()
func field(v):
	if v.x>=711 or v.y<85 or v.y>=650:return
	var b=sides[0]
	if pick>=0:
		if place(b,pick,v):
			ping(5)
			pick=-1
			ttl=0
		else:
			note="Faltan doblones" if b.cash<COST[pick] else "Busca un hueco libre"
			ttl=1
		return
	chosen={}
	for t in b.t:
		if v.distance_to(t.v-Vector2(0,14))<35:
			chosen=t
			break
func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE:
			if screen=="play":
				if pick>=0 or not chosen.is_empty():
					pick=-1
					chosen={}
				else:screen="pause"
			elif screen=="pause":screen="play"
			elif screen=="inspect":menu("book")
			else:menu("home")
		elif screen=="play" and e.keycode==KEY_SPACE:action("go")
	if e is InputEventMouseMotion:
		pointer=e.position
		if screen=="inspect" and e.button_mask&1:
			spin=false
			yaw+=e.relative.x*0.013
	if e is InputEventMouseButton and e.button_index==1:
		pointer=e.position
		if not e.pressed:
			if drag and screen=="play":field(pointer)
			drag=false
			return
		for b in buttons:
			if b[0].has_point(pointer):
				action(b[1])
				return
		if screen=="play":field(pointer)











