extends SceneTree
## Follow actual sidebar routes, collect all optional notes, and load the save.
const Rules = preload("res://scripts/case_rules.gd")
var game
var failures = 0
var checks = 0

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)

func _initialize() -> void:
	call_deferred("run")

func arrive(index: int) -> bool:
	game.station_buttons[index].pressed.emit()
	for tick in range(2100):
		await physics_frame
		if game.overlay.visible: return true
	return false

func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.auto_save.stop()
	game.state=Rules.fresh()
	for floor_number in range(7,0,-1):
		game.state.floor=floor_number
		game._build_floor(true)
		game._refresh_ui()
		await physics_frame
		await physics_frame
		var before = game.state.notes.size()
		for slot in range(2):
			var index=game.suites.lab_start+slot
			var record=game.suites.lab.records[slot]
			check(game.station_buttons[index].visible,"Lab shortcut visible")
			check(await arrive(index),"Walk from the cabin or first bench to "+record.title)
			check(game.player.position.z<0 and game.player.position.x>11,"Player inside east lab")
			check(game.dialog_title.text==record.title,"Opened correct artifact")
			var note=game.state.notes[-1]
			check(note.source.collection=="lab" and note.text.contains(record.observation) and note.text.contains(record.case_link),"Recorded observation and interpretation")
			game.close_dialog()
			game.interact()
			check(game.dialog_title.text==record.title,"Physical E interaction at the bench")
			game.close_dialog()
		check(game.state.notes.size()==before+2,"Both clues copied once")
		check(game.state.inspected.get(str(floor_number),[]).is_empty() and game.state.completed.is_empty(),"No puzzle credit for optional clues")
		game._notebook()
		var buttons=game.dialog_body.find_children("*","Button",true,false)
		var found=false
		for button in buttons:
			if button.text.begins_with("Laboratory clues"):
				button.pressed.emit()
				for body in game.dialog_body.find_children("*","RichTextLabel",true,false):
					if body.is_visible_in_tree() and body.text.contains(game.suites.lab.records[1].observation):
						found=true
		check(found,"Lab notes can be opened and read")
		game.close_dialog()
		game.save_progress()
		var saved=Vector2(game.player.position.x,game.player.position.z)
		game.state=Rules.fresh()
		game._load_progress()
		game._build_floor(false)
		game._refresh_ui()
		await physics_frame
		check(game.state.notes.size()==before+2 and saved.distance_to(Vector2(game.player.position.x,game.player.position.z))<.12,"Notes and annex location survive reload")
		check(await arrive(game.elevator_station_index()),"Walk back to elevator")
		check(game.elevator.inside(game.player.position),"Reached physical cabin")
		game.close_dialog()
	game.queue_free()
	await process_frame
	print("LABORATORY ANNEX TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
