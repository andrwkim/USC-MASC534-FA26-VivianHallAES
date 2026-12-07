extends RefCounted
## Full-height side wings around the existing landing. Geometry, interactions and
## routing are derived from the same room dimensions (world X/Z, in metres).
const Set = preload("res://scripts/night_atmosphere.gd")
const LabDoor = preload("res://scripts/lab_door.gd")
const LabInstrument = preload("res://scripts/lab_instrument.gd")
const LAB_LENGTH = 6.5
const POSTER = preload("res://assets/exhibits/two_beam_runs.png")
const DOOR_WIDTH = 1.85
const WALL = 0.16
const HEIGHT = 3.4
# Entries per wing: depth from hall, dividing wall Z, hall entrances (front,
# rear or both), connecting doorway through divider, and the two station IDs.
const WINGS = {
	7: [[5.5, 5.0, "both", false, 1, 2], [6.5, 6.0, "rear", true, 3, 0]],
	6: [[7.0, 6.0, "front", true, 1, 0], [5.5, 4.75, "both", true, 3, 2]],
	5: [[6.5, 5.25, "both", false, 2, 1], [7.5, 5.75, "both", true, 3, 0]],
	4: [[5.5, 4.75, "both", true, 0, 3], [7.5, 6.0, "rear", true, 2, 1]],
	3: [[6.5, 6.25, "rear", true, 1, 3], [6.0, 5.0, "front", true, 2, 0]],
	2: [[7.5, 5.75, "both", true, 1, 0], [6.5, 5.0, "front", true, 2, 3]],
	1: [[6.0, 5.0, "both", false, 0, 2], [6.5, 6.25, "both", false, 1, 3]],
}
# Station zero is the submission desk. Evidence station IDs match the notebook.
const FURNITURE = {
	7: ["files", "books", "books", "samples"],
	6: ["files", "rack", "books", "books"],
	5: ["rack", "books", "printer", "rack"],
	4: ["rack", "samples", "printer", "books"],
	3: ["books", "books", "files", "printer"],
	2: ["rack", "samples", "files", "printer"],
	1: ["files", "samples", "printer", "files"],
}
const NAMES = {
	7: ["Seminar room", "Reading room", "Graduate office", "Sample receiving"],
	6: ["Depth analysis", "Geometry lab", "Calculation office", "Transport library"],
	5: ["Spectrum analysis", "Calibration archive", "Print room", "Spectrum gallery"],
	4: ["Imaging control", "Probe test lab", "Map review", "Counting office"],
	3: ["Modeling studio", "Film theory office", "Instrument scheduling", "Group meeting"],
	2: ["Comparison lab", "Control specimens", "Dose analysis", "Verification office"],
	1: ["Report review", "Methods room", "Handoff office", "Records archive"],
}
const EXHIBIT_STATION = {7: 3, 6: 1, 5: 3, 4: 1, 3: 2, 2: 1, 1: 1}
const EXHIBITS = {
	7: ["INTAKE   /   VH–Cu–17", "Suspect contact    250 Ω\nClean reference    ~40 Ω\nCompare the two before naming a cause."],
	6: ["ANGLE REFERENCE", "0°    Along the surface normal\n60°    Tilted from the normal\nDepth z is measured perpendicular to the film."],
	4: ["PROBE TEST TARGET", "Stripe width    50 nm\nTry 20, 35, 50 and 85 nm FWHM.\nRead the response at the stripe center."],
	3: ["INSTRUMENT BOOKINGS", "Baseline    1.60 nm EAL at 0°\nTwo follow-up slots available.\nLog the EAL and angle for each scan."],
	2: ["MATCHED SPECIMENS", "Reference and suspect films\nUse matched line responses.\nCompare C with C and O with O."],
	1: ["METHOD REQUESTS", "50 nm surface feature   /   bonding state\nLarger particles   /   buried structure\nWhich measurement fits each question?"],
}
const ACCENTS = ["608383", "ac8657", "6488a1", "a57568"]
var lab_catalog: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lab_clues.json"))
var lab: Dictionary
var lab_start: int
var lab_doors: Array = []
var lab_left: float
var room_data: Dictionary
var floor_node: Node3D
var group: Node3D
var number: int
var min_x: float
var max_x: float
var obstacles: Array
var grid = AStarGrid2D.new()
const CELL = 0.25

func build(scene: Node3D, floor_number: int, original: Dictionary) -> void:
	floor_node = scene
	number = floor_number
	room_data = original.duplicate(true)
	lab = lab_catalog[str(number)]
	lab_start = room_data.stations.size()
	lab_doors.clear()
	lab_left = 7.0 if number==1 else 4.1
	# The original hub islands stay fixed; its first four obstacles were desks.
	obstacles = room_data.collision.slice(4)
	room_data.collision = obstacles
	group = Node3D.new()
	group.name = "FloorSuites"
	scene.add_child(group)
	for name in ["WestWall", "EastWall", "WestWallBody", "EastWallBody", "ColorRail0", "ColorRail1"]:
		scene.get_node(name).free()
	var spec: Array = WINGS[number]
	min_x = -float(spec[0][0])
	max_x = 11.0 + float(spec[1][0])
	_build_wing(0, spec[0])
	_build_wing(1, spec[1])
	_build_laboratory()
	_directory()
	_build_navigation()

func _solid(tag: String, pos: Vector3, dims: Vector3, color: String, blocks_walk := true) -> void:
	var mesh = Set.box(group, tag, pos, dims, Set.material(color))
	var body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = dims
	collision.shape = shape
	mesh.add_child(body)
	body.add_child(collision)
	if blocks_walk:
		obstacles.append([pos.x-dims.x/2, pos.x+dims.x/2, pos.z-dims.z/2, pos.z+dims.z/2])

func _label(parent: Node3D, at: Vector3, yaw: float, words: String, scale_m: float, color := "ffe5ae") -> Label3D:
	var label = Label3D.new()
	label.position = at
	label.rotation.y = yaw
	label.text = words
	label.font_size = 48
	label.pixel_size = scale_m
	label.modulate = Color(color)
	label.outline_size = 3
	label.outline_modulate = Color("17262c")
	parent.add_child(label)
	return label

# Split a wall into solid spans and overhead lintels. Navigation sees the same
# openings that the capsule can physically pass through.
func _wall(x_axis: bool, fixed: float, lo: float, hi: float, openings: Array, color: String) -> void:
	var cursor = lo
	for center in openings:
		_span(x_axis, fixed, cursor, center-DOOR_WIDTH/2, 0, HEIGHT, color)
		_span(x_axis, fixed, center-DOOR_WIDTH/2, center+DOOR_WIDTH/2, 2.55, HEIGHT, color)
		cursor = center + DOOR_WIDTH/2
	_span(x_axis, fixed, cursor, hi, 0, HEIGHT, color)

func _span(x_axis: bool, fixed: float, lo: float, hi: float, bottom: float, top: float, color: String) -> void:
	if hi <= lo: return
	var mid = (lo+hi)/2
	var mid_y = (bottom+top)/2
	var pos = Vector3(mid, mid_y, fixed) if x_axis else Vector3(fixed, mid_y, mid)
	var dims = Vector3(hi-lo, top-bottom, WALL) if x_axis else Vector3(WALL, top-bottom, hi-lo)
	_solid("Lintel" if bottom>0 else "Wall", pos, dims, color, bottom==0)

func _build_wing(side: int, spec: Array) -> void:
	var depth = float(spec[0])
	var split = float(spec[1])
	var join = bool(spec[3])
	var edge = 0.0 if side==0 else 11.0
	var outside = -1.0 if side==0 else 1.0
	var end = edge + outside*depth
	var left = minf(end,edge)
	var right = maxf(end,edge)
	var center = (left+right)/2
	var split_openings = [center] if join else []
	var openings = []
	for half in range(2):
		var station = int(spec[4+half])
		var near_z = 0.0 if half==0 else split
		var far_z = split if half==0 else 11.0
		var z = (near_z+far_z)/2
		var index = 2*side+half
		var color: String = ACCENTS[index]
		_solid("RoomFloor%d"%station, Vector3(center,-0.08,z), Vector3(depth,0.16,far_z-near_z), "434a4b" if half==0 else "554e47", false)
		Set.box(group, "Ceiling", Vector3(center,3.43,z), Vector3(depth,0.12,far_z-near_z), Set.material("343a40"))
		Set.box(group, "StripLight", Vector3(center,3.33,z), Vector3(1.6,.04,.14), Set.material("f4ddad",0.9))
		Set.omni(group, "RoomFill", Vector3(center,2.85,z), "f1d1aa" if half==0 else "bbd7df", 0.95, depth*.9)
		if spec[2]=="both" or spec[2]==("front" if half==0 else "rear"):
			openings.append(z)
			var nameplate: String = NAMES[number][station]
			if spec[2]!="both": nameplate += "\nvia here: "+str(NAMES[number][spec[5-half]])
			_entry_sign(Vector3(edge-outside*.11,2.93,z), -outside, nameplate, color)
		var is_exhibit = EXHIBIT_STATION[number]==station
		_place_station(station, end, outside, z, is_exhibit)
		if is_exhibit: _exhibit(end, outside, z-.67)
		_room_furniture(station, center, far_z, color)
		if join:
			# Read from either room as you approach the connecting doorway.
			var facing = -1.0 if half==0 else 1.0
			_label(group, Vector3(center,2.88,split+facing*.10), PI if half==0 else 0.0, NAMES[number][int(spec[5-half])], .0028)
	_wall(false, edge, 0, 11, openings, "77817d" if side==0 else "7a7671")
	_wall(false, end, 0, 11, [], "59696a")
	_wall(true, 0, left, right, [center] if side==1 else [], "586064")
	_wall(true, 11, left, right, [], "686862")
	_wall(true, split, left, right, split_openings, "717974")

func _entry_sign(pos: Vector3, facing: float, words: String, accent: String) -> void:
	Set.box(group,"DoorPlate",pos,Vector3(.04,.56,2.8),Set.material("223439"))
	Set.box(group,"DoorStripe",pos+Vector3(facing*.026,-.225,0),Vector3(.012,.045,2.65),Set.material(accent,.55))
	_label(group,pos+Vector3(facing*.028,.015,0), facing*PI/2, words,.0026)

func _place_station(id: int, end: float, outside: float, z: float, exhibit: bool) -> void:
	var desk = floor_node.get_node("StationDesk%d"%id)
	var old_goal = float(room_data.stations[id].x)
	var old_facing = signf(old_goal-desk.position.x)
	var facing = -outside
	if old_facing != facing: desk.rotation.y += PI
	desk.position = Vector3(end+facing*.92,0,z+(.90 if exhibit else 0.0))
	obstacles.append([desk.position.x-.70,desk.position.x+.70,desk.position.z-1.21,desk.position.z+1.21])
	var target = Vector3(desk.position.x+facing*1.4,0,z- (.64 if exhibit else 0.0))
	var device = Vector3(end+facing*.12,0,target.z) if exhibit else desk.position+Vector3(facing*.14,0,0)
	room_data.stations[id] = {"x":target.x,"y":target.z}
	room_data.devices[id] = {"x":device.x,"y":device.z}
	floor_node.get_node("Station%d"%id).position = target
	var label = floor_node.get_node("StationLabel%d"%id)
	label.position = Vector3(desk.position.x, 2.52, desk.position.z+(.26 if exhibit else 0.0))

func _room_furniture(id: int, center: float, far: float, accent: String) -> void:
	# A short storage unit sits against the room's end wall, away from the
	# through-door in adjoining suites. Its front is open toward the room.
	var offset = 1.45 if center<0 else -1.45
	var origin = Vector3(center+offset,0,far-.38)
	_solid("Storage%d"%id,origin+Vector3(0,.55,0),Vector3(1.22,1.1,.52),"37484b")
	var surface = Node3D.new()
	surface.position = origin + Vector3.UP*1.1
	group.add_child(surface)
	var dark = Set.material("364346")
	var cream = Set.material("e4dac5")
	match FURNITURE[number][id]:
		"books":
			for i in range(7):
				var height = .30 + .035*(i%3)
				Set.box(surface,"Book",Vector3(-.47+i*.145,height/2,0),Vector3(.12,height,.26),Set.material([accent,"875f52","526777"][i%3]))
				Set.box(surface,"SpineLabel",Vector3(-.47+i*.145,.13,-.134),Vector3(.084,.057,.008),cream)
		"samples":
			Set.box(surface,"FoamCarrier",Vector3(0,.045,0),Vector3(.99,.09,.40),dark)
			for i in range(4):
				var wafer = MeshInstance3D.new()
				var disk = CylinderMesh.new()
				disk.top_radius=.095
				disk.bottom_radius=.095
				disk.height=.028
				wafer.mesh=disk
				wafer.material_override=Set.material("b18365")
				wafer.position=Vector3(-.36+i*.24,.11,0)
				surface.add_child(wafer)
		"printer":
			Set.box(surface,"Printer",Vector3(0,.16,0),Vector3(.82,.32,.46),cream)
			Set.box(surface,"ScannerLid",Vector3(0,.34,0),Vector3(.8,.04,.45),dark)
			Set.box(surface,"PaperSlot",Vector3(0,.15,-.235),Vector3(.53,.08,.014),dark)
			Set.box(surface,"Printout",Vector3(0,.12,-.28),Vector3(.44,.012,.17),cream)
		"rack":
			for i in range(3):
				Set.box(surface,"RackUnit",Vector3(0,.08+i*.16,0),Vector3(.83,.15,.43),dark)
				Set.box(surface,"Display",Vector3(-.16,.08+i*.16,-.218),Vector3(.28,.07,.012),Set.material("77ad9d",.55))
				Set.box(surface,"Dial",Vector3(.24,.08+i*.16,-.225),Vector3(.05,.05,.035),cream)
		"files":
			for i in range(4):
				Set.box(surface,"ArchiveBox",Vector3(-.45+i*.30,.15,0),Vector3(.24,.30,.33),Set.material(accent))
				Set.box(surface,"FileTab",Vector3(-.45+i*.30,.19,-.17),Vector3(.14,.06,.012),cream)

	_label(group,origin+Vector3(0,.78,-.28), PI, "VH   /   %d%02d"%[number,id+1],.0024)

func _exhibit(end: float, outside: float, z: float) -> void:
	var post = Node3D.new()
	post.name = "WallExhibit"
	post.position = Vector3(end-outside*.12,1.99,z)
	post.rotation.y = -outside*PI/2
	group.add_child(post)
	Set.box(post,"Frame",Vector3.ZERO,Vector3(2.68,1.65,.045),Set.material("293638"))
	if number==5:
		var picture = Sprite3D.new()
		picture.name = "BeamComparison"
		picture.texture = POSTER
		picture.pixel_size = 2.60 / POSTER.get_width()
		picture.position.z = .028
		picture.double_sided = false
		post.add_child(picture)
	else:
		Set.box(post,"Mount",Vector3(0,0,.025),Vector3(2.58,1.55,.012),Set.material("233b40",.12))
		_label(post,Vector3(0,.43,.038),0,EXHIBITS[number][0],.0031)
		_label(post,Vector3(0,-.11,.038),0,EXHIBITS[number][1],.0022,"f5f3e8")

func _build_laboratory() -> void:
	# Preserve the east-wing equipment and clue coordinates from prior saves.
	# Extend the actual laboratory up to the landing's existing LAB ENTRY.
	var width = max_x-11.0
	var center = (max_x+11.0)/2
	var room_width = max_x-lab_left
	var room_center = (max_x+lab_left)/2
	var mid_z = -LAB_LENGTH/2
	_solid("LabFloor",Vector3(room_center,-.08,mid_z),Vector3(room_width,.16,LAB_LENGTH),"53625e",false)
	Set.box(group,"LabCeiling",Vector3(room_center,3.43,mid_z),Vector3(room_width,.12,LAB_LENGTH),Set.material("384544"))
	_wall(false,lab_left,-LAB_LENGTH,0,[],"69797a")
	_wall(false,max_x,-LAB_LENGTH,0,[],"69797a")
	_wall(true,-LAB_LENGTH,lab_left,max_x,[],"657373")
	_build_lab_entries(center)
	Set.omni(group,"EntranceLight",Vector3(lab_left+1.8,2.65,-2.4),"d3dfc2",1.12,5.5)
	_label(group,Vector3(lab_left+2.5,1.92,-LAB_LENGTH+.10),0,"WORKBENCHES   →",.005)
	for z in [-1.7,-4.9]:
		Set.box(group,"TaskStrip",Vector3(center,3.32,z),Vector3(1.8,.035,.13),Set.material("c1dfd8",.85))
	Set.omni(group,"LabFill",Vector3(center,2.8,mid_z),"c4e3d8",1.45,6.0)
	Set.box(group,"LabDoorPlate",Vector3(center,2.9,.12),Vector3(3.22,.50,.05),Set.material("214449",.2))
	_label(group,Vector3(center,2.91,.155),0,lab.name,.00285)
	_label(group,Vector3(center,2.9,-.11),PI,"Return to "+str(NAMES[number][WINGS[number][1][4]]),.00265)
	var bench_z = -LAB_LENGTH+1.00
	_solid("InstrumentBench",Vector3(center,.46,bench_z),Vector3(width-.85,.92,1.12),"445b5b")
	var model = Node3D.new()
	model.name = "LabInstrument"
	model.position = Vector3(center-.59,.92,bench_z)
	group.add_child(model)
	LabInstrument.build(model,number)
	_label(group,Vector3(center,2.46,-LAB_LENGTH+.10),0,lab.name.to_upper(),.0039)
	var side_x = max_x-.54
	_solid("RecordsBench",Vector3(side_x,.46,-2.25),Vector3(.84,.92,1.80),"57574e")
	_add_lab_record(0,Vector3(center+.77,.92,bench_z+.20),Vector2(center+.77,bench_z+1.32))
	_add_lab_record(1,Vector3(side_x,.92,-2.25),Vector2(side_x-1.18,-2.25))

func _build_lab_entries(east_x: float) -> void:
	var landing_x = 8.5 if number==1 else 5.5
	if number==1:
		# HOME still owns the central front doorway. Cut a second opening in
		# the right wall, inside the enlarged failure analysis laboratory.
		floor_node.get_node("FrontRight").free()
		floor_node.get_node("FrontRightBody").free()
		_wall(true,0,6.5,11.0,[landing_x],"77817d")
		_label(group,Vector3(landing_x,2.92,.13),0,"LAB ENTRY",.004)
	else:
		floor_node.get_node("ExitDoors").free()
		# Original front wall bodies remain. Add their footprints to routing,
		# now that the grid also covers the other side of the landing wall.
		obstacles.append([0.0,4.5,-.16,0.0])
		obstacles.append([6.5,11.0,-.16,0.0])
		# Close the space between the 2.55 m leaves and the original header.
		_span(true,0,4.5,6.5,2.55,3.40,"657373")
		floor_node.get_node("ExitSign").modulate = Color("e5d4a5")
	_label(group,Vector3(landing_x,2.81,-.14),PI,"RETURN TO LANDING",.0031)
	var entry_width = DOOR_WIDTH if number==1 else 2.0
	_add_lab_door("LandingLabDoor",landing_x,entry_width)
	_add_lab_door("EastLabDoor",east_x,DOOR_WIDTH)

func _add_lab_door(id: String, x: float, width: float) -> void:
	var door = LabDoor.new()
	door.name = id
	door.position = Vector3(x,0,-.075)
	group.add_child(door)
	door.configure(width)
	lab_doors.append(door)

func reachable_door():
	for door in lab_doors:
		if door.within_reach(): return door
	return null

func _add_lab_record(slot: int, location: Vector3, approach: Vector2) -> void:
	var record: Dictionary = lab.records[slot]
	var holder = Node3D.new()
	holder.name = "LabRecord%d"%slot
	holder.position = location
	group.add_child(holder)
	LabInstrument.record_object(holder,record.kind)
	var tag = _label(holder,Vector3(0,.47,0),0,record.object,.0028)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	room_data.devices.append({"x":location.x,"y":location.z})
	room_data.stations.append({"x":approach.x,"y":approach.y})

func _directory() -> void:
	var board = Node3D.new()
	board.name = "LandingDirectory"
	board.position = Vector3(8.42,1.82,.12)
	if number==1:
		board.position = Vector3(.14,1.83,5.0)
		board.rotation.y = PI/2
	group.add_child(board)
	Set.box(board,"Backing",Vector3.ZERO,Vector3(3.35,1.78,.055),Set.material("223438",.2))
	_label(board,Vector3(0,.64,.04),0,"LEVEL %02d   /   DIRECTORY"%number,.0037)
	var entries: Array = []
	for side in range(2):
		var spec: Array = WINGS[number][side]
		entries.append(("WEST" if side==0 else "EAST")+" WING")
		entries.append("%s   /   %s"%[NAMES[number][spec[4]],NAMES[number][spec[5]]])
	entries.append("LAB   /   "+str(lab.name))
	entries.append("LAB ENTRY   /   Press E at the door")
	_label(board,Vector3(0,-.07,.04),0,"\n".join(entries),.00255,"e1e9df")

func can_stand(p: Vector2) -> bool:
	if not p.is_finite(): return false
	var inside = p.x>=min_x+.30 and p.x<=max_x-.30 and p.y>=.35 and p.y<=10.65
	var doorway = p.x>=4.78 and p.x<=6.22 and p.y>=10.65 and p.y<=11.45
	var cabin = p.x>=4.25 and p.x<=6.75 and p.y>=11.40 and p.y<=14.25
	var laboratory = p.x>=lab_left+.30 and p.x<=max_x-.30 and p.y>=-LAB_LENGTH+.30 and p.y<=.36
	if not (inside or doorway or cabin or laboratory): return false
	for box in obstacles:
		if p.x>box[0]-.25 and p.x<box[1]+.25 and p.y>box[2]-.25 and p.y<box[3]+.25: return false
	return true

func _build_navigation() -> void:
	var first = floori(min_x/CELL)
	var front = floori(-LAB_LENGTH/CELL)
	grid.region = Rect2i(first,front,ceili(max_x/CELL)-first,60-front)
	grid.cell_size = Vector2.ONE*CELL
	grid.offset = Vector2.ONE*CELL/2
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	grid.update()
	for x in range(first,grid.region.end.x):
		for z in range(front,grid.region.end.y):
			var cell = Vector2i(x,z)
			if not can_stand(grid.get_point_position(cell)): grid.set_point_solid(cell)

func _nearest_cell(p: Vector2) -> Vector2i:
	# A manually walking player can hug a wall more closely than the padded
	# path grid. Join the nearest free centre on the same side of that wall.
	var base = Vector2i((p/CELL).floor())
	var nearest = Vector2i(-1000,-1000)
	var best = INF
	for dx in [-1,0,1]:
		for dz in [-1,0,1]:
			var cell = base + Vector2i(dx,dz)
			if not grid.is_in_boundsv(cell) or grid.is_point_solid(cell): continue
			var distance = p.distance_squared_to(grid.get_point_position(cell))
			if distance<best:
				nearest=cell
				best=distance
	return nearest

func route_to(start: Vector2, goal: Vector2) -> Array:
	var first = _nearest_cell(start)
	var last = _nearest_cell(goal)
	if not grid.is_in_boundsv(first) or not grid.is_in_boundsv(last): return []
	var path = Array(grid.get_point_path(first,last))
	if not path.is_empty(): path.append(goal)
	return path
