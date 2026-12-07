extends SceneTree
## Physical evidence, source provenance and compatible notebook attribution.
## Run sequentially with the other suites: inspecting a record exercises saves.
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("LAB RECORDS: "+message)
func flat_text(parent: Node) -> String:
	var result=""
	if parent is Label or parent is RichTextLabel: result+=parent.text+"\n"
	for child in parent.get_children(): result+=flat_text(child)
	return result
func luminance(c: Color) -> float:
	var linear=c.srgb_to_linear()
	return linear.r*0.2126+linear.g*0.7152+linear.b*0.0722
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.auto_save.stop()
	game.state=Rules.fresh()
	var kinds={}
	var physical_count=0
	var computer_count=0
	for f in range(7,0,-1):
		game.state.floor=f
		game._build_floor(false)
		game._refresh_ui()
		await process_frame
		var main_desk=game.floor_scene.get_node("StationDesk0")
		if game.data.main_surfaces[str(f)]=="computer":
			check(main_desk.has_node("Display"),"appropriate analysis computer retained F%d"%f)
			computer_count+=1
		else:
			check(not main_desk.has_node("Display") and main_desk.has_node("EvidenceObject"),"worksheet or report replaces main monitor F%d"%f)
		for i in range(1,4):
			var a=game.data.artifacts[str(f)][i-1]
			kinds[a.kind]=true
			var desk=game.floor_scene.get_node("StationDesk%d"%i)
			check(not desk.has_node("Display") and not desk.has_node("MonitorHousing") and not desk.has_node("Keyboard"),"physical evidence is not another computer F%d/%d"%[f,i])
			var prop=desk.get_node_or_null("EvidenceObject")
			check(prop!=null and prop.get_meta("evidence_kind")==a.kind,"native prop matches record medium F%d/%d"%[f,i])
			if prop:
				physical_count+=1
				check(prop.find_children("*","MeshInstance3D",true,false).size()>=5,"substantive physical model F%d/%d"%[f,i])
				check(prop.get_meta("record_id")==a.record_id,"physical tag identifies correct source F%d/%d"%[f,i])
			check(game.floor_scene.get_node("StationLabel%d"%i).text==a.title,"world label agrees F%d/%d"%[f,i])
			check(game.station_names()[i]==a.title and game.station_buttons[i].text==a.title,"sidebar agrees F%d/%d"%[f,i])
			check(game.interaction_prompt(i).begins_with("Inspect " if a.kind=="sample_tray" else "Read "),"contextual interaction verb")
			game._inspect(i)
			await process_frame
			await process_frame
			var card=game.dialog_body.get_child(0)
			check(card.get_meta("artifact_source").record_id==a.record_id,"attributed reading panel")
			var all_text=flat_text(card)
			for key in ["location","record_id","date","author","source","status","archive"]:
				check(all_text.contains(a[key]),"visible source metadata "+key)
			check(all_text.contains("Synthetic teaching record"),"synthetic records distinguished from real lab records")
			var scientific=card.find_children("*","RichTextLabel",true,false)[0]
			check(scientific.text==game.data.clues[str(f)][i-1][1],"complete science and added annotation remain selectable")
			var bg=card.get_theme_stylebox("panel").bg_color
			var fg=scientific.get_theme_color("default_color")
			check((maxf(luminance(bg),luminance(fg))+0.05)/(minf(luminance(bg),luminance(fg))+0.05)>=4.5,"actual source-paper contrast")
			var note=game.state.notes[-1]
			check(note.source.record_id==a.record_id and note.title==a.title,"notebook retains full source attribution")
			check(not game.mouse_captured,"paper reading releases pointer")
			game.close_dialog()
			check(desk.has_node("EvidenceObject") and game.mouse_captured,"original stays in place; closing resumes exploration")
	check(kinds.size()==8 and physical_count==21,"eight physical forms across all 21 records")
	check(computer_count==4,"only four main analysis/acquisition computers")
	# Simulate the previous science edition's notes without writing a fixture file.
	game.state=Rules.fresh()
	game.state.floor=3
	game.state.lowest=3
	game.state.completed={"7":true,"6":true,"5":true,"4":true}
	game.state.inspected={"7":[1,2,3],"3":[1]}
	game.state.attempts={"3":2}
	for f in range(1,8):
		var a=game.data.artifacts[str(f)][0]
		game.state.notes.append({"floor":f,"title":a.legacy_title,"text":"Legacy clue payload"})
	var accepted_payload=JSON.stringify({"accepted_answers":{"f":0.7,"t":2.4},"fit":{"f":0.7,"t":2.4}})
	game.state.notes.append({"floor":3,"title":"Accepted investigation results","text":accepted_payload})
	game.save_progress()
	game.state=Rules.fresh()
	game._load_progress()
	check(game.state.floor==3 and game.state.lowest==3 and game.state.completed.size()==4,"attribution update preserves progress")
	check(game.state.attempts["3"]==2 and game.state.inspected["7"].size()==3,"attempt and collection counts preserved")
	for f in range(1,8):
		var note=game.state.notes[f-1]
		check(note.title==game.data.artifacts[str(f)][0].title and note.source.kind==game.data.artifacts[str(f)][0].kind,"legacy source title attributed F%d"%f)
	check(game.state.notes[-1].text==accepted_payload,"accepted analysis is not rewritten")
	var before=JSON.stringify(game.state)
	game._refresh_record_sources()
	check(JSON.stringify(game.state)==before,"migration idempotent; no duplicate notes")
	game._notebook()
	await process_frame
	await process_frame
	check(flat_text(game.dialog_body).contains("SOURCE:") and flat_text(game.dialog_body).contains("CAL-05") and flat_text(game.dialog_body).contains("PROBE-04"),"notebook uses migrated per-source metadata")
	game.close_dialog()
	game.queue_free()
	await process_frame
	print("LAB RECORD TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
