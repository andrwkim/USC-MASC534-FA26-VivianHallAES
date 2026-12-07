extends SceneTree
## Catch visible obstructions even when meshes have NO physics collider.
## The interior clearance prism stays below the header, above the threshold,
## and inside the jambs. Waiting elevator doors are open during this check.
var checks=0
var failures=0
func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		push_error("ELEVATOR CLEARANCE: "+message)
func _initialize() -> void:call_deferred("run")
func run() -> void:
	for floor_number in range(1,8):
		var scene=load("res://scenes/floors/Floor%d.tscn"%floor_number).instantiate()
		root.add_child(scene)
		await process_frame
		var opening=AABB(Vector3(4.75,0.10,10.85),Vector3(1.50,2.55,0.30))
		var obstructions=[]
		for mesh in scene.find_children("*","MeshInstance3D",true,false):
			if mesh.is_visible_in_tree() and mesh.mesh!=null:
				var world_bounds=mesh.global_transform*mesh.get_aabb()
				if world_bounds.intersects(opening):obstructions.append(str(scene.get_path_to(mesh)))
		check(obstructions.is_empty(),"visible doorway clear F%d; intersections: %s"%[floor_number,str(obstructions)])
		check(scene.has_node("SkyWindow0") and scene.has_node("SkyWindow2"),"side windows retained F%d"%floor_number)
		scene.queue_free();await process_frame
	print("ELEVATOR CLEARANCE TESTS: %d checks; %d failures"%[checks,failures])
	quit(1 if failures else 0)
