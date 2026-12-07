extends SceneTree
const Rules = preload("res://scripts/case_rules.gd")
var game
var answers: Dictionary
var checks = 0
var failures = 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("QUESTION CLUES: " + message)

func settle() -> void:
	await process_frame
	await process_frame
	await process_frame

func prepare_floor(floor_number: int) -> void:
	game.state = Rules.fresh()
	game.state.floor = floor_number
	game.state.lowest = floor_number
	game.state.inspected[str(floor_number)] = [1,2,3]
	game.state.map_acquired = true
	game.state.coverage = 0.7
	game.state.fit = {"f":0.7,"t":2.4}
	game.state.validation = {"f":0.2,"t":1.2}
	game.state.contamination_workup = {"reviewed":true,"carbon_excess":0.5653,"standard_u_excess":0.01414213562}
	if floor_number==3:
		Rules.acquire(game.state,0.75,0)
		Rules.acquire(game.state,1.6,60)
	game.drafts[str(floor_number)] = answers[str(floor_number)].duplicate(true)
	game._puzzle()
	game._refresh_ui()

func _initialize() -> void: call_deferred("run")

func run() -> void:
	answers = JSON.parse_string(FileAccess.get_file_as_string("res://tests/answers.json"))
	game = load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await settle()
	game.auto_save.stop()
	game.challenge_clock.set_process(false)
	for floor_number in range(7,0,-1):
		prepare_floor(floor_number)
		var key = str(floor_number)
		var assigned = []
		for question in game.data.question_help[key]:
			var number = int(question.number)
			assigned.append_array(question.fields)
			check(not question.clue.is_empty(), "authored clue F%d Q%d" % [floor_number,number])
			check(not question.prompt.is_empty(), "PDF question text provided F%d Q%d" % [floor_number,number])
			var prompt_visible = false
			for text_widget in game.dialog_body.find_children("*","RichTextLabel",true,false):
				prompt_visible = prompt_visible or text_widget.text==question.prompt
			check(prompt_visible, "PDF question displayed verbatim F%d Q%d" % [floor_number,number])
			check(game._question_result(number,answers[key]).status=="correct", "accepted answer independently passes F%d Q%d" % [floor_number,number])
		check(assigned.size()==game.data.fields[key].size(), "all fields assigned exactly once F%d" % floor_number)
		for field in game.data.fields[key]:
			var wrong = answers[key].duplicate(true)
			if field[2]=="number": wrong[field[0]] = 1000000
			elif field[2]=="choice": wrong[field[0]] = "invalid_selection"
			else: wrong[field[0]] = not bool(wrong.get(field[0],false))
			for question in game.data.question_help[key]:
				var status = game._question_result(int(question.number),wrong).status
				var owns_field = field[0] in question.fields
				check(status==("wrong" if owns_field else "correct"), "field belongs only to its question F%d %s Q%d" % [floor_number,field[0],int(question.number)])
		check(game.state.get("question_attempts",{}).is_empty(), "checking rules alone never mutates counters")
		game.close_dialog()
	# The uploaded guide permits either scan order. Grade the actual last setting.
	prepare_floor(3)
	check(not game.values.has("uniform"),"intermediate uniform thickness is not an extra question entry")
	game.state.scans.reverse()
	var reversed_answer = answers["3"].duplicate(true)
	var last = game.state.scans[-1]
	reversed_answer.gap = 100.0*(last.ratio-Rules.atten(Rules.uniform_d(),last.length,last.angle))
	check(game._question_result(3,reversed_answer).status=="correct","reverse scan order grades its own last gap")
	reversed_answer.gap = 12.67
	check(game._question_result(3,reversed_answer).status=="wrong","gap from the other scan is rejected")
	game.close_dialog()
	prepare_floor(1)
	check(not game.values.has("scope_preparation") and not game.values.has("claim_scope"),"report instrument question has no extra assessment fields")
	game.close_dialog()
	# A wrong energy cannot reveal any other question's clue.
	prepare_floor(7)
	game.values.kinetic.text = "100"
	game._check_question(2)
	check(game.state.question_attempts["7"]["2"]==1, "first incorrect check tracked")
	check(not game.question_feedback[2].clue.visible, "no clue on first wrong answer")
	game._check_question(2)
	check(game.state.question_attempts["7"]["2"]==2 and not game.question_feedback[2].clue.visible, "no clue on second wrong answer")
	game._check_question(2)
	check(game.state.question_attempts["7"]["2"]==3 and game.question_feedback[2].clue.visible, "third wrong answer automatically reveals clue")
	check(game.state.question_clues["7"].size()==1, "only that question's clue unlocked")
	var notes = game.state.notes.size()
	game._check_question(2)
	check(game.state.notes.size()==notes and game.state.question_attempts["7"]["2"]==3, "further wrong answers do not duplicate clue notes")
	game.values.kinetic.text = "920"
	game._check_question(2)
	check(game.question_feedback[2].status.text.contains("checks out") and game.question_feedback[2].clue.visible, "correct answer retains unlocked clue")
	game.values["yield"].text = ""
	game._check_question(3)
	check(not game.state.question_attempts["7"].has("3"), "blank field does not count as wrong")
	game.values["yield"].text = "0.6"
	game.values.kinetic.text = "100"
	game.values.beam_change.select(2)
	# Set this choice using schema metadata to guarantee a wrong selected answer.
	for index in range(1,game.values.beam_change.item_count):
		if game.values.beam_change.get_item_metadata(index)!="fixed":
			game.values.beam_change.select(index)
			break
	game._submit()
	check(game.state.question_attempts["7"]["4"]==1, "whole-floor submission counts a different completed wrong question")
	check(game.state.question_attempts["7"]["2"]==3, "whole-floor submit respects cap")
	check(not game.state.completed.has("7"), "wrong submission keeps floor locked")
	# Save/reload preserves counters, clue notebook entries and current floor.
	game.save_progress()
	game.queue_free()
	await settle()
	game = load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await settle()
	game.auto_save.stop()
	game.challenge_clock.set_process(false)
	game._puzzle()
	check(game.state.question_attempts["7"]["2"]==3 and game.question_feedback[2].clue.visible, "clue and counter survive reload")
	check(game.state.notes.size()==notes, "saved notebook retains one attributed clue")
	game.close_dialog()
	prepare_floor(4)
	game.state.map_acquired = false
	for i in range(3): game._acquire_map()
	check(game.state.question_clues["4"]["1"] and game.question_feedback[1].clue.visible, "three failing probe acquisitions reveal acquisition clue")
	game.close_dialog()
	prepare_floor(3)
	game.state.scans = []
	for i in range(3): game._acquire_scan()
	check(game.state.question_clues["3"]["1"], "three invalid scan settings reveal planning clue")
	game.close_dialog()
	prepare_floor(7)
	game.state.inspected["7"] = []
	game.values.kinetic.text = "100"
	for i in range(3): game._check_question(2)
	check(game.state.get("question_attempts",{}).is_empty(), "missing evidence never spends incorrect checks")
	game.state.inspected["7"] = [1,2,3]
	game.values.kinetic.text = "920"
	game._submit()
	check(game.state.completed.has("7") and game.state.lowest==6, "full accepted form unlocks next floor")
	game.queue_free()
	await process_frame
	print("QUESTION CLUE TESTS: %d checks; %d failures" % [checks, failures])
	quit(1 if failures else 0)
