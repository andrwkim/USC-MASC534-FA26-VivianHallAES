extends SceneTree
## Native numerical checks against independently generated Python benchmarks.
## Does not write saves. Contains worked assessment answers (spoilers).
const Rules=preload("res://scripts/case_rules.gd")
const Explorer=preload("res://scripts/explorer.gd")
var checks=0
var failures=0
func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("SCIENCE: "+message)
func near(a: float,b: float,tolerance: float,message: String) -> void:
	check(is_finite(a) and abs(a-b)<=tolerance,message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var benchmarks=JSON.parse_string(FileAccess.get_file_as_string("res://validation/benchmarks.json"))
	var actuals=[Rules.atten(3.2,1.6,0),Rules.atten(3.2,1.6,60),1.0-Rules.atten(Rules.information_depth(1.6,0,0.95),1.6,0),Rules.stripe(0,35),Rules.gaussian_width(3,2),Rules.signal_to_noise(20,80,1),Rules.ratio(1,1.6,1.6,0),Rules.ratio(0.7,2.4,1.6,0),Rules.thickness_uncertainty(0.5,1.6,0.02,0.1)]
	for i in range(actuals.size()):
		# The erf approximation's stated absolute error requires 2e-7 here.
		near(actuals[i],benchmarks[i].independent,2e-7 if i==3 else 1e-7,benchmarks[i].test)
	near(Rules.atten(0,1.6,60),1,1e-12,"surface survival")
	near(Rules.information_depth(1.6,60,0.95),Rules.information_depth(1.6,0,0.95)/2,1e-10,"angular D95 halves")
	near(Rules.information_depth(1.6,0,0),0,1e-12,"zero cumulative depth")
	near(Rules.gaussian_width(3,0),3,1e-12,"zero instrumental broadening")
	near(Rules.signal_to_noise(20,80,6.25),5,1e-12,"target SNR dwell")
	near(Rules.signal_to_noise(20,0,1),sqrt(20),1e-12,"no-background Poisson limit")
	near(Rules.signal_to_noise(20,80,0),0,1e-12,"zero dwell")
	near(Rules.ratio(0,8,1.6,60),1,1e-12,"bare limit")
	near(Rules.ratio(0.7,0,1.6,60),1,1e-12,"zero-thickness limit")
	near(Rules.ratio(0.7,100,1.6,60),0.3,1e-12,"opaque patch limit")
	near(Rules.thickness_uncertainty(0.5,1.6,0,0),0,1e-12,"zero supplied uncertainty")
	for angle in [0,30,60]:
		for length in [0.5,1.6,3.0]:
			check(Rules.atten(3.2,length,angle)>=0 and Rules.atten(3.2,length,angle)<=1,"survival stays a probability")
	check(Rules.stripe(0,20)>=0.9 and Rules.stripe(0,35)>=0.9,"both accepted probes satisfy stripe threshold")
	check(Rules.stripe(0,50)<0.9 and Rules.stripe(0,85)<0.9,"broad probes fail stripe threshold")
	# Every control changes an actual readout, and each UI domain boundary is finite.
	for floor_number in range(2,8):
		var lab=Explorer.new()
		root.add_child(lab)
		lab.configure(floor_number)
		lab.size=Vector2(850,850)
		await process_frame
		check(lab.readout.text.length()>80,"substantive explorer explanation F%d"%floor_number)
		check(lab.chart.size.y>=245,"chart allocated F%d"%floor_number)
		for key in lab.controls:
			var control=lab.controls[key]
			var original=control.value
			var before=lab.rendered_text
			control.value=original+control.step
			check(lab.rendered_text!=before,"interactive model responds F%d %s"%[floor_number,key])
			control.value=original
			for bound in [control.min_value,control.max_value]:
				control.value=bound
				check(not lab.rendered_text.to_lower().contains("nan") and not lab.rendered_text.to_lower().contains(" inf"),"finite readout boundary F%d %s"%[floor_number,key])
				await process_frame
			control.value=original
		lab.queue_free()
		await process_frame
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/case.json"))
	var answers=JSON.parse_string(FileAccess.get_file_as_string("res://tests/answers.json"))
	# Each newly introduced question must reject a representative misconception.
	var traps={7:{"process":"radiative","transition":"LLL","kinetic":1420,"threshold":920,"yield":0.4,"beam_change":"increases"},6:{"p_normal":13.53,"p_60":0.1353,"d95_normal":1.6,"d95_60":4.79,"sensitivity":"normal","lengths":"same"},5:{"gain":1,"offset":0,"observed_width":5,"resolved":"no"},4:{"snr":20,"dwell":2.5,"dose_limit":"unlimited"},3:{"limit_uncovered":0,"limit_zero":0,"limit_uniform":1},2:{"workup_excess":0,"scope_excess_u":0,"validation_kind":"experimental"},1:{"tool_map":"XPS","tool_states":"AES","tool_micro":"AES","claim_scope":"absolute"}}
	for f in range(7,0,-1):
		var state=Rules.fresh()
		state.floor=f
		state.inspected[str(f)]=[1,2,3]
		state.coverage=0.7
		state.map_acquired=true
		state.fit={"f":0.7,"t":2.4}
		state.validation={"f":0.2,"t":1.2}
		state.contamination_workup={"reviewed":true,"carbon_excess":0.5653,"standard_u_excess":0.01414213562}
		if f==3:
			Rules.acquire(state,0.75,0)
			Rules.acquire(state,1.6,60)
		check(Rules.validate(state,answers[str(f)],data.fields[str(f)]).ok,"new floor answers accepted F%d"%f)
		for key in traps[f]:
			var wrong=answers[str(f)].duplicate(true)
			wrong[key]=traps[f][key]
			check(not Rules.validate(state,wrong,data.fields[str(f)]).ok,"misconception rejected F%d %s"%[f,key])
	# The ungated lab must not grant case progress or mutate its measurements.
	var game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.state=Rules.fresh()
	var original_state=JSON.stringify(game.state.merged({"challenge": {}}, true))
	game._science_library()
	check(game.overlay.visible and not game.mouse_captured,"Science desk releases pointer")
	for f in range(1,8):
		game._read_science_floor(f)
		await process_frame
		check(game.dialog_body.get_child_count()>2,"ungated Science content F%d"%f)
	game._quantitative_checks()
	await process_frame
	await process_frame
	check(game.dialog_title.text=="Quantitative analysis and validation","course quantitative view opens")
	var report=JSON.parse_string(FileAccess.get_file_as_string("res://data/validation_summary.json"))
	check(report.passed==23 and report.rows.size()==23,"all independent comparisons included")
	var report_text=""
	for item in game.dialog_body.find_children("*","Label",true,false): report_text+=item.text+" "
	for item in game.dialog_body.find_children("*","RichTextLabel",true,false): report_text+=item.text+" "
	for fragment in ["2.40 nm","percentage points","normalized current-times-dwell","synthetic inputs"]:
		check(report_text.contains(fragment),"quantitative view defines "+fragment)
	var model_charts=game.dialog_body.find_children("*","Control",true,false).filter(func(node):return node.get_script()==load("res://scripts/chart.gd"))
	check(model_charts.size()==1 and model_charts[0].parameters.has("uniform_thickness"),"comparison chart contains uniform competitor")
	check(JSON.stringify(game.state.merged({"challenge": {}}, true))==original_state,"Science exploration never changes case progress")
	game.close_dialog()
	game.queue_free()
	await process_frame
	print("SCIENCE TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
