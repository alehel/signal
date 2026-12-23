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
	"entrance": ENTRANCE, "garage": GARAGE, "utility": UTILITY}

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
	Entrance.new(self).build()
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
	for d: Dictionary in FloorPlan.DOORS.values() + [FloorPlan.FRONT_DOOR]:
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


## Two lockers at the far end of the hall.
func _build_lockers() -> void:
	var r: Rect2 = FloorPlan.ROOMS.hall
	var paint := _st._mat(Color("6f7f78"), 0.45)
	var dark := _st._mat(Color("2a302e"))
	var n := _st._on_wall(Vector3(r.position.x, 0, r.get_center().y), PI * 0.5)
	for i in 2:
		var x := (i - 0.5) * 0.52
		_st._box(Vector3(0.515, 1.80, 0.42), Vector3(x, 0.98, 0.21), _st._mat(Color("5f6e68"), 0.5), n, 0.004)
		_st._box(Vector3(0.475, 1.74, 0.016), Vector3(x, 0.98, 0.424), paint, n, 0.004)
		for k in 5:
			for y in [1.62, 0.32]:
				_st._box(Vector3(0.20, 0.007, 0.002), Vector3(x, y + k * 0.024, 0.4325), dark, n, 0.0)
		_st._box(Vector3(0.022, 0.10, 0.018), Vector3(x + 0.19, 1.02, 0.440), _steel, n, 0.004)
		_st._box(Vector3(0.07, 0.03, 0.002), Vector3(x, 1.50, 0.433), _st._mat(Station.PAPER), n, 0.0)
	_st._box(Vector3(1.0, 0.08, 0.38), Vector3(0, 0.04, 0.20), dark, n, 0.0)
	_st._shadow(Vector2(0.60, 1.20), Vector3(r.position.x + 0.24, 0.003 - Station.TOP, r.get_center().y))


## A bench to sit on while you tie your boots.
func _build_bench(at: Vector3, turn: float) -> void:
	var dark := _st._mat(Color("2a302e"))
	var n := _st._on_wall(at, turn)
	for z in [0.10, 0.225, 0.35]:
		_st._box(Vector3(1.30, 0.028, 0.11), Vector3(0, 0.446, z - 0.005), _wood[0 if turn == 0.0 else 2], n, 0.005)
	for x in [-0.52, 0.52]:
		for z in [0.06, 0.35]:
			_st._box(Vector3(0.032, 0.432, 0.032), Vector3(x, 0.216, z), dark, n, 0.003)
		_st._box(Vector3(0.032, 0.032, 0.30), Vector3(x, 0.416, 0.205), dark, n, 0.003)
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
