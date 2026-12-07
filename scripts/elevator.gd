extends Node3D
## Shared walk-in cabin. Only the main game changes case progress/floors.
## Button hitboxes use physics layer 4; body collisions use the ordinary layer 1.
signal destination_requested(floor_number: int)
var current_floor=7
var lowest_floor=7
var doors_open=true
var door_tween: Tween

func _ready() -> void:
	set_doors_open(true)

func configure(floor_number: int,lowest: int) -> void:
	current_floor=floor_number
	lowest_floor=lowest
	$FloorIndicator.text="FLOOR %d"%current_floor
	for number in range(1,8):
		var button=get_node("FloorButton%d"%number)
		var material=StandardMaterial3D.new()
		material.albedo_color=Color("ffd66b") if number==current_floor else (Color("78d3a5") if available(number) else Color("717f86"))
		material.roughness=0.6
		button.get_node("Face").material_override=material
		button.set_meta("available",available(number))
		button.set_meta("current",number==current_floor)

func available(number: int) -> bool:
	return number>=lowest_floor and number<=7 and number>=1 and number!=current_floor

func inside(world_position: Vector3) -> bool:
	# Require the entire player's capsule to be past the sliding doorway.
	var p=to_local(world_position)
	return abs(p.x)<=1.20 and p.z>=0.55 and p.z<=3.25 and p.y>=-0.15 and p.y<=1.2

func aimed_floor(camera: Camera3D) -> int:
	var origin=camera.global_position
	var query=PhysicsRayQueryParameters3D.create(origin,origin-camera.global_basis.z*2.5,4)
	var hit=get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():return -1
	return int(hit.collider.get_meta("elevator_floor",-1))

func press_floor(number: int) -> bool:
	if not available(number):return false
	destination_requested.emit(number)
	return true

func set_doors_open(opened: bool) -> void:
	if is_instance_valid(door_tween):door_tween.kill()
	doors_open=opened
	$DoorLeft.position.x=-1.60 if opened else -0.515
	$DoorRight.position.x=1.60 if opened else 0.515

func animate_doors(opened: bool,duration: float=0.32) -> void:
	if is_instance_valid(door_tween):door_tween.kill()
	doors_open=opened
	door_tween=create_tween().set_parallel(true)
	door_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	door_tween.tween_property($DoorLeft,"position:x",-1.60 if opened else -0.515,duration)
	door_tween.tween_property($DoorRight,"position:x",1.60 if opened else 0.515,duration)
	await door_tween.finished
