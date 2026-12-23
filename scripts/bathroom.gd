class_name Bathroom
extends RefCounted
## The bathroom: the toilet, the basin, the shower and the washing machine.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var tiles := _st._grained(Color("c9cfc6"), "tiles", 1.0)
	tiles.roughness = 0.35
	tiles.uv1_scale = Vector3.ONE / 1.2
	var slabs := _st._grained(Color("6f8a88"), "tiles", 1.0)
	slabs.roughness = 0.45
	slabs.uv1_scale = Vector3.ONE / 0.8
	_q._shell("bathroom", tiles, slabs, false)
	_q._batten("bathroom light", Vector2(r.get_center().x, 8.9), 0.64, true, 0.62, 4.0)
	_st._build_switch("bathroom light")
	_build_toilet()
	_build_basin()
	_build_shower()
	_build_washer()


## The toilet, and the paper on the wall beside it.
func _build_toilet() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(0.75, 0, r.end.y), PI)
	var oval := func(profile: Array, at: Vector3, m: Material) -> void:
		_st._mesh(Shapes.turned(profile, 36), m, at, n).scale = Vector3(1.0, 1.0, 1.28)
	oval.call([[0.115, 0.0], [0.110, 0.03], [0.092, 0.12], [0.098, 0.20], [0.140, 0.30], [0.172, 0.365], [0.176, 0.39], [0.168, 0.40], [0.0, 0.40]], Vector3(0, 0, 0.43), china)
	oval.call([[0.180, 0.0], [0.184, 0.008], [0.182, 0.018], [0.0, 0.021]], Vector3(0, 0.402, 0.43), white)
	oval.call([[0.182, 0.0], [0.185, 0.008], [0.178, 0.020], [0.10, 0.026], [0.0, 0.027]], Vector3(0, 0.425, 0.43), white)
	_st._box(Vector3(0.20, 0.40, 0.26), Vector3(0, 0.20, 0.15), china, n, 0.03)
	_st._box(Vector3(0.38, 0.34, 0.17), Vector3(0, 0.60, 0.095), china, n, 0.022)
	_st._box(Vector3(0.40, 0.035, 0.19), Vector3(0, 0.785, 0.10), china, n, 0.010)
	_st._cylinder(0.022, 0.010, Vector3(0, 0.806, 0.10), chrome, n, -1.0, 20)
	_st._shadow(Vector2(0.54, 0.88), Vector3(0.75, 0.003 - Station.TOP, r.end.y - 0.40))

	# The paper, on the wall beside it.
	var holder := _st._on_wall(Vector3(r.position.x, 0.72, 10.15), PI * 0.5)
	_st._rod(Vector3(-0.07, 0.03, 0.0), Vector3(-0.07, 0.03, 0.062), 0.005, chrome, holder)
	_st._rod(Vector3(-0.07, 0.03, 0.060), Vector3(0.065, 0.03, 0.060), 0.005, chrome, holder)
	_st._cylinder(0.050, 0.10, Vector3(0, 0.0, 0.060), _st._mat(Color("e4e2d8")), holder, -1.0, 24).rotation.z = PI * 0.5
	_st._box(Vector3(0.10, 0.12, 0.001), Vector3(0, -0.06, 0.110), _st._mat(Color("e4e2d8")), holder, 0.0)


## The basin, its tap, a mirror with a shelf under it, and a towel on a rail.
func _build_basin() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(r.end.x, 0, 8.325), -PI * 0.5)
	_st._mesh(Shapes.turned([[0.075, 0.0], [0.066, 0.05], [0.060, 0.40], [0.085, 0.70]], 28), china, Vector3(0, 0, 0.17), n)
	var bowl := _st._mesh(Shapes.turned([[0.07, 0.68], [0.15, 0.72], [0.225, 0.80], [0.243, 0.845], [0.240, 0.855], [0.226, 0.855], [0.205, 0.82], [0.13, 0.755], [0.02, 0.745], [0.0, 0.745]], 40), china, Vector3(0, 0, 0.215), n)
	bowl.scale.z = 0.84
	_st._box(Vector3(0.40, 0.06, 0.09), Vector3(0, 0.825, 0.045), china, n, 0.014)
	_st._cylinder(0.018, 0.002, Vector3(0, 0.748, 0.215), chrome, n, -1.0, 18)
	_st._cylinder(0.020, 0.07, Vector3(0, 0.888, 0.055), chrome, n, 0.017, 18)
	_st._mesh(Shapes.tube([Vector3(0, 0.905, 0.055), Vector3(0, 0.930, 0.09), Vector3(0, 0.928, 0.15), Vector3(0, 0.905, 0.165)], 0.010, 5, 10), chrome, Vector3.ZERO, n)
	_st._rod(Vector3(0, 0.925, 0.05), Vector3(0, 0.960, 0.012), 0.006, chrome, n)
	_st._box(Vector3(0.075, 0.022, 0.05), Vector3(0.16, 0.866, 0.05), _st._mat(Color("b9c7a4"), 0.4), n, 0.008)
	_q._mirror(Vector2(0.44, 0.58), Vector3(0, 1.56, 0), n, chrome)
	_st._box(Vector3(0.46, 0.012, 0.11), Vector3(0, 1.18, 0.06), white, n, 0.003)
	_st._mesh(Shapes.lathe([[0.032, 0.0], [0.035, 0.09], [0.032, 0.09], [0.030, 0.008], [0.0, 0.008]], 20), _st._mat(Color("4f7a74"), 0.3), Vector3(-0.14, 1.186, 0.06), n)
	for brush: Array in [[Color("b8463a"), 0.35], [Color("3a6a9a"), -0.25]]:
		_st._rod(Vector3(-0.14, 1.20, 0.06), Vector3(-0.14 + brush[1] * 0.12, 1.36, 0.052), 0.004, _st._mat(brush[0], 0.4), n)
	_st._mesh(Shapes.lathe([[0.022, 0.0], [0.024, 0.09], [0.012, 0.105], [0.012, 0.125], [0.0, 0.126]], 18), _st._mat(Color("3e5f46"), 0.3), Vector3(0.13, 1.186, 0.055), n)

	# A towel on a rail next to it.
	var rail := _st._on_wall(Vector3(r.end.x, 0, 7.72), -PI * 0.5)
	_st._rod(Vector3(-0.24, 1.20, 0.06), Vector3(0.24, 1.20, 0.06), 0.008, chrome, rail)
	for s in [-1.0, 1.0]:
		_st._rod(Vector3(s * 0.235, 1.20, 0.0), Vector3(s * 0.235, 1.20, 0.06), 0.007, chrome, rail)
	var towel := PackedVector2Array([Vector2(0.074, -0.56), Vector2(0.076, -0.05), Vector2(0.072, 0.006), Vector2(0.060, 0.014), Vector2(0.048, 0.006), Vector2(0.044, -0.42)])
	_st._mesh(Shapes.moulding(towel, 0.34), _st._grained(Color("b7764f"), "carpet", 5.0), Vector3(0, 1.20, 0), rail)


## The shower, in the corner behind a curtain that is pulled half aside.
func _build_shower() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var tray := Vector3(1.675, 0, 10.425)
	_st._box(Vector3(0.85, 0.10, 0.85), tray + Vector3(0, 0.05, 0), china, null, 0.012)
	_st._box(Vector3(0.75, 0.002, 0.75), tray + Vector3(0, 0.1005, 0), _st._mat(Color("b9bbb2"), 0.3), null, 0.0)
	_st._cylinder(0.035, 0.003, tray + Vector3(0, 0.103, 0), chrome, null, -1.0, 20)
	var post := Vector3(1.25, 2.02, 10.00)
	_st._rod(post, Vector3(r.end.x, 2.02, 10.00), 0.010, chrome)
	_st._rod(post, Vector3(1.25, 2.02, r.end.y), 0.010, chrome)
	_st._ball(0.014, post, chrome, null, 10)
	var cloth := _st._mat(Color("a9bdb4"), 0.5)
	Bedroom.curtain(0.44, 1.84, Vector3(1.88, 1.09, 10.00), 8.0, cloth, _st._here, _st)
	var side := Node3D.new()
	_st._here.add_child(side)
	side.position = Vector3(1.25, 1.09, 10.425)
	side.rotation.y = -PI * 0.5
	Bedroom.curtain(0.83, 1.84, Vector3.ZERO, 9.0, cloth, side, _st)
	var n := _st._on_wall(Vector3(1.72, 0, r.end.y), PI)
	_st._rod(Vector3(0, 1.12, 0.035), Vector3(0, 1.95, 0.035), 0.008, chrome, n)
	_st._rod(Vector3(0, 1.94, 0.035), Vector3(0, 1.97, 0.14), 0.008, chrome, n)
	_st._mesh(Shapes.lathe([[0.012, 0.0], [0.020, 0.012], [0.050, 0.030], [0.050, 0.040], [0.0, 0.040]], 24), chrome, Vector3(0, 1.98, 0.15), n).rotation.x = PI * 0.78
	_st._cylinder(0.022, 0.24, Vector3(0, 1.10, 0.045), chrome, n, -1.0, 18).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		_st._cylinder(0.026, 0.04, Vector3(s * 0.135, 1.10, 0.045), white, n, -1.0, 18).rotation.z = PI * 0.5
	_st._box(Vector3(0.62, 0.014, 0.42), Vector3(1.05, 0.007, 9.70), _st._grained(Color("b7a68a"), "carpet", 5.0), null, 0.005)


## A washing machine, with a round door.
func _build_washer() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(r.position.x, 0, 8.57), PI * 0.5)
	_st._box(Vector3(0.595, 0.84, 0.58), Vector3(0, 0.43, 0.30), white, n, 0.010)
	_st._box(Vector3(0.56, 0.09, 0.004), Vector3(0, 0.785, 0.591), _st._mat(Color("b9bbb2"), 0.4), n, 0.001)
	_st._box(Vector3(0.17, 0.055, 0.006), Vector3(-0.18, 0.785, 0.594), white, n, 0.002)
	for x in [0.10, 0.20]:
		_st._cylinder(0.024, 0.020, Vector3(x, 0.785, 0.602), chrome, n, -1.0, 18).rotation.x = PI * 0.5
	_st._mesh(Shapes.lathe([[0.175, 0.0], [0.172, 0.018], [0.140, 0.024], [0.132, 0.010], [0.0, 0.016]], 32), chrome, Vector3(0, 0.45, 0.590), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.lathe([[0.130, 0.0], [0.09, 0.012], [0.0, 0.016]], 28), _st._mat(Color("20282c"), 0.15), Vector3(0, 0.45, 0.602), n).rotation.x = PI * 0.5
	_st._shadow(Vector2(0.76, 0.76), Vector3(r.position.x + 0.31, 0.003 - Station.TOP, 8.57))
