extends SceneTree
var g
func _initialize():
	call_deferred("test")
func shot(id):
	g.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	print(id," ",pic.get_size()," ",pic.save_png(ProjectSettings.globalize_path("res://../"+id+".png")))
func test():
	g=load("res://Islas.tscn").instantiate()
	root.add_child(g)
	g.active_test=true
	g.sound=false
	g.rng.seed=123456
	g.set_process(false)
	await shot("Portada")
	g.action("book")
	await shot("Tripulacion")
	for k in range(16):
		g.inspect_model(k)
		g.exhibit.rotation.y=-0.26
		if k in [0,5,14]:await shot("Aliado"+str(k))
	g.action("back")
	g.action("enemy")
	g.action("page")
	await shot("Invasores")
	for k in range(16):
		g.inspect_model(k)
		g.exhibit.rotation.y=0.32
		if k in [12,13,15]:await shot("Enemigo"+str(k))
	g.action("back")
	g.action("maps")
	await shot("Islas")
	for j in 12:
		g.island=j
		g.difficulty=j%3
		g.action("start")
		var b=g.sides[0]
		for i in 16:
			for q in 100:
				var v=Vector2(70+q%10*62,134+q/10*51)
				if g.legal(b,v) and v.distance_to(g.route.get_closest_point(v))<99:
					if g.place(b,(i+j*3)%16,v):break
		g.action("go")
		for t in 450:
			g.step(1.0/60)
			if t==0:
				assert(b.e[0].i==g.sides[1].e[0].i and b.e[0].d==g.sides[1].e[0].d)
			if t%60==0:await process_frame
		print("Isla ",j," defensas ",b.t.size()," bot ",g.sides[1].t.size()," bajas ",b.kills)
		if j<4:await shot("Isla"+str(j))
		g.power(1)
		g.power(2)
		g.power(0)
		for t in 2000:
			g.step(1.0/60)
			if g.phase=="prep":break
		assert(g.phase=="prep")
		await process_frame
	g.island=0
	g.difficulty=1
	g.start()
	await shot("Preparar")
	click(Vector2(155,700))
	click(Vector2(136,220))
	assert(g.sides[0].t.size()==1)
	g.field(Vector2(136,220))
	g.action("b0")
	g.action("b1")
	g.action("b2")
	g.action("focus")
	await shot("Mejoras")
	assert(g.chosen.l==[1,1,1] and g.chosen.focus==1)
	g.action("sell")
	assert(g.sides[0].t.is_empty())
	for difficulty in 3:
		g.island=difficulty
		g.difficulty=difficulty
		g.start()
		var b=g.sides[0]
		var bot=g.sides[1]
		while g.screen=="play":
			for q in 9:g.ai(b)
			g.action("go")
			g.action("go")
			assert(g.screen=="pause")
			g.action("resume")
			var seen=false
			for i in 7000:
				if g.remaining==0 and g.wave==5 and i>=710 and not seen:
					seen=true
					await shot("Jefe"+str(difficulty))
				g.step(1.0/60)
				if i%240==0:await process_frame
				if g.phase=="prep" or g.screen=="end":break
			assert(g.phase=="prep" or g.screen=="end")
			print("ronda ",g.wave," vidas ",b.hp,"/",bot.hp," bajas ",b.kills,"/",bot.kills)
			await process_frame
		await shot("Final"+str(difficulty))
	print("FIN")
	quit()


func click(v):
	var e=InputEventMouseButton.new()
	e.button_index=1
	e.pressed=true
	e.position=v
	g._input(e)
	e.pressed=false
	g._input(e)

