extends RefCounted
## Original after-hours set dressing. Procedural props have no collision or
## interaction and never replace evidence, routes or elevator opening geometry.
static func material(color: String,emission: float=0.0) -> StandardMaterial3D:
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=0.82
	if emission>0.0:
		mat.emission_enabled=true
		mat.emission=Color(color)
		mat.emission_energy_multiplier=emission
	return mat
static func box(parent: Node,name: String,pos: Vector3,dimensions: Vector3,mat: Material) -> MeshInstance3D:
	var node=MeshInstance3D.new()
	node.name=name
	var mesh=BoxMesh.new()
	mesh.size=dimensions
	node.mesh=mesh
	node.material_override=mat
	node.position=pos
	parent.add_child(node)
	return node
static func omni(parent: Node,name: String,pos: Vector3,color: String,energy: float,radius: float) -> OmniLight3D:
	var light=OmniLight3D.new()
	light.name=name
	light.position=pos
	light.light_color=Color(color)
	light.light_energy=energy
	light.omni_range=radius
	light.omni_attenuation=1.0
	light.light_specular=0.15
	light.shadow_enabled=false
	parent.add_child(light)
	return light
static func dress(floor_scene: Node3D,number: int) -> void:
	var night=Node3D.new()
	night.name="AfterHoursSet"
	floor_scene.add_child(night)
	var charcoal=material("252d36")
	var steel=material("536069")
	var wall=material("858071")
	var wood=material("675947")
	var warm=material("ffcc85",0.65)
	var off=material("252e35")
	for mesh in floor_scene.find_children("*","MeshInstance3D",true,false):
		var id=str(mesh.name)
		if id=="FloorSlab":mesh.material_override=material("363a3c")
		elif id.begins_with("Tile_"):mesh.material_override=material("59615f")
		elif id in ["WestWall","EastWall","BackWall","FrontLeft","FrontRight","LiftOpeningWallLeft","LiftOpeningWallRight"]:mesh.material_override=wall
		elif id=="Ceiling":mesh.material_override=charcoal
		elif id.begins_with("ColorRail"):mesh.material_override=material("704636")
		elif id=="Cabinet":mesh.material_override=steel
		elif id=="Countertop":mesh.material_override=wood
		elif id.begins_with("WindowMullion") or id.begins_with("WindowSill"):mesh.material_override=charcoal
		elif id.begins_with("SkyWindow"):
			var pane=ShaderMaterial.new()
			pane.shader=load("res://shaders/night_window.gdshader")
			pane.set_shader_parameter("floor_index",float(number))
			mesh.material_override=pane
		elif id.begins_with("CeilingLight"):mesh.material_override=off
		elif id in ["CabinCeiling","CabinWallLeft","CabinWallRight","CabinBack"]:mesh.material_override=steel
	# Exactly two general ceiling pools, four local task lamps, one cabin lamp
	# and the player's spotlight: bounded light count for Compatibility mode.
	for index in [number%3,3+(number+1)%3]:
		var fixture=floor_scene.get_node_or_null("CeilingLight%d"%index)
		if fixture==null:continue
		fixture.material_override=warm
		var light=SpotLight3D.new()
		light.name="CeilingPool%d"%index
		light.position=fixture.position-Vector3(0,0.10,0)
		light.rotation_degrees.x=-90.0
		light.light_color=Color("ffd5a0")
		light.light_energy=1.35
		light.spot_angle=56.0
		light.spot_range=6.0
		light.spot_attenuation=0.8
		light.shadow_enabled=false
		night.add_child(light)
	for i in range(4):
		var desk=floor_scene.get_node("StationDesk%d"%i)
		var lamp=Node3D.new()
		lamp.name="TaskLamp%d"%i
		lamp.position=desk.position+desk.basis*Vector3(0.43,0,0.77)
		night.add_child(lamp)
		box(lamp,"Base",Vector3(0,0.995,0),Vector3(0.24,0.035,0.21),charcoal)
		box(lamp,"Stem",Vector3(0,1.24,0),Vector3(0.025,0.45,0.025),steel)
		box(lamp,"Shade",Vector3(0,1.49,-0.05),Vector3(0.33,0.09,0.28),charcoal)
		box(lamp,"Diffuser",Vector3(0,1.438,-0.05),Vector3(0.28,0.012,0.23),warm)
		omni(lamp,"TaskLight",Vector3(0,1.38,-0.05),"ffdcae" if i%2==0 else "b8d9dc",0.85,2.8)
	omni(night,"CabinLight",Vector3(5.5,2.65,12.7),"efcf9b",1.15,3.0)
	# Luminous navigation remains legible even outside the flashlight cone.
	for label in floor_scene.find_children("StationLabel*","Label3D",true,false):
		label.modulate=Color("f0d7a5")
		label.outline_modulate=Color("101923")
		label.outline_size=6
	# Wall trim is outside the walkable area and clear of both doors.
	if not floor_scene.has_node("FloorSuites"):
		for x in [0.025,10.975]:box(night,"Wainscot",Vector3(x,0.56,5.4),Vector3(0.025,0.88,10.6),material("35434a"))
	_security_camera(night,Vector3(0.35,2.85,0.9),Vector3(6,1.4,6))
	_security_camera(night,Vector3(10.65,2.85,9.7),Vector3(5,1.4,4))
	box(night,"LiftStatusPlate",Vector3(5.5,2.94,10.80),Vector3(1.9,0.33,0.035),charcoal)
	var sign=Label3D.new()
	sign.name="NightShiftSign"
	sign.position=Vector3(5.5,2.94,10.772)
	sign.text="AFTER HOURS  /  LEVEL %d"%number
	sign.font_size=38
	sign.pixel_size=0.0018
	sign.modulate=Color("f0bf78")
	sign.rotation_degrees.y=180
	night.add_child(sign)
static func _security_camera(parent: Node3D,location: Vector3,target: Vector3) -> void:
	var camera=Node3D.new()
	camera.name="SecurityCamera"
	camera.position=location
	parent.add_child(camera)
	camera.look_at(target,Vector3.UP)
	box(camera,"Housing",Vector3.ZERO,Vector3(0.34,0.21,0.40),material("65716c"))
	box(camera,"LensFace",Vector3(0,0,-0.212),Vector3(0.23,0.15,0.035),material("0b1218"))
	box(camera,"RedStatusLED",Vector3(0.12,0.057,-0.239),Vector3(0.024,0.024,0.012),material("db4b32",1.3))
	box(camera,"Bracket",Vector3(0,-0.18,0.12),Vector3(0.045,0.2,0.04),material("29333b"))
