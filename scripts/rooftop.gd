class_name Rooftop
extends RefCounted
## The stairs at the end of the hall, and the roof that they lead to, where you can look at the
## stars. The stairs go to the right on the map, past the archive, and come out in a small house
## on the roof.
##
## Built with the station's own functions, like the rooms in quarters.gd. The stairs and their house
## are built as seen from the door in the hall: z leads away from it, and x is 0 in its middle.

const HEIGHT := 3.24       ## Of the roof you walk on: eighteen steps up.
const STEPS := 18
const TREAD := 0.26
const DOOR_AT := Vector2(3.65, 6.55)  ## The door to the stairs, in floor_plan.gd: x and z.
const FIRST_STEP := 1.15   ## Where the first step rises, in metres from that door.
const OUT := 6.5           ## The way out onto the roof: the outside of the house. From the door too,
const EXIT := DOOR_AT.x + OUT  ## and as x on the map.
const DOOR := Vector2(0.9, 2.05)
const EXIT_HIGH := 2.0
const WELL := Vector2(-0.55, 0.55)   ## The walls of the stairs, seen from the door.
const BEND := 1.5          ## Where the ceiling starts to rise, and
const LEVEL := BEND + (HEIGHT - 0.29) * TREAD * STEPS / HEIGHT  ## where it is level again.
const HOUSE := Rect2(EXIT - 4.205, DOOR_AT.y - 0.67, 4.205, 1.34)  ## What stands on the roof over them: x and z on the map.
const HOUSE_HIGH := 2.4
## The outside of the parapet, which follows the walls of the rooms below, as rectangles,
const WINGS: Array[Rect2] = [Rect2(-2.75, -0.85, 15.3, 8.2), Rect2(-2.75, 7.35, 8.5, 3.6)]
## and its corners.
const EDGE: PackedVector2Array = [Vector2(-2.75, -0.85), Vector2(12.55, -0.85), Vector2(12.55, 7.35), Vector2(5.75, 7.35),
	Vector2(5.75, 10.95), Vector2(-2.75, 10.95)]
const MAST := Vector2(-2.49, 10.69)  ## Where the wind is measured.
const SPOUTS := [1.9, 6.6]  ## Holes through the front of it, for the rain: their x.
const SET_BACK := 0.06      ## How deep the window and the big door are in the wall.
const PARAPET := Vector2(0.2, 0.95)  ## How thick and high it is.

var _st: Station


func _init(station: Station) -> void:
	_st = station


func build() -> void:
	_build_stairs()
	_build_roof()
	_st.enter_room("", 1)


## Height of the stairs at `x` on the map, as a slope: what you walk on.
static func climb(x: float) -> float:
	return _climb(x - DOOR_AT.x)


## Height of the ceiling over them. It rises along with the steps.
static func ceiling(x: float) -> float:
	return _ceiling(x - DOOR_AT.x)


static func _climb(z: float) -> float:
	return clampf((z - FIRST_STEP) / TREAD + 0.5, 0.0, STEPS) * HEIGHT / STEPS


static func _ceiling(z: float) -> float:
	return minf(2.55 + maxf(0.0, z - BEND) * HEIGHT / STEPS / TREAD, HEIGHT + 2.26)


## The corners of the roof inside the parapet.
static func inside() -> PackedVector2Array:
	return Geometry2D.offset_polygon(EDGE, -PARAPET.x, Geometry2D.JOIN_MITER)[0]


## What you can't walk through on the roof: the walls of the house, and the vents behind it.
static func house_walls() -> Array[Rect2]:
	var h := HOUSE
	var side := h.size.y * 0.5 - WELL.y
	var front := (h.size.y - DOOR.x) * 0.5
	return [Rect2(h.position, Vector2(h.size.x, side)), Rect2(h.position.x, h.end.y - side, h.size.x, side),
		Rect2(h.position.x - 0.6, h.position.y + 0.1, 0.65, h.size.y - 0.2),
		Rect2(h.end.x - 0.1, h.position.y, 0.1, front), Rect2(h.end.x - 0.1, h.end.y - front, 0.1, front)]


## A node at the door in the hall, facing up the stairs.
func _from_door() -> Node3D:
	return _st._on_wall(Vector3(DOOR_AT.x, 0, DOOR_AT.y), PI * 0.5)


## A light, seen from that door. It only lights the room that is being built.
func _lamp(at: Vector3, c: Color, energy: float, reach: float) -> void:
	_st._omni(Vector3(DOOR_AT.x + at.z, at.y, DOOR_AT.y - at.x), c, energy, reach).light_specular = 0.2


## A concrete staircase between painted walls: dark up to the height of your chest, as in
## any public building, and light above.
func _build_stairs() -> void:
	_st.enter_room("stairs", Quarters.STAIRS)
	var n := _from_door()
	var concrete := _st._grained(Color("8b8c86"), "speck", 3.0)
	var nose := _st._mat(Color("2c2e30"), 0.7)
	var dado := _st._mat(Color("6c7f74"), 0.45)
	var cream := _st._mat(Color("c4bfa6"), 0.8)
	var line := _st._mat(Color("4c5c53"), 0.5)
	var steel := _st._mat(Color("b4b8ba"), 0.3)
	var wide := WELL.y - WELL.x
	var mid := (WELL.x + WELL.y) * 0.5
	_st._box(Vector3(wide, 0.1, FIRST_STEP - 0.005), Vector3(mid, -0.05, (FIRST_STEP + 0.105) * 0.5), concrete, n, 0.0)
	var rise := HEIGHT / STEPS
	for i in STEPS:
		var z := FIRST_STEP + i * TREAD
		var deep := TREAD + 0.03 if i < STEPS - 1 else OUT - z
		_st._box(Vector3(wide, rise, deep), Vector3(mid, (i + 0.5) * rise, z + deep * 0.5), concrete, n, 0.004)
		_st._box(Vector3(wide, 0.032, 0.036), Vector3(mid, (i + 1) * rise - 0.0145, z + 0.0155), nose, n, 0.003)

	# The side walls, in pieces between the places where the floor or the ceiling bends.
	var bends := [0.05, FIRST_STEP - TREAD * 0.5, BEND, FIRST_STEP + (STEPS - 0.5) * TREAD, LEVEL, OUT - 0.1]
	for x in [WELL.x, WELL.y]:
		var out := Vector3(1.0 if x == WELL.x else -1.0, 0, 0)
		for i in bends.size() - 1:
			var a: float = bends[i]
			var b: float = bends[i + 1]
			var band := func(low: Callable, high: Callable, m: Material) -> void:
				_facet(n, Vector3(x, low.call(a), a), Vector3(x, high.call(a), a), Vector3(x, high.call(b), b), Vector3(x, low.call(b), b), out, m)
			band.call(func(z: float) -> float: return _climb(z) - 0.3, func(z: float) -> float: return _climb(z) + 1.16, dado)
			band.call(func(z: float) -> float: return _climb(z) + 1.16, func(z: float) -> float: return _climb(z) + 1.185, line)
			band.call(func(z: float) -> float: return _climb(z) + 1.185, _ceiling, cream)
	for i in bends.size() - 1:
		var a: float = bends[i]
		var b: float = bends[i + 1]
		_facet(n, Vector3(WELL.x, _ceiling(a), a), Vector3(WELL.y, _ceiling(a), a), Vector3(WELL.y, _ceiling(b), b), Vector3(WELL.x, _ceiling(b), b), Vector3.DOWN, cream)
	# The back of the wall that the door is in.
	var z := 0.055
	var from := -DOOR.x * 0.5
	var to := DOOR.x * 0.5
	for r: Rect2 in [Rect2(WELL.x, 0, from - WELL.x, 2.55), Rect2(to, 0, WELL.y - to, 2.55), Rect2(from, DOOR.y, DOOR.x, 2.55 - DOOR.y)]:
		_facet(n, Vector3(r.position.x, r.position.y, z), Vector3(r.end.x, r.position.y, z), Vector3(r.end.x, r.end.y, z), Vector3(r.position.x, r.end.y, z), Vector3.BACK, cream)

	# And the inside of the one with the way out. The moon doesn't light this side.
	z = OUT - 0.102
	for r: Rect2 in [Rect2(WELL.x, 0, from - WELL.x, 2.3), Rect2(to, 0, WELL.y - to, 2.3), Rect2(from, EXIT_HIGH, DOOR.x, 2.3 - EXIT_HIGH)]:
		_facet(n, Vector3(r.position.x, HEIGHT + r.position.y, z), Vector3(r.end.x, HEIGHT + r.position.y, z), Vector3(r.end.x, HEIGHT + r.end.y, z), Vector3(r.position.x, HEIGHT + r.end.y, z), Vector3.FORWARD, cream)

	# A handrail on your right as you go up. The door rests against the wall in front of it.
	var rail := WELL.x + 0.075
	var low := Vector3(rail, _climb(FIRST_STEP) + 0.92, FIRST_STEP)
	var top := FIRST_STEP + (STEPS - 0.5) * TREAD
	var high := Vector3(rail, _climb(top) + 0.92, top)
	_st._mesh(Shapes.tube([low + Vector3(-0.07, 0, -0.03), low + Vector3(-0.01, 0, -0.03), low, high, high + Vector3(0, 0.0, 0.42), high + Vector3(-0.07, 0, 0.45)], 0.019, 3, 10), steel, Vector3.ZERO, n)
	for i in 5:
		var at := low.lerp(high, (i + 0.4) / 4.8)
		_st._rod(at, at + Vector3(0, -0.06, 0), 0.007, steel, n)
		_st._rod(at + Vector3(0, -0.06, 0), at + Vector3(-0.075, -0.06, 0), 0.007, steel, n)

	# The way out is through the hall, for those who come down.
	_st._exit_sign(_st._on_wall(Vector3(DOOR_AT.x + 0.055, 0, DOOR_AT.y), PI * 0.5))

	# The lamps: a plain one below, and a red one above, so that you keep your night vision.
	for lamp in [[Vector3(mid, 2.55, 0.6), Color("ffe2b0"), 1.3], [Vector3(mid, HEIGHT + 2.26, OUT - 0.45), Station.RED, 0.8]]:
		var at: Vector3 = lamp[0]
		_st._cylinder(0.10, 0.03, at + Vector3(0, -0.015, 0), nose, n)
		var glass := _st._glow(lamp[1])
		glass.emission_energy_multiplier = lamp[2]
		_st._ball(0.075, at + Vector3(0, -0.035, 0), glass, n).scale.y = 0.7
	# The door to the roof stands open against the wall.
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position = Vector3(WELL.y - 0.084, HEIGHT, OUT - 0.565)
	leaf.rotation.y = -PI * 0.5
	leaf.scale.y = 0.965
	Door.new(_st).build(_st._on(leaf, Vector3(0, 0.004, 0)), -1.0)

	_lamp(Vector3(0, 2.2, 0.65), Color("ffe2b0"), 0.75, 5.0)
	_lamp(Vector3(0, HEIGHT + 1.9, OUT - 0.6), Color("ff6a4a"), 0.55, 4.0)


## The roof: felt, a parapet all round, and the stairhouse, with nothing between you and the sky.
func _build_roof() -> void:
	_st.enter_room("roof", Quarters.ROOF)
	var n := _st._here
	var render := _st._grained(Color("a3a496"), "plaster", 3.0)
	render.vertex_color_use_as_albedo = true
	render.vertex_color_is_srgb = true
	var zinc := _st._mat(Color("8d979c"), 0.85)
	var wood := _st._grained(Color("8a7d68"), "wood", 3.0)
	var dark := _st._mat(Color("34383a"), 0.7)
	var house := HOUSE

	# Strips of felt, laid across, with a gap for the stairs.
	var felts := [_st._grained(Color("5d6367"), "speck", 2.2), _st._grained(Color("555b5f"), "speck", 2.2)]
	var strip := 0
	for wing in WINGS:
		var z := wing.position.y
		while z < wing.end.y - 0.01:
			var to := minf(z + 1.0, wing.end.y)
			var runs := [[wing.position.x, wing.end.x, z, to]]
			if to > house.position.y and z < house.end.y:
				runs = [[wing.position.x, house.position.x, z, to], [house.end.x, wing.end.x, z, to],
					[house.position.x, house.end.x, z, minf(to, house.position.y)], [house.position.x, house.end.x, maxf(z, house.end.y), to]]
			for run in runs:
				if run[3] - run[2] > 0.001:
					_facet(n, Vector3(run[0], HEIGHT, run[2]), Vector3(run[1], HEIGHT, run[2]), Vector3(run[1], HEIGHT, run[3]), Vector3(run[0], HEIGHT, run[3]), Vector3.UP, felts[strip % 2])
					if run[2] == z and z > wing.position.y:  # not at the wall, or it would stick out through it
						_st._box(Vector3(run[1] - run[0], 0.006, [0.022, 0.034, 0.028][strip % 3]), Vector3((run[0] + run[1]) * 0.5, HEIGHT + 0.002, z), dark, n, 0.0)
			z = to
			strip += 1

	# Where one length of felt ends and the next begins, and two drains, with a grating over each.
	for i in 7:
		_st._box(Vector3(0.03, 0.006, 0.96), Vector3(fmod(i * 4.7, 11.0) - 1.6, HEIGHT + 0.002, i + 0.15 + 0.5), dark, n, 0.0)
	for at: Vector2 in [Vector2(9.6, 3.2), Vector2(0.4, 2.1)]:
		_st._cylinder(0.16, 0.008, Vector3(at.x, HEIGHT + 0.004, at.y), dark, n, -1.0, 20)
		for i in 6:
			var way := Vector3.RIGHT.rotated(Vector3.UP, i * PI / 6.0)
			_st._mesh(Shapes.tube([Vector3(at.x, HEIGHT + 0.01, at.y) - way * 0.09, Vector3(at.x, HEIGHT + 0.07, at.y), Vector3(at.x, HEIGHT + 0.01, at.y) + way * 0.09], 0.005, 2, 5), zinc, Vector3.ZERO, n)

	# The parapet, under a metal cap, and the outside of the walls below it.
	var thick := PARAPET.x
	var tall := PARAPET.y
	for i in EDGE.size():
		var a := EDGE[i]
		var b := EDGE[(i + 1) % EDGE.size()]
		var along := (b - a).normalized()
		var inward := Vector2(-along.y, along.x)
		# Every piece fills the corner where it ends. In an inner corner, the next one does.
		var next := (EDGE[(i + 2) % EDGE.size()] - b).normalized()
		var before := (a - EDGE[i - 1]).normalized()
		var from := a + along * (thick if along.dot(Vector2(-before.y, before.x)) > 0.0 else 0.0)
		var to := b + along * (0.0 if next.dot(inward) > 0.0 else thick)
		var mid := (from + to) * 0.5 + inward * thick * 0.5
		var long := from.distance_to(to)
		var is_across := absf(along.x) > 0.5
		if i == 0:
			mid += inward * 0.01  # behind the wall that _build_front() makes
		_st._box(Vector3(long, tall + 0.4, thick) if is_across else Vector3(thick, tall + 0.4, long), Vector3(mid.x, HEIGHT + tall * 0.5 - 0.2, mid.y), render, n, 0.0)
		# The felt goes up it on the inside, under a strip of metal.
		var foot_a := a + (Vector2(-before.y, before.x) + inward) * (thick + 0.006)
		var foot_b := b + (inward + Vector2(-next.y, next.x)) * (thick + 0.006)
		var foot := (foot_a + foot_b) * 0.5
		var run_long := foot_a.distance_to(foot_b)
		for piece: Array in [[0.20, 0.012, 0.10, dark], [0.03, 0.018, 0.20, zinc]]:
			_st._box(Vector3(run_long, piece[0], piece[1]) if is_across else Vector3(piece[1], piece[0], run_long), Vector3(foot.x, HEIGHT + piece[2], foot.y), piece[3], n, 0.0)
		# The cap sticks out a little on both sides, and is mitred at the corners.
		var turned := Vector2(-before.y, before.x) + inward
		var turning := inward + Vector2(-next.y, next.x)
		var cap := func(at: Vector2, corner: Vector2, deep: float, up: float) -> Vector3:
			return Vector3(at.x + corner.x * deep, HEIGHT + tall + up, at.y + corner.y * deep)
		var far := thick + 0.04
		_facet(n, cap.call(a, turned, -0.04, 0.03), cap.call(b, turning, -0.04, 0.03), cap.call(b, turning, far, 0.03), cap.call(a, turned, far, 0.03), Vector3.UP, zinc)
		for side: Array in [[-0.04, -1.0], [far, 1.0]]:
			_facet(n, cap.call(a, turned, side[0], -0.005), cap.call(b, turning, side[0], -0.005), cap.call(b, turning, side[0], 0.03), cap.call(a, turned, side[0], 0.03), Vector3(inward.x, 0, inward.y) * side[1], zinc)
		if i == 0:
			_build_front(n, render)
		else:
			_facet(n, Vector3(a.x, -3.0, a.y), Vector3(b.x, -3.0, b.y), Vector3(b.x, HEIGHT, b.y), Vector3(a.x, HEIGHT, a.y), Vector3(-inward.x, 0, -inward.y), render)

	# The stairhouse: a wedge that rises with the stairs.
	n = _from_door()
	house = Rect2(-0.67, HOUSE.position.x - DOOR_AT.x, 1.34, HOUSE.size.x)
	var flat := LEVEL
	var peak := HEIGHT + 2.4
	var a := house.position
	var b := house.end
	for x in [a.x, b.x]:
		var out := Vector3(-1.0 if x == a.x else 1.0, 0, 0)
		_facet(n, Vector3(x, HEIGHT, a.y), Vector3(x, HEIGHT, flat), Vector3(x, peak, flat), Vector3(x, HEIGHT, a.y), out, render)
		_facet(n, Vector3(x, HEIGHT, flat), Vector3(x, HEIGHT, b.y), Vector3(x, peak, b.y), Vector3(x, peak, flat), out, render)
	for part in [[a.y - 0.05, HEIGHT - 0.01, flat, peak + 0.025], [flat, peak + 0.025, b.y + 0.12, peak + 0.025]]:
		_facet(n, Vector3(a.x - 0.05, part[1], part[0]), Vector3(b.x + 0.05, part[1], part[0]), Vector3(b.x + 0.05, part[3], part[2]), Vector3(a.x - 0.05, part[3], part[2]), Vector3.UP, zinc)
		for x in [a.x - 0.05, b.x + 0.05]:
			var from := Vector3(x, part[1] - 0.02, part[0])
			var to := Vector3(x, part[3] - 0.02, part[2])
			var bar := _st._box(Vector3(0.03, 0.09, from.distance_to(to)), (from + to) * 0.5, zinc, n, 0.004)
			bar.rotation.x = -atan2(to.y - from.y, to.z - from.z)
	_st._box(Vector3(b.x - a.x + 0.13, 0.09, 0.03), Vector3((a.x + b.x) * 0.5, peak + 0.005, b.y + 0.12), zinc, n, 0.004)
	_facet(n, Vector3(a.x - 0.05, peak - 0.03, b.y), Vector3(b.x + 0.05, peak - 0.03, b.y), Vector3(b.x + 0.05, peak - 0.03, b.y + 0.12), Vector3(a.x - 0.05, peak - 0.03, b.y + 0.12), Vector3.DOWN, zinc)
	# Its front, around the way out. The frame shows from inside as well.
	var left := -DOOR.x * 0.5
	var right := DOOR.x * 0.5
	for r: Rect2 in [Rect2(a.x, 0, left - a.x, 2.4), Rect2(right, 0, b.x - right, 2.4), Rect2(left, EXIT_HIGH, DOOR.x, 2.4 - EXIT_HIGH)]:
		_st._box(Vector3(r.size.x, r.size.y, 0.1), Vector3(r.get_center().x, HEIGHT + r.get_center().y, OUT - 0.05), render, n, 0.0)
	var front := _st._parts.size()
	for x in [left + 0.02, right - 0.02]:
		_st._box(Vector3(0.04, EXIT_HIGH, 0.13), Vector3(x, HEIGHT + EXIT_HIGH * 0.5, OUT - 0.05), dark, n, 0.004)
	_st._box(Vector3(DOOR.x, 0.04, 0.13), Vector3(0, HEIGHT + EXIT_HIGH - 0.02, OUT - 0.05), dark, n, 0.004)
	_st._box(Vector3(DOOR.x, 0.03, 0.16), Vector3(0, HEIGHT + 0.005, OUT - 0.05), zinc, n, 0.004)
	var after := _st._parts.size()

	# Duckboards in front of it, to keep your feet dry.
	for x in [-0.45, 0.0, 0.45]:
		_st._box(Vector3(0.05, 0.03, 2.2), Vector3(x, HEIGHT + 0.015, OUT + 1.2), wood, n, 0.0)
	for i in 20:
		_st._box(Vector3(1.1, 0.02, 0.085), Vector3(0, HEIGHT + 0.04, OUT + 0.15 + i * 0.111), wood, n, 0.003)
	# Vents where the stairhouse begins. The mast in the corner is in models/wind_gauge.gd.
	for vent in [[-0.35, 0.5, 0.07], [0.25, 0.72, 0.09]]:
		var at := Vector3(vent[0], HEIGHT, 1.9)
		_st._cylinder(vent[2] * 1.5, 0.04, at + Vector3(0, 0.02, 0), dark, n)
		_st._cylinder(vent[2], vent[1], at + Vector3(0, vent[1] * 0.5, 0), zinc, n)
		_st._mesh(Shapes.lathe([[vent[2] * 1.7, 0.0], [vent[2] * 1.7, 0.03], [0.0, 0.11]], 20), zinc, at + Vector3(0, vent[1] + 0.04, 0), n)
		_st._cylinder(vent[2] * 0.6, 0.06, at + Vector3(0, vent[1] + 0.02, 0), dark, n)
	_st.wind_gauge.build(_st._on_wall(Vector3(MAST.x, HEIGHT, MAST.y), 0.0))
	for i in range(front, after):
		_st._parts[i].layers = Quarters.ROOF | Quarters.STAIRS
	# What the red lamp throws out through the door.
	_lamp(Vector3(0, HEIGHT + 1.5, OUT + 0.35), Color("ff6a4a"), 0.22, 2.6)


## The wall towards the road, with a hole for the front door. The window of the control room and the
## big door of the garage are only made to look at.
func _build_front(n: Node3D, render: Material) -> void:
	var z := EDGE[0].y
	var left := EDGE[0].x
	var right := EDGE[1].x
	var d: Dictionary = FloorPlan.DOORS["front door"]
	var gap := FloorPlan.DOORWAY
	var garage := Rect2((FloorPlan.ROOMS.garage as Rect2).get_center().x - 1.7, 0.0, 3.4, 2.2)
	var window := Rect2(-1.2, 1.37, 2.4, 0.95)
	var streaks := [[-1.28, 1.34, 0.8], [1.28, 1.34, 0.8]]
	for x in SPOUTS:
		streaks.append([x, HEIGHT, 1.7])
	_build_wall(n, render, z, [Rect2(d.x - gap.x * 0.5, 0.0, gap.x, gap.y), garage, window], streaks)
	for hole: Rect2 in [garage, window]:  # their sides
		var c := [hole.position, Vector2(hole.end.x, hole.position.y), hole.end, Vector2(hole.position.x, hole.end.y)]
		for i in 4:
			var p: Vector2 = c[i]
			var q: Vector2 = c[(i + 1) % 4]
			var into := (hole.get_center() - (p + q) * 0.5)
			_facet(n, Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), Vector3(q.x, q.y, z + SET_BACK), Vector3(p.x, p.y, z + SET_BACK), Vector3(into.x if i % 2 else 0.0, 0.0 if i % 2 else into.y, 0), render)
	var f := _st._on_wall(Vector3(0, 0, z), PI)  # so x is the other way round here
	var frame := _st._mat(Color("c9c6b6"), 0.6)
	var zinc := _st._mat(Color("8d979c"), 0.85)
	var back := _st._on(f, Vector3(0, 0, -SET_BACK))
	# Rain that the drains can't swallow runs out here.
	for x in SPOUTS:
		_st._cylinder(0.04, 0.14, Vector3(-x, HEIGHT + 0.04, 0.06), zinc, f, -1.0, 12).rotation.x = PI * 0.5
	# A strip of metal where the plinth begins, and a duct for the cables to the dishes.
	for r: Vector2 in [Vector2(left, d.x - gap.x * 0.5 - 0.07), Vector2(d.x + gap.x * 0.5 + 0.07, garage.position.x), Vector2(garage.end.x, right)]:
		_st._box(Vector3(r.y - r.x, 0.02, 0.02), Vector3(-(r.x + r.y) * 0.5, 0.0, 0.01), zinc, f, 0.0)
	_st._box(Vector3(0.10, 3.2, 0.05), Vector3(-11.9, 1.0, 0.025), zinc, f, 0.004)
	var warm := _st._flat(Color("8c8459"))
	var dim := _st._flat(Color("5f5b41"))
	for s in [-1.0, 1.0]:
		_st._quad(Vector2(1.14, 0.92), Vector3(s * 0.6, 1.83, 0.004), warm, back)
		_st._quad(Vector2(1.14, 0.16), Vector3(s * 0.6, 2.21, 0.005), dim, back)  # the blind, pulled up
		_st._box(Vector3(0.06, 1.02, 0.03), Vector3(s * 1.2, 1.83, 0.015), frame, back, 0.004)
	_st._box(Vector3(0.05, 0.92, 0.03), Vector3(0, 1.83, 0.015), frame, back, 0.004)
	_st._box(Vector3(2.46, 0.06, 0.03), Vector3(0, 2.32, 0.015), frame, back, 0.004)
	_st._box(Vector3(2.56, 0.03, 0.12), Vector3(0, 1.345, 0.05), zinc, f, 0.004)
	# The big door, with a ramp up to it.
	var big := -garage.get_center().x
	var paint := _st._mat(Color("8b9a94"), 0.5)
	for i in 4:
		_st._box(Vector3(3.4, 0.535, 0.03), Vector3(big, 0.275 + i * 0.55, 0.015), paint, back, 0.006)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.09, 2.29, 0.05), Vector3(big + s * 1.745, 1.145, 0.025), frame, f, 0.004)
	_st._box(Vector3(3.58, 0.09, 0.05), Vector3(big, 2.245, 0.025), frame, f, 0.004)
	var ramp := _st._box(Vector3(3.6, 0.3, 1.8), Vector3(big, -0.33, 0.80), _st._mat(Color("8b8c86")), f, 0.01)
	ramp.rotation.x = 0.2
	# A trim around the door, a small roof over it, a lamp, and the name of the place.
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.07, gap.y + 0.07, 0.025), Vector3(-d.x + s * (gap.x + 0.07) * 0.5, (gap.y + 0.07) * 0.5, 0.0125), frame, f, 0.004)
	_st._box(Vector3(gap.x, 0.07, 0.025), Vector3(-d.x, gap.y + 0.035, 0.0125), frame, f, 0.004)
	_st._box(Vector3(1.7, 0.06, 0.95), Vector3(-d.x, 2.62, 0.475), zinc, f, 0.008)
	for s in [-1.0, 1.0]:  # what holds it up
		_st._rod(Vector3(-d.x + s * 0.78, 2.98, 0.0), Vector3(-d.x + s * 0.78, 2.64, 0.80), 0.012, zinc, f)
	_st._box(Vector3(0.30, 0.15, 0.03), Vector3(-d.x, 2.34, 0.015), _st._mat(Color("34383a"), 0.7), f, 0.004)
	for x in [-0.05, 0.05]:
		_st._box(Vector3(0.008, 0.12, 0.10), Vector3(-d.x + x, 2.34, 0.055), _st._mat(Color("34383a"), 0.7), f, 0.0)
	var glow := _st._glow(Color("ffe2b0"))
	_st._box(Vector3(0.24, 0.10, 0.09), Vector3(-d.x, 2.34, 0.045), glow, f, 0.012)
	var lamp := _st._omni(Vector3(d.x, 2.25, z - 0.45), Color("ffe2b0"), 0.8, 5.0)
	lamp.light_cull_mask = Station.OUTSIDE | Quarters.ROOF
	lamp.light_specular = 0.2


## The front in small pieces, so that each corner can have its own shade: it is dirty near the ground and
## under the cap, and where water runs down. Holes and streaks are in x and y; a streak is [x, top, length].
func _build_wall(n: Node3D, m: Material, z: float, holes: Array, streaks: Array) -> void:
	var xs := []
	var ys := [-3.0, -0.6, -0.35, -0.2, -0.001, 0.0]
	for i in 62:
		xs.append(lerpf(EDGE[0].x, EDGE[1].x, i / 61.0))
	for i in 24:
		ys.append((i + 1) * (HEIGHT + PARAPET.y) / 24.0)
	for h: Rect2 in holes:
		xs.append_array([h.position.x, h.end.x])
		ys.append_array([h.position.y, h.end.y])
	for s: Array in streaks:
		xs.append_array([s[0] - 0.07, s[0], s[0] + 0.07])
	xs.sort()
	ys.sort()
	var noise := FastNoiseLite.new()
	noise.frequency = 0.5
	var shade := func(x: float, y: float) -> Color:
		var c := Color.WHITE.lerp(Color("b9bcae"), clampf(0.35 + 0.5 * noise.get_noise_2d(x * 2.0, y * 0.5), 0.0, 1.0) * 0.7)
		c = c.lerp(Color("7d8570"), 0.7 * smoothstep(0.45, -0.3, y))
		c = c.lerp(Color("8d9088"), 0.5 * smoothstep(3.7, 4.19, y))
		for s: Array in streaks:
			if y <= s[1]:
				c = c.lerp(Color("6f7268"), 0.6 * maxf(0.0, 1.0 - absf(x - s[0]) / 0.07) * clampf(1.0 - (s[1] - y) / s[2], 0.0, 1.0))
		return c * Color(0.72, 0.73, 0.72) if y < -0.0005 else c  # the plinth
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	for i in xs.size() - 1:
		for k in ys.size() - 1:
			var r := Rect2(xs[i], ys[k], xs[i + 1] - xs[i], ys[k + 1] - ys[k])
			if r.size.x < 0.0005 or r.size.y < 0.0005 or holes.any(func(h: Rect2) -> bool: return h.has_point(r.get_center())):
				continue
			var a := r.position
			var c := r.end
			for p: Vector2 in [a, Vector2(c.x, a.y), c, a, c, Vector2(a.x, c.y)]:
				verts.append(Vector3(p.x, p.y, z))
				colors.append(shade.call(p.x, p.y))
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	normals.fill(Vector3.FORWARD)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	_st._mesh(arrays, m, Vector3.ZERO, n)


## A flat piece with these four corners, in order, seen from the side that `out` points to.
func _facet(parent: Node3D, a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, m: Material) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var verts := PackedVector3Array([a, b, c, a, c, d])
	if normal.dot(out) < 0.0:
		normal = -normal
		verts = PackedVector3Array([a, c, b, a, d, c])
	var normals := PackedVector3Array()
	normals.resize(6)
	normals.fill(normal)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	_st._mesh(arrays, m, Vector3.ZERO, parent)
