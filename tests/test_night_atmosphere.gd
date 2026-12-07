extends SceneTree
## Native lighting/input/clearance regression. This does not replace a GPU
## screenshot review: it checks real nodes, materials, bounds and reading themes.
const Rules=preload("res://scripts/case_rules.gd")
const Night=preload("res://scripts/night_atmosphere.gd")
var game
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("NIGHT ATMOSPHERE: "+message)
func luminance(c: Color) -> float:
	var v=c.srgb_to_linear()
	return 0.2126*v.r+0.7152*v.g+0.0722*v.b
func contrast(a: Color,b: Color) -> float:
	return (maxf(luminance(a),luminance(b))+0.05)/(minf(luminance(a),luminance(b))+0.05)
func geometry(root_node: Node) -> Array:
	var list=[]
	for shape in root_node.find_children("*","CollisionShape3D",true,false):list.append([str(root_node.get_path_to(shape)),shape.global_transform,shape.shape.get_rid()])
	return list
func f_key() -> void:
	var event=InputEventKey.new()
	event.physical_keycode=KEY_F
	event.pressed=true
	game._unhandled_input(event)
func _initialize() -> void:call_deferred("run")
func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.auto_save.stop()
	game.state=Rules.fresh()
	check(game.night_environment.ambient_light_energy<=0.25,"night ambient below former daylight")
	check(luminance(game.night_environment.background_color)<0.03,"dark exterior background")
	check(game.flashlight.get_parent()==game.player.camera and game.flashlight.visible,"usable camera-mounted light starts on")
	check(game.flashlight.shadow_enabled,"flashlight casts directional shadows")
	var source=JSON.stringify(game.state.merged({"challenge": {}}, true))
	f_key();check(not game.flashlight.visible,"F turns flashlight off")
	f_key();check(game.flashlight.visible,"F restores flashlight")
	game._inspect(1)
	f_key();check(game.flashlight.visible,"typing inside a clue does not change flashlight")
	game.close_dialog()
	game._toggle_calculator()
	f_key();check(game.flashlight.visible,"calculator input cannot toggle flashlight")
	game._toggle_calculator()
	game.night_visibility.value=0.45
	check(is_equal_approx(game.night_environment.ambient_light_energy,0.45),"visibility slider raises only world fill")
	game.night_visibility.value=0.2
	game._toggle_ambience();check(not game.ambience_enabled,"room hum can be muted")
	game._toggle_ambience();check(game.ambience_enabled,"room hum can be restored")
	check(game.ambience.volume_db<=-20,"quiet default ambience level")
	# Clear the note deliberately collected for the text-input check above.
	game.state=Rules.fresh()
	var unchanged=JSON.stringify(game.state.merged({"challenge": {}}, true))
	for n in range(1,8):
		var scene=load("res://scenes/floors/Floor%d.tscn"%n).instantiate()
		root.add_child(scene)
		await process_frame
		var before=geometry(scene)
		Night.dress(scene,n)
		check(geometry(scene)==before,"collision shapes and transforms unchanged F%d"%n)
		var set=scene.get_node("AfterHoursSet")
		check(set.find_children("*","CollisionShape3D",true,false).is_empty(),"set dressing cannot block walking F%d"%n)
		check(set.find_children("*","SpotLight3D",true,false).size()==2,"two ceiling pools F%d"%n)
		check(set.find_children("*","OmniLight3D",true,false).size()==5,"four task lights and cabin light F%d"%n)
		var on=0
		for i in range(6):
			var fixture=scene.get_node("CeilingLight%d"%i)
			if fixture.material_override.emission_enabled:on+=1
		check(on==2,"most ceiling fixtures are off F%d"%n)
		for id in ["SkyWindow0","SkyWindow2"]:
			check(scene.get_node(id).material_override is ShaderMaterial,"night skyline window F%d/%s"%[n,id])
		var opening=AABB(Vector3(4.75,0.10,10.85),Vector3(1.5,2.55,0.30))
		var blocked=[]
		for mesh in scene.find_children("*","MeshInstance3D",true,false):
			if mesh.is_visible_in_tree() and (mesh.global_transform*mesh.get_aabb()).intersects(opening):blocked.append(str(mesh.name))
		check(blocked.is_empty(),"dressed elevator doorway visibly clear F%d: %s"%[n,blocked])
		for i in range(4):
			check(set.has_node("TaskLamp%d/TaskLight"%i),"evidence desk illumination F%d/%d"%[n,i])
			var label=scene.get_node("StationLabel%d"%i)
			check(contrast(label.modulate,label.outline_modulate)>4.5,"readable station label F%d/%d"%[n,i])
		scene.queue_free();await process_frame
	check(JSON.stringify(game.state.merged({"challenge": {}}, true))==unchanged,"lighting does not change case progress")
	game.state.floor=7
	game._inspect(1)
	await process_frame
	var body=game.dialog_body.find_children("*","RichTextLabel",true,false)[0]
	check(contrast(body.get_theme_color("default_color"),Color("fff8e7"))>=4.5,"paper content keeps reading contrast")
	check(body.text==game.data.clues["7"][0][1],"full teaching text retained")
	game.close_dialog()
	game._toggle_calculator()
	check(contrast(game.calculator.history_text.get_theme_color("default_color"),Color("f7fbfa"))>=4.5,"calculator stays bright and readable")
	game._toggle_calculator()
	game.queue_free()
	await process_frame
	print("NIGHT ATMOSPHERE TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
