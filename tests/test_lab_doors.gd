extends SceneTree
const Rules = preload("res://scripts/case_rules.gd")
var game
var checks := 0
var failures := 0

func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(description)

func frames(count: int) -> void:
	for i in range(count): await physics_frame

func key(code: int, pressed: bool) -> void:
	var event = InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=pressed
	Input.parse_input_event(event)

func press_e() -> void:
	key(KEY_E,true)
	await frames(2)
	key(KEY_E,false)
	await frames(26)

func forward(ticks: int) -> void:
	key(KEY_W,true)
	await frames(ticks)
	key(KEY_W,false)
	await frames(2)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.auto_save.stop()
	game.state=Rules.fresh()
	for n in range(7,0,-1):
		game.state.floor=n
		game._build_floor(true)
		game._refresh_ui()
		await frames(2)
		for door in game.suites.lab_doors:
			var id="%d / %s"%[n,door.name]
			game.player.position=door.position+Vector3(0,.06,1.1)
			game.player.rotation.y=0
			game._set_mouse_capture(true)
			await frames(3)
			check(not door.opened and game.footer.text.contains("Open lab door"),"Prompt initially closed "+id)
			await forward(35)
			check(game.player.position.z>door.position.z+.20,"Closed body stops walking "+id)
			await press_e()
			check(door.opened and is_equal_approx(door.fraction,1),"E opens from landing "+id)
			await forward(26)
			check(game.player.position.z<door.position.z-.5,"Walked through into laboratory "+id)
			game.player.rotation.y=PI
			await press_e()
			check(not door.opened and is_zero_approx(door.fraction),"E closes from lab "+id)
			await forward(35)
			check(game.player.position.z<door.position.z-.20,"Closed body stops return "+id)
			await press_e()
			game.player.position=door.position+Vector3(0,.06,.02)
			await frames(2)
			await press_e()
			check(door.opened,"Cannot close on player "+id)
			await forward(24)
			check(game.player.position.z>door.position.z+.6,"Walked out through same door "+id)
		game.save_progress()
		game.state=Rules.fresh()
		game._load_progress()
		game._build_floor(false)
		check(game.suites.lab_doors[0].opened and game.suites.lab_doors[1].opened,"Restored both open doors F%d"%n)
		check(game.state.completed.is_empty() and game.state.inspected.get(str(n),[]).is_empty(),"Door use awards no evidence or progress")
		if n==1:
			game.player.position=Vector3(5.5,.1,1.15)
			game.player.rotation.y=0
			await frames(2)
			await press_e()
			check(game.dialog_title.text=="Front exit" and not game.state.escaped,"HOME still requires the report")
	game.queue_free()
	await process_frame
	print("LAB DOORS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
