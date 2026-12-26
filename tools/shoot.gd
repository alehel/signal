extends SceneTree
## Takes pictures of the station from set places, to compare how something in it looks before and
## after a change:
##
##   godot --path . --windowed --resolution 64x64 --fixed-fps 10 --disable-vsync --script tools/shoot.gd -- --out=DIR
##
##   --only=a,b      Just these of VIEWS.
##   --view=NAME:X,Y,Z:X,Y,Z:LENS:ROOM   One of your own: your eyes, what you look at, the angle of
##                   the lens in degrees, and the room you stand in. Can be given many times.
##   --off=a,b       Lights that are off, by their names in Station.LIGHTS. All are on otherwise.
##   --size=1600x1000
##   --lang=nb       Everything in Norwegian.
##
## It draws in a view of its own, with the smoothing and the shadows of the game.

## Your eyes, what you look at, the lens and the room.
const VIEWS := {
	"control": [Vector3(1.9, 1.64, 2.3), Vector3(-0.5, 0.95, -0.4), 60.0, "control"],
	"control-back": [Vector3(0.6, 1.64, 0.7), Vector3(-0.3, 0.95, 4.6), 65.0, "control"],
	"sofa": [Vector3(-0.1, 1.5, 2.5), Vector3(-2.3, 0.55, 2.95), 50.0, "control"],
	"coffee": [Vector3(-1.1, 1.5, 3.75), Vector3(-2.4, 0.95, 4.25), 45.0, "control"],
	"books": [Vector3(0.6, 1.5, 2.6), Vector3(2.5, 0.95, 3.2), 55.0, "control"],
	"table": [Vector3(0.7, 1.64, 2.7), Vector3(1.35, 0.8, 4.3), 50.0, "control"],
	"radiator": [Vector3(-0.3, 1.4, 3.2), Vector3(-0.05, 0.4, 4.6), 45.0, "control"],
	"chair": [Vector3(1.2, 1.5, 2.1), Vector3(0.0, 0.55, 0.9), 45.0, "control"],
	"hall": [Vector3(3.2, 1.64, 6.0), Vector3(-2.0, 1.0, 5.9), 65.0, "hall"],
	"hall-back": [Vector3(-1.7, 1.64, 5.9), Vector3(3.4, 1.0, 6.0), 65.0, "hall"],
	"lockers": [Vector3(-0.8, 1.55, 6.3), Vector3(-2.4, 0.95, 5.95), 55.0, "hall"],
	"bench": [Vector3(1.0, 1.5, 6.5), Vector3(1.5, 0.45, 4.9), 50.0, "hall"],
	"door": [Vector3(0.6, 1.6, 5.7), Vector3(0.85, 1.1, 7.2), 65.0, "hall"],
	"entrance": [Vector3(4.6, 1.64, 4.3), Vector3(3.7, 0.9, -0.5), 65.0, "entrance"],
	"coat-rail": [Vector3(4.6, 1.5, 1.3), Vector3(2.8, 0.85, 1.0), 55.0, "entrance"],
	"boots": [Vector3(3.8, 1.1, 1.1), Vector3(2.9, 0.12, 1.0), 40.0, "entrance"],
	"front-door": [Vector3(4.6, 1.6, 1.9), Vector3(4.2, 1.05, -0.8), 60.0, "entrance"],
	"garage": [Vector3(6.4, 1.64, 5.3), Vector3(10.2, 0.9, -0.4), 70.0, "garage"],
	"garage-back": [Vector3(11.8, 1.64, 0.0), Vector3(7.5, 0.9, 5.6), 70.0, "garage"],
	"small-car": [Vector3(8.2, 1.2, -8.6), Vector3(13.0, 0.2, -4.4), 60.0, "outside"],
	"utility": [Vector3(11.3, 1.6, 6.25), Vector3(8.9, 0.8, 6.9), 65.0, "utility"],
	"fuse-box": [Vector3(10.6, 1.55, 6.12), Vector3(10.6, 1.48, 7.15), 60.0, "utility"],
	"tank": [Vector3(10.3, 1.6, 6.3), Vector3(12.0, 0.95, 6.8), 60.0, "utility"],
	"bags": [Vector3(10.0, 1.4, 6.2), Vector3(9.0, 0.25, 6.8), 50.0, "utility"],
	"bedroom": [Vector3(-0.3, 1.64, 7.6), Vector3(-1.7, 0.7, 10.6), 65.0, "bedroom"],
	"bedroom-back": [Vector3(-1.0, 1.64, 10.3), Vector3(-1.6, 0.9, 7.4), 70.0, "bedroom"],
	"bed": [Vector3(-0.7, 1.5, 9.2), Vector3(-2.0, 0.5, 10.1), 55.0, "bedroom"],
	"wardrobe": [Vector3(-0.5, 1.5, 8.5), Vector3(-2.3, 1.0, 7.8), 60.0, "bedroom"],
	"drawers": [Vector3(-1.4, 1.5, 9.3), Vector3(0.1, 0.95, 9.58), 60.0, "bedroom"],
	"radio": [Vector3(-0.55, 1.28, 9.44), Vector3(0.02, 0.92, 9.50), 50.0, "bedroom"],
	"bathroom": [Vector3(0.95, 1.64, 7.5), Vector3(1.25, 0.8, 10.6), 70.0, "bathroom"],
	"bathroom-back": [Vector3(0.9, 1.64, 9.95), Vector3(1.2, 0.8, 7.4), 70.0, "bathroom"],
	"toilet": [Vector3(0.95, 1.5, 9.2), Vector3(0.7, 0.45, 10.6), 50.0, "bathroom"],
	"basin": [Vector3(0.75, 1.5, 8.2), Vector3(2.0, 1.1, 8.33), 65.0, "bathroom"],
	"shower": [Vector3(0.75, 1.6, 9.2), Vector3(1.75, 0.95, 10.5), 65.0, "bathroom"],
	"washer": [Vector3(1.6, 1.35, 8.9), Vector3(0.5, 0.5, 8.57), 55.0, "bathroom"],
	"archive": [Vector3(2.7, 1.64, 7.6), Vector3(4.6, 0.95, 10.2), 65.0, "archive"],
	"shelves": [Vector3(3.6, 1.5, 8.7), Vector3(5.4, 0.95, 8.95), 65.0, "archive"],
	"rolls": [Vector3(3.9, 1.5, 8.7), Vector3(2.3, 0.75, 9.15), 55.0, "archive"],
	"chart-cabinet": [Vector3(4.3, 1.6, 8.5), Vector3(3.55, 0.75, 10.0), 55.0, "archive"],
	"stairs": [Vector3(4.0, 1.64, 6.5), Vector3(8.0, 2.2, 6.55), 65.0, "stairs"],
	"steps": [Vector3(6.5, 1.3, -7.5), Vector3(3.4, 1.2, -0.8), 65.0, "outside"],
	"road": [Vector3(4.2, 1.6, -2.2), Vector3(4.0, -1.0, -24.0), 65.0, "outside"],
	"river": [Vector3(7.5, 0.4, -20.5), Vector3(5.0, -3.4, -44.0), 65.0, "outside"],
	"farm-gate": [Vector3(-16.5, -1.7, -48.5), Vector3(-26.0, -3.0, -58.5), 65.0, "outside"],
	"gate": [Vector3(-27.4, -2.4, -72.5), Vector3(-28.0, -3.2, -78.0), 60.0, "outside"],
	"gate-lock": [Vector3(-26.3, -2.72, -76.9), Vector3(-26.25, -3.05, -78.2), 45.0, "outside"],
	"van-open": [Vector3(-21.05, -2.75, -90.35), Vector3(-19.75, -3.45, -90.55), 62.0, "outside"],
	"power-shut": [Vector3(-24.6, -3.0, -87.5), Vector3(-25.0, -3.6, -91.6), 55.0, "outside"],
	"power": [Vector3(-25.0, -3.05, -90.45), Vector3(-25.0, -3.35, -91.7), 62.0, "outside"],
}


func _initialize() -> void:
	_run()


func _run() -> void:
	var out := "shots"
	var size := Vector2i(1600, 1000)
	var only: PackedStringArray = []
	var off: PackedStringArray = []
	var lang := "en"
	var views := {}
	for a in OS.get_cmdline_user_args():
		var value := a.get_slice("=", 1)
		if a.begins_with("--out="):
			out = value
		elif a.begins_with("--only="):
			only = value.split(",")
		elif a.begins_with("--lang="):
			lang = value
		elif a.begins_with("--off="):
			off = value.split(",")
		elif a.begins_with("--size="):
			size = Vector2i(int(value.get_slice("x", 0)), int(value.get_slice("x", 1)))
		elif a.begins_with("--view="):
			var part := value.split(":")
			views[part[0]] = [_point(part[1]), _point(part[2]), float(part[3]), part[4]]
	if views.is_empty() or only:
		for v: String in VIEWS:
			if only.is_empty() or v in only:
				views[v] = VIEWS[v]
	DirAccess.make_dir_recursive_absolute(out)
	TranslationServer.set_locale(lang)

	var view := SubViewport.new()
	view.size = size
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	root.position = Vector2i(0, 4000)  # out of your way
	root.unfocusable = true
	var camera := Camera3D.new()
	camera.near = 0.02
	camera.far = 500.0
	view.add_child(camera)
	camera.make_current()
	var station := Station.new()
	view.add_child(station)
	while not station.warm:
		await process_frame
	station.phone = "idle"
	for light: String in Station.LIGHTS:
		if station._lights[light].on == (light in off):
			station.flip(light)
	for v: String in views:
		station.room = views[v][3]
		station.outdoors = float(station.room in ["roof", "outside"])
		if v == "power":
			station.power.is_open = true
			station.power._part = 1.0
			station.power.tray = "cabinet"
			station.power._place_fuses()
			station.power.run(0.0, Transform3D())
		if v == "van-open":
			for door: String in ServiceVan.DOORS:
				station.van.use(door)
			station.van.run(ServiceVan.DOOR_SEC)
		camera.fov = views[v][2]
		camera.look_at_from_position(views[v][0], views[v][1])
		# Until the lights are steady, and the light from everywhere is that of this room.
		view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		for i in 24 if v == views.keys()[0] else 6:
			await process_frame
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		# By hand, as macOS doesn't draw a window that is covered.
		RenderingServer.force_draw()
		RenderingServer.force_draw()
		view.get_texture().get_image().save_png(out.path_join(v + ".png"))
		print("%s: %d draw calls, %d triangles" % [v, _count(view, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), _count(view, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)])
	print("%d pictures in %s" % [views.size(), out])
	quit()


func _count(view: SubViewport, what: Viewport.RenderInfo) -> int:
	return view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, what)


func _point(s: String) -> Vector3:
	var d := s.split_floats(",")
	return Vector3(d[0], d[1], d[2])
