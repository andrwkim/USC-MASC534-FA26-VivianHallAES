extends SceneTree
## Native walk-in cabin, raycast buttons, lock rules, ride/input transitions,
## physical doors, auto-navigation and cabin save/reload.
const Rules=preload("res://scripts/case_rules.gd")
var game
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("ELEVATOR: "+message)
func frames(count: int) -> void:
	for _i in range(count):await physics_frame
func key(code: int,pressed: bool) -> void:
	var event=InputEventKey.new();event.keycode=code;event.physical_keycode=code;event.pressed=pressed
	Input.parse_input_event(event)
func point_at(number: int) -> void:
	var target=game.elevator.get_node("FloorButton%d"%number).global_position
	var offset=target-game.player.global_position
	game.player.rotation.y=atan2(-offset.x,-offset.z)
	game.player.camera.look_at(target,Vector3.UP)
func wait_for_ride() -> void:
	var count=0
	while game.elevator_in_transit and count<600:
		count+=1;await process_frame
	check(not game.elevator_in_transit and not game.busy,"ride finishes without a stuck busy state")
func wait_for_panel() -> void:
	var count=0
	while not game.overlay.visible and count<2000:
		count+=1;await physics_frame
	check(game.overlay.visible,"auto-walk reaches physical lift and opens controls")
func _initialize() -> void:call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate();root.add_child(game);await process_frame
	game.auto_save.stop();game.state=Rules.fresh()
	# Every level has a complete physical cabin without changing the case evidence.
	for f in range(7,0,-1):
		game.state.floor=f;game._build_floor(false);game._refresh_ui();await frames(2)
		check(game.floor_scene.has_node("Elevator/CabinFloorBody"),"solid cabin floor F%d"%f)
		check(not game.floor_scene.has_node("RearWallBody"),"rear entrance is open F%d"%f)
		check(game.floor_scene.has_node("LiftOpeningWallLeftBody") and game.floor_scene.has_node("LiftOpeningWallRightBody"),"rear wall keeps solid sides F%d"%f)
		check(game.elevator.doors_open,"waiting doors open F%d"%f)
		for number in range(1,8):
			check(game.elevator.has_node("FloorButton%d/Hitbox/Collision"%number),"native floor button F%d/%d"%[f,number])
		check(game.can_stand(Vector2(5.5,12.6)),"cabin navigation allowed F%d"%f)
		check(not game.can_stand(Vector2(2,12)) and not game.can_stand(Vector2(5.5,15)),"navigation remains bounded outside cabin")
		check(not game.route_to(Vector2(5.5,9.8),Vector2(5.5,12.6)).is_empty(),"navigation crosses new opening F%d"%f)
		check(game.elevator_station_index()==(5 if f==1 else 4),"correct lift station index F%d"%f)
	game.state=Rules.fresh();game._build_floor(false);game._refresh_ui();await frames(3)
	check(not game.elevator.press_floor(6) and not game.busy,"locked physical button cannot start ride")
	check(not game.elevator.press_floor(7),"current-floor button cannot start ride")
	game._ride_elevator(0);game._ride_elevator(8)
	check(not game.busy and game.state.floor==7,"invalid destinations rejected")
	game._elevator();await process_frame
	check(game.dialog_title.text=="Step inside the elevator" and game.state.floor==7,"external use asks player to enter")
	game.close_dialog()
	game.state.lowest=6;game._refresh_ui()
	game.player.position=Vector3(5.5,.08,12.65);game.player.rotation.y=0;game.player.camera.rotation=Vector3.ZERO
	await frames(4)
	check(game.elevator.inside(game.player.global_position),"player can occupy cabin")
	game._elevator();await process_frame
	check(game.elevator_floor_buttons.size()==7,"accessible panel lists seven floors")
	for number in range(1,8):
		check(game.elevator_floor_buttons[number].disabled==(number!=6),"panel matches unlocked/current rule floor %d"%number)
	game.close_dialog();point_at(6);await frames(2)
	check(game.elevator.aimed_floor(game.player.camera)==6,"crosshair ray reaches physical floor 6 button")
	var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
	game._unhandled_input(click)
	check(game.elevator_in_transit and game.busy,"physical left click starts ride")
	check(not game.player.enabled and not game.mouse_captured and game.transit_label.visible,"ride pauses player and displays status")
	var position=game.player.global_position
	key(KEY_W,true);key(KEY_SHIFT,true)
	var jump=InputEventKey.new();jump.physical_keycode=KEY_SPACE;jump.pressed=true;game.player._unhandled_input(jump)
	game._set_mouse_capture(true);game._request_floor(7)
	await frames(3)
	check(game.player.global_position.distance_to(position)<0.001 and not game.player.enabled,"movement and jump cannot escape ride")
	key(KEY_W,false);key(KEY_SHIFT,false)
	await wait_for_ride()
	check(game.state.floor==6 and game.elevator.inside(game.player.global_position),"arrives inside destination cabin")
	check(game.elevator.current_floor==6 and game.elevator.doors_open,"arrival display and open doors match floor")
	check(game.player.enabled and game.mouse_captured and not game.transit_label.visible,"arrival restores exploration")
	await frames(6);key(KEY_W,true);await frames(60);key(KEY_W,false)
	check(game.player.global_position.z<10.65 and game.player.global_position.y>-.2,"can walk out through open doors onto lab floor")
	await frames(2)
	game._request_floor(7)
	check(game.state.floor==6 and not game.elevator_in_transit,"sidebar does not teleport from lab")
	await wait_for_panel()
	check(game.elevator.inside(game.player.global_position),"automatic route actually enters cabin")
	game.elevator_floor_buttons[7].pressed.emit();await wait_for_ride()
	check(game.state.floor==7,"accessible floor button completes return ride")
	# E uses the same physical raycast button as clicking.
	point_at(6);await frames(2)
	var interact=InputEventKey.new();interact.physical_keycode=KEY_E;interact.pressed=true
	game.player._unhandled_input(interact)
	check(game.elevator_in_transit,"E on a physical button starts ride")
	await wait_for_ride();check(game.state.floor==6,"E arrives at selected floor")
	# Lobby has both an independent front exit and a rear cabin.
	game.state.floor=1;game.state.lowest=1;game._build_floor(false);game._refresh_ui();await frames(3)
	check(game.room().stations.size()==8 and game.station_names()[4]=="Front exit" and game.station_names()[5]=="Walk into elevator","lobby separates exit and elevator")
	game._front_exit();await process_frame
	var clock_button: Button
	for button in game.dialog_body.find_children("*","Button",true,false):
		if button.text=="Clock out and go home":clock_button=button
	check(clock_button!=null and clock_button.disabled,"lobby lift does not bypass final diagnosis/exit rule")
	game.close_dialog();game.travel(5);await wait_for_panel()
	check(game.dialog_title.text=="Elevator / floor 1","lobby rear station opens lift controls")
	check(not game.elevator_floor_buttons[7].disabled and game.elevator_floor_buttons[1].disabled,"lobby can revisit unlocked upper floors")
	game.close_dialog();game.save_progress();game.state=Rules.fresh();game._load_progress();game._build_floor(false);await frames(3)
	check(game.state.floor==1 and game.elevator.inside(game.player.global_position),"saved cabin position restores normally")
	# Closed door panels are physical; opening them restores passage.
	game.player.position=Vector3(5.5,.08,11.85);game.player.rotation.y=0;game.player.camera.rotation=Vector3.ZERO
	game.elevator.set_doors_open(false);await frames(4)
	key(KEY_W,true);await frames(35);key(KEY_W,false)
	check(game.player.global_position.z>11.1,"closed sliding doors block the native player")
	game.elevator.set_doors_open(true);await frames(3)
	key(KEY_W,true);await frames(50);key(KEY_W,false)
	check(game.player.global_position.z<10.65,"open sliding doors permit exit")
	game.queue_free();await process_frame
	print("ELEVATOR TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
