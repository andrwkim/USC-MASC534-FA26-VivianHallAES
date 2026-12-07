extends SceneTree
## Native sidecar integration: nested panels, input capture, text layout,
## draft preservation, working equations, history and unchanged case state.
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("CALCULATOR UI: "+message)
func press(key: int) -> void:
	var event=InputEventKey.new()
	event.physical_keycode=key
	event.pressed=true
	game._input(event)
func wait_layout() -> void:
	await process_frame
	await process_frame
	await process_frame
func _initialize() -> void:call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await wait_layout()
	game.auto_save.stop()
	game.state=Rules.fresh()
	game._build_floor(false)
	check(not game.calculator.visible,"calculator starts hidden")
	check(game.mouse_captured,"normal exploration starts captured")
	var original=JSON.stringify(game.state.merged({"challenge": {}}, true))
	press(KEY_F2)
	await wait_layout()
	var calc=game.calculator
	check(calc.visible,"F2 opens")
	check(not game.player.enabled and not game.mouse_captured,"calculator pauses movement and releases mouse")
	check(not game.resume_button.visible,"resume control cannot obscure calculator")
	check(calc.get_global_rect().encloses(calc.panel.get_global_rect()),"calculator starts within viewport: root %s; panel %s"%[calc.get_global_rect(),calc.panel.get_global_rect()])
	press(KEY_N)
	check(not game.overlay.visible,"typing n in calculator cannot open notebook")
	calc.mode.select(0)
	calc._update_mode()
	calc.expression.clear()
	for token in ["7","+","8","="]:
		for button in calc.general_host.find_children("*","Button",true,false):
			if button.text==token:button.pressed.emit();break
	check(abs(calc.ans-15.0)<0.00000001,"on-screen keypad enters and evaluates")
	calc.expression.text="123"
	calc.expression.caret_column=3
	for button in calc.general_host.find_children("*","Button",true,false):
		if button.text=="Backspace":button.pressed.emit();break
	check(calc.expression.text=="12","on-screen backspace edits preceding digit")
	calc.size=Vector2(1100,700)
	await wait_layout()
	check(calc.get_global_rect().encloses(calc.panel.get_global_rect()),"calculator stays inside resized surface")
	calc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await wait_layout()
	calc.expression.text="cos(60)"
	calc.calculate_expression()
	await wait_layout()
	check(calc.last_results.size()==1 and abs(calc.ans-0.5)<0.00000001,"degree-mode arithmetic")
	calc.expression.text="ln(exp(2))"
	calc.calculate_expression()
	check(abs(calc.ans-2.0)<0.00000001,"scientific functions")
	var saved_history=calc.history.size()
	press(KEY_F2)
	check(not calc.visible and game.mouse_captured,"F2 closes and restores exploring")
	press(KEY_F2)
	check(calc.expression.text=="ln(exp(2))" and calc.history.size()==saved_history,"entry and history survive hide")
	press(KEY_ESCAPE)
	check(not calc.visible and game.mouse_captured,"Esc closes calculator first")
	check(JSON.stringify(game.state.merged({"challenge": {}}, true))==original,"calculator does not change specimen/progress")
	# Free-cursor mode stays free when a calculator opened from it is dismissed.
	game._set_mouse_capture(false)
	press(KEY_F2);press(KEY_ESCAPE)
	check(not game.mouse_captured,"free cursor restored")
	game._set_mouse_capture(true)
	# All seven answer forms remain alive while calculating; no modal rebuild.
	for f in range(7,0,-1):
		game.state.floor=f
		game._puzzle()
		await wait_layout()
		var number_key=""
		for field in game.data.fields[str(f)]:
			if field[2]=="number":number_key=field[0];break
		var entry=game.values[number_key]
		entry.text="1.23"
		game.dialog_scroll.scroll_vertical=100
		var saved_scroll=game.dialog_scroll.scroll_vertical
		press(KEY_F2)
		await wait_layout()
		check(calc.visible and game.overlay.visible,"sidecar over form F%d"%f)
		check(calc.current_floor==f and int(calc.tool_schema(calc.selected_tool).floor)==f,"floor-appropriate tool F%d"%f)
		calc.mode.select(1);calc._update_mode()
		check(is_instance_valid(entry) and entry.text=="1.23","typed answer kept F%d"%f)
		check(game.dialog_scroll.scroll_vertical==saved_scroll,"underlying reading position kept F%d"%f)
		calc.panel.position=Vector2(-900,-900);calc._clamp_position()
		check(calc.panel.position.x>=8 and calc.panel.position.y>=8,"drag clamp top/left")
		calc.panel.position=Vector2(100000,100000);calc._clamp_position()
		check(calc.get_global_rect().encloses(calc.panel.get_global_rect()),"drag clamp bottom/right")
		press(KEY_ESCAPE)
		check(not calc.visible and game.overlay.visible and not game.mouse_captured,"Esc keeps question open F%d"%f)
		check(entry.text=="1.23","answer survives dismiss F%d"%f)
		game.close_dialog()
	# Real tool fields, error recovery and persistence across tool selection.
	press(KEY_F2)
	calc.mode.select(1);calc._update_mode()
	calc.select_tool("calibration")
	for key in {"true1":"500","display1":"512","true2":"1500","display2":"1524"}:calc.formula_fields[key].text={"true1":"500","display1":"512","true2":"1500","display2":"1524"}[key]
	calc.calculate_tool()
	await wait_layout()
	check(calc.last_results.size()==2,"calibration tool outputs")
	check(abs(calc.last_results[0].value-1.012)<0.0000000001,"gain is not rounded internally")
	calc._use_answer(calc.last_results[0].value)
	calc.select_tool("correct")
	for key in {"display":"937.040","gain":"ans","offset":"6","beam":"3000"}:calc.formula_fields[key].text={"display":"937.040","gain":"ans","offset":"6","beam":"3000"}[key]
	calc.calculate_tool()
	check(abs(calc.last_results[0].value-920)<0.000001,"full-precision gain chains through ans")
	calc.select_tool("calibration")
	check(calc.formula_fields.display1.text=="512","tool inputs retained across switching")
	calc.select_tool("escape")
	for key in {"z":"3.2","length":"0","angle":"60","fraction":"0.95"}:calc.formula_fields[key].text={"z":"3.2","length":"0","angle":"60","fraction":"0.95"}[key]
	calc.calculate_tool()
	check(calc.last_results.is_empty() and calc.status.text.contains("positive"),"invalid input clears stale result and explains")
	calc.formula_fields.length.text="1.6"
	calc.degrees.select(1)
	calc.calculate_tool()
	check(calc.last_results.size()==3,"recover after invalid input")
	check(abs(calc.last_results[0].value-exp(-4))<0.000000001,"guided angle stays degrees even when scientific mode is RAD")
	# Every tool can be laid out without horizontal scrolling or raw markup.
	for tool in calc.tools:
		calc.select_tool(tool.id)
		await wait_layout()
		check(calc.formula_fields.size()==tool.fields.size(),"fields shown "+tool.id)
		check(calc.scroll.get_h_scroll_bar().max_value<=calc.scroll.size.x+2,"no horizontal overflow "+tool.id)
		for rich in calc.tool_host.find_children("*","RichTextLabel",true,false):
			check(not rich.get_parsed_text().contains("[img"),"formula parsed "+tool.id)
			check(rich.get_content_width()<=rich.size.x+2,"formula fits "+tool.id)
		for label in calc.tool_host.find_children("*","Label",true,false):check(label.get_line_count()>0,"tool text shaped "+tool.id)
	var dialog=game.dialog_body
	press(KEY_ESCAPE)
	game._inspect(1)
	await wait_layout()
	var clue=game.dialog_body.find_children("*","RichTextLabel",true,false)[0]
	press(KEY_F2);press(KEY_ESCAPE)
	check(game.overlay.visible and is_instance_valid(clue),"clue stays open after calculator")
	check(clue.text==game.data.clues[str(int(game.state.floor))][0][1],"clue content preserved")
	game.close_dialog()
	game.queue_free()
	await process_frame
	print("CALCULATOR UI TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
