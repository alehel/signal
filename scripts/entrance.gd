class_name Entrance
extends RefCounted
## The entrance, which goes round the corner of the hall: the front door, the coat rail and the boots.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.entrance
	var wall := _st._grained(Color("aeb09a"), "plaster", 5.0)
	var nook := FloorPlan.NOOK
	for part in [r, nook]:
		_q._slabs(part, _st._grained(Color("6d7168"), "speck", 2.2))
	# Six walls, since it goes round the corner of the hall.
	_q._wall_of(r, 0, Quarters.HEIGHT, wall)
	_q._wall_of(r, 1, Quarters.HEIGHT, wall)
	_q._wall_of(Rect2(r.position, Vector2(nook.position.x - r.position.x, r.size.y)), 2, Quarters.HEIGHT, wall, true, -1)
	_q._wall_of(nook, 1, Quarters.HEIGHT, wall, true, 1)
	_q._wall_of(nook, 2, Quarters.HEIGHT, wall)
	_q._wall_of(r.merge(nook), 3, Quarters.HEIGHT, wall)
	_q._batten("entrance light", Vector2(r.get_center().x, 2.4), 1.24, false, 0.66, 5.5)
	_st._build_switch("entrance light")
	_build_front_door()
	_q._build_bench(Vector3(r.position.x, 0, 3.0), PI * 0.5)
	_build_coat_rail()


## An empty coat rail by the front door, with boots under it on a mat.
func _build_coat_rail() -> void:
	var r: Rect2 = FloorPlan.ROOMS.entrance
	var rail := _st._on_wall(Vector3(r.position.x, 0, 1.0), PI * 0.5)
	_st._box(Vector3(1.0, 0.09, 0.02), Vector3(0, 1.72, 0.01), _q._wood[0], rail, 0.004)
	for i in 5:
		var x := (i - 2) * 0.21
		_st._mesh(Shapes.tube([Vector3(x, 1.73, 0.015), Vector3(x, 1.725, 0.06), Vector3(x, 1.75, 0.085)], 0.006, 4, 7), _q._steel, Vector3.ZERO, rail)
	_st._box(Vector3(0.95, 0.012, 0.32), Vector3(0, 0.006, 0.19), _st._mat(Color("2b2c2b")), rail, 0.004)
	for pair: Array in [[-0.30, Color("38432f")], [0.18, Color("4a3524")]]:
		for s in [-0.055, 0.055]:
			var leather := _st._mat(pair[1], 0.5)
			_st._mesh(Shapes.lathe([[0.044, 0.0], [0.046, 0.02], [0.042, 0.10], [0.050, 0.27], [0.044, 0.272], [0.036, 0.12], [0.0, 0.10]], 18), leather, Vector3(pair[0] + s, 0.012, 0.13), rail)
			_st._mesh(Shapes.loft([[0.062, 0.034, 0.016, 0.10, -0.020], [0.088, 0.062, 0.030, 0.06, -0.006], [0.092, 0.080, 0.036, 0.0, 0.003], [0.086, 0.080, 0.036, -0.06, 0.003]], true, true, true),
				leather, Vector3(pair[0] + s, 0.050, 0.20), rail)


## The way out. It is shut. Like the other doors, but with a bar to push.
func _build_front_door() -> void:
	var gap := FloorPlan.DOORWAY
	var d := FloorPlan.FRONT_DOOR
	var n := _st._on_wall(Vector3(d.x, 0, d.z), 0.0)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.022, gap.y, FloorPlan.WALL + 0.02), Vector3(s * (gap.x * 0.5 - 0.010), gap.y * 0.5, 0), _q._trim, n, 0.0)
	_st._box(Vector3(gap.x, 0.022, FloorPlan.WALL + 0.02), Vector3(0, gap.y - 0.010, 0), _q._trim, n, 0.0)
	_st._box(Vector3(gap.x, 0.05, FloorPlan.WALL), Vector3(0, -0.025, 0), _st._mat(Color("4d4a42"), 0.6), n, 0.0)
	_st._box(Vector3(Quarters.PLATE.x, Quarters.PLATE.y, Quarters.THICK), Vector3(0, Quarters.PLATE.y * 0.5, 0), _st._mat(Color("59686b"), 0.5), n, 0.002)
	var face := Node3D.new()
	n.add_child(face)
	face.position.z = Quarters.THICK * 0.5 - 0.014
	_st._door_face(face, 0.0)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.03, 0.09, 0.05), Vector3(s * 0.34, 1.04, Quarters.THICK * 0.5 + 0.025), _q._steel, n, 0.004)
	_st._rod(Vector3(-0.34, 1.04, 0.07), Vector3(0.34, 1.04, 0.07), 0.013, _st._mat(Color("a8322a"), 0.4), n)
	_st._exit_sign(_st._on_wall(Vector3(d.x, 0, FloorPlan.ROOMS.entrance.position.y), 0.0))
	# A mat to wipe your feet on.
	_st._box(Vector3(0.90, 0.014, 0.55), Vector3(0, 0.007, 0.45), _st._grained(Color("4a4438"), "carpet", 5.0), n, 0.004)
