extends SceneTree
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("BUILDING ACCESS: "+message)
func press(key: int) -> void:
	var event=InputEventKey.new()
	event.physical_keycode=key
	event.pressed=true
	game._input(event)
func settle() -> void:
	await process_frame
	await process_frame
	await process_frame
func _initialize() -> void:call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await settle()
	game.auto_save.stop()
	game.state=Rules.fresh()
	game._build_floor(false)
	var original=JSON.stringify(game.state.merged({"challenge": {}}, true))
	check(not game.access_panel.visible,"starts closed with existing save too")
	check(game.access_tab.is_visible_in_tree(),"tab remains visible")
	check(game.access_tab.size.x<=100,"collapsed strip is narrow")
	check(game.ui.get_global_rect().encloses(game.access_tab.get_global_rect()),"tab on screen")
	press(KEY_B)
	await settle()
	check(game.access_panel.visible and game.access_tab.button_pressed,"B opens tab")
	check(not game.mouse_captured and not game.player.enabled,"open menu releases cursor and pauses walking")
	check(not game.resume_button.visible,"resume overlay stays out of menu")
	check(game.access_panel.size.x>=280,"full panel width restored")
	check(game.ui.get_global_rect().encloses(game.access_panel.get_global_rect()),"expanded panel fits viewport")
	check(game.station_buttons[0].is_visible_in_tree(),"station shortcuts available")
	check(game.night_visibility.is_visible_in_tree(),"lighting settings available")
	press(KEY_B)
	await settle()
	check(not game.access_panel.visible and game.mouse_captured,"B closes and resumes prior exploration")
	check(not game.access_tab.button_pressed,"tab state synchronized")
	game._set_mouse_capture(false)
	game.access_tab.pressed.emit()
	await settle()
	check(game.access_panel.visible,"click opens tab")
	game.access_tab.pressed.emit()
	check(not game.access_panel.visible and not game.mouse_captured,"click close preserves prior free cursor")
	game._set_mouse_capture(true)
	press(KEY_B);press(KEY_ESCAPE)
	check(not game.access_panel.visible and game.mouse_captured,"Esc closes access and resumes")
	press(KEY_B);press(KEY_M)
	check(not game.access_panel.visible and game.mouse_captured,"M resumes and closes menu")
	press(KEY_B)
	var scroll=game.access_panel.get_child(0)
	scroll.scroll_vertical=100
	await settle()
	var old_scroll=scroll.scroll_vertical
	press(KEY_B);press(KEY_B)
	await settle()
	check(scroll.scroll_vertical==old_scroll,"scroll position retained")
	game.travel(1)
	check(not game.access_panel.visible and game.player.enabled,"station shortcut closes menu and starts walking")
	game.player.route.clear()
	check(JSON.stringify(game.state.merged({"challenge": {}}, true))==original,"menu never alters case progress")
	game._inspect(1)
	await settle()
	press(KEY_B)
	check(game.overlay.visible and not game.access_panel.visible,"B does not disrupt a clue")
	game.close_dialog()
	game._toggle_calculator()
	press(KEY_B)
	check(game.calculator.visible and not game.access_panel.visible,"B typed in calculator cannot open menu")
	game._toggle_calculator()
	for floor_number in range(7,0,-1):
		game.state.floor=floor_number
		game._build_floor(false)
		game._refresh_ui()
		press(KEY_B)
		await settle()
		check(game.access_panel.visible,"menu available F%d"%floor_number)
		check(game.station_buttons[0].text==game.data.main_stations[str(floor_number)],"correct floor content F%d"%floor_number)
		press(KEY_B)
	game.queue_free()
	await process_frame
	print("BUILDING ACCESS TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
