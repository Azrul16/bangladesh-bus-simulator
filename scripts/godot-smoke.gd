extends SceneTree


func _initialize() -> void:
	var physics_engine = ProjectSettings.get_setting("physics/3d/physics_engine")
	if physics_engine != "Jolt Physics" or not ClassDB.class_exists("Terrain3D"):
		push_error("Jolt configuration or Terrain3D registration missing")
		quit(1)
		return
	var body := PhysicsServer3D.body_create()
	PhysicsServer3D.free_rid(body)
	if DisplayServer.get_name() != "headless":
		if RenderingServer.get_current_rendering_method() != "forward_plus":
			push_error("Forward+ initialization failed")
			quit(1)
			return
	print("Physics server ", PhysicsServer3D.get_class(), " and Terrain3D registration passed.")
	quit()
