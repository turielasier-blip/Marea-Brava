extends RefCounted
# Ensamblar piezas en una sola superficie por figura.
var verts=PackedVector3Array()
var norms=PackedVector3Array()
var colors=PackedColorArray()
var indices=PackedInt32Array()
var shapes={}
var library={}
var ink="232039"
var gold="ffc337"
var milk="fff4cc"
var mat=StandardMaterial3D.new()
func _init():
	mat.vertex_color_use_as_albedo=true
	mat.roughness=0.76
	for k in range(5):
		var m
		if k==0:
			m=SphereMesh.new()
			m.radius=0.5
			m.height=1
			m.radial_segments=12
			m.rings=7
		elif k==1:
			m=BoxMesh.new()
		else:
			m=CylinderMesh.new()
			m.radial_segments=12 if k==2 else 7
			m.height=1
			m.bottom_radius=0.5
			m.top_radius=[0,0,0.5,0,0.31][k]
		shapes[k]=m.get_mesh_arrays()
func p(c,x,y,z,w,h,d,k=0,rz=0.0,ry=0.0,rx=0.0):
	var a=shapes[k]
	var b=Basis.from_euler(Vector3(rx,ry,rz))*Basis.from_scale(Vector3(w,h,d))
	var nb=b.inverse().transposed()
	var pos=Vector3(x,y,z)
	var base=verts.size()
	var col=Color(c)
	for i in a[0].size():
		verts.append(pos+b*a[0][i])
		norms.append((nb*a[1][i]).normalized())
		colors.append(col)
	for i in a[12]: indices.append(base+i)
func bake(key):
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[0]=verts
	a[1]=norms
	a[3]=colors
	a[12]=indices
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	mesh.surface_set_material(0,mat)
	library[key]=mesh
	verts=PackedVector3Array()
	norms=PackedVector3Array()
	colors=PackedColorArray()
	indices=PackedInt32Array()
func item(key,parent,pos,s=1.0,rot=0.0):
	var n=MeshInstance3D.new()
	n.mesh=library[key]
	n.position=pos
	n.scale=Vector3.ONE*s
	n.rotation.y=rot
	parent.add_child(n)
	return n
func shot_model(i):
	var key=200+i
	if library.has(key):return key
	var c=Color(["ffcf55","9f79ff","ff9e38","63eaff","7be85a","5effe7","bceeff","a8e64f","ff557b","4ccfff","ffc944","db79ff","ff5229","42efb1","fff1a1","758cff"][i])
	var dark=c.darkened(0.48)
	var light=c.lightened(0.45)
	# Each guild weapon has its own sculpted, readable projectile silhouette.
	match i:
		0: # Corsair: three-finned steel dart
			p("d8e6e9",0,0,0,7,7,25,4,0,0,PI/2);p(c,0,0,13,4,4,9,3,0,0,PI/2)
			for j in range(3):var a=j*TAU/3;p(c,7*cos(a),7*sin(a),-5,8,2,9,1,a)
			p("fff3bd",0,0,17,2,2,4,3)
		1: # Astral lens and orbital runes
			p(c,0,0,0,18,18,18);p(light,0,0,0,10,10,10);ring(0,0,0,15,light,12)
			for j in 6:var a=j*TAU/6;p("fff0a1",17*cos(a),17*sin(a),0,3,3,4,3)
		2: # Engineer: segmented shell with stabilizers
			p("35374a",0,0,0,16,16,17);p(c,0,0,1,13,13,14,4);p("ffd16c",0,0,10,7,7,7,3)
			for j in [-1,1]:p(light,j*11,0,-2,7,3,12,1,0,j*0.35);p(dark,j*9,0,-7,4,4,4,3)
		3: # Mantarraya: layered frost crystal
			p("b8faff",0,0,0,12,23,12,3,0,0,0.22);p(c,0,0,0,8,17,8,3,0,0,-0.18)
			for j in [-1,1]:p(light,j*7,0,-1,4,12,5,3,0,0,j*0.55)
		4: # Reef poison: thorned seed pod
			p("457c37",0,0,0,13,12,19);p(c,0,0,3,9,9,13);gem(0,0,13,"baff68",4)
			for j in [-1,1]:p(dark,j*8,0,-3,5,4,10,4,0,j*0.6);p(light,j*5,4,1,2,3,7,3,0,0,0.4)
		5: # Electric bee: branching lightning bolt
			for j in range(5):p(c,(j%2)*7-3,0,8-j*4,5,5,8,3,0,0,0.32)
			for j in [-1,1]:p(light,j*7,0,1,4,4,9,3,0,0,j*0.55);gem(0,0,13,"ffffff",3)
		6: # Polar hare: faceted ice star
			p("d9ffff",0,0,0,10,20,10,3);p(c,0,0,0,7,13,7,3,0,0,0.35)
			for j in range(4):var a=j*PI/2;p(light,11*cos(a),11*sin(a),0,4,4,5,3)
		7: # Forest: spinning leaf with barbs
			p("376d33",0,0,0,16,8,20,0,0,0,0.4);p(c,0,0,1,12,5,16,0,0,0,0.4);p(light,0,0,0,2,7,14,1,0,0,0.4)
			for j in [-1,1]:p("c8f46e",j*7,0,-4,4,3,8,3,0,0,j*0.7)
		8: # Lynx: crescent blade
			p("a82755",0,0,0,5,18,19,3,0,0,0.3);p(c,0,0,4,3,14,14,3,0,0,0.3)
			for j in [-1,1]:p(light,j*7,0,2,5,15,4,4,0,0,j*0.5)
		9: # Captain: miniature breaking wave
			p("1779b8",0,0,0,18,12,19);p(c,0,4,4,16,7,13);p("efffff",0,8,7,12,3,7,4)
			for j in [-1,1]:p(light,j*8,-2,-4,4,4,10,3)
		10: # Apiary: polished honey token
			p("8a4826",0,0,0,15,15,7,2);p(c,0,0,4,12,12,3,2);p(light,0,0,6,6,6,2,2)
			for j in range(6):var a=j*TAU/6;p(dark,9*cos(a),9*sin(a),0,2,2,8,3)
		11: # Bat: resonant violet sonic ring
			for j in range(3):ring(0,0,-j*4,13-j*3,[c,light,"ffffff"][j],14)
			p("492d82",0,0,-5,5,5,12,3);gem(0,0,4,c,4)
		12: # Dragon: layered fireball with ember crown
			p("c7271e",0,0,0,18,18,18);p(c,0,0,2,14,14,14);p("fff28a",0,0,7,8,8,8)
			for j in range(7):var a=j*TAU/7;p(light,12*cos(a),12*sin(a),-2,5,8,5,3,0,0,a)
		13: # Jade guardian: living support sigil
			p("21765d",0,0,0,12,12,8,2);ring(0,0,0,16,c,12);gem(0,0,2,"efffbd",5)
			for j in range(4):var a=j*PI/2;p(light,18*cos(a),18*sin(a),0,4,7,4,3)
		14: # Solar bird: radiant spear and halo
			p("b76a22",0,0,0,7,7,28,4,0,0,PI/2);p(c,0,0,0,5,5,23,3,0,0,PI/2)
			for j in range(8):var a=j*TAU/8;p(light,11*cos(a),11*sin(a),0,3,3,8,3,0,0,a)
		15: # Storm owl: spinning thunder prism
			p("45318e",0,0,0,14,14,17,3);p(c,0,0,1,8,8,20,3,0,0,0.4)
			for j in range(5):var a=j*TAU/5;p(light,12*cos(a),12*sin(a),-2,4,6,12,3,0,0,a)
		16:
			p("484654",0,0,0,22,18,24,1);p(c,0,0,3,17,14,19,4);p("ffd67b",0,0,14,12,12,12,3)
			for j in [-1,1]:p(dark,j*13,0,-8,8,5,16,1,0,j*0.4)
	bake(key)
	return key
func add_evolution(parent,tower,branch,level,color):
	var key=1000+tower*100+branch*10+level
	if not library.has(key):
		var c=Color(color);var hi=c.lightened(0.55);var dark=c.darkened(0.4)
		match branch:
			0:
				p(dark,20+level*2,39+level*3,0,10+level*3,12+level*4,11+level*3,4)
				p(c,20+level*2,49+level*3,5,7+level*2,7+level*3,8+level*2,3)
				for j in level:p(hi,16+j*4,57+level*3,9,3,8,3,3)
			1:
				for j in [-1,1]:
					p(dark,j*(22+level*3),31,0,7+level*2,16+level*4,8+level*2,4,-j*0.35)
					p(hi,j*(24+level*3),39,6,5+level,10+level*3,5,3,-j*0.35)
			2:
				ring(0,49+level*4,0,20+level*4,c,12+level*2)
				for j in range(4+level):
					var a=j*TAU/(4+level)
					p(hi,(20+level*4)*cos(a),49+level*4,(20+level*4)*sin(a),4+level,7+level*2,4+level,3)
		bake(key)
	item(key,parent,Vector3.ZERO,1.0)
func figure(i,c,enemy=false):
	var key=i+100 if enemy else i
	if library.has(key):return key
	var dark=Color(c).darkened(0.46)
	var fur=[ "fa773d","ffdeac","9667ce","6ad7e6","ffcb44","f890aa","f5f6ff","9ac551","b6724f","64a9ea","e59e47","c8a9ff","da5941","4cd4aa","f4bf81","91adcc"][i%16]
	var a=ink
	if enemy:
		p(dark,0,10,-3,30,17,30)
		p(c,0,17,0,32,25,29)
		for j in [-1,1]:
			for l in range(2+i%3):
				p(dark,j*14,6,9-l*7,9,10,6,0,j*0.45)
			if i%4==0:
				p(c,j*19,14,9,10,14,9,0,-j*0.5)
				p(milk,j*21,20,10,5,8,6,3,-j*0.4)
			elif i%4==1:
				p("affcff",j*16,20,-7,16,5,28,0,0,-j*0.65)
				p(gold,j*9,29,0,3,14,3,2,-j*0.4)
			elif i%4==2:
				p(a,j*13,23,0,9,19,12,4,-j*0.42)
			else:
				p(c,j*15,18,0,12,22,14,3,-j*1.1)
		if i>=4:
			p(a,0,24,-4,30,13,25)
			for l in range(3+i%5):
				var t=l*TAU/(3+i%5)
				p(gold if i>=12 else c,11*cos(t),32,-4+10*sin(t),7,8+i%6,7,3)
		if i==12:
			p(gold,0,33,-4,23,6,23,2)
			p(c,0,39,-4,11,15,11,4)
			for j in [-1,1]:p(milk,j*15,32,-3,9,22,9,3,-j*0.52)
		p(a,0,20,10,26,13,12)
		for j in [-1,1]:
			p("ffdc52",j*5,23,15,7,4,4,0,j*0.38)
			p(milk,j*5,14,14,4,6,4,3,PI)
	else:
		p(a,0,2,0,42,5,42,2)
		p(c,0,5,0,39,4,39,2)
		p(dark,0,14,0,24,21,21)
		p(c,0,19,0,28,6,26,2)
		p(gold,0,18,12,7,7,4,4)
		p(fur,0,30,0,33,27,29)
		p(milk,0,28,11,23,15,10)
		p(a,0,30,16,6,4,4)
		for j in [-1,1]:
			p(a,j*8,9,8,11,8,13)
			p(c,j*14,17,7,10,11,13)
			p(fur,j*14,18,13,8,8,9)
			var h=[16,10,29,13][i%4]
			var k=[3,0,0,4][i%4]
			p(fur,j*12,41,0,13,h,10,k,-j*0.3)
			p("f58f83",j*12,41,4,7,h*0.7,5,k,-j*0.3)
			p(a,j*7,34,12,6,9,6)
			p("ffffff",j*7-1,36,14,2.6,3,2.6)
			p("f57c67",j*11,29,11,5,2,3)
		p(c,0,40,-2,31,9,27)
		match i%8:
			0,5:
				p(dark,0,42,-2,31,3,24,2)
				p(c,0,47,0,26,12,24,4)
				p(gold,0,50,0,27,3,25,2)
			1,6:
				p(c,0,53,-3,27,29,26,3,0.24)
				p(gold,-4,67,-3,7,7,7)
			2,7:
				for j in [-1,1]:
					p(a,7*j,42,9,14,13,10)
					p("65edff",7*j,43,11,10,10,9)
			3,4:
				for j in [-1,0,1]:
					p(c,j*8,47,0,9,19,9,3,-j*0.4)
					p(gold,j*11,55,0,5,5,5)
		# Instrumentos del gremio
		match i/4:
			0:
				p(a,14,22,21,10,10,23,2,0,0,PI/2)
				p(gold,14,22,31,12,12,5,2,0,0,PI/2)
				p(c,14,22,34,7,7,4)
			1:
				p("824339",17,23,16,4,39,4,2)
				p(gold,17,38,16,15,5,15,2)
				p(c,17,47,16,14,19,14,4)
			2:
				for j in [-1,1]:
					p(gold,j*17,20,20,18,5,6,1,j*0.8)
					p(a,j*17,20,21,7,7,7)
			3:
				p(a,0,19,21,32,13,12,1)
				for j in range(5):p(c,j*6-12,22,24,4,9+j%3*3,7,2)
	if enemy:
		monster(i,c)
	else:
		crew(i,c,fur)
	bake(key)
	return key
func scenery():
	p("854928",0,25,0,10,53,10,4,-0.13)
	for j in 9:
		var t=j*2.4
		p(["288958","5abc49","b5de42"][j%3],15*sin(t),47+j%3*4,15*cos(t),16,9,47,0,0,t,0.27)
	for j in 3:p("99502e",j*7-4,44,6,9,10,9)
	for j in 6:
		p("b46a36",j*1.1,5+j*7,0,11,2,11,2,-0.13)
		p("6aa938",sin(j)*9,5,cos(j)*9,8,19,7,0,sin(j))
	bake("palma")
	for j in 3:
		p(["1e665c","2b9865","74c459"][j],0,18+j*16,0,48-j*9,43,48-j*9,3)
		p("f6ffff",0,28+j*16,0,28-j*5,25,28-j*5,3)
	for j in 12:
		p(milk,14*sin(j*2.4),14+j%3*9,14*cos(j*2.4),8,5,8)
		p("1d765d",16*sin(j*2.4),11+j%3*9,16*cos(j*2.4),12,10,12,3)
	bake("pino")
	for j in [-1,0,1]:
		p("644474",j*14,10,0,23,22,25,4)
		p(["ff79bc","8f65ff","46eefc"][j+1],j*14,25,0,17,50-abs(j)*14,19,4,-j*0.25)
		p("fcdfff",j*17,54-abs(j)*9,0,11,11,12,3,-j*0.25)
	for j in 7:
		p("704597",sin(j)*19,6,cos(j)*16,14,12,11,4)
		p("ffcaff",sin(j)*19,14,cos(j)*16,6,15,7,3)
	bake("gema")
	for j in 4:
		p("c14a21",0,10+j*10,0,55-8*j,15,51-8*j,4)
	p("ffcc45",0,43,0,25,5,25,2)
	for j in 6:p("ff7824",12*sin(j),47+j%3*5,12*cos(j),8,16,8,3)
	for j in 8:
		p("57304a",24*sin(j*0.8),6,24*cos(j*0.8),19,15,16,4)
		p("ff9235",18*sin(j*0.8),14,18*cos(j*0.8),5,7,26,1,0,j*0.8,0.84)
	bake("lava")
	for j in range(5):p(["d13e41",milk][j%2],0,9+j*16,0,42-4*j,17,42-4*j,2)
	p(ink,0,81,0,39,5,39,2)
	p(gold,0,91,0,21,17,21,2)
	p("ed4347",0,108,0,39,20,39,3)
	for j in range(6):p(ink,12*sin(j*PI/3),91,12*cos(j*PI/3),3,18,3,2)
	for j in 10:
		p(ink,18*sin(j*TAU/10),85,18*cos(j*TAU/10),2,11,2,2)
		p(gold,18*sin(j*TAU/10),91,18*cos(j*TAU/10),3,3,3)
	p(ink,0,13,20,13,26,5,1)
	p(gold,0,14,22,10,20,4,1)
	for j in 3:gem(0,35+j*15,18-j*2,"349bb7",4)
	bake("faro")
	for j in [-1,1]:
		p("ab4b30",j*16,17,0,7,35,7,2)
		p(milk,j*16,34,0,9,6,9,2)
	p("824329",0,20,0,49,26,29,1)
	p("ca742a",0,33,0,49,22,29)
	for j in [-1,1]:p(gold,j*14,24,0,5,34,31,1)
	p(gold,0,24,16,9,10,4,1)
	for j in [-1,1]:
		for l in range(5):p(ink,j*14,9+l*6,16,2,2,2)
		for l in 3:p(gold,j*21,2+l*3,19,10,3,10,2)
	p(ink,0,24,18,3,6,3,1)
	bake("cofre")
	for j in 6:
		p(["387a40","77b53a","acd938"][j%3],sin(j)*9,7,cos(j)*9,11,21,10,0,sin(j),j)
		p(["fff5bc","ff8d32","ff5881"][j%3],sin(j)*11,14,cos(j)*11,7,6,7)
	bake("flor")
	for j in range(4):p(["e6375c","ec3e60","ff6681","ffb468"][j],0,6+j*8,0,36-j*7,10,36-j*7,4)
	ring(0,10,0,17,gold,9)
	p(ink,0,36,0,13,14,13,2)
	p("ef4266",0,46,0,16,7,16,3)
	bake("puerta")
	for j in range(3):p([ink,"28d4ca",milk][j],0,4+j*7,0,40-j*7,8,40-j*7,2)
	p(gold,0,29,0,23,24,23,4)
	ring(0,21,0,14,gold,9)
	gem(0,42,0,"32ffe1",7)
	bake("tesoro")
	p("403145",0,0,0,35,0.7,30,2)
	bake("sombra")
	for j in range(3):
		p(["ffe45e","ffffff","63fcff"][j],0,0,-j*6,10-j*3,10-j*3,12)
	bake("luz")
	p(milk,0,0,0,25,1,4,2)
	bake("ola")
# Orfebrería, emblemas, plumas y relicarios
func gem(x,y,z,c,r=5.0):
	p(ink,x,y,z,r*2.35,r*2.35,r*1.65)
	p(gold,x,y+0.6,z+0.5,r*2.13,r*2.13,r*1.6)
	p(c,x,y+1,z+1,r*1.73,r*1.73,r*1.6)
	p("ffffff",x-r*0.25,y+r*0.68,z+r*0.73,r*0.49,r*0.44,r*0.5)
func plume(x,y,z,t,c,s=1.0):
	p(Color(c).darkened(0.35),x,y,z,8*s,22*s,6*s,0,t)
	p(c,x,y+1,z+1,7*s,21*s,6*s,0,t)
	p(milk,x,y,z+4*s,1*s,17*s,1*s,2,t)
func ring(x,y,z,r,c,count=10):
	for j in count:
		var t=TAU*j/count
		p(c,x+r*sin(t),y,z+r*cos(t),3,3,3)
func crew(i,c,fur):
	var blue="18325b"
	var cyan="39ecff"
	var red="fa3859"
	var wood="843c27"
	for j in [-1,1]:
		p(blue,j*10,13,-10,11,16,10,4,-j*0.3)
		p(gold,j*10,18,-10,12,3,11,2)
		p(c,j*11,14,10,10,5,9,2,j*0.32)
		p(gold,j*10,10,11,4,3,5)
		p(milk,j*6,28,16,6,5,3)
		p(ink,j*2.1,27,17,4,1.1,1,1,j*0.21)
		for l in 3:
			p(wood,j*(9+l*1.6),28+l%2,14,1.1,1.1,1.1)
		for l in 3:p(gold,j*(6+l*4),5,17-l*3,2,2,2)
	p(blue,0,20,-13,23,20,10,1)
	p(c,0,23,-15,21,9,9,4)
	p(wood,0,17,-18,8,12,3,1)
	gem(0,18,-19,c,3)
	gem(0,18,14,c,3.8)
	ring(0,7,0,18,gold,12)
	match i:
		0: # Zorro corsario
			for j in [-1,1]:
				p(blue,j*9,45,2,20,12,22,0,j*0.5)
				p(gold,j*10,46,12,21,2.4,3,1,j*0.48)
				p(fur,j*19,18,-7,11,32,12,0,-j*0.65)
				p(milk,j*27,28,-7,9,13,10,3,-j*0.6)
			plume(-13,56,1,0.65,red)
			gem(0,46,10,red)
			for l in 3:p(gold,14,22,18+l*4,11,2,11,2,0,0,PI/2)
		1: # Astrónoma
			for l in 3:
				p(blue,-l*1.2,46+l*5,-3,25-l*5,2,25-l*5,2)
				gem(l*2,47+l*5,10-l*2,cyan,2.4)
			for l in 9:
				var t=l*TAU/9
				p(gold,-21+8*sin(t),31+8*cos(t),6,3,3,3)
			gem(-21,31,6,"ee45ff",4)
			plume(15,46,-7,-0.65,cyan)
		2: # Ingeniera
			for j in [-1,1]:
				p(wood,j*16,31,-1,9,17,17,2,0,0,PI/2)
				gem(j*18,33,2,red)
				p(blue,j*11,31,-15,12,27,11,2)
				p(gold,j*11,44,-15,14,4,14,2)
				p(ink,j*11,46,-15,9,1,9,2)
				p(milk,j*7-1,46,14,5,1.4,1.4,1,0.63)
			for l in 5:p(gold,0,39,-14+l*5,3,8,3,1)
		3: # Mantarraya
			for j in [-1,1]:
				for l in 4:plume(j*(15+l*2),38-l*4,-4,-j*(0.6+l*0.22),[milk,cyan,"259acd",blue][l],0.87)
			gem(0,43,10,blue)
			for l in 4:p("dbffff",-18,26+l*4,14,8-l,8-l,8-l)
		4: # Jardinera de arrecife
			for j in [-1,1]:
				for l in range(3):
					p(red,j*(17+3*l),32+4*l,-7,4,18,4,2,-j*0.33)
					p("fff4db",j*(20+3*l),41+4*l,-7,5,5,5)
			for l in 7:p("fff1a7",8+6*cos(l*0.9),44+6*sin(l*0.9),10,6,6,5)
			gem(8,44,10,red,4)
			ring(17,44,16,8,milk)
		5: # Abeja eléctrica
			for j in [-1,1]:
				plume(j*19,24,-11,-j*0.88,"d5ffff",1.3)
				plume(j*16,16,-14,-j*1.3,cyan,0.86)
				p(ink,j*7,48,1,3,20,3,2,-j*0.4)
				gem(j*11,58,1,gold,3.5)
			for l in 4:p(ink,0,40+l*3,-1,28-l*3,1.6,26-l*3,2)
			gem(17,48,20,cyan,5)
		6: # Liebre polar
			for j in [-1,1]:
				p(milk,j*14,49,-6,9,36,9,0,-j*0.3)
				p("ff9cb2",j*14,51,-3,4,25,5,0,-j*0.3)
				p(blue,j*16,33,0,10,16,16)
				gem(j*17,34,4,cyan)
				for l in 3:p(milk,j*(8+l*3),21,9,7,7,7)
			for l in 6:p(milk,17,48,17,3,26,3,1,l*PI/6)
			gem(17,48,20,cyan)
		7: # Guardabosque
			for l in range(7):plume(13*sin(l*0.9),44,10*cos(l*0.9),sin(l)*0.9,["4cb23f","b9e93e","107555"][l%3],0.9)
			for l in 5:p(red,17+5*sin(l*1.25),51,16+5*cos(l*1.25),6,7,6)
			gem(17,54,16,gold,3)
			p(wood,-19,23,5,10,20,12,4)
			ring(-19,32,5,6,gold)
		8: # Lince
			for j in [-1,1]:
				for l in 3:
					p(ink,j*14,28+l*4,5,8,2,7,3,j*1.25)
					p(milk,j*(16+l*4),25,21,3,18,3,3,-j*0.44)
				plume(j*12,43,-5,-j*0.75,ink)
			p(red,0,41,3,34,5,28,2)
			plume(-19,44,-7,1.26,red,1.3)
			gem(0,42,15,gold,3)
		9: # Capitán
			p(milk,0,45,-1,35,13,30,4)
			p(blue,0,41,4,34,4,31,2)
			gem(0,46,12,blue)
			for j in [-1,1]:
				p(gold,j*18,19,17,3,28,3,2)
				for l in [-1,1]:
					p(cyan,j*18+l*5,34,17,3,17,3,3,-l*0.32)
				p(milk,j*18,38,17,4,20,4,3)
		10: # Apicultora
			for l in 5:p("f49222",0,41+l*4,-2,32-l*5,7,31-l*5,0)
			for j in [-1,1]:
				p(wood,j*19,16,4,15,17,16,4)
				p(gold,j*19,25,4,15,5,16,2)
				ring(j*19,29,4,5,gold)
				gem(j*19,18,12,gold,3)
			gem(0,48,10,ink,4)
		11: # Murciélago
			for j in [-1,1]:
				for l in 4:
					p(blue,j*(15+4*l),27+l*3,-9,10,24-l*2,7,3,-j*0.77)
					p("fb6cfe",j*(15+4*l),27+l*3,-6,5,15-l,6,3,-j*0.77)
				gem(j*17,33,2,"fb6cfe")
				p(milk,j*4,25,16,3,6,3,3,PI)
		12: # Dragón
			for j in [-1,1]:
				for l in 4:plume(j*(17+l*2),27+l*3,-9,-j*0.42,[red,"fe7326",gold,milk][l],1.3-l*0.13)
				p(ink,j*12,48,0,8,25,9,3,-j*0.34)
			for l in 4:p(gold,0,49-l*5,-l*5,8,18,7,3)
			gem(0,42,10,red)
		13: # Guardiana de jade
			p("14755a",0,51,0,46,19,44,3)
			p(gold,0,42,0,47,2,45,2)
			ring(0,42,0,20,"8ffad3",17)
			for j in [-1,1]:
				for l in 4:p(gold,j*20,38-4*l,9,2,4,2,2)
				gem(j*20,24,9,c)
		14: # Ave solar
			for j in [-1,1]:
				for l in 5:plume(j*(14+l*3),39-l*4,-6,-j*(0.4+l*0.21),milk if l%2 else gold,1.2)
			for l in range(-3,4):p(gold,l*6,48-abs(l)*2,0,6,27,6,3,-l*0.39)
			p(gold,0,30,17,9,10,9,3,0,0,1.45)
			gem(0,48,8,red)
		15: # Búho del trueno
			for j in [-1,1]:
				p(blue,j*9,31,10,17,17,9)
				gem(j*8,33,14,cyan,6)
				plume(j*13,43,9,-j*0.93,milk,0.91)
				for l in 3:
					p(ink,j*(16+3*l),28,-6,6,21+l*5,6,2)
					p(cyan,j*(16+3*l),39+l*2,-6,7,5,7,2)
			p(gold,0,29,17,7,10,7,3,PI)
		16:
			p("424351",18,28,5,20,19,25,1,0,0,PI/2)
			p("d58a48",18,29,21,17,17,17,4)
			p("ffc94a",18,30,30,13,13,8,3)
			for j in [-1,1]:p("424351",j*19,14,2,9,23,10,4);p("ffd675",j*19,25,8,10,4,11,2)
			for j in 5:p("272b3b",18,21+j*4,32,2,2,2,2)
func monster(i,c):
	var bone="fff2bc"
	var red="fa2d4d"
	var ice="75efff"
	var purple="852eff"
	var steel="8098b7"
	for j in [-1,1]:
		p(ink,j*5,23,17,1.8,4,1.7)
		p("ffffff",j*5-1,24,17.4,1.3,1.4,1.4)
		for l in 3:
			p(Color(c).lightened(0.35),j*13,18+l*2,8-l*3,2,2,2)
		p(Color(c).darkened(0.28),j*6,10,12,8,7,8)
		p(bone,j*7,10,16,3,2,4,3,0,0,1.5)
	match i:
		0:
			for j in [-1,1]:
				p(c,j*21,18,14,9,10,9)
				p(ink,j*21,19,17,8,2,3,1,j*0.4)
				p(c,j*7,28,5,4,12,4,2,-j*0.36)
				gem(j*9,34,6,gold,3)
			for l in 3:p(bone,0,28,-l*4,7-l,1.4,2,1)
		1:
			for j in [-1,1]:
				plume(j*17,23,-7,-j*1.12,ice,0.82)
				gem(j*12,22,6,"ef3361",5)
			for l in 4:p(ink,0,17,-8-l*4,19-l*4,17-l*3,2,2,0,0,PI/2)
			p(bone,0,17,-27,6,13,6,3,0,0,-1.57)
		2:
			p(steel,0,27,-2,34,13,31)
			ring(0,27,-2,16,gold,13)
			for l in 6:p(red,0,35,-13+l*4,6,12,6,4)
			for j in [-1,1]:p(steel,j*13,18,10,5,17,5,1)
		3:
			for j in [-1,1]:
				for l in 3:plume(j*19,15+l*3,-l*5,-j*1.4,["197da9",ice,milk][l])
				p(c,j*6,20,-21,8,22,8,3,-j*0.73)
			p("1475a6",0,33,-5,7,20,19,3)
		4:
			p("d05725",0,28,-9,34,28,35)
			for l in 9:
				var t=l*0.83
				p(bone,(12-l)*sin(t),40-l*0.25,-9+(12-l)*cos(t),5,4,5)
			for j in [-1,1]:
				p(c,j*20,13,12,15,16,13)
				p(bone,j*23,22,15,7,14,7,3)
		5:
			for j in [-1,1]:
				p(ink,j*11,25,6,13,12,13)
				gem(j*11,27,9,red,4)
				plume(j*21,18,-2,-j*1.27,"cbfb54",1.3)
			for l in 4:p([ink,c][l%2],0,18,-10-l*5,21-l*4,21-l*4,7,2,0,0,PI/2)
		6:
			for l in 3:
				p(steel,0,24-l*2,1-l*9,38-l*4,14,13,4)
				p(ink,0,30-l*2,1-l*9,20-l*3,3,7,1)
				for j in [-1,1]:p(gold,j*14,26-l*2,1-l*9,4,4,4)
			gem(0,30,3,red)
		7:
			for j in [-1,1]:
				for l in 4:
					p(purple,j*(12+2*l),15,-8-l*6,8,10,23,0,0,-j*0.3)
					p(ice,j*(12+2*l),16,-13-l*6,4,10,13,0)
			gem(0,32,1,ice,6)
		8:
			p(milk,0,31,-4,30,13,29,4)
			p(red,0,38,-4,18,2,6,1)
			p(red,0,38,-4,6,2,18,1)
			for j in [-1,1]:
				p(steel,j*16,22,-9,9,22,9,2)
				p(ice,j*16,32,-9,7,7,7)
		9:
			for j in [-1,1]:
				for l in 3:plume(j*(13+l*3),28-l*4,-11,-j*0.76,["ff3059",gold,bone][l],0.85)
			for l in 4:p(milk,0,31-l*2,-l*5,6,4,6)
			gem(0,32,6,red)
		10:
			for j in [-1,0,1]:
				for l in 3:
					p("312b43",j*11,25,-l*9,14,14+l*5,15,4,-j*0.3)
					p("ff672a",j*11,32+l*2,-l*9,8,5,8,4)
			for j in [-1,1]:gem(j*16,18,4,red,5)
		11:
			for j in [-1,1]:
				for l in 4:plume(j*(9+l*4),30-l*3,-9,-j*(0.2+l*0.38),[ice,milk,c,purple][l])
			ring(0,35,0,13,gold,13)
			gem(0,33,1,"ee65cc",7)
		12:
			for j in [-1,1]:
				p(ink,j*21,17,11,21,19,19)
				p(red,j*22,19,12,20,17,19)
				for l in [-1,1]:p(gold,j*22+l*5,23,21,8,19,8,3,l*0.25,0,0.85)
				gem(j*22,27,12,red,5)
				plume(j*15,38,-5,-j*0.6,red,1.2)
			ring(0,38,-4,12,gold)
			gem(0,39,7,red,6)
		13:
			for j in [-1,1]:
				for l in 5:
					p(ice,j*(16+l*4),28-l*2,-8,9,34-l*3,9,4,-j*0.6)
					p(milk,j*(24+l*3),43-3*l,-8,6,10,6,3,-j*0.6)
				gem(j*16,23,6,"7462ef",5)
			for l in 12:p(milk,15*cos(l*PI/6),51,15*sin(l*PI/6),6,4,6)
		14:
			for j in [-1,1]:
				p("69433b",j*19,23,0,22,30,31,4,-j*0.4)
				for l in 3:p("ff872d",j*20,21+l*6,9,21,2,15,1,j*0.17)
				gem(j*21,35,0,red,6)
			for l in 5:p("423547",0,35,-l*6,20,17+l*4,15,4)
			p("ffc12c",0,51,-19,11,21,11,3)
		15:
			for j in [-1,1]:
				for l in 5:
					var z=15-l*8
					p(purple,j*22,13,z,30,10,9,0,j*(l-2)*0.38)
					p("f845bd",j*34,14+j*j*(l-2)*5,z,8,8,8)
					for h in 3:p(ice,j*(17+5*h),18+(l-2)*h*2,z,3,4,3)
			gem(0,39,0,"e944ff",11)
			p(ink,0,47,5,4,8,10)



