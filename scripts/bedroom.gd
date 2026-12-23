class_name Bedroom
extends RefCounted
## The bedroom: the wardrobe, the chest of drawers with the radio, and the curtains. The bed and the
## night stand are in station.gd.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	_q._shell("bedroom", _st._grained(Color("b5ab90"), "plaster", 5.0), _st._grained(Color("5d5a50"), "carpet", 3.4))
	_q._batten("bedroom light", Vector2(-0.9, 8.85), 1.24, false, 0.70, 5.0)
	_st._build_switch("bedroom light")
	_st._build_bed()
	_st._build_night_stand()
	Photos.hang(_st, "orion", 0.52, _q._wood[1], _st._on_wall(Vector3(r.position.x, 1.62, 9.70), PI * 0.5))
	# What the lamp by the bed throws back off the walls. Without it, the pillows lose
	# their colour as they are turned away from the lamp.
	var bounce := _st._omni(Vector3(-1.4, 1.3, 8.6), Color("ffbe80"), 0.36, 2.8)
	bounce.omni_attenuation = 0.5
	bounce.light_specular = 0.0
	_st._switched("bed lamp", bounce)

	_build_wardrobe()
	_build_drawers()
	_build_window()


## At the foot of the bed, with one door not quite shut.
func _build_wardrobe() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var n := _st._on_wall(Vector3(r.position.x, 0, 7.80), PI * 0.5)
	var dark := _st._mat(Color("38281c"), 0.6)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	_st._box(Vector3(0.96, 0.07, 0.50), Vector3(0, 0.035, 0.26), dark, n, 0.0)
	_st._box(Vector3(1.0, 1.86, 0.54), Vector3(0, 1.0, 0.27), _q._wood[1], n, 0.004)
	_st._box(Vector3(1.04, 0.03, 0.58), Vector3(0, 1.945, 0.285), _q._wood[1], n, 0.006)
	_st._box(Vector3(0.95, 1.80, 0.004), Vector3(0, 1.0, 0.541), dark, n, 0.0)
	for s in [-1.0, 1.0]:
		var leaf := Node3D.new()
		n.add_child(leaf)
		leaf.position = Vector3(s * 0.485, 1.0, 0.545)
		leaf.rotation.y = 0.06 if s > 0.0 else 0.0
		_st._box(Vector3(0.478, 1.80, 0.018), Vector3(-s * 0.240, 0, 0.009), _q._wood[1], leaf, 0.003)
		_st._box(Vector3(0.36, 1.62, 0.005), Vector3(-s * 0.240, 0, 0.0195), _q._wood[1], leaf, 0.002)
		_st._ball(0.014, Vector3(-s * 0.450, 0, 0.032), brass, leaf, 12)
	_st._shadow(Vector2(0.72, 1.16), Vector3(r.position.x + 0.30, 0.003 - Station.TOP, 7.80))


## A chest of drawers, with a radio on it and a mirror over it.
func _build_drawers() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var dark := _st._mat(Color("38281c"), 0.6)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var n := _st._on_wall(Vector3(r.end.x, 0, 9.575), -PI * 0.5)
	_st._box(Vector3(0.86, 0.07, 0.36), Vector3(0, 0.035, 0.19), dark, n, 0.0)
	_st._box(Vector3(0.90, 0.72, 0.38), Vector3(0, 0.43, 0.19), _q._wood[2], n, 0.004)
	_st._box(Vector3(0.95, 0.024, 0.42), Vector3(0, 0.802, 0.21), _q._wood[2], n, 0.006)
	for i in 4:
		var y := 0.17 + i * 0.176
		_st._box(Vector3(0.865, 0.172, 0.003), Vector3(0, y, 0.3805), dark, n, 0.0)
		_st._box(Vector3(0.850, 0.162, 0.016), Vector3(0, y, 0.388), _q._wood[2], n, 0.004)
		for x in [-0.25, 0.25]:
			_st._ball(0.012, Vector3(x, y, 0.405), brass, n, 12)
	_st._box(Vector3(0.30, 0.17, 0.085), Vector3(-0.22, 0.90, 0.17), _st._mat(Color("4a2f22"), 0.5), n, 0.012)
	_st._box(Vector3(0.16, 0.13, 0.002), Vector3(-0.27, 0.90, 0.2130), _st._mat(Color("b59f72")), n, 0.0)
	for i in 9:
		_st._box(Vector3(0.155, 0.004, 0.003), Vector3(-0.27, 0.846 + i * 0.0135, 0.2140), dark, n, 0.0)
	for y in [0.87, 0.93]:
		_st._cylinder(0.016, 0.014, Vector3(-0.125, y, 0.218), brass, n, -1.0, 16).rotation.x = PI * 0.5
	_st._rod(Vector3(-0.10, 0.98, 0.15), Vector3(0.02, 1.28, 0.13), 0.002, _q._steel, n)
	var y := 0.814
	for b: Array in [[Color("5b6b3c"), 0.030, 0.1], [Color("7a3d33"), 0.024, -0.12], [Color("38506b"), 0.036, 0.04]]:
		y = _st._book(b[0], Vector3(0.20, b[1], 0.145), Vector3(0.24, y, 0.20), b[2], n)
	_q._mirror(Vector2(0.50, 0.70), Vector3(0, 1.52, 0), n, _q._wood[2])
	_st._shadow(Vector2(0.56, 1.06), Vector3(r.end.x - 0.22, 0.003 - Station.TOP, 9.575))


## The curtains are drawn: at this hour there is nothing to see but the dark.
func _build_window() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var n := _st._on_wall(Vector3(-0.62, 0, r.end.y), PI)
	_st._rod(Vector3(-0.78, 2.12, 0.07), Vector3(0.78, 2.12, 0.07), 0.011, brass, n)
	# They overlap a little in the middle.
	for s in [-1.0, 1.0]:
		_st._ball(0.020, Vector3(s * 0.79, 2.12, 0.07), brass, n, 12)
		_st._rod(Vector3(s * 0.72, 2.12, 0.0), Vector3(s * 0.72, 2.12, 0.07), 0.007, brass, n)
		curtain(0.74, 1.28, Vector3(s * 0.352, 1.46, 0.07), 7.0, _st._grained(Color("6d4038"), "speck", 4.0), n, _st)
	_st._mesh(Shapes.moulding(PackedVector2Array([Vector2(0, -0.03), Vector2(0.06, -0.03), Vector2(0.066, -0.015), Vector2(0.06, 0.0), Vector2(0, 0.0)]), 1.46), _q._trim, Vector3(0, 0.80, 0), n)


## Cloth that hangs in folds.
static func curtain(wide: float, tall: float, at: Vector3, folds: float, m: Material, parent: Node3D, st: Station) -> void:
	var wave := PackedVector2Array()
	var count := int(folds * 10.0)
	for i in count + 1:
		var k := float(i) / count
		wave.append(Vector2(0.024 * sin(k * folds * TAU) + 0.008 * sin(k * folds * 2.3 + 1.0), (k - 0.5) * wide))
	# Down one side and up the other, so that it can be seen from both.
	for i in range(count, -1, -1):
		wave.append(wave[i] - Vector2(0.004, 0.0))
	st._mesh(Shapes.moulding(wave, tall), m, at, parent).rotation.z = PI * 0.5
