extends SceneTree
## Checks that the station hides only what you can't see, and that its shadows don't miss it (see Station._show_rooms()): draws it from random places, with
## and without that, and compares the pictures.
##
##   godot --path . --windowed --resolution 64x64 --disable-vsync --script tools/check_sight.gd -- --count=300 --seed=1 --out=DIR
##
## Pictures that differ are saved in DIR.

const SETTLE := 0.7  ## Seconds until the renderer may give a lamp another place for its shadows.
const SEAMS := 100  ## So many pixels may differ: whatever is behind a wall shows in the hairline cracks between its parts.

var _rng := RandomNumberGenerator.new()
var _station: Station
var _camera: Camera3D
var _view: SubViewport


func _initialize() -> void:
	_run()


func _option(key: String, or_else: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % key):
			return a.get_slice("=", 1)
	return or_else


func _run() -> void:
	_rng.seed = int(_option("seed", "1"))
	var out := _option("out", "shots")
	_view = SubViewport.new()
	_view.size = Vector2i(480, 300)
	_view.own_world_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(_view)
	root.position = Vector2i(0, 4000)  # out of your way
	root.unfocusable = true
	_camera = Camera3D.new()
	_camera.near = 0.02
	_camera.far = 500.0
	_view.add_child(_camera)
	_camera.make_current()
	_station = Station.new()
	_view.add_child(_station)
	while not _station.warm:
		await process_frame
	_station.phone = "idle"
	paused = true  # so that nothing moves between the two pictures
	var count := int(_option("count", "300"))
	var wrong := 0
	for i in count:
		var where := _somewhere()
		await process_frame  # or the camera and the doors would still be drawn where they were
		_station._process(1.0)  # until the light from everywhere is that of the room
		_station.sky._process(0.0)
		_station.skyline._process(0.0)
		var pair := _pair()
		if _difference(pair[0], pair[1]) > SEAMS:
			# The lamps may only just have got a finer or coarser shadow for the new place. Those that were wrong stay so.
			await create_timer(SETTLE).timeout
			_picture()
			pair = _pair()
		var with := pair[0]
		var without := pair[1]
		var off := _difference(with, without)
		if off > SEAMS:
			wrong += 1
			print("%d: %s differs in %d pixels" % [i, where, off])
			DirAccess.make_dir_recursive_absolute(out)
			with.save_png(out.path_join("%d-with.png" % i))
			without.save_png(out.path_join("%d-without.png" % i))
	print("%d of %d pictures differ" % [wrong, count])
	quit(1 if wrong else 0)


## Goes to a random place, with random doors open, and looks somewhere.
func _somewhere() -> String:
	var plan := _station.plan
	for door: String in plan.doors:
		var part := 1.0 if _rng.randf() < 0.65 else _rng.randf() if _rng.randf() < 0.5 else 0.0
		plan.doors[door].part = part
		plan.doors[door].open = part > 0.0
		plan.swing(0.0, Vector2.INF)
	_station.swing_doors(0.0, Vector2.INF)
	var places := FloorPlan.ROOMS.keys() + ["roof", "outside", "nook"] + FloorPlan.DOORS.keys()
	var place: String = places[_rng.randi() % places.size()]
	var area := Rect2()
	var room := place
	if FloorPlan.DOORS.has(place):
		plan.doors[place].part = 1.0  # or you would stand inside it
		plan.doors[place].open = true
		_station.swing_doors(0.0, Vector2.INF)
		area = FloorPlan.doorway(place)
		room = FloorPlan.sides(place)[_rng.randi() % 2]
	elif place == "nook":
		area = FloorPlan.NOOK
		room = "entrance"
	elif place == "stairs":
		area = FloorPlan.STAIRWELL.grow_individual(0, -0.2, 0, -0.2)
	elif place == "roof":
		area = Rect2(Rooftop.EXIT - 0.2, 5.2, 4.0, 2.6)
	elif place == "outside":
		area = Rect2(-2.0, -9.0, 10.0, 8.0)
	else:
		area = FloorPlan.ROOMS[place].grow(-0.1)
	var at := area.position + Vector2(_rng.randf(), _rng.randf()) * area.size
	var floor_ := 0.0
	if room == "roof":
		floor_ = Rooftop.HEIGHT
	elif room == "stairs":
		floor_ = clampf((at.x - Rooftop.DOOR_AT.x - Rooftop.FIRST_STEP) / Rooftop.TREAD * Rooftop.HEIGHT / Rooftop.STEPS, 0.0, Rooftop.HEIGHT)
	elif room == "outside":
		floor_ = _station.height_at(at)
	var eye := Vector3(at.x, floor_ + _rng.randf_range(1.0, 1.68), at.y)
	_station.room = room
	_station.outdoors = float(room in ["roof", "outside"])
	_camera.position = eye
	_camera.fov = _rng.randf_range(50.0, 90.0)
	# Mostly towards a door that is open, or the window.
	var to := eye + Vector3(_rng.randfn(), _rng.randfn(0.0, 0.3), _rng.randfn())
	if _rng.randf() < 0.7:
		var door: String = FloorPlan.DOORS.keys()[_rng.randi() % FloorPlan.DOORS.size()]
		var d: Dictionary = FloorPlan.DOORS[door]
		to = Vector3(d.x, _rng.randf_range(0.5, 2.5), d.z)
	_camera.look_at(to if to.distance_to(eye) > 0.1 else eye + Vector3(1, 0, 0.1))
	return "%s at %s towards %s" % [room, eye, to]


## Pictures of what the game shows, and of everything.
func _pair() -> Array[Image]:
	_station._show_rooms()
	_redraw_shadows()
	var with := _picture()
	var near := _station.plan.in_view(_station.room)
	var shows_land := _station._shows_land
	_camera.cull_mask = Station.EVERYTHING
	_station._rooms.roof.visible = "roof" in near
	for part in _station._land:
		part.visible = "control" in near or "roof" in near or "outside" in near
	_redraw_shadows()
	var without := _picture()
	for part in _station._land:
		part.visible = shows_land
	return [with, without]


## The renderer keeps the shadows it has drawn, and draws them only with what the camera may see. So they would be the
## same in both pictures, however wrong.
func _redraw_shadows() -> void:
	var lit: Array = _station._casters.keys().filter(func(lamp: Light3D): return lamp.visible)
	for lamp: Light3D in lit:
		lamp.visible = false
	RenderingServer.force_draw(false, 0.0)
	for lamp: Light3D in lit:
		lamp.visible = true


func _picture() -> Image:
	RenderingServer.force_draw(false, 0.0)
	RenderingServer.force_draw(false, 0.0)
	return _view.get_texture().get_image()


## How many pixels differ by more than you could tell.
static func _difference(a: Image, b: Image) -> int:
	var one := a.get_data()
	var two := b.get_data()
	if one == two:
		return 0
	var each := one.size() / (a.get_width() * a.get_height())
	var count := 0
	for i in range(0, one.size(), each):
		if absi(one[i] - two[i]) > 3 or absi(one[i + 1] - two[i + 1]) > 3 or absi(one[i + 2] - two[i + 2]) > 3:
			count += 1
	return count
