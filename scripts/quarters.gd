class_name Quarters
extends RefCounted
## The rooms around the control room, and what they have in common: walls, doors and lamps. The hall and
## the archive, where the star charts and the papers are kept, are here too. The others are in bedroom.gd,
## bathroom.gd, entrance.gd and outhouse.gd. Where the rooms are is in floor_plan.gd.
##
## Built from the same pieces as the control room, so all of these use the station's own
## functions. Each room has a render layer, so that its lamps don't shine through the walls.

const HEIGHT := 2.5  ## Of these rooms. The control room is a little higher.
const HALL := 8      ## Render layers.
const BEDROOM := 16
const BATHROOM := 32
const ARCHIVE := 64
const STAIRS := 128
const ROOF := 256    ## Which the moon lights.
const ENTRANCE := 512
const GARAGE := 1024
const UTILITY := 2048
const LOW := 2.2     ## The ceiling of the utility room, under the stairs.
const LAYERS := {"control": 1, "hall": HALL, "bedroom": BEDROOM, "bathroom": BATHROOM, "archive": ARCHIVE, "stairs": STAIRS, "roof": ROOF,
	"entrance": ENTRANCE, "garage": GARAGE, "utility": UTILITY, "outside": ROOF}

const TRIM := Color("6b6250")
const PLATE := Vector2(0.88, 2.035)  ## A door, a little smaller than its doorway.
const THICK := 0.04

var _st: Station
var _trim: Material
var _steel: Material


func _init(station: Station) -> void:
	_st = station
	_trim = _st._mat(TRIM, 0.6)
	_steel = _st._mat(Color("b4b8ba"), 0.25)


func build() -> void:
	_build_doors()
	_st.enter_room("hall", HALL)
	_build_hall()
	_st.enter_room("bedroom", BEDROOM)
	Bedroom.new(self).build()
	_st.enter_room("bathroom", BATHROOM)
	Bathroom.new(self).build()
	_st.enter_room("archive", ARCHIVE)
	_build_archive()
	_st.enter_room("entrance", ENTRANCE)
	Entrance.new(self).build()
	_st.enter_room("garage", GARAGE)
	var outhouse := Outhouse.new(self)
	outhouse.build_garage()
	_st.enter_room("utility", UTILITY)
	outhouse.build_utility()
	_st.enter_room("", 1)
	# Where the bed used to be.
	ChartTable.new(_st).build(_st._on_wall(Vector3(1.3, 0, FloorPlan.ROOMS.control.end.y), PI))


# --- walls and doors ---

## The floor, the ceiling and the walls of a room, with openings where its doors are.
func _shell(room: String, wall: Material, floor_mat: Material, skirted := true, high := HEIGHT) -> void:
	_slabs(FloorPlan.ROOMS[room], floor_mat, high)
	for side in 4:
		build_wall(room, side, high, wall, skirted)


## A floor, and the ceiling over it.
func _slabs(r: Rect2, floor_mat: Material, high := HEIGHT) -> void:
	var mid := r.get_center()
	_st._box(Vector3(r.size.x, 0.1, r.size.y), Vector3(mid.x, -0.05, mid.y), floor_mat, null, 0.0)
	_st._box(Vector3(r.size.x + 0.1, 0.1, r.size.y + 0.1), Vector3(mid.x, high + 0.05, mid.y), _st._grained(Color("c9c6b4"), "plaster", 4.0), null, 0.0)


## One wall of a room, with its skirting and the casing of its doors. `side` counts from the one
## behind the control room's desk (0), by way of the left (1) and the back (2) to the right (3).
func build_wall(room: String, side: int, height: float, wall: Material, skirted := true) -> void:
	_wall_of(FloorPlan.ROOMS[room], side, height, wall, skirted)


## The same for any part of the floor. `ends` says where the wall stops at a corner that sticks out
## into the room: on its left (-1), on its right (1), or nowhere (0).
func _wall_of(r: Rect2, side: int, height: float, wall: Material, skirted := true, ends := 0) -> void:
	var mid := r.get_center()
	var out: Vector2 = [Vector2(0, -1), Vector2(-1, 0), Vector2(0, 1), Vector2(1, 0)][side]
	var at := mid + out * r.size * 0.5
	var n := _st._on_wall(Vector3(at.x, 0, at.y), side * PI * 0.5)
	var length := r.size.x if side % 2 == 0 else r.size.y
	const HALF := FloorPlan.WALL * 0.5
	var gap := FloorPlan.DOORWAY
	# The middles of the doorways in it, from left to right.
	var doors := []
	for d: Dictionary in FloorPlan.DOORS.values():
		var to_it := Vector2(d.x, d.z) - at
		if d.has("turned") == (side % 2 == 1) and absf(to_it.dot(out)) < FloorPlan.WALL and absf(to_it.dot(out.orthogonal())) < length * 0.5:
			doors.append(to_it.dot(-out.orthogonal()))
	doors.sort()
	var from := -length * 0.5
	for x: float in doors + [INF]:
		var to := minf(length * 0.5, x - gap.x * 0.5)
		# Out past the corners, so that no light gets through there.
		var a := from - (HALF if from == -length * 0.5 and ends != -1 else 0.0)
		var b := to + (HALF if x == INF and ends != 1 else 0.0)
		_st._box(Vector3(b - a, height, HALF), Vector3((a + b) * 0.5, height * 0.5, -HALF * 0.5), wall, n, 0.0)
		if skirted:
			a = from + (0.075 if from > -length * 0.5 else -0.018 if ends == -1 else 0.0)
			b = to - (0.075 if x != INF else -0.018 if ends == 1 else 0.0)
			_st._mesh(Shapes.moulding(_st._skirting(), b - a), _trim, Vector3((a + b) * 0.5, 0, 0), n)
		if x == INF:
			break
		_st._box(Vector3(gap.x, height - gap.y, HALF), Vector3(x, (height + gap.y) * 0.5, -HALF * 0.5), wall, n, 0.0)
		for s in [-1.0, 1.0]:
			_st._box(Vector3(0.075, gap.y + 0.075, 0.030), Vector3(x + s * (gap.x + 0.075) * 0.5, (gap.y + 0.075) * 0.5, 0.015), _trim, n, 0.006)
		_st._box(Vector3(gap.x, 0.075, 0.030), Vector3(x, gap.y + 0.0375, 0.015), _trim, n, 0.006)
		from = x + gap.x * 0.5


## The doors, and what is inside the doorways. They stand between two rooms, so they belong to
## neither: the light of both falls on them.
func _build_doors() -> void:
	var gap := FloorPlan.DOORWAY
	var names := {"control door": "CONTROL ROOM", "bedroom door": "ON CALL", "bathroom door": "WC", "archive door": "ARCHIVE", "stair door": "STAIRS",
		"entrance door": "ENTRANCE", "garage door": "GARAGE", "utility door": "UTILITY"}
	for door: String in FloorPlan.DOORS:
		if door == "front door":
			continue  # that is another kind; see models/front_door.gd
		var d: Dictionary = FloorPlan.DOORS[door]
		var layers: int = LAYERS[FloorPlan.sides(door)[0]] | LAYERS[d.room]
		_st.enter_room(door, layers)
		var frame := _st._on_wall(Vector3(d.x, 0, d.z), FloorPlan.facing(door))
		for s in [-1.0, 1.0]:
			_st._box(Vector3(0.012, gap.y, FloorPlan.WALL + 0.02), Vector3(s * (gap.x * 0.5 - 0.005), gap.y * 0.5, 0), _trim, frame, 0.0)
		_st._box(Vector3(gap.x, 0.012, FloorPlan.WALL + 0.02), Vector3(0, gap.y - 0.005, 0), _trim, frame, 0.0)
		_st._box(Vector3(gap.x, 0.05, FloorPlan.WALL), Vector3(0, -0.025, 0), _st._mat(Color("4d4a42"), 0.6), frame, 0.0)
		_st._box(Vector3(gap.x - 0.012, 0.005, 0.05), Vector3(0, 0.0025, 0), _steel, frame, 0.002)

		var leaf := _st.add_door(door)
		var side := -float(d.hinge)  # it reaches this way from the hinges
		var middle := Vector3(side * gap.x * 0.5, 0.004, -d.way * (FloorPlan.PIVOT + THICK * 0.5 + 0.002))
		_st._box(Vector3(PLATE.x, PLATE.y, THICK), middle + Vector3(0, PLATE.y * 0.5, 0), _st._mat(Color("59686b"), 0.5), leaf, 0.002)
		for face in [-1.0, 1.0]:
			var n := Node3D.new()
			leaf.add_child(n)
			n.position = middle + Vector3(0, 0, face * (THICK * 0.5 - 0.014))
			n.rotation.y = 0.0 if face > 0.0 else PI
			_st._door_face(n, side * face)
			# The name is on the side towards the hall.
			if face == (1.0 if d.room == "control" else -1.0):
				_st._box(Vector3(0.26, 0.07, 0.004), Vector3(0, 1.60, 0.018), _st._mat(Station.SIGN_WHITE), n, 0.001)
				_st._text(names[door], Vector3(0, 1.60, 0.0206), 0.034, Color("2b2d2f"), n)
		for y in [0.25, 1.02, 1.80]:
			_st._cylinder(0.008, 0.09, Vector3(0, y, 0), _steel, leaf, -1.0, 10)


## A fluorescent batten on the ceiling, `long` metres, along z or across.
func _batten(light: String, at: Vector2, long: float, across: bool, energy: float, reach: float, high := HEIGHT) -> void:
	var fit := Node3D.new()
	_st._here.add_child(fit)
	_st._moving.append(fit)  # so that it casts no shadow: its lamp hangs under it, and would draw it on the ceiling
	fit.position = Vector3(at.x, high, at.y)
	fit.rotation.y = 0.0 if across else PI * 0.5
	_st._box(Vector3(long, 0.035, 0.11), Vector3(0, -0.0175, 0), _st._mat(Color("d5d3c6"), 0.5), fit, 0.004)
	var glow := _st._glow(Color("e4f7e6"))
	glow.emission_energy_multiplier = 1.1
	_st._shine(light, glow, Color("a3a79e"))
	var cover := PackedVector2Array([Vector2(-0.048, 0.0)])
	for i in 9:
		var a := PI + i * PI / 8.0
		cover.append(Vector2(cos(a) * 0.048, sin(a) * 0.03 - 0.014))
	cover.append(Vector2(0.048, 0.0))
	_st._mesh(Shapes.moulding(cover, long - 0.05), glow, Vector3(0, -0.035, 0), fit)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.03, 0.052, 0.104), Vector3(s * (long * 0.5 - 0.014), -0.055, 0), _st._mat(Color("c4c2b4"), 0.5), fit, 0.004)
	var lamp := _st._omni(Vector3(at.x, high - 0.20, at.y), Color("dce6d2"), energy, reach)
	lamp.shadow_enabled = true
	lamp.shadow_blur = 2.0
	lamp.shadow_opacity = 0.65
	_st._switched(light, lamp)
	if light == "hall light":
		# It falls into the other rooms through their doors.
		lamp.light_cull_mask = HALL | BEDROOM | BATHROOM | ARCHIVE | ENTRANCE


# --- the hall ---

func _build_hall() -> void:
	var r: Rect2 = FloorPlan.ROOMS.hall
	_shell("hall", _st._grained(Color("aeb09a"), "plaster", 5.0), _st._grained(Color("6d7168"), "speck", 2.2))
	_batten("hall light", Vector2(r.get_center().x, r.get_center().y), 1.24, true, 0.62, 5.5)
	_st._build_switch("hall light")
	# The way out is through here.
	_st._exit_sign(_st._on_wall(Vector3(r.end.x, 0, FloorPlan.DOORS["entrance door"].z), -PI * 0.5))

	# At the far end. On top is what was too big to go inside.
	var lockers := _st._on_wall(Vector3(r.position.x, 0, r.get_center().y), PI * 0.5)
	Lockers.new(_st).build(lockers)
	HardHat.new(_st).build(_st._on(lockers, Vector3(-0.27, 1.884, 0.235), 0.45))
	Rucksack.new(_st).build(_st._on(lockers, Vector3(0.262, 1.884, 0.045), -0.10))
	Bench.new(_st).build(_st._on_wall(Vector3(1.5, 0, r.position.y), 0.0))
	var black := _st._mat(Color("26282b"), 0.4)
	Photos.hang(_st, "mars", 0.42, black, _st._on_wall(Vector3(0.98, 1.60, r.position.y), 0.0))
	Photos.hang(_st, "earthrise", 0.42, black, _st._on_wall(Vector3(1.50, 1.60, r.position.y), 0.0))
	Photos.hang(_st, "saturn", 0.42, black, _st._on_wall(Vector3(2.02, 1.60, r.position.y), 0.0))


# --- the archive ---

func _build_archive() -> void:
	var r: Rect2 = FloorPlan.ROOMS.archive
	_shell("archive", _st._grained(Color("a9a88f"), "plaster", 5.0), _st._grained(Color("736a58"), "speck", 2.2))
	_batten("archive light", Vector2(r.get_center().x, 8.95), 1.24, false, 0.80, 5.5)
	_st._build_switch("archive light")
	BoxShelves.new(_st).build(_st._on_wall(Vector3(r.end.x, 0, 8.95), -PI * 0.5))
	ChartRack.new(_st).build(_st._on_wall(Vector3(r.position.x, 0, 9.15), PI * 0.5))
	var cabinet := ChartCabinet.new(_st)
	var n := _st._on_wall(Vector3(FloorPlan.CABINET.get_center().x, 0, r.end.y), PI)
	cabinet.build(n)
	# The charts open the drawers, and lie in them.
	for i in cabinet.drawers.size():
		_st.charts.add_drawer("drawer %d" % i, n, cabinet.drawers[i], cabinet.inside(i), cabinet.front_of(i), ARCHIVE)
	_st.charts.add_shelf("cabinet", n, cabinet.on_top(), ARCHIVE)
	_st.charts.add_hook("left hook", _st._on_wall(Vector3(4.11, 1.64, r.end.y), PI), ARCHIVE)
	_st.charts.add_hook("right hook", _st._on_wall(Vector3(3.09, 1.64, r.end.y), PI), ARCHIVE)
