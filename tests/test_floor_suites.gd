extends SceneTree
## Traverse the actual scene with the player capsule, including nested rooms.
const Rules = preload("res://scripts/case_rules.gd")
var game
var failures = 0
var checks = 0

func require(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	game = load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.auto_save.stop()
	game.state = Rules.fresh()
	for n in range(7,0,-1):
		game.state.floor = n
		game._build_floor(true)
		game._refresh_ui()
		await physics_frame
		await physics_frame
		for station in [1,2,3,0,game.elevator_station_index()]:
			game.travel(station)
			var frames = 0
			while not game.overlay.visible and frames<2000:
				await physics_frame
				frames += 1
			require(game.overlay.visible,"Timed out at floor %d, station %d, position %s"%[n,station,game.player.position])
			if game.overlay.visible:
				var expected = game.station_names()[station]
				if station < 4:
					require(game.dialog_title.text==expected, "Wrong destination at "+expected)
				else:
					require(game.elevator.inside(game.player.position),"Reached the elevator cabin")
				if n==5 and station==3:
					var image = game.dialog_body.find_child("SpectrumPrint",true,false)
					await process_frame
					require(image!=null and image.size.x>300 and image.size.y>100,"Readable spectrum print")
				game.close_dialog()
			else: break
		require(game.state.inspected.get(str(n),[]).size()==3,"Collected all original records on floor %d"%n)
		require(game.floor_scene.has_node("FloorSuites/WallExhibit"),"Case evidence mounted on wall")
		if n==1:
			game.travel(4)
			for tick in range(2000):
				await physics_frame
				if game.overlay.visible: break
			require(game.overlay.visible and game.neighboring()==4,"Cabin to front exit on foot")
			if game.overlay.visible: game.close_dialog()
	game.queue_free()
	await process_frame
	print("FLOOR SUITES: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
