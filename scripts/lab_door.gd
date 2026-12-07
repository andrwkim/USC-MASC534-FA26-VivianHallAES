extends Node3D
## A two-sided pocket door. Visual panels and their collision bodies move
## together during physics ticks. The walk planner treats the door as operable.
signal changed(opened: bool)
const Decor = preload("res://scripts/night_atmosphere.gd")
const OPEN_SECONDS = 0.38
var opened := false
var fraction := 0.0
var width: float
var player: CharacterBody3D
var panels: Array[AnimatableBody3D] = []

func configure(span: float) -> void:
	width = span
	for side in [-1,1]:
		var body = AnimatableBody3D.new()
		body.name = "LeftLeaf" if side<0 else "RightLeaf"
		body.sync_to_physics = false
		add_child(body)
		var dims = Vector3(width/2,2.55,.095)
		var collision = CollisionShape3D.new()
		var shape = BoxShape3D.new()
		shape.size = dims
		collision.shape = shape
		body.add_child(collision)
		Decor.box(body,"Panel",Vector3.ZERO,dims,Decor.material("476164"))
		for face in [-1,1]:
			Decor.box(body,"ObservationPane",Vector3(0,.52,face*.052),Vector3(width*.34,.48,.009),Decor.material("84a8af",.15))
			Decor.box(body,"Handle",Vector3(-side*width*.17,-.17,face*.063),Vector3(.045,.31,.03),Decor.material("dbcbaa"))
		panels.append(body)
	_position_panels()

func _position_panels() -> void:
	var shift = width*.25 + (width*.5+.075)*smoothstep(0.0,1.0,fraction)
	panels[0].position = Vector3(-shift,1.275,0)
	panels[1].position = Vector3(shift,1.275,0)

func occupied() -> bool:
	var p = to_local(player.global_position)
	return absf(p.x)<width*.5+.30 and absf(p.z)<.42

func restore(was_open: bool) -> void:
	opened = was_open or occupied()
	fraction = 1.0 if opened else 0.0
	_position_panels()

func request(open: bool) -> void:
	if opened==open or (not open and occupied()): return
	opened = open
	changed.emit(opened)

func within_reach() -> bool:
	var p = to_local(player.global_position)
	if absf(p.z)>1.8 or absf(p.x)>width*.5+.22: return false
	var look = -player.camera.global_basis.z
	# Doors are parallel to world X on both entries. Looking through the open
	# frame from either side is sufficient, even when its leaves are recessed.
	if absf(p.z)<.25: return true
	return look.z*signf(p.z)<-.32

func prompt() -> String:
	if opened and occupied(): return "Lab door · step clear to close"
	return "Close lab door · press E" if opened else "Open lab door · press E"

func _auto_route_needs_door() -> bool:
	if player.route.is_empty() or not player.enabled: return false
	var here = to_local(player.global_position)
	if absf(here.z)>1.6 or absf(here.x)>width*.5+1.0: return false
	var previous = here
	for i in range(mini(12,player.route.size())):
		var waypoint: Vector2 = player.route[i]
		var next = to_local(Vector3(waypoint.x,0,waypoint.y))
		if previous.z*next.z<=0.0 and not is_equal_approx(previous.z,next.z):
			var x = lerpf(previous.x,next.x,-previous.z/(next.z-previous.z))
			if absf(x)<width*.5: return true
		previous=next
	return false

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player): return
	if not opened and ((fraction>0 and occupied()) or _auto_route_needs_door()):
		request(true)
	var target = 1.0 if opened else 0.0
	if fraction!=target:
		fraction = move_toward(fraction,target,delta/OPEN_SECONDS)
		_position_panels()
