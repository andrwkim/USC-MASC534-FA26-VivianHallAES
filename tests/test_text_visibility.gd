extends SceneTree
## Regression for the blank evidence/notebook bug. Uses the actual Godot theme
## resolver, text layout and scroll containers, not just the stored strings.
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0

func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("TEXT VISIBILITY: "+message)

func luminance(color: Color) -> float:
	var linear=color.srgb_to_linear()
	return 0.2126*linear.r+0.7152*linear.g+0.0722*linear.b

func contrast(foreground: Color, background: Color) -> float:
	var a=luminance(foreground)
	var b=luminance(background)
	return (maxf(a,b)+0.05)/(minf(a,b)+0.05)

func verify_body(context: String) -> void:
	var labels=game.dialog_body.find_children("*","RichTextLabel",true,false)
	check(not labels.is_empty(),context+": has explanatory text widgets")
	var background=game.ui.theme.get_stylebox("panel","PanelContainer").bg_color
	for label in labels:
		if label.text.is_empty(): continue
		check(label.is_visible_in_tree(),context+": widget visible")
		check(label.get_theme_color("default_color").a>=0.99,context+": text opaque")
		check(contrast(label.get_theme_color("default_color"),background)>=4.5,context+": readable resolved color")
		check(label.size.x>=300.0 and label.size.y>0.0,context+": positive wrapped text size")
		check(label.get_content_height()<=label.size.y+2.0,context+": fit_content does not clip text")
		check(label.get_total_character_count()>0,context+": actual shaped characters present")
		check(label.selection_enabled,context+": evidence can be copied")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.state=Rules.fresh()
	game._notebook()
	await process_frame
	await process_frame
	verify_body("Empty notebook guidance")
	game.close_dialog()
	# Every clue on every floor must contain the exact archived data AND have a
	# readable resolved text color and a non-clipped text layout after wrapping.
	for floor_number in range(7,0,-1):
		game.state.floor=floor_number
		for index in range(1,4):
			game._inspect(index)
			await process_frame
			await process_frame
			var first=game.dialog_body.find_children("*","RichTextLabel",true,false)[0]
			check(first.text==game.data.clues[str(floor_number)][index-1][1],"Exact clue data F%d/%d" % [floor_number,index])
			verify_body("Clue F%d/%d" % [floor_number,index])
			game.close_dialog()
		game.state.hints[str(floor_number)]=3
		game._puzzle()
		await process_frame
		await process_frame
		verify_body("Method, options and hints F%d" % floor_number)
		check(game.dialog_body.find_children("*","RichTextLabel",true,false)[0].text==game.data.evidence[str(floor_number)],"Method card retained")
		if floor_number==4:
			game.probe.select(1)
			game._acquire_map()
			await process_frame
			await process_frame
			verify_body("Acquired raw map table")
			check(str(game.map_text.get_meta("raw_table_text", "")).contains("TILE") and str(game.map_text.get_meta("raw_table_text", "")).contains("1000"),"Raw map text present")
		if floor_number==3:
			game.scan_length.select(1)
			game.scan_angle.text="0"
			game._acquire_scan()
			await process_frame
			await process_frame
			verify_body("Follow-up measurement table")
		game.close_dialog()
	# Saved records from the previous release are plain strings; no migration or
	# restart should be necessary for those records to be readable after the fix.
	var note_count=game.state.notes.size()
	game.save_progress()
	game.state=Rules.fresh()
	game._load_progress()
	check(game.state.notes.size()==note_count,"All saved evidence survives reload")
	game._notebook()
	await process_frame
	await process_frame
	verify_body("Reloaded complete notebook")
	var notebook_text=""
	for label in game.dialog_body.find_children("*","RichTextLabel",true,false):
		notebook_text+=label.text+"\n"
	for floor_number in range(1,8):
		for record in game.data.clues[str(floor_number)]:
			check(notebook_text.contains(record[1]),"Notebook contains full clue: "+record[0])
	check(game.dialog_body.size.y>game.dialog_scroll.size.y,"Long notebook has scrollable content")
	# Button/check/input text states have their own Godot theme items, too.
	for type in ["Button","OptionButton","CheckBox"]:
		for state_color in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
			check(contrast(game.ui.theme.get_color(state_color,type),Color("e7f0f1"))>=4.5,"Readable "+type+" "+state_color)
	check(contrast(game.ui.theme.get_color("font_placeholder_color","LineEdit"),Color.WHITE)>=4.5,"Readable input placeholders")
	print("TEXT VISIBILITY TESTS: %d checks; %d failures" % [checks,failures])
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
