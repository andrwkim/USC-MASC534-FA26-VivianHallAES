extends SceneTree
const Rules=preload("res://scripts/case_rules.gd")
const Diagnosis=preload("res://scripts/diagnosis_rules.gd")
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("DIAGNOSIS: "+message)
func text_of(parent: Node) -> String:
	var text=""
	if parent is Label or parent is RichTextLabel:text+=parent.text+"\n"
	for child in parent.get_children():text+=text_of(child)
	return text
func _initialize() -> void:call_deferred("run")
func run() -> void:
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/case.json"))
	var answers=JSON.parse_string(FileAccess.get_file_as_string("res://tests/answers.json"))
	var benchmark=JSON.parse_string(FileAccess.get_file_as_string("res://validation/diagnostic_benchmarks.json"))
	var u=Diagnosis.combined_u(.01,.01)
	var results=[.6053-.04,u,(.6053-.04)/u,(.612-.6053)/u,(.240-.230)/Diagnosis.combined_u(.02,.02)]
	for i in range(results.size()):check(abs(results[i]-benchmark[i].independent)<1e-7,"independent workup reference "+benchmark[i].test)
	check(abs(.612-.6053)<3*u,"limited dose test is below declared threshold")
	check(.6053-.04>3*u,"unexpected C exceeds declared threshold")
	var s=Rules.fresh();s.floor=2;s.inspected["2"]=[1,2,3];s.fit={"f":.7,"t":2.4};s.coverage=.7
	var valid=Rules.validate(s,answers["2"],data.fields["2"])
	check(valid.ok and valid.updates.contamination_workup.reviewed,"complete workup accepted")
	var traps={"workup_excess":[.6053,56.53,0,"nan"],"scope_excess_u":[.02,0,"inf"],"scope_dose_check":["all_beam","never_beam"],"workup_oxygen":["unique_oxide","zero_oxygen"]}
	for key in traps:
		for value in traps[key]:
			var wrong=answers["2"].duplicate(true);wrong[key]=value
			var before=JSON.stringify(s)
			check(not Rules.validate(s,wrong,data.fields["2"]).ok,"unsupported workup rejected "+str(key)+"="+str(value))
			check(JSON.stringify(s)==before,"rejected workup leaves state unchanged")
	s.floor=1;s.inspected["1"]=[1,2,3];s.validation={"f":.2,"t":1.2}
	check(not Rules.validate(s,answers["1"],data.fields["1"]).ok,"final diagnosis requires reviewed floor-2 evidence")
	s.merge(valid.updates,true);s.floor=1
	valid=Rules.validate(s,answers["1"],data.fields["1"])
	check(valid.ok and valid.updates.report_ready,"supported diagnosis unlocks report")
	check(valid.updates.diagnosis.contaminant_class=="Carbon-rich surface residue","named contamination class recorded")
	check(abs(valid.updates.diagnosis.pre_coverage-.7)<1e-12 and abs(valid.updates.diagnosis.pre_overlayer_thickness_nm-2.4)<1e-12,"diagnosis uses accepted fit")
	for key in ["diagnosis_class","diagnosis_location","diagnosis_confidence","diagnosis_next"]:
		var wrong=answers["1"].duplicate(true);wrong.erase(key)
		check(not Rules.validate(s,wrong,data.fields["1"]).ok,"diagnosis cannot omit "+key)
		for field in data.fields["1"]:
			if field[0]!=key:continue
			for option in field[3]:
				if option[0]==answers["1"][key]:continue
				wrong=answers["1"].duplicate(true);wrong[key]=option[0]
				check(not Rules.validate(s,wrong,data.fields["1"]).ok,"alternative/overclaim rejected "+option[0])
	# Upgrade completed and partial scope saves without mutating their original.
	var old=Rules.fresh();old.version=3;old.floor=1;old.lowest=1;old.report_ready=true;old.escaped=true
	old.fit={"f":.7,"t":2.4};old.scans=[{"length":.75,"angle":0}]
	old.player=[1.0,1.0]
	for f in range(1,8):
		var key=str(f);old.completed[key]="old accepted record";old.inspected[key]=[1,2,3];old.hints[key]=2;old.attempts[key]=3;old.scope_checks[key]={"accepted":true};old.notes.append({"floor":f,"title":"Method card","text":"old method"})
	var before=JSON.stringify(old);var upgraded=Diagnosis.upgrade_scope_save(old)
	check(JSON.stringify(old)==before,"migration preserves source save object")
	check(upgraded.version==4 and upgraded.floor==2 and upgraded.lowest==2,"completed case reopens at workup")
	check(upgraded.completed.size()==5 and not upgraded.completed.has("2") and not upgraded.completed.has("1"),"earlier five lessons preserved; last two reopen")
	check(upgraded.scope_checks.size()==5 and not upgraded.report_ready and not upgraded.escaped,"old final approval cannot bypass diagnosis")
	check(upgraded.inspected.size()==5 and upgraded.notes.size()==5,"new final-floor evidence must be read")
	check(upgraded.fit==old.fit and upgraded.scans==old.scans and upgraded.hints["3"]==2 and upgraded.attempts["3"]==3,"existing first-five model/acquisition/hint progress preserved")
	check(not upgraded.has("player"),"migration avoids spawning at an obsolete final-floor location")
	old.floor=5;old.lowest=5;old.completed={"7":"done","6":"done"}
	upgraded=Diagnosis.upgrade_scope_save(old)
	check(upgraded.floor==5 and upgraded.lowest==5,"partial playthrough is not advanced to unseen workup")
	# Native final panels explain the defect and keep the exit as a separate action.
	var game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame
	game.auto_save.stop();s.merge(valid.updates,true);game.state=s
	check(game.SAVE_PATH.contains("contamination_v4"),"new case uses separate save")
	game.open_dialog("Review diagnosis");game._diagnosis_card(game.dialog_body);await process_frame
	var text=text_of(game.dialog_body)
	for fragment in ["Carbon-rich surface residue","70.0%","2.40 nm","0.5653","UNRESOLVED","NEXT:"]:
		check(text.contains(fragment),"readable final evidence summary "+fragment)
	check(not game.state.escaped,"viewing diagnosis does not clock out")
	game.close_dialog();game._finish();await process_frame
	check(game.state.escaped and text_of(game.dialog_body).contains("Carbon-rich surface residue"),"clock-out presents the supported contamination diagnosis")
	game.queue_free();await process_frame
	print("DIAGNOSIS TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
