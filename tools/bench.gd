extends SceneTree
## Measures how long the station takes to draw, from the places in tools/shoot.gd and some more:
##
##   godot --path . --windowed --resolution 64x64 --disable-vsync --script tools/bench.gd -- --size=1280x800
##
##   --only=a,b      Just these views.
##   --copies=8      How many times each picture is drawn at once. See below.
##   --quality=low   With this preset from Quality.PRESETS.
##
## A graphics card with little to do slows itself down, and then the times mean nothing. So it draws several
## copies at once, and divides. Take fewer of them for big pictures: 2 are enough for 3840x2160. Run nothing else
## at the same time.

const Shoot := preload("res://tools/shoot.gd")
const DOORS_OPEN := ["control door", "bedroom door", "stair door"]  ## As they are for most of the game.
const VIEWS := {
	"roof": [Vector3(3, 5.0, 5), Vector3(-15, 3, -91), 70.0, "roof"],
	"woods": [Vector3(30, 2.5, -30), Vector3(22, -2, -40), 65.0, "outside"],
}
const USUAL := ["control", "control-back", "hall", "hall-back", "entrance", "bedroom", "garage", "stairs", "roof", "front", "road", "river"]
const RUNS := 5

var _views: Array[SubViewport] = []
var _cameras: Array[Camera3D] = []


func _initialize() -> void:
	_run()


func _option(key: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % key):
			return a.get_slice("=", 1)
	return or_else


func _run() -> void:
	var quality := _option("quality", "high")
	Quality._chosen = Quality.PRESETS[quality]
	var size := _option("size", "1280x800")
	root.position = Vector2i(0, 4000)  # out of your way
	root.unfocusable = true
	for i in int(_option("copies", "8")):
		var view := SubViewport.new()
		view.size = Vector2i(int(size.get_slice("x", 0)), int(size.get_slice("x", 1)))
		if i == 0:
			view.own_world_3d = true
		else:
			view.world_3d = _views[0].find_world_3d()
		view.msaa_3d = Quality.smoothing()
		view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(view)
		var camera := Camera3D.new()
		camera.near = 0.02
		camera.far = 500.0
		view.add_child(camera)
		camera.make_current()
		_views.append(view)
		_cameras.append(camera)
	var station := Station.new()
	_views[0].add_child(station)
	while not station.warm:
		await process_frame
	for view in _views.slice(1):
		view.positional_shadow_atlas_size = _views[0].positional_shadow_atlas_size
		view.positional_shadow_atlas_16_bits = _views[0].positional_shadow_atlas_16_bits
		for i in 4:
			view.set_positional_shadow_atlas_quadrant_subdiv(i, _views[0].get_positional_shadow_atlas_quadrant_subdiv(i))
	station.phone = "idle"
	for door: String in station.plan.doors:
		var is_open := door in DOORS_OPEN
		station.plan.doors[door] = {"open": is_open, "part": float(is_open)}
	station.swing_doors(0.0, Vector2.INF)
	var all := Shoot.VIEWS.merged(VIEWS)
	var only := _option("only", "").split(",", false)
	var sum := 0.0
	var count := 0
	for v: String in only if only else PackedStringArray(USUAL):
		station.room = all[v][3]
		station.outdoors = float(station.room in ["roof", "outside"])
		for camera in _cameras:
			camera.fov = all[v][2]
			camera.look_at_from_position(all[v][0], all[v][1])
		for i in 10:
			await process_frame
		for camera in _cameras:
			camera.cull_mask = _cameras[0].cull_mask  # the station only knows the first
		_time(2)
		var times := []
		for i in RUNS:
			times.append(_time(3))
		times.sort()
		sum += times[RUNS / 2]
		count += 1
		print("%-13s %6.2f ms  (%.2f to %.2f)  %4d draw calls, %4dk triangles" % [v, times[RUNS / 2], times[0], times[-1],
			_views[0].get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME),
			_views[0].get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME) / 1000])
	print("%-13s %6.2f ms" % ["mean", sum / count])
	quit()


## Milliseconds for one picture. Reading them back at the end waits until they are really drawn.
func _time(frames: int) -> float:
	RenderingServer.force_draw(false)
	for view in _views:
		view.get_texture().get_image()
	var from := Time.get_ticks_usec()
	for i in frames:
		RenderingServer.force_draw(false)
	for view in _views:
		view.get_texture().get_image()
	return (Time.get_ticks_usec() - from) / 1000.0 / frames / _views.size()
