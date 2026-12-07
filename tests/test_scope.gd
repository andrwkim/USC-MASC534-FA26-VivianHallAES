extends SceneTree
const Rules=preload("res://scripts/case_rules.gd")
const Scope=preload("res://scripts/scope_rules.gd")
const Explorer=preload("res://scripts/explorer.gd")
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("TOPIC SCOPE: "+message)
func flat_text(parent: Node) -> String:
	var text=""
	if parent is Label or parent is RichTextLabel: text+=parent.text+"\n"
	for child in parent.get_children():text+=flat_text(child)
	return text
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/case.json"))
	var answers=JSON.parse_string(FileAccess.get_file_as_string("res://tests/answers.json"))
	var benchmarks=JSON.parse_string(FileAccess.get_file_as_string("res://validation/scope_benchmarks.json"))
	var values=[Scope.counting_snr(20,80,1,true),Scope.target_dwell(20,80,5,true),Scope.uniform_angle_prediction(0.5,60),1018.4-(1.012*1000+6),(0.35-Scope.uniform_angle_prediction(0.5,60))/0.01]
	for i in range(values.size()):
		check(abs(values[i]-benchmarks[i].independent)<benchmarks[i].tolerance,"independent reference "+benchmarks[i].test)
	check(abs(Scope.counting_snr(20,80,1)-2)<1e-10,"known-background limit retained")
	check(abs(Scope.target_dwell(20,80,5)-6.25)<1e-10,"known-background target retained")
	check(Scope.counting_snr(20,80,0,true)==0,"zero dwell finite")
	check(abs(Scope.counting_snr(20,0,1,true)-sqrt(20))<1e-10,"zero background limit")
	check(Scope.uniform_angle_prediction(1,60)==1,"bare uniform limit")
	check(abs(Scope.uniform_angle_prediction(0.5,0)-0.5)<1e-12,"normal-angle limit")
	var state=Rules.fresh()
	var checkpoint_count=0
	for f in range(7,0,-1):
		var k=str(f)
		check(data.curriculum[k].areas.size()==5,"all five scope areas linked F%d"%f)
		for area in data.scope_areas:
			check(data.curriculum[k].areas.has(area) and data.curriculum[k].areas[area].length()>60,"substantive scope connection "+area)
		state.floor=f;state.inspected[k]=[1,2,3];state.map_acquired=true;state.coverage=0.7
		state.fit={"f":0.7,"t":2.4};state.validation={"f":0.2,"t":1.2}
		if f==3:
			Rules.acquire(state,0.75,0);Rules.acquire(state,1.6,60)
		var valid=Rules.validate(state,answers[k],data.fields[k])
		check(valid.ok,"complete scope assessment accepted F%d"%f)
		if valid.ok:state.merge(valid.updates,true)
		for field in data.fields[k]:
			if not str(field[0]).begins_with("scope_"):continue
			checkpoint_count+=1
			var wrong=answers[k].duplicate(true)
			wrong[field[0]]="not_a_correct_choice" if field[2]=="choice" else 999
			var before=JSON.stringify(state)
			check(not Rules.validate(state,wrong,data.fields[k]).ok,"incorrect new checkpoint rejected "+field[0])
			check(JSON.stringify(state)==before,"failed checkpoint leaves state unchanged")
			wrong.erase(field[0])
			check(not Rules.validate(state,wrong,data.fields[k]).ok,"missing checkpoint rejected "+field[0])
	check(checkpoint_count==11,"eleven retained required scope fields")
	check(state.scope_checks.size()==7,"accepted scope status retained for seven floors")
	# Real native parameter controls must alter the active noise curve and target.
	var lab=Explorer.new();root.add_child(lab);lab.configure(4)
	await process_frame
	check(lab.rendered_text.contains("6.2500"),"known background readout")
	lab.background_mode.select(1);lab.background_mode.item_selected.emit(1)
	check(lab.rendered_text.contains("11.2500") and lab.rendered_text.contains("22.5000"),"equal-dwell background shows per-acquisition and total times")
	check(lab.chart.parameters.estimated_background,"chart uses selected variance model")
	lab.background_mode.select(0);lab.background_mode.item_selected.emit(0)
	check(not lab.chart.parameters.estimated_background,"switching back restores known-background chart")
	lab.queue_free()
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game)
	await process_frame
	game.auto_save.stop();game.state=Rules.fresh()
	check(game.SAVE_PATH.contains("contamination_v4") and game.state.version==4,"new final assessments use a separate contamination save slot")
	game._scope_overview();await process_frame
	for area in data.scope_areas:
		check(flat_text(game.dialog_body).contains(area),"scope map displays "+area)
	check(game.state.completed.is_empty(),"viewing scope map grants no completion")
	game.close_dialog()
	for f in range(7,0,-1):
		game.state.floor=f;game._puzzle();await process_frame
		check(flat_text(game.dialog_body).contains(data.curriculum[str(f)].question),"case question visible in assessment F%d"%f)
		var toggle: Button
		for button in game.dialog_body.find_children("*","Button",true,false):
			if button.text.begins_with("Show / close"):toggle=button
		check(toggle!=null,"optional scope detail control exists")
		if toggle:
			toggle.pressed.emit();await process_frame
			for area in data.scope_areas:check(flat_text(game.dialog_body).contains(area),"expanded scope detail "+area)
			toggle.pressed.emit();await process_frame
		game.close_dialog()
	game.queue_free();await process_frame
	print("TOPIC SCOPE TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
