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

const SPINES := ["SCANS", "TAPE LOGS", "LETTERS", "REPORTS", "SKY SURVEY", "ACCOUNTS", "WEATHER", "REPAIRS"]
const SHEET := Vector2i(1208, 360)    ## All the labels.
const LABEL := Vector2(302, 60)       ## The label of a drawer.
const SPINE := Vector2(100, 76)       ## And of a box: 12 in a row.
const SPINES_AT := 190.0  ## Under those of the drawers.

var _st: Station
## Wood whose grain runs across (0), up (1) or along z (2).
var _wood: Array[StandardMaterial3D] = []
var _trim: Material
var _steel: Material
var _paper: StandardMaterial3D  ## Shows SHEET.


func _init(station: Station) -> void:
	_st = station
	_trim = _st._mat(TRIM, 0.6)
	_steel = _st._mat(Color("b4b8ba"), 0.25)


func build() -> void:
	for along in 3:
		var m := _st._grained(Color("85583a"), "plaster", 9.0)
		m.roughness = 0.5
		m.uv1_scale[along] = 0.45
		_wood.append(m)
	_paper = _st._drawn(SHEET, _draw_sheet)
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
	_st.entrance = Entrance.new(self)
	_st.entrance.build()
	_st.enter_room("garage", GARAGE)
	var outhouse := Outhouse.new(self)
	outhouse.build_garage()
	_st.enter_room("utility", UTILITY)
	outhouse.build_utility()
	_st.enter_room("", 1)
	_build_table()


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
			continue  # that is another kind; see entrance.gd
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

	_build_lockers()
	_build_bench(Vector3(1.5, 0, r.position.y), 0.0)
	var black := _st._mat(Color("26282b"), 0.4)
	Photos.hang(_st, "mars", 0.42, black, _st._on_wall(Vector3(0.98, 1.60, r.position.y), 0.0))
	Photos.hang(_st, "earthrise", 0.42, black, _st._on_wall(Vector3(1.50, 1.60, r.position.y), 0.0))
	Photos.hang(_st, "saturn", 0.42, black, _st._on_wall(Vector3(2.02, 1.60, r.position.y), 0.0))


## Two lockers at the far end of the hall, for those on the rota. Each has a card with a name, and
## something on top that was too big to go inside.
func _build_lockers() -> void:
	var r: Rect2 = FloorPlan.ROOMS.hall
	var n := _st._on_wall(Vector3(r.position.x, 0, r.get_center().y), PI * 0.5)
	var prints := _st._drawn(LOCKER_SHEET, _draw_locker_sheet)
	_st._box(Vector3(0.98, 0.08, 0.375), Vector3(0, 0.04, 0.19), _st._mat(Color("2a302e")), n, 0.002)
	for i in 2:
		var locker := Node3D.new()
		n.add_child(locker)
		locker.position.x = (i - 0.5) * 0.516  # a dark seam of 2 mm between them
		_build_locker(i, locker, prints)
	_build_padlock(Vector3(-0.258 + LATCH.x, LATCH.y, FIELD), n)
	_build_scarf(Vector3(0.258, 0, 0), n)
	_build_hard_hat(Vector3(-0.27, 1.884, 0.235), n, prints)
	_build_rucksack(Vector3(0.262, 1.884, 0.045), n)
	_st._shadow(Vector2(0.60, 1.20), Vector3(r.position.x + 0.24, 0.003 - Station.TOP, r.get_center().y))


const LOCKER := Vector3(0.514, 1.80, 0.420)
const RIM := 0.4205  ## How far the rim of a locker door is from the wall,
const FIELD := 0.4165     ## and the panel that is pressed in.
const LATCH := Vector2(0.163, 1.03)
const LOCKER_SHEET := Vector2i(384, 256)
const NAME_CARDS := Rect2(0, 0, 160, 68)  ## The first; the other is below it.
const SATURN := Rect2(176, 4, 176, 176)
const HAT_BADGE := Rect2(4, 188, 120, 60)
const MAKER := Rect2(132, 196, 160, 40)


## Folded from sheet steel: a carcass with a frame round its mouth, and a door set in the frame
## with 3 mm to spare. The door has a rim, and a panel that is pressed in.
func _build_locker(i: int, n: Node3D, prints: StandardMaterial3D) -> void:
	var body := _st._mat(Color("5f6e68"), 0.5)
	var paint := _st._mat(Color("6f7f78"), 0.5)
	var gap := _st._mat(Color("1b201e"))
	var w := LOCKER.x
	var h := LOCKER.y
	var middle := Vector3(0, 0.08 + h * 0.5, 0)
	_st._mesh(Shapes.loft([[w - 0.048, h - 0.060, 0.004, 0.400], [w - 0.048, h - 0.060, 0.004, 0.418], [w - 0.051, h - 0.063, 0.005, LOCKER.z],
		[w - 0.005, h - 0.005, 0.003, LOCKER.z], [w, h, 0.005, LOCKER.z - 0.0025], [w, h, 0.005, 0.0]], false, false), body, middle, n)
	_st._quad(Vector2(w - 0.04, h - 0.05), middle + Vector3(0, 0, 0.401), gap, n)
	# The top is a lid with a lip.
	_st._mesh(Shapes.loft([[w - 0.004, 0.428, 0.006, 0.0045], [w, 0.432, 0.008, 0.002], [w, 0.432, 0.008, -0.016], [w - 0.004, 0.428, 0.006, -0.018]]),
		body, Vector3(0, 1.880, 0.216), n).rotation.x = -PI * 0.5

	var d := Vector2(w - 0.054, h - 0.066)
	var p := d - Vector2(0.068, 0.068)
	_st._mesh(Shapes.loft([[p.x, p.y, 0.008, FIELD], [p.x + 0.007, p.y + 0.007, 0.011, RIM], [d.x - 0.005, d.y - 0.005, 0.004, RIM],
		[d.x, d.y, 0.006, RIM - 0.0025], [d.x, d.y, 0.006, 0.403]], false, false), paint, middle, n)
	# Boots and elbows have left their marks: x, y, how wide and how deep.
	var dents: Array = [[Vector3(-0.05, 0.62, 0.055), 0.0110], [Vector3(0.045, 0.555, 0.036), 0.0060]] if i == 0 else [[Vector3(-0.08, 0.80, 0.050), 0.0090]]
	var pressed := func(q: Vector2) -> Vector3:
		var at := Vector3((q.x - 0.5) * p.x, middle.y + (0.5 - q.y) * p.y, FIELD)
		for dent: Array in dents:
			at.z -= dent[1] * exp(-Vector2(at.x - dent[0].x, at.y - dent[0].y).length_squared() / (dent[0].z * dent[0].z))
		return at
	_st._mesh(Shapes.printed(pressed, Vector2i(12, 60), Rect2()), paint, Vector3.ZERO, n)

	for low: float in [1.590, 0.265]:
		for k in 5:
			_louvre(Vector3(0, low + k * 0.032, FIELD), 0.110, paint, gap, n)
			if low < 1.0:
				# You see these from above, where the hood hides the slit but not its shadow.
				_st._box(Vector3(0.206, 0.0070, 0.0008), Vector3(0, low + k * 0.032 - 0.0155, FIELD + 0.0006), _st._mat(Color("4a5652"), 0.5), n, 0.0)
	# Three hinges, each of three knuckles on a pin.
	for y: float in [0.30, 0.98, 1.66]:
		var hinge := []
		for k in 3:
			var foot := -0.036 + k * 0.024
			hinge.append_array([[0.0045, foot], [0.0062, foot + 0.0012], [0.0062, foot + 0.0228], [0.0045, foot + 0.024]])
		_st._mesh(Shapes.lathe([[0.0, -0.036]] + hinge + [[0.0, 0.036]], 10), body, Vector3(-d.x * 0.5 - 0.0015, y, 0.4215), n)

	_st._mesh(Shapes.halo(Vector2(0.076, 0.034), 0.009, 0.6), _st._blob, Vector3(0.001, 1.497, FIELD + 0.0004), n)
	# The card slides into a holder from above.
	_st._mesh(Shapes.sheet(Vector2(0.074, 0.0315), _st._portion(Rect2(NAME_CARDS.position + Vector2(0, i * NAME_CARDS.size.y), NAME_CARDS.size).grow(-2.0), LOCKER_SHEET), _st._level, 1),
		prints, Vector3(0, 1.500 + i * 0.001, FIELD + 0.0012), n)
	_st._box(Vector3(0.082, 0.0060, 0.0034), Vector3(0, 1.4820, FIELD + 0.0017), _steel, n, 0.0012)
	for x: float in [-0.0385, 0.0385]:
		_st._box(Vector3(0.0060, 0.0400, 0.0034), Vector3(x, 1.4990, FIELD + 0.0017), _steel, n, 0.0012)
		_small_screw(Vector3(x * 1.26, 1.500, FIELD), 0.0032, n)
		_st._box(Vector3(0.0135, 0.0095, 0.0014), Vector3(x * 1.23, 1.500, FIELD + 0.0004), _steel, n, 0.0005)
	_st._mesh(Shapes.sheet(Vector2(0.048, 0.012), _st._portion(MAKER, LOCKER_SHEET), _st._level, 1), prints, Vector3(-0.165, 1.8305, RIM + 0.0006), n)

	_build_latch(Vector3(LATCH.x, LATCH.y, FIELD), n)
	if i == 1:
		_st._mesh(Shapes.disc(0.041, _st._portion(SATURN, LOCKER_SHEET), 32), prints, Vector3(-0.105, 1.36, FIELD + 0.0008), n)


## A slit that is pressed out into a small hood, open below.
func _louvre(at: Vector3, half: float, m: Material, gap: Material, parent: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	for p: Vector2 in [Vector2(0.0110, 0.0), Vector2(0.0080, 0.0018), Vector2(-0.0050, 0.0078), Vector2(-0.0075, 0.0080), Vector2(-0.0085, 0.0066), Vector2(-0.0070, 0.0050)]:
		var row := PackedVector3Array()
		for k: float in [-1.0, -0.985, -0.95, -0.89, 0.89, 0.95, 0.985, 1.0]:
			var deep := sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (absf(k) - 0.89) / 0.11), 2.0)))
			row.append(Vector3(k * half, lerpf(0.004, p.x, 0.35 + 0.65 * deep), p.y * deep))
		rows.append(row)
	_st._mesh(Shapes.grid(rows), m, at, parent)
	_st._box(Vector3(half * 1.86, 0.0080, 0.0008), at + Vector3(0, -0.0085, 0.0006), gap, parent, 0.0)


## A screw with a slot, no bigger than it has to be. There are many.
func _small_screw(at: Vector3, r: float, parent: Node3D) -> void:
	_st._turned([[r, 0.0], [r * 0.8, r * 0.4], [0.0, r * 0.5]], at + Vector3(0, 0, 0.0008), _steel, parent, 8)
	_st._box(Vector3(r * 1.5, r * 0.35, r * 0.2), at + Vector3(0, 0, 0.0008 + r * 0.45), _st._mat(Color("2a302e")), parent, 0.0).rotation.z = at.x * 41.0 + at.y * 67.0


## A handle that turns, and drops over an eye that takes a padlock.
func _build_latch(at: Vector3, parent: Node3D) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	_st._mesh(Shapes.loft([[0.033, 0.121, 0.0075, 0.0032], [0.036, 0.124, 0.009, 0.0018], [0.036, 0.124, 0.009, 0.0]], true, false), _steel, Vector3(0, -0.018, 0), n)
	_st._mesh(Shapes.halo(Vector2(0.026, 0.112), 0.012, 0.6), _st._blob, Vector3(0.001, -0.021, 0.0006), n)
	for y: float in [0.034, -0.071]:
		_small_screw(Vector3(0, y, 0.0026), 0.0042, n)
	_st._turned([[0.0150, 0.0030], [0.0150, 0.0060], [0.0125, 0.0075], [0.0125, 0.0100]], Vector3.ZERO, _steel, n, 20)
	# From the boss down to the tip.
	_st._mesh(Shapes.loft([[0.0230, 0.0065, 0.0030, 0.0125], [0.0265, 0.0085, 0.0040, 0.0090], [0.0255, 0.0085, 0.0040, -0.0060], [0.0165, 0.0070, 0.0032, -0.0220],
		[0.0165, 0.0060, 0.0028, -0.0540], [0.0140, 0.0045, 0.0020, -0.0585]], true, true, true), _steel, Vector3(0, 0, 0.0138), n).rotation.x = -PI * 0.5
	_st._box(Vector3(0.0062, 0.0230, 0.0006), Vector3(0, -0.0430, 0.0170), _st._mat(Color("1b201e")), n, 0.0)
	var eye := [Vector3(0, -0.0350, 0.004), Vector3(0, -0.0350, 0.0235)]
	for q in Shapes.arc(Vector2(-0.0430, 0.0235), 0.0080, 0.0, 2.0, 6):
		eye.append(Vector3(0, q.x, q.y))
	eye.append(Vector3(0, -0.0510, 0.004))
	_st._mesh(Shapes.tube(eye, 0.0019, 1, 6), _steel, Vector3.ZERO, n)


## Hangs from the eye of a latch at `at`.
func _build_padlock(at: Vector3, parent: Node3D) -> void:
	var lock := Node3D.new()
	parent.add_child(lock)
	lock.position = at + Vector3(0, -0.0462, 0.0225)
	lock.rotation.z = 0.05
	_st._mesh(Shapes.halo(Vector2(0.026, 0.020), 0.013, 0.7), _st._blob, Vector3(0.002, -0.046, -0.0212), lock)
	var brass := _st._mat(Color("9a8250"), 0.25)
	var bow := [Vector3(-0.0115, -0.030, 0), Vector3(-0.0115, -0.0115, 0)]
	for q in Shapes.arc(Vector2(0, -0.0115), 0.0115, 2.0, 0.0, 8):
		bow.append(Vector3(q.x, q.y, 0))
	bow.append(Vector3(0.0115, -0.030, 0))
	_st._mesh(Shapes.tube(bow, 0.0028, 1, 8), _steel, Vector3.ZERO, lock)
	_st._mesh(Shapes.loft([[0.0350, 0.0300, 0.0050, 0.0072], [0.0385, 0.0335, 0.0065, 0.0055], [0.0385, 0.0335, 0.0065, -0.0055], [0.0350, 0.0300, 0.0050, -0.0072]]),
		brass, Vector3(0, -0.0405, 0), lock)
	# The bottom third is a cap, and the maker is stamped in an oval.
	_st._box(Vector3(0.0392, 0.0013, 0.0118), Vector3(0, -0.0500, 0), _st._mat(Color("5c4a26")), lock, 0.0)
	_st._mesh(Shapes.loft([[0.0195, 0.0095, 0.0047, 0.0080], [0.0210, 0.0110, 0.0054, 0.0068]], true, false), brass, Vector3(0, -0.0370, 0), lock)


## Something flat or round along a path, such as a strap, seen from all sides. `section` gives the
## outline for how far along you are (0 to 1) and how far round (0 to 1, from the back): x across, y out.
func _swept(points: Array, steps: int, around: int, section: Callable) -> Array:
	var path := PackedVector3Array()
	for i in points.size() - 1:
		for k in steps:
			path.append((points[i] as Vector3).cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, points.size() - 1)], float(k) / steps))
	path.append(points[-1])
	var last := path.size() - 1
	var place := func(q: Vector2) -> Vector3:
		var i := roundi(q.y * last)
		var dir := (path[mini(i + 1, last)] - path[maxi(i - 1, 0)]).normalized()
		var across := (Vector3.RIGHT - dir * dir.x).normalized()
		var s: Vector2 = section.call(q.y, q.x)
		return path[i] + across * s.x + dir.cross(across) * s.y
	return Shapes.printed(place, Vector2i(around, last), Rect2())


## The outline of a strap `half` wide each way and `thick` through. It gets narrower by `less` at the
## very end, which rounds the corners of a flap.
func _flat_section(half: float, thick: float, less := 0.0) -> Callable:
	return func(along: float, around: float) -> Vector2:
		const RING := [[0, -1], [-0.9, -1], [-1, -0.4], [-1, 0.4], [-0.9, 1], [0, 1], [0.9, 1], [1, 0.4], [1, -0.4], [0.9, -1], [0, -1]]
		var k: Array = RING[roundi(around * 10)]
		return Vector2(k[0] * (half - less * pow(maxf(0.0, along * 5.0 - 4.0), 2.0)), k[1] * thick * 0.5)


## The end of somebody's scarf, caught in the door.
func _build_scarf(at: Vector3, parent: Node3D) -> void:
	var path := [Vector3(0.2310, 0.690, 0.412), Vector3(0.2290, 0.692, 0.428), Vector3(0.2240, 0.672, 0.4375), Vector3(0.2170, 0.630, 0.4350), Vector3(0.2120, 0.560, 0.4320),
		Vector3(0.2090, 0.480, 0.4315), Vector3(0.2080, 0.400, 0.4315)]
	var folds := func(along: float, around: float) -> Vector2:
		var a := (around * 2.0 - 1.0) * PI
		var open := smoothstep(0.0, 0.75, along)
		var x := sin(a) * lerpf(0.0080, 0.044, open)
		var fold := cos(sin(a) * 7.5 + 0.8 + along * 0.7) * 0.0042 * (1.0 - 0.45 * along) * smoothstep(0.1, 0.35, along)
		return Vector2(x, cos(a) * lerpf(0.017, 0.0048, smoothstep(0.0, 0.4, along)) + (fold if absf(a) < PI * 0.5 else 0.0) * absf(cos(a)))
	const AROUND := 32
	var cloth := _swept(path, 6, AROUND, folds)
	var red := Color("7d3029")
	var cream := Color("b9b099")
	var colors := PackedColorArray()
	for v in (cloth[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
		# Six points to each cell of the grid. It is darker down in the folds.
		var row := v / 6 / AROUND
		var cell: int = v / 6 % AROUND + [0, 1, 1, 0, 1, 0][v % 6]
		var deep := 0.5 - 0.5 * cos(sin((cell * 2.0 / AROUND - 1.0) * PI) * 7.5 + 0.8 + row * 0.02)
		colors.append((cream if row in [14, 15, 18, 19, 27, 28, 31, 32] else red).darkened(0.34 * deep))
	cloth[Mesh.ARRAY_COLOR] = colors
	_st._mesh(cloth, _st._mat(Color.WHITE), at, parent)
	for i in 8:
		var x := 0.2080 + (i - 3.5) * 0.0112
		var foot := Vector3(x + sin(i * 2.3) * 0.0025, 0.356 + sin(i * 4.1) * 0.003, 0.4305)
		_st._rod(at + Vector3(x, 0.402, 0.4315), at + foot, 0.0026, _st._mat([cream, red.darkened(0.1)][i % 2]), parent, 0.0040)
	_st._mesh(Shapes.halo(Vector2(0.060, 0.22), 0.022, 0.6), _st._blob, at + Vector3(0.206, 0.475, RIM + 0.0006), parent)


## For going up to the dishes.
func _build_hard_hat(at: Vector3, parent: Node3D, prints: StandardMaterial3D) -> void:
	var hat := Node3D.new()
	parent.add_child(hat)
	hat.position = at
	hat.rotation.y = 0.45
	var shell := _st._mat(Color("b08a30"), 0.5)
	# A ridge along the middle, and a lower one on each side.
	var dome := func(q: Vector2) -> Vector3:
		var a := q.x * TAU
		var up := q.y * PI * 0.5
		var out := Vector3(sin(a) * sin(up) * 0.104, cos(up) * 0.128, cos(a) * sin(up) * 0.126)
		var bump := 0.0065 * (smoothstep(0.017, 0.011, absf(out.x)) + 0.6 * smoothstep(0.008, 0.003, absf(absf(out.x) - 0.040)))
		return out * (1.0 + bump * smoothstep(1.0, 0.72, q.y) / 0.128) + Vector3(0, 0.012, 0)
	_st._mesh(Shapes.printed(dome, Vector2i(72, 12), Rect2()), shell, Vector3.ZERO, hat)
	# The brim: from under the shell out over the edge, longest in front.
	var brim := func(q: Vector2) -> Vector3:
		var a := q.x * TAU
		var ring: Array = [[0.0, 0.014], [0.25, 0.0115], [0.85, 0.0075], [1.0, 0.0060], [1.0, 0.0030], [0.9, 0.0015]][roundi(q.y * 5)]
		var peak := pow(maxf(0.0, cos(a)), 2.0)
		var reach: float = ring[0] * lerpf(0.011, 0.040, peak)
		return Vector3(sin(a) * (0.1035 + reach), ring[1] - 0.004 * peak * ring[0] + 0.002, cos(a) * (0.1255 + reach))
	_st._mesh(Shapes.printed(brim, Vector2i(48, 5), Rect2()), shell, Vector3.ZERO, hat)
	var badge := func(q: Vector2) -> Vector3:
		var x := (q.x - 0.5) * 0.050
		var y := 0.066 - (q.y - 0.5) * 0.025
		return Vector3(x, y, 0.1345 * sqrt(1.0 - pow(x / 0.110, 2.0) - pow((y - 0.012) / 0.134, 2.0)))
	_st._mesh(Shapes.printed(badge, Vector2i(6, 3), _st._portion(HAT_BADGE, LOCKER_SHEET)), prints, Vector3.ZERO, hat)


## An old canvas rucksack with leather straps, leaning on the wall.
func _build_rucksack(at: Vector3, parent: Node3D) -> void:
	var bag := Node3D.new()
	parent.add_child(bag)
	bag.position = at + Vector3(0, 0.170, 0)
	bag.rotation.y = -0.10
	var canvas := _st._mat(Color("6d6347"))
	var pocket := _st._mat(Color("665c41"))
	var leather := _st._mat(Color("4a3122"), 0.5)
	# It isn't full: wide at the foot, and slack at the top.
	var slump := func(v: Vector3) -> Vector3:
		var up := v.y / 0.17
		return Vector3(v.x * (1.0 - 0.09 * up) + sin(v.y * 31.0) * 0.003, v.y + (0.012 * cos(v.x * 14.0) if up > 0.5 else 0.0), v.z * (1.0 - 0.13 * up) + 0.004 * sin(v.x * 23.0 + v.y * 17.0) * smoothstep(0.03, 0.12, v.z))
	_st._mesh(Shapes.cushion(Vector2(0.340, 0.340), 0.070, [[0.110, 0.186], [0.060, 0.182], [0.030, 0.170], [0.010, 0.145], [0.0, 0.110], [0.0, 0.060], [0.012, 0.025], [0.045, 0.0]], slump),
		canvas, Vector3.ZERO, bag)
	var out := func(v: Vector3) -> Vector3: return v + Vector3(0, 0, 0.010 * -v.y / 0.07)
	_st._mesh(Shapes.cushion(Vector2(0.200, 0.140), 0.030, [[0.050, 0.046], [0.022, 0.043], [0.007, 0.032], [0.0, 0.015], [0.0, 0.0]], out), pocket, Vector3(0, -0.078, 0.180), bag)
	# The flap over the top, a small one over the pocket, and the straps that hold them. The hems
	# are flaps of their own, a little larger and just behind.
	var flap := _st._mat(Color("776c4e"))
	var hem := _st._mat(Color("3f3626"))
	for k in 2:
		_st._mesh(_swept([Vector3(0, 0.130, 0.004), Vector3(0, 0.182, 0.030), Vector3(0, 0.196, 0.085), Vector3(0, 0.180, 0.140), Vector3(0, 0.120, 0.180), Vector3(0, 0.040 - k * 0.005, 0.196)], 5, 10,
			_flat_section(0.152 + k * 0.004, 0.006 - k * 0.003, 0.035)), [flap, hem][k], Vector3.ZERO, bag)
		_st._mesh(_swept([Vector3(0, -0.012, 0.176), Vector3(0, -0.012, 0.205), Vector3(0, -0.030, 0.224), Vector3(0, -0.066 - k * 0.004, 0.231)], 6, 10,
			_flat_section(0.100 + k * 0.003, 0.005 - k * 0.003, 0.030)), [flap, hem][k], Vector3.ZERO, bag)
	for x: float in [-0.085, 0.085]:
		_st._mesh(_swept([Vector3(x, 0.196, 0.110), Vector3(x, 0.170, 0.158), Vector3(x, 0.120, 0.1855), Vector3(x, 0.040, 0.2015), Vector3(x, -0.004, 0.2080 + 0.004)], 3, 10,
			_flat_section(0.0100, 0.0035)), leather, Vector3.ZERO, bag)
		_buckle(Vector3(x, 0.068, 0.1995), bag)
	_st._mesh(_swept([Vector3(0, -0.018, 0.2190), Vector3(0, -0.040, 0.2300), Vector3(0, -0.066, 0.2350), Vector3(0, -0.106, 0.2350)], 3, 10, _flat_section(0.0085, 0.0035)), leather, Vector3.ZERO, bag)
	_buckle(Vector3(0, -0.074, 0.2365), bag)
	# A loop to carry it by, and a strap for the shoulder that was left hanging over the edge.
	_st._mesh(Shapes.tube([Vector3(-0.045, 0.185, 0.030), Vector3(-0.032, 0.222, 0.026), Vector3(0.0, 0.235, 0.024), Vector3(0.032, 0.222, 0.026), Vector3(0.045, 0.185, 0.030)], 0.0055, 4, 6), leather, Vector3.ZERO, bag)
	_st._mesh(_swept([Vector3(0.176, -0.130, 0.080), Vector3(0.186, -0.160, 0.150), Vector3(0.184, -0.1655, 0.240), Vector3(0.180, -0.1655, 0.340), Vector3(0.179, -0.1665, 0.3760),
		Vector3(0.179, -0.1780, 0.3940), Vector3(0.179, -0.2050, 0.3960), Vector3(0.179, -0.2650, 0.3945)], 3, 10, _flat_section(0.0130, 0.0035)), leather, Vector3.ZERO, bag)
	for k in 3:
		_st._turned([[0.0022, 0.0], [0.0, 0.0002]], Vector3(0.179, -0.206 - k * 0.018, 0.3982), _st._mat(Color("1b201e")), bag, 8)


func _buckle(at: Vector3, parent: Node3D) -> void:
	_st._mesh(Shapes.loft([[0.0200, 0.0140, 0.002, 0.0], [0.0200, 0.0140, 0.002, 0.0040], [0.0275, 0.0215, 0.004, 0.0040], [0.0275, 0.0215, 0.004, 0.0]], false, false), _steel, at, parent)
	_st._box(Vector3(0.0028, 0.0180, 0.0024), at + Vector3(0, 0, 0.0042), _steel, parent, 0.0)


## The name cards, the sticker, the badge and the maker's plates.
func _draw_locker_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var card := Color("d3cfb8")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), card)
	for i in 2:
		var o := NAME_CARDS.position + Vector2(0, i * NAME_CARDS.size.y)
		c.draw_line(o + Vector2(42, 8), o + Vector2(42, 60), Color("8c2f2a"), 2.0)
		c.draw_string(font, o + Vector2(0, 48), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 42, 36, Station.PRINT)
		c.draw_line(o + Vector2(50, 52), o + Vector2(152, 52), Color("a5a28f"), 1.5)
		Station.scrawl(c, ["Lind", "Okoro"][i], o + Vector2(54, 48), 21.0, Station.PEN)
	# From somebody's holiday, or a cereal box.
	var night := Color("22344f")
	var gold := Color("c39a4e")
	c.draw_rect(SATURN.grow(4), Color("cfc9b4"))
	var o := SATURN.get_center()
	c.draw_circle(o, 80, night, true, -1.0, true)
	for star: Array in [[-52, -30, 2.5], [-30, -56, 2.0], [40, -50, 3.0], [58, -14, 2.0], [-58, 22, 2.0], [16, -62, 1.8]]:
		c.draw_circle(o + Vector2(star[0], star[1]), star[2], card, true, -1.0, true)
	c.draw_set_transform(o + Vector2(0, -8), -0.35)
	var ring := func(from: float, to: float) -> void:
		var pts := PackedVector2Array()
		for k in 25:
			pts.append(Vector2.from_angle(lerpf(from, to, k / 24.0)) * Vector2(56, 14))
		c.draw_polyline(pts, Color("d9c48c"), 7.0, true)
	ring.call(PI, TAU)
	c.draw_circle(Vector2.ZERO, 31, gold, true, -1.0, true)
	c.draw_line(Vector2(-29, -8), Vector2(29, -8), gold.darkened(0.18), 5.0)
	c.draw_line(Vector2(-25, 14), Vector2(25, 14), gold.darkened(0.18), 5.0)
	ring.call(0.0, PI)
	c.draw_set_transform(Vector2.ZERO)
	_st._centred(c, "NIGHT OWL", o.y + 56, 120, 17, card, o.x - 60)
	c.draw_rect(HAT_BADGE.grow(4), Color("2c4a66"))
	c.draw_rect(HAT_BADGE.grow(-4), card, false, 2.0)
	c.draw_string(font, HAT_BADGE.position + Vector2(0, 42), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, HAT_BADGE.size.x, 34, card)
	c.draw_rect(MAKER.grow(4), Color("3a3b3a"))
	c.draw_string(font, MAKER.position + Vector2(0, 30), "CORVAL", HORIZONTAL_ALIGNMENT_CENTER, MAKER.size.x, 28, Color("c9c7b8"))


## A bench to sit on while you tie your boots: slats screwed to a frame of bent steel tube, with
## bars to put the boots on.
func _build_bench(at: Vector3, turn: float) -> void:
	var enamel := _st._mat(Color("4a5551"), 0.5)
	var rubber := _st._mat(Color("1b1d1e"))
	var n := _st._on_wall(at, turn)
	const TUBE := 0.0135
	var under_slats := 0.432
	for i in 4:
		var slat := [[0.0710, 0.0220, 0.005, 0.650], [0.0760, 0.0265, 0.007, 0.6475], [0.0780, 0.0280, 0.0075, 0.644],
			[0.0780, 0.0280, 0.0075, -0.644], [0.0760, 0.0265, 0.007, -0.6475], [0.0710, 0.0220, 0.005, -0.650]]
		# The grain runs along the slat, whichever way the bench stands.
		_st._mesh(Shapes.loft(slat), _wood[0 if turn == 0.0 else 2], Vector3(0, under_slats + 0.014, 0.070 + i * 0.0900), n).rotation.y = PI * 0.5
		for x: float in [-0.52, 0.52]:
			for side: float in [-0.020, 0.020]:
				var screw := Node3D.new()
				n.add_child(screw)
				screw.position = Vector3(x, under_slats + 0.0282, 0.070 + i * 0.0900 + side)
				screw.rotation.x = -PI * 0.5
				_st._turned([[0.0062, 0.0], [0.0062, 0.0002], [0.0, 0.0002]], Vector3.ZERO, _st._mat(Color("2a1a10")), screw, 12)
				_st._turned([[0.0052, 0.0004], [0.0, 0.0010]], Vector3.ZERO, _st._mat(Color("83888a"), 0.25), screw, 10)
				_st._box(Vector3(0.0080, 0.0016, 0.0004), Vector3(0, 0, 0.0012), rubber, screw, 0.0).rotation.z = x * 3.0 + i * 1.9 + side * 40.0
	for x: float in [-0.52, 0.52]:
		# Each end is one tube, bent twice.
		var top := under_slats - TUBE
		var bend := 0.050
		var tube := [Vector3(x, 0.012, 0.052)]
		for q in Shapes.arc(Vector2(0.052 + bend, top - bend), bend, 2.0, 1.0, 6):
			tube.append(Vector3(x, q.y, q.x))
		for q in Shapes.arc(Vector2(0.358 - bend, top - bend), bend, 1.0, 0.0, 6):
			tube.append(Vector3(x, q.y, q.x))
		tube.append(Vector3(x, 0.012, 0.358))
		_st._mesh(Shapes.tube(tube, TUBE, 1, 12), enamel, Vector3.ZERO, n)
		_st._rod(Vector3(x, 0.130, 0.052), Vector3(x, 0.130, 0.358), 0.0095, enamel, n)
		for z: float in [0.052, 0.358]:
			_st._mesh(Shapes.lathe([[0.0, 0.0], [0.0175, 0.0], [0.0185, 0.004], [0.0165, 0.034], [0.0145, 0.036], [0.0130, 0.036]], 14), rubber, Vector3(x, 0, z), n)
			# A bead of weld where the bar meets the leg.
			_st._mesh(Shapes.lathe([[0.0125, -0.004], [0.0110, 0.0], [0.0095, 0.004]], 10), enamel, Vector3(x, 0.130, z + (TUBE if z < 0.2 else -TUBE)), n).rotation.x = PI * 0.5 if z < 0.2 else -PI * 0.5
	for z: float in [0.100, 0.1525, 0.205, 0.2575, 0.310]:
		_st._rod(Vector3(-0.535, 0.1435, z), Vector3(0.535, 0.1435, z), 0.0050, enamel, n)
	# A stay under the slats keeps the ends upright.
	_st._rod(Vector3(-0.52, 0.360, 0.052), Vector3(0.52, 0.360, 0.052), 0.0095, enamel, n)
	var under := at + Vector3(0, 0.003 - Station.TOP, 0.20).rotated(Vector3.UP, turn)
	_st._shadow(Vector2(1.44, 0.52) if turn == 0.0 else Vector2(0.52, 1.44), under)


## A framed mirror. It shows no reflection, only a sheen like that of the window.
func _mirror(dims: Vector2, at: Vector3, parent: Node3D, frame: Material) -> void:
	_st._mesh(Shapes.halo(dims + Vector2(0.03, 0.03), 0.03, 0.7), _st._blob, at + Vector3(0, -0.01, 0.0012), parent)
	var rim := PackedVector2Array([Vector2(0.004, -0.004), Vector2(0.018, 0.0), Vector2(0.022, 0.008), Vector2(0.018, 0.026), Vector2(0.0, 0.028)])
	_st._frame(dims, at, rim, frame, parent)
	var glass := _st._quad(dims, at + Vector3(0, 0, 0.006), _st._mat(Color.WHITE, 0.15), parent)
	var sheen := PackedColorArray()
	for v: Vector3 in glass.arrays[Mesh.ARRAY_VERTEX]:
		sheen.append(Color("66736f").lerp(Color("a9b4ae"), 0.5 + 0.5 * (v.x / dims.x + v.y / dims.y)))
	glass.arrays[Mesh.ARRAY_COLOR] = sheen


# --- the archive ---

func _build_archive() -> void:
	var r: Rect2 = FloorPlan.ROOMS.archive
	_shell("archive", _st._grained(Color("a9a88f"), "plaster", 5.0), _st._grained(Color("736a58"), "speck", 2.2))
	_batten("archive light", Vector2(r.get_center().x, 8.95), 1.24, false, 0.80, 5.5)
	_st._build_switch("archive light")
	_build_shelves(Vector3(r.end.x, 0, 8.95))
	_build_rolls(Vector3(r.position.x, 0, 9.15))
	_build_cabinet(Vector3(FloorPlan.CABINET.get_center().x, 0, r.end.y))
	_st.charts.add_hook("left hook", _st._on_wall(Vector3(4.11, 1.64, r.end.y), PI), ARCHIVE)
	_st.charts.add_hook("right hook", _st._on_wall(Vector3(3.09, 1.64, r.end.y), PI), ARCHIVE)


func _on_sheet(r: Rect2) -> Rect2:
	return _st._portion(r, SHEET)


## Three bays of steel shelving, full of boxes of papers.
func _build_shelves(at: Vector3) -> void:
	var n := _st._on_wall(at, -PI * 0.5)
	var steel := _st._mat(Color("7f867f"), 0.5)
	var dice := RandomNumberGenerator.new()
	dice.seed = 1967
	for i in 4:
		for z in [0.02, 0.40]:
			_st._box(Vector3(0.035, 2.10, 0.035), Vector3((i - 1.5) * 0.99, 1.05, z), steel, n, 0.002)
	var colors := [Color("9b8a66"), Color("8f8465"), Color("6d7a78"), Color("a39776"), Color("7b5f4a")]
	for bay in 3:
		for level in 5:
			var y := 0.10 + level * 0.41
			_st._box(Vector3(0.96, 0.022, 0.41), Vector3((bay - 1) * 0.99, y, 0.21), steel, n, 0.003)
			if level == 4:
				continue
			var x := (bay - 1.5) * 0.99 + 0.03
			var end := x + 0.93
			var c: Color = colors[dice.randi() % colors.size()]
			while true:
				var w: float = [0.085, 0.11, 0.13][dice.randi() % 3]
				if x + w > end:
					break
				x += w
				if dice.randf() < 0.10:
					c = colors[dice.randi() % colors.size()]
					continue  # one is missing
				var h := dice.randf_range(0.29, 0.32)
				var out := 0.375 + dice.randf_range(-0.02, 0.015)
				var middle := Vector3(x - w * 0.5, y + 0.011 + h * 0.5, 0)
				_st._box(Vector3(w - 0.004, h, 0.30), middle + Vector3(0, 0, out - 0.15), _st._mat(c, 0.8), n, 0.003)
				var spine := dice.randi() % 24
				_st._mesh(Shapes.sheet(Vector2(0.076, 0.058), _on_sheet(Rect2(Vector2(spine % 12, spine / 12) * SPINE + Vector2(0, SPINES_AT), SPINE)), _st._level, 1),
					_paper, middle + Vector3(0, 0.055, out + 0.0008), n)
				_st._mesh(Shapes.lathe([[0.013, 0.0], [0.013, 0.002], [0.009, 0.002], [0.009, 0.0004], [0.0, 0.0004]], 14), _st._mat(Color("3a3a36")), middle + Vector3(0, -0.075, out), n).rotation.x = PI * 0.5
	# What didn't fit went on top.
	for box: Array in [[-1.05, 0.42, 0.22, 0.05], [-0.30, 0.36, 0.26, -0.08], [0.95, 0.44, 0.20, 0.10]]:
		_st._box(Vector3(box[1], box[2], 0.32), Vector3(box[0], 1.752 + box[2] * 0.5, 0.21), _st._mat(Color("a08256"), 0.9), n, 0.003).rotation.y = box[3]
	_st._shadow(Vector2(0.60, 3.14), Vector3(at.x - 0.24, 0.003 - Station.TOP, at.z))


## A rack of pigeonholes, for charts that are kept rolled up.
func _build_rolls(at: Vector3) -> void:
	var n := _st._on_wall(at, PI * 0.5)
	const CELL := 0.206
	const COLS := 6
	const ROWS := 7
	const DEEP := 0.46
	var w := COLS * CELL
	var h := ROWS * CELL
	_st._box(Vector3(w + 0.016, 0.10, DEEP - 0.04), Vector3(0, 0.05, DEEP * 0.5 - 0.02), _st._mat(Color("38281c"), 0.6), n, 0.0)
	_st._box(Vector3(w, h, 0.01), Vector3(0, 0.10 + h * 0.5, 0.006), _st._mat(Color("4a3322")), n, 0.0)
	for i in COLS + 1:
		_st._box(Vector3(0.014, h + 0.014, DEEP), Vector3(i * CELL - w * 0.5, 0.10 + h * 0.5, DEEP * 0.5), _wood[1], n, 0.002)
	for j in ROWS + 1:
		_st._box(Vector3(w, 0.014, DEEP - 0.002), Vector3(0, 0.10 + j * CELL, DEEP * 0.5), _wood[2], n, 0.002)
	var dice := RandomNumberGenerator.new()
	dice.seed = 1420
	for i in COLS:
		for j in ROWS:
			var count := dice.randi_range(0, 4)
			var x := (i + 0.5) * CELL - w * 0.5
			var y := 0.107 + j * CELL
			for k in count:
				# Two on the bottom, and more on top of those.
				var radius := dice.randf_range(0.030, 0.042)
				var place := Vector3(x + (-0.046 if k % 2 == 0 else 0.046), y + radius + (0.076 if k > 1 else 0.0), DEEP - 0.02 + dice.randf_range(-0.05, 0.05))
				_roll(place, radius, 0.40, n)
	_st._shadow(Vector2(0.62, w + 0.16), Vector3(at.x + 0.24, 0.003 - Station.TOP, at.z))


## A rolled-up chart whose near end is at `at`, pointing at you: blue inside and white outside.
func _roll(at: Vector3, r: float, long: float, parent: Node3D) -> void:
	_st._mesh(Shapes.lathe([[r, -long], [r, 0.0], [r - 0.004, 0.0]], 18), _st._mat(Color("d2cdb8")), at, parent).rotation.x = PI * 0.5
	_st._mesh(Shapes.lathe([[r - 0.004, 0.0], [r - 0.006, -0.05], [0.0, -0.05]], 18), _st._mat(Color("22344c")), at, parent).rotation.x = PI * 0.5


## The cabinet for charts that lie flat: wide, shallow drawers, one for each chart.
## They open; see charts.gd.
func _build_cabinet(at: Vector3) -> void:
	var n := _st._on_wall(at, PI)
	var w := FloorPlan.CABINET.size.x
	var d := FloorPlan.CABINET.size.y
	const STEP := 0.088
	var paint := _st._mat(Color("7d8a80"), 0.5)
	var front := _st._mat(Color("8d998d"), 0.5)
	var dark := _st._mat(Color("26302c"))
	var top := 0.12 + Charts.CHARTS.size() * STEP
	_st._box(Vector3(w - 0.06, 0.10, d - 0.08), Vector3(0, 0.05, d * 0.5 - 0.02), dark, n, 0.0)
	# A steel case, dark inside.
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.014, top - 0.09, d - 0.02), Vector3(s * (w * 0.5 - 0.007), (top + 0.09) * 0.5, d * 0.5 - 0.01), paint, n, 0.003)
		_st._box(Vector3(0.002, top - 0.12, d - 0.04), Vector3(s * (w * 0.5 - 0.0155), (top + 0.10) * 0.5, d * 0.5 - 0.01), dark, n, 0.0)
	_st._box(Vector3(w - 0.03, 0.014, d - 0.022), Vector3(0, 0.107, d * 0.5 - 0.012), paint, n, 0.0)
	_st._box(Vector3(w - 0.03, top - 0.10, 0.01), Vector3(0, (top + 0.10) * 0.5, 0.01), dark, n, 0.0)
	_st._box(Vector3(w + 0.03, 0.028, d + 0.02), Vector3(0, top + 0.014, (d + 0.02) * 0.5), _wood[0], n, 0.006)
	for i in Charts.CHARTS.size():
		var y := top - 0.004 - (i + 0.5) * STEP
		var drawer := Node3D.new()
		n.add_child(drawer)
		_st._moving.append(drawer)
		var z := d - 0.012
		_st._box(Vector3(w - 0.036, STEP - 0.007, 0.018), Vector3(0, y, z), front, drawer, 0.003)
		var floor_y := y - STEP * 0.5 + 0.009
		_st._box(Vector3(w - 0.05, 0.004, d - 0.04), Vector3(0, floor_y, d * 0.5 - 0.005), paint, drawer, 0.0)
		for s in [-1.0, 1.0]:
			_st._box(Vector3(0.006, 0.05, d - 0.04), Vector3(s * (w * 0.5 - 0.027), floor_y + 0.025, d * 0.5 - 0.005), front, drawer, 0.0)
			_st._mesh(_st._cup_pull(), _st._mat(Color("85867f"), 0.25), Vector3(s * 0.42, y - 0.012, z + 0.009), drawer)
		_st._box(Vector3(0.262, 0.056, 0.004), Vector3(0, y, z + 0.010), _steel, drawer, 0.0015)
		_st._mesh(Shapes.sheet(Vector2(0.250, 0.0497), _on_sheet(Rect2(Vector2(i % 4, i / 4) * LABEL, LABEL)), _st._level, 1),
			_paper, Vector3(0, y, z + 0.0126), drawer)
		var shut := AABB(Vector3(-w * 0.5, y - STEP * 0.5, d - 0.003), Vector3(w, STEP, 0.003))
		_st.charts.add_drawer("drawer %d" % i, n, drawer, Vector3(0, floor_y + 0.003, d * 0.5 + 0.005), shut, ARCHIVE)
	_st.charts.add_shelf("cabinet", n, Vector3(0.14, top + 0.029, 0.57), ARCHIVE)
	# Two weights to hold a chart down, and a magnifier.
	for p in [Vector3(-0.22, top + 0.028, 0.16), Vector3(0.52, top + 0.028, 0.92)]:
		_st._mesh(Shapes.lathe([[0.026, 0.0], [0.028, 0.004], [0.028, 0.030], [0.024, 0.034], [0.008, 0.036], [0.008, 0.048], [0.0, 0.050]], 22), _st._mat(Color("a08a52"), 0.3), p, n)
	var flat := Node3D.new()
	n.add_child(flat)
	flat.position = Vector3(-0.49, top + 0.029, 0.60)
	flat.rotation.x = -PI * 0.5
	var ring := []
	for i in 25:
		ring.append(Vector3(cos(i * TAU / 24.0) * 0.042, sin(i * TAU / 24.0) * 0.042, 0.010))
	_st._mesh(Shapes.tube(ring, 0.005, 1, 7), _st._mat(Station.BLACK, 0.4), Vector3.ZERO, flat)
	_st._rod(Vector3(0, -0.045, 0.009), Vector3(-0.005, -0.16, 0.009), 0.008, _st._mat(Station.BLACK, 0.4), flat)
	_st._shadow(Vector2(w + 0.18, d + 0.18), Vector3(at.x, 0.003 - Station.TOP, at.z - d * 0.5))


## In the control room, where the bed used to be: a table to unroll charts on.
func _build_table() -> void:
	var n := _st._on_wall(Vector3(1.3, 0, FloorPlan.ROOMS.control.end.y), PI)
	var steel := _st._mat(Color("605d52"), 0.5)
	_st._box(Vector3(1.6, 0.028, 0.80), Vector3(0, 0.726, 0.42), _wood[0], n, 0.006)
	for x in [-0.74, 0.74]:
		for z in [0.08, 0.76]:
			_st._box(Vector3(0.04, 0.712, 0.04), Vector3(x, 0.356, z), steel, n, 0.004)
		_st._box(Vector3(0.03, 0.05, 0.64), Vector3(x, 0.685, 0.42), steel, n, 0.003)
	for z in [0.08, 0.76]:
		_st._box(Vector3(1.44, 0.05, 0.03), Vector3(0, 0.685, z), steel, n, 0.003)
	# Rolled charts that nobody has put back.
	for roll: Array in [[Vector3(0.52, 0.776, 0.40), 0.036, 1.36], [Vector3(0.44, 0.772, 0.52), 0.032, 1.52]]:
		var turned := Node3D.new()
		n.add_child(turned)
		turned.position = roll[0]
		turned.rotation.y = roll[2]
		_roll(Vector3.ZERO, roll[1], 0.80, turned)


# --- what is printed ---

func _draw_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e0dcc8"))
	var ink := Color("2a2f33")
	for i in Charts.CHARTS.size():
		var at := Vector2(i % 4, i / 4) * LABEL
		_st._centred(c, Charts.title(i), at.y + 41, LABEL.x, 32, ink, at.x)
	for i in 24:
		var at := Vector2(i % 12, i / 12) * SPINE + Vector2(0, SPINES_AT)
		c.draw_rect(Rect2(at + Vector2(3, 3), SPINE - Vector2(6, 6)), Color("8c3a30"), false, 2.0)
		_st._centred(c, SPINES[i % SPINES.size()], at.y + 32, SPINE.x, 14, ink, at.x)
		_st._centred(c, str(1971 + (i * 7) % 24), at.y + 60, SPINE.x, 24, ink, at.x)
