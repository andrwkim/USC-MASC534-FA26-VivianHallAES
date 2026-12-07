extends SceneTree
## Native physics and synthetic key-event regressions for jump/sprint.
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("MOVEMENT: "+message)
func key(code: int,pressed: bool) -> void:
	var event=InputEventKey.new()
	event.physical_keycode=code;event.keycode=code;event.pressed=pressed
	Input.parse_input_event(event)
func space(echo: bool=false) -> void:
	var event=InputEventKey.new()
	event.physical_keycode=KEY_SPACE;event.keycode=KEY_SPACE
	event.pressed=true;event.echo=echo
	game.player._unhandled_input(event)
func frames(count: int) -> void:
	for _i in range(count): await physics_frame
func reset() -> void:
	for code in [KEY_W,KEY_A,KEY_D,KEY_SHIFT]:key(code,false)
	if game.overlay.visible:game.close_dialog()
	game.player.route.clear();game.player.velocity=Vector3.ZERO
	game.player.position=Vector3(5.5,0.08,9.8);game.player.rotation.y=0
	game._set_mouse_capture(true)
	await frames(15)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate();root.add_child(game)
	await process_frame;game.auto_save.stop();game.state=Rules.fresh();game._build_floor(false)
	await reset()
	check(game.player.is_on_floor(),"native body settles onto floor")
	var start=game.player.position
	key(KEY_W,true);await frames(15);key(KEY_W,false)
	var walked=Vector2(game.player.position.x-start.x,game.player.position.z-start.z).length()
	check(walked>0.4,"physical W key moves body")
	await reset();start=game.player.position
	key(KEY_SHIFT,true);key(KEY_W,true);await frames(15);key(KEY_W,false);key(KEY_SHIFT,false)
	var sprinted=Vector2(game.player.position.x-start.x,game.player.position.z-start.z).length()
	check(sprinted>walked*1.55 and sprinted<walked*1.85,"holding Shift sprints at approximately 1.7 times walk speed")
	await reset();key(KEY_W,true);await frames(3)
	var straight=Vector2(game.player.velocity.x,game.player.velocity.z).length()
	key(KEY_D,true);await frames(3)
	check(abs(Vector2(game.player.velocity.x,game.player.velocity.z).length()-straight)<0.01,"diagonal travel normalized")
	await reset();key(KEY_SHIFT,true);await frames(10)
	check(Vector2(game.player.velocity.x,game.player.velocity.z).length()<0.001,"Shift alone does not move body")
	await reset();var floor_y=game.player.position.y
	space();await frames(3)
	check(game.player.position.y>floor_y+0.05 and game.player.velocity.y>0,"Space produces upward motion with native physics")
	var rising=game.player.velocity.y
	space();await frames(3)
	check(game.player.velocity.y<rising,"Space in air cannot double jump")
	var max_y=game.player.position.y
	for _i in range(80):
		await physics_frame
		max_y=maxf(max_y,game.player.position.y)
	check(max_y-floor_y>0.5 and max_y-floor_y<0.75,"jump reaches expected low indoor height")
	check(game.player.is_on_floor() and abs(game.player.position.y-floor_y)<0.015,"gravity returns to ground")
	space(true);await frames(3)
	check(game.player.is_on_floor(),"keyboard repeat does not auto-jump on landing")
	space();await frames(3)
	check(not game.player.is_on_floor(),"new Space press jumps again after landing")
	# Panels clear pending jumps even if opened/closed within one physics frame.
	await reset();space();check(game.player.jump_requested,"Space queues a grounded jump")
	game._notebook();check(not game.player.jump_requested,"opening notebook clears queued jump")
	game.close_dialog();await frames(4)
	check(game.player.is_on_floor(),"closing notebook does not replay queued jump")
	game._notebook();start=game.player.position
	key(KEY_W,true);key(KEY_SHIFT,true);space();await frames(20)
	check(game.player.position.distance_to(start)<0.001,"reading blocks sprint and jump")
	check(not game.player.jump_requested,"reading cannot queue a jump")
	key(KEY_W,false);key(KEY_SHIFT,false);game.close_dialog()
	await reset();game._set_mouse_capture(false);space();await frames(3)
	check(game.player.is_on_floor() and not game.player.jump_requested,"free-cursor exploration blocks jump")
	# A manual jump cancels automatic walking; holding Shift can accelerate it.
	await reset();game.travel(1);check(not game.player.route.is_empty(),"automatic path exists")
	space();check(game.player.route.is_empty(),"Space cancels automatic walking")
	await reset();key(KEY_SHIFT,true);game.travel(1)
	var ticks=0
	while not game.overlay.visible and ticks<2000:
		ticks+=1;await physics_frame
	key(KEY_SHIFT,false)
	check(game.overlay.visible and game.state.inspected.get("7",[]).has(1),"sprinting along automatic route arrives and opens intended source")
	await reset();key(KEY_SHIFT,true);key(KEY_A,true);await frames(120)
	check(game.player.position.x>=0.20 and game.player.position.y>-0.2,"native walls still block sprinting")
	key(KEY_A,false);key(KEY_SHIFT,false)
	game.queue_free();await process_frame
	print("MOVEMENT TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
