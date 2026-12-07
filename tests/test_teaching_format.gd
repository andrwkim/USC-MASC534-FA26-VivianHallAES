extends SceneTree
## Real RichTextLabel layout verifies bundled image decoding, BBCode parsing,
## responsive equation sizing and preservation of answers while reading help.
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("TEACHING FORMAT: "+message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.state=Rules.fresh()
	for width in [360.0,850.0]:
		for key in game.data.equations:
			var item=game.data.equations[key]
			var texture=load(item.asset) as Texture2D
			check(texture!=null,"decodes "+key)
			if texture==null:continue
			var host=VBoxContainer.new()
			host.theme=game.ui.theme
			root.add_child(host)
			host.size=Vector2(width,0)
			var label=game._rich(host,"[img width=100%]"+item.asset+"[/img]")
			await process_frame
			await process_frame
			var expected=width*texture.get_height()/float(texture.get_width())
			check(label.bbcode_enabled,"math markup parsed "+key)
			check(not label.get_parsed_text().contains("[img"),"no raw image tag "+key)
			check(label.get_content_height()>=expected-2.0 and label.get_content_height()<=expected+24.0,"image height tracks column width %s/%s: %s vs %s"%[key,width,label.get_content_height(),expected])
			check(label.get_content_width()<=width+2.0,"formula fits column "+key)
			host.queue_free()
	for floor_number in range(7,0,-1):
		game.state.floor=floor_number
		game._puzzle()
		await process_frame
		var number_key=""
		for field in game.data.fields[str(floor_number)]:
			if field[2]=="number":number_key=field[0];break
		game.values[number_key].text="1.23"
		var toggle: Button
		for button in game.dialog_body.find_children("*","Button",true,false):
			if button.text=="Explain the physics, symbols and method":toggle=button;break
		check(toggle!=null,"teaching control F%d"%floor_number)
		toggle.pressed.emit()
		await process_frame
		await process_frame
		var notes=game.dialog_body.find_children("*","RichTextLabel",true,false).filter(func(label): return label.text==game.data.theory[str(floor_number)].text)
		check(notes.size()==1 and notes[0].is_visible_in_tree(),"teaching notes expanded F%d"%floor_number)
		check(game.values[number_key].text=="1.23","draft survives expansion F%d"%floor_number)
		for label in game.dialog_body.find_children("*","RichTextLabel",true,false):
			if label.bbcode_enabled:
				check(not label.get_parsed_text().contains("[b]") and not label.get_parsed_text().contains("[img"),"no leaked markup F%d"%floor_number)
				check(label.get_content_width()<=label.size.x+2.0,"full guide stays within reading column F%d"%floor_number)
		toggle.pressed.emit()
		await process_frame
		check(not notes[0].is_visible_in_tree(),"notes collapse F%d"%floor_number)
		check(game.values[number_key].text=="1.23","draft survives collapse F%d"%floor_number)
		game.close_dialog()
	# Existing collected notes refresh in place; titles/source IDs remain stable.
	game.state.notes=[{"floor":6,"title":game.data.clues["6"][0][0],"text":"old compact clue","source":{}}]
	game._refresh_record_sources()
	check(game.state.notes[0].text==game.data.clues["6"][0][1],"old notebook receives expanded explanation")
	game._notebook()
	await process_frame
	var notebook=game.dialog_body.find_children("*","RichTextLabel",true,false).filter(func(label): return label.text==game.data.clues["6"][0][1])
	check(notebook.is_empty()==false and notebook[0].bbcode_enabled,"refreshed notebook renders equations")
	print("TEACHING FORMAT TESTS: %d checks; %d failures"%[checks,failures])
	game.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
