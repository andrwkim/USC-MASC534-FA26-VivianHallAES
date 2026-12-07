extends SceneTree
## Optional regression tests. Contains worked answers: spoilers.
## godot --headless --path . --script res://tests/run_tests.gd --fixed-fps 60
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
var answers: Dictionary

func check(condition: bool, message: String) -> void:
	checks+=1
	if not condition:
		failures+=1
		push_error("TEST: "+message)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	answers=JSON.parse_string(FileAccess.get_file_as_string("res://tests/answers.json"))
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.state=Rules.fresh()
	game._build_floor(false)
	await physics_frame
	check(game.state.floor==7,"starts on floor 7")
	game.change_floor(6)
	check(game.state.floor==7,"locked floor cannot be entered")
	# All maps have clear spawns, distinct layouts, and walkable station routes.
	var signatures={}
	for f in range(1,8):
		game.state.floor=f
		game._build_floor(false)
		signatures[JSON.stringify(game.room().collision)]=true
		check(game.can_stand(Vector2(5.5,9.8)),"spawn clear F%d"%f)
		check(game.can_stand(Vector2(5.5,1.8)),"entry clear F%d"%f)
		for start in game.room().stations:
			for goal in game.room().stations:
				var path=game.route_to(Vector2(start.x,start.y),Vector2(goal.x,goal.y))
				check(not path.is_empty(),"station pair route F%d"%f)
				for p in path:
					if not game.can_stand(p): check(false,"route intersects furniture")
	check(signatures.size()==7,"seven distinct floor layouts")
	game.state=Rules.fresh()
	game._build_floor(false)
	# Exercise actual CharacterBody3D movement and its automatic interaction.
	await physics_frame
	game.travel(1)
	var ticks=0
	while not game.overlay.visible and ticks<2000:
		ticks+=1
		await physics_frame
	check(game.overlay.visible,"physics auto-walk arrives and opens record")
	check(game.state.inspected.get("7",[]).has(1),"arrival inspected intended record")
	game.close_dialog()
	for f in range(7,0,-1):
		check(int(game.state.floor)==f,"correct progression floor")
		var schema=game.data.fields[str(f)]
		check(not Rules.validate(game.state,answers[str(f)],schema).ok,"records required before submission")
		for i in range(1,4):
			game._inspect(i)
			game.close_dialog()
		game._puzzle()
		await process_frame
		check(game.form_floor==f,"native puzzle constructed F%d"%f)
		check(not Rules.validate(game.state,{},schema).ok,"blanks rejected F%d"%f)
		if f==4:
			game.probe.select(0)
			game._acquire_map()
			check(game.state.map_acquired,"narrow passing probe accepted without an invented acquisition-time rule")
			game.state.map_acquired=false
			game.probe.select(3)
			game._acquire_map()
			check(not game.state.map_acquired,"wide probe fails resolution")
			game.probe.select(1)
			game._acquire_map()
			check(game.state.map_acquired,"broadest passing probe acquires map")
			check(str(game.map_text.get_meta("raw_table_text", "")).contains("1000"),"raw count map table rendered")
		if f==3:
			check(not Rules.acquire(game.state,1.6,0).ok,"baseline duplicate rejected")
			game.scan_length.select(1)
			game.scan_angle.text="0"
			game._acquire_scan()
			check(not Rules.acquire(game.state,0.75,0).ok,"duplicate follow-up rejected")
			game.scan_length.select(0)
			game.scan_angle.text="60"
			game._acquire_scan()
			check(not Rules.acquire(game.state,0.75,50).ok,"two-slot budget enforced")
			check(game.scan_text.text.contains("Follow-up 2"),"follow-up measurement table rendered")
		for key in game.values:
			var widget=game.values[key]
			var value=answers[str(f)].get(key,false if widget is CheckBox else "")
			if widget is CheckBox: widget.button_pressed=value
			elif widget is LineEdit: widget.text=str(value)
			elif widget is OptionButton:
				for i in range(widget.item_count):
					if widget.get_item_metadata(i)==value: widget.select(i)
		if f==3: game._preview_model()
		check(Rules.validate(game.state,game.collect_answers(),schema).ok,"rounded correct answers accepted F%d"%f)
		var traps={7:{"kinetic":1420},6:{"d95_normal":1.6},5:{"comp2":776},4:{"fraction":0.6},3:{"model":"uniform"},2:{"electrical":-170},1:{"claim1":true}}
		var wrong=game.collect_answers().duplicate(true)
		wrong.merge(traps[f],true)
		check(not Rules.validate(game.state,wrong,schema).ok,"plausible trap rejected F%d"%f)
		game._submit()
		check(game.state.completed.has(str(f)),"native form submit completed floor %d"%f)
		game.close_dialog()
		if f>1:
			game.change_floor(f-1)
			await process_frame
			await physics_frame
	check(game.state.report_ready and not game.state.escaped,"report alone does not clock out")
	game._front_exit()
	game._finish()
	check(game.state.escaped,"front exit completes game")
	check(game.state.completed.size()==7,"all seven floors completed")
	game.close_dialog()
	game._notebook()
	await process_frame
	game.close_dialog()
	# Atomic state transitions: rejected answers must not mutate the case.
	var before=JSON.stringify(game.state)
	var invalid=answers["1"].duplicate(true)
	invalid.pre="nan"
	check(not Rules.validate(game.state,invalid,game.data.fields["1"]).ok,"nonfinite input rejected")
	check(JSON.stringify(game.state)==before,"validator is side-effect free")
	# Use actual CharacterBody3D physics to reach EVERY station on EVERY scene.
	for f in range(7,0,-1):
		game.state.floor=f
		game.state.erase("player")
		game._build_floor(false)
		await physics_frame
		await physics_frame
		for station in range(5):
			game.travel(station)
			var frames=0
			while not game.overlay.visible and frames<2000:
				frames+=1
				await physics_frame
			check(game.overlay.visible,"physics path to station %d on floor %d" % [station,f])
			check(game.neighboring()==station,"correct arrival station %d on floor %d" % [station,f])
			game.close_dialog()
		print("Physics navigation verified on floor ",f)
	print("GODOT TESTS: %d checks; %d failures" % [checks,failures])
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
