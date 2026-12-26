extends SceneTree
## Takes the picture of the control room that you see through its window from outside:
## textures/control_room.webp. Do it again when the room has changed much. Needs a real renderer:
##
##   godot --path . --windowed --resolution 64x64 --fixed-fps 10 --disable-vsync --script tools/make_window.gd

const SIZE := Vector2i(2048, 1400)


func _initialize() -> void:
	_run()


func _run() -> void:
	var view := SubViewport.new()
	view.size = SIZE
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	root.position = Vector2i(0, 4000)  # out of your way
	root.unfocusable = true
	var camera := Camera3D.new()
	camera.near = 0.02
	camera.fov = LitWindow.LENS
	view.add_child(camera)
	camera.make_current()
	var station := Station.new()
	view.add_child(station)
	while not station.warm:
		await process_frame
	station.phone = "idle"
	station.room = "control"
	station.outdoors = 0.0
	camera.look_at_from_position(LitWindow.FROM, LitWindow.FROM + Vector3.BACK)
	for i in 24:
		await process_frame
	# By hand, as macOS doesn't draw a window that is covered.
	RenderingServer.force_draw()
	RenderingServer.force_draw()
	view.get_texture().get_image().save_webp("res://textures/control_room.webp", true, 0.85)
	quit()
