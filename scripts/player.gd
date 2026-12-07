extends CharacterBody3D
## Godot handles collision response and camera transforms. The game disables
## this body while reading, typing or using menus, so those inputs cannot move it.
signal interaction_requested
signal route_finished

var jump_requested = false
var enabled = true:
	set(value):
		enabled = value
		# Discard a pending Space press immediately, even if a panel opens and
		# closes between physics frames. Closing a panel must not trigger a jump.
		if not value: jump_requested = false
var route: Array = []
var auto_target = -1
@export var speed = 2.6
@export var sprint_multiplier = 1.7
@export var jump_velocity = 4.0
@export var gravity = 12.0
var camera: Camera3D
var dragging = false
var mouse_look_active = false

func _ready() -> void:
	var capsule = CapsuleShape3D.new()
	capsule.radius = 0.22
	capsule.height = 1.6
	var collision = CollisionShape3D.new()
	collision.shape = capsule
	collision.position.y = 0.82
	add_child(collision)
	camera = Camera3D.new()
	camera.position.y = 1.63
	camera.fov = 70.0
	camera.current = true
	camera.near = 0.05
	add_child(camera)
	floor_snap_length = 0.2

func _unhandled_input(event: InputEvent) -> void:
	# Mouse look requires captured exploration mode, without clicking/dragging.
	if not enabled or not mouse_look_active:
		return
	if event is InputEventMouseMotion:
		var motion = event.screen_relative
		rotation.y -= motion.x * 0.0026
		camera.rotation.x = clamp(camera.rotation.x-motion.y*0.0026,-0.8,0.75)
		if motion.length_squared()>0.0: route.clear()
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E:
			interaction_requested.emit()
		elif event.physical_keycode == KEY_SPACE:
			# One jump per fresh press, while grounded. There is no automatic
			# repeat or double jump. Space returns control from automatic walking.
			jump_requested = is_on_floor()
			route.clear()

func _physics_process(delta: float) -> void:
	if not enabled:
		jump_requested = false
		velocity = Vector3.ZERO
		return
	var manual = Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	if manual.length_squared() > 0.0:
		route.clear()
	var turn = float(Input.is_physical_key_pressed(KEY_LEFT))-float(Input.is_physical_key_pressed(KEY_RIGHT))
	rotation.y += turn * delta * 1.6
	# Normalize diagonals so W+D does not move faster than W alone.
	var direction = (basis * Vector3(manual.x,0,manual.y)).normalized()
	var move_speed = speed * (sprint_multiplier if Input.is_physical_key_pressed(KEY_SHIFT) else 1.0)
	if not route.is_empty():
		var target = Vector3(route[0].x,global_position.y,route[0].y)
		var offset = target-global_position
		if offset.length() < 0.075:
			route.pop_front()
			if route.is_empty():
				velocity = Vector3.ZERO
				route_finished.emit()
				return
		else:
			direction = offset.normalized()
			rotation.y = atan2(-direction.x,-direction.z)
			# Prevent sprinting past a waypoint and oscillating at low frame rates.
			move_speed = minf(move_speed,offset.length()/maxf(delta,0.000001))
	velocity.x = direction.x*move_speed
	velocity.z = direction.z*move_speed
	if jump_requested and is_on_floor():
		velocity.y = jump_velocity
	elif not is_on_floor():
		velocity.y -= gravity*delta
	else:
		velocity.y = 0.0
	jump_requested = false
	move_and_slide()
	# Recover if externally edited geometry leaves the player below the floor.
	if global_position.y < -5.0:
		global_position = Vector3(5.5,0.1,9.8)
		velocity = Vector3.ZERO
