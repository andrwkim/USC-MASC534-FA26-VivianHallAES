extends SceneTree
## Native-engine input state and presentation regressions. No OS mouse needed.
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("PRESENTATION/INPUT: "+message)
func press(key: int) -> void:
	var event=InputEventKey.new()
	event.physical_keycode=key
	event.pressed=true
	game._input(event)
func motion(x: float,y: float) -> void:
	var event=InputEventMouseMotion.new()
	event.screen_relative=Vector2(x,y)
	event.relative=Vector2(x,y)
	event.button_mask=0
	game.player._unhandled_input(event)
func flat_text(parent: Node) -> String:
	var text=""
	if parent is Label or parent is RichTextLabel: text+=parent.text+"\n"
	for child in parent.get_children(): text+=flat_text(child)
	return text
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.state=Rules.fresh()
	game._build_floor(false)
	check(game.mouse_captured,"starts captured")
	check(game.player.enabled and game.reticle.visible,"exploration active and crosshair visible")
	var center=game.reticle.get_global_rect().get_center()
	check(center.distance_to(game.ui.size/2.0)<2.0,"crosshair centered on capture point")
	var yaw=game.player.rotation.y
	var pitch=game.player.camera.rotation.x
	motion(24,-12)
	check(not is_equal_approx(yaw,game.player.rotation.y),"mouse yaw without dragging")
	check(not is_equal_approx(pitch,game.player.camera.rotation.x),"mouse pitch without dragging")
	press(KEY_ESCAPE)
	check(not game.mouse_captured,"Esc releases cursor")
	check(not game.player.enabled and not game.reticle.visible,"free-cursor mode pauses movement")
	check(game.resume_button.visible,"visible resume action")
	check(game.ui.get_global_rect().encloses(game.resume_button.get_global_rect()),"resume button is on screen")
	yaw=game.player.rotation.y
	motion(24,0)
	check(is_equal_approx(yaw,game.player.rotation.y),"free cursor does not turn camera")
	press(KEY_M)
	check(game.mouse_captured and game.player.enabled,"M recaptures")
	press(KEY_N)
	check(game.overlay.visible and not game.player.enabled,"N opens notebook and disables player")
	check(not game.mouse_captured,"notebook releases cursor")
	check(not game.resume_button.visible,"resume overlay hidden behind notebook")
	press(KEY_ESCAPE)
	check(not game.overlay.visible and game.player.enabled,"Esc closes notebook")
	check(game.mouse_captured,"closing notebook recaptures")
	for i in range(1,4):
		game._inspect(i)
		await process_frame
		await process_frame
		check(not game.mouse_captured,"clue releases pointer")
		var cards=game.dialog_body.find_children("*","PanelContainer",true,false)
		check(not cards.is_empty(),"clue styled as an evidence card")
		var text=flat_text(game.dialog_body)
		check(text.contains(game.data.clues["7"][i-1][1]),"complete clue data preserved")
		check(text.contains("EXHIBIT"),"evidence stamp present")
		if i==1:
			check(text.contains("core") and text.contains("vacancy"),"new emission record explains the core vacancy")
		game.close_dialog()
		check(game.mouse_captured,"closing clue resumes continuous look")
	game._puzzle()
	await process_frame
	await process_frame
	var text=flat_text(game.dialog_body)
	check(text.contains("01 / ANALYZE") and text.contains("02 / YOUR ANALYSIS"),"puzzle section hierarchy")
	check(text.contains("03 / CHECK & CONTINUE"),"submission section labeled")
	check(game.dialog_title.get_theme_font_size("font_size")>game.ui.theme.default_font_size,"larger document title")
	var rich=game.dialog_body.find_children("*","RichTextLabel",true,false)[0]
	check(rich.get_theme_font_size("normal_font_size")>=18,"comfortable body size")
	check(rich.get_theme_constant("line_separation")>=4,"increased line spacing")
	var yaw_before=game.player.rotation.y
	motion(50,50)
	check(is_equal_approx(yaw_before,game.player.rotation.y),"forms cannot move camera")
	press(KEY_M)
	check(game.overlay.visible and not game.mouse_captured,"M does not steal focus from form")
	game.close_dialog()
	game._focus_lost()
	check(not game.mouse_captured and not game.player.enabled,"focus loss safely releases")
	game._focus_returned()
	check(game.mouse_captured,"returning to exploring window restores capture")
	game.external_dialog_open=true
	game._set_mouse_capture(true)
	check(not game.mouse_captured and not game.player.enabled,"external file picker overrides capture")
	game.external_dialog_open=false
	game._set_mouse_capture(true)
	# Closing a real Godot file-picker node restores the previous exploration or
	# panel context, without writing a file during this test.
	game._export()
	check(game.external_dialog_open and not game.mouse_captured,"file picker releases mouse")
	var picker=game.ui.get_children().filter(func(node): return node is FileDialog)[0]
	picker.canceled.emit()
	await process_frame
	check(not game.external_dialog_open and game.mouse_captured,"cancel export resumes exploration")
	game._notebook()
	game._export()
	picker=game.ui.get_children().filter(func(node): return node is FileDialog)[0]
	picker.canceled.emit()
	await process_frame
	check(game.overlay.visible and not game.mouse_captured and not game.player.enabled,"cancel export inside notebook keeps reading mode")
	game.close_dialog()
	game.state.floor=4
	game.state.inspected["4"]=[1,2,3]
	game._puzzle()
	game.probe.select(1)
	game._acquire_map()
	await process_frame
	await process_frame
	check(game.table_host.get_child_count()==1,"native map grid exists")
	var grid=game.table_host.get_child(0)
	check(grid.columns==5 and grid.get_child_count()==55,"map grid contains all ten records plus headers")
	check(grid.get_global_rect().end.x<=game.dialog_scroll.get_global_rect().end.x+2.0,"table columns fit the reading panel")
	var maptext=flat_text(grid)
	for row in game.data.map_rows:
		for value in row: check(maptext.contains(str(value)),"map value retained")
	game.close_dialog()
	game._set_mouse_capture(false)
	game.travel(0)
	check(game.player.enabled and game.mouse_captured,"auto-walk captures and resumes from sidebar")
	print("PRESENTATION / MOUSE TESTS: %d checks; %d failures" % [checks,failures])
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
