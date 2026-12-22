class_name Quarters
extends RefCounted
## The rooms behind the control room: a hall, a bedroom, a bathroom, and the archive, where
## the star charts and the papers are kept. Where the rooms are is in floor_plan.gd.
##
## Built from the same pieces as the control room, so all of these use the station's own
## functions. Each room has a render layer, so that its lamps don't shine through the walls.

const HEIGHT := 2.5  ## Of these rooms. The control room is a little higher.
const HALL := 8      ## Render layers.
const BEDROOM := 16
const BATHROOM := 32
const ARCHIVE := 64
const LAYERS := {"control": 1, "hall": HALL, "bedroom": BEDROOM, "bathroom": BATHROOM, "archive": ARCHIVE}

const TRIM := Color("6b6250")
const PLATE := Vector2(0.88, 2.035)  ## A door, a little smaller than its doorway.
const THICK := 0.04

## The charts that are out in the archive, in the style of the one in the control room: a name, and
## the right ascension at the right edge. Each is five hours wide.
const CHARTS := [["THE AUTUMN SKY", 22.0], ["THE WINTER SKY", 3.0], ["THE SPRING SKY", 8.0], ["THE EARLY SUMMER SKY", 13.0]]
const CHART_SIZE := Vector2(604, 671)  ## In pixels.
const FAINTEST := 5.0  ## The faintest stars on them, in magnitudes.
const FIGURES := [
	[0.14, 29.1, 23.06, 28.1, 23.08, 15.2, 0.22, 15.2, 0.14, 29.1, 0.66, 30.9, 1.16, 35.6, 2.07, 42.3],  # Pegasus and Andromeda
	[2.12, 23.5, 1.91, 20.8], [1.88, 29.6, 2.16, 35.0, 2.29, 33.8, 1.88, 29.6],  # Aries, Triangulum
	[5.92, 7.4, 5.68, -1.9, 5.60, -1.2, 5.53, -0.3, 5.42, 6.35, 5.92, 7.4],  # Orion, as far as his belt
	[5.63, 21.1, 4.60, 16.5, 4.33, 15.6, 4.48, 19.2, 5.44, 28.6],  # Taurus
	[5.28, 46.0, 5.99, 44.9, 5.99, 37.2, 5.44, 28.6, 4.95, 33.2, 5.28, 46.0],  # Auriga
	[7.58, 31.9, 6.73, 25.1, 6.38, 22.5], [6.63, 16.4, 7.34, 22.0, 7.76, 28.0, 7.58, 31.9],  # Gemini
	[3.14, 41.0, 3.41, 49.9, 3.72, 47.8, 3.96, 40.0, 3.90, 31.9], [7.66, 5.2, 7.45, 8.3],  # Perseus, Canis Minor
	[9.76, 23.8, 9.88, 26.0, 10.28, 23.4, 10.33, 19.8, 10.12, 16.8, 10.14, 12.0, 11.24, 15.4, 11.82, 14.6, 11.24, 20.5, 10.33, 19.8],  # Leo
	[11.03, 56.4, 11.90, 53.7, 12.26, 57.0, 12.90, 56.0], [13.40, 54.9, 13.79, 49.3],  # the Plough
	[14.26, 19.2, 14.75, 27.1, 15.26, 33.3, 15.03, 40.4, 14.53, 38.3, 14.53, 30.4, 14.26, 19.2],  # Bootes
	[15.46, 29.1, 15.58, 26.7, 15.71, 26.3, 15.83, 26.1, 15.96, 26.9],  # Corona Borealis
	[16.71, 38.9, 16.69, 31.6, 17.00, 30.9, 17.25, 36.8, 16.71, 38.9],  # Hercules
]
## Where names go on them: right ascension and declination.
const WORDS := {
	"PEGASUS": [23.6, 21.5], "ANDROMEDA": [1.5, 46.0], "THE RAM": [2.0, 17.0], "ORION": [5.1, 1.5], "THE BULL": [4.2, 23.0],
	"THE CHARIOTEER": [5.6, 50.5], "THE TWINS": [6.9, 34.5], "PERSEUS": [3.65, 53.0], "Procyon": [7.3, 2.0], "THE LION": [10.9, 8.5],
	"THE PLOUGH": [11.9, 49.0], "THE HERDSMAN": [14.6, 45.0], "Arcturus": [14.0, 15.5], "THE CROWN": [15.7, 21.5], "HERCULES": [16.9, 26.5],
}
const DRAWERS := ["POLAR SKY   +60 to +90", "SPRING   8h - 13h", "EARLY SUMMER   13h - 18h", "SUMMER   17h - 22h", "AUTUMN   22h - 3h",
	"WINTER   3h - 8h", "OLD CHARTS   1950.0", "SKETCHES", "BLANK CHARTS"]
const SPINES := ["SCANS", "TAPE LOGS", "LETTERS", "REPORTS", "SKY SURVEY", "ACCOUNTS", "WEATHER", "REPAIRS"]
const SHEET := Vector2i(1208, 1760)   ## The charts, and the labels under them.
const LABEL := Vector2(302, 60)       ## The label of a drawer.
const SPINE := Vector2(100, 76)       ## And of a box: 12 in a row.
const LABELS_AT := 1344.0
const SPINES_AT := 1530.0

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
	_build_bedroom()
	_st.enter_room("bathroom", BATHROOM)
	_build_bathroom()
	_st.enter_room("archive", ARCHIVE)
	_build_archive()
	_st.enter_room("", 1)
	_build_table()


# --- walls and doors ---

## The floor, the ceiling and the walls of a room, with openings where its doors are.
func _shell(room: String, wall: Material, floor_mat: Material, skirted := true) -> void:
	var r: Rect2 = FloorPlan.ROOMS[room]
	var mid := r.get_center()
	_st._box(Vector3(r.size.x, 0.1, r.size.y), Vector3(mid.x, -0.05, mid.y), floor_mat, null, 0.0)
	_st._box(Vector3(r.size.x + 0.1, 0.1, r.size.y + 0.1), Vector3(mid.x, HEIGHT + 0.05, mid.y), _st._grained(Color("c9c6b4"), "plaster", 4.0), null, 0.0)
	for side in 4:
		build_wall(room, side, HEIGHT, wall, skirted)


## One wall of a room, with its skirting and the casing of its doors. `side` counts from the one
## behind the control room's desk (0), by way of the left (1) and the back (2) to the right (3).
func build_wall(room: String, side: int, height: float, wall: Material, skirted := true) -> void:
	var r: Rect2 = FloorPlan.ROOMS[room]
	var mid := r.get_center()
	var out: Vector2 = [Vector2(0, -1), Vector2(-1, 0), Vector2(0, 1), Vector2(1, 0)][side]
	var at := mid + out * r.size * 0.5
	var n := _st._on_wall(Vector3(at.x, 0, at.y), side * PI * 0.5)
	var length := r.size.x if side % 2 == 0 else r.size.y
	const HALF := FloorPlan.WALL * 0.5
	var gap := FloorPlan.DOORWAY
	# The middles of the doorways in it, from left to right.
	var doors := []
	if side % 2 == 0:
		for d: Dictionary in FloorPlan.DOORS.values():
			if absf(d.z - at.y) < FloorPlan.WALL and d.x > r.position.x and d.x < r.end.x:
				doors.append((d.x - mid.x) * (1.0 if side == 0 else -1.0))
	doors.sort()
	var from := -length * 0.5
	for x: float in doors + [INF]:
		var to := minf(length * 0.5, x - gap.x * 0.5)
		# Out past the corners, so that no light gets through there.
		var a := from - (HALF if from == -length * 0.5 else 0.0)
		var b := to + (HALF if x == INF else 0.0)
		_st._box(Vector3(b - a, height, HALF), Vector3((a + b) * 0.5, height * 0.5, -HALF * 0.5), wall, n, 0.0)
		if skirted:
			a = from + (0.075 if from > -length * 0.5 else 0.0)
			b = to - (0.075 if x != INF else 0.0)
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
	var names := {"control door": "CONTROL ROOM", "bedroom door": "ON CALL", "bathroom door": "WC", "archive door": "ARCHIVE"}
	for door: String in FloorPlan.DOORS:
		var d: Dictionary = FloorPlan.DOORS[door]
		var layers: int = HALL | LAYERS[d.room]
		_st.enter_room(door, layers)
		for s in [-1.0, 1.0]:
			_st._box(Vector3(0.012, gap.y, FloorPlan.WALL + 0.02), Vector3(d.x + s * (gap.x * 0.5 - 0.005), gap.y * 0.5, d.z), _trim, null, 0.0)
		_st._box(Vector3(gap.x, 0.012, FloorPlan.WALL + 0.02), Vector3(d.x, gap.y - 0.005, d.z), _trim, null, 0.0)
		_st._box(Vector3(gap.x, 0.05, FloorPlan.WALL), Vector3(d.x, -0.025, d.z), _st._mat(Color("4d4a42"), 0.6), null, 0.0)
		_st._box(Vector3(gap.x - 0.012, 0.005, 0.05), Vector3(d.x, 0.0025, d.z), _steel, null, 0.002)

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
func _batten(light: String, at: Vector2, long: float, across: bool, energy: float, reach: float) -> void:
	var fit := Node3D.new()
	_st._here.add_child(fit)
	fit.position = Vector3(at.x, HEIGHT, at.y)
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
	var lamp := _st._omni(Vector3(at.x, HEIGHT - 0.20, at.y), Color("dce6d2"), energy, reach)
	lamp.shadow_enabled = true
	lamp.shadow_blur = 2.0
	lamp.shadow_opacity = 0.65
	_st._switched(light, lamp)
	if light == "hall light":
		# It falls into the other rooms through their doors.
		lamp.light_cull_mask = HALL | BEDROOM | BATHROOM | ARCHIVE


# --- the hall ---

func _build_hall() -> void:
	var r: Rect2 = FloorPlan.ROOMS.hall
	_shell("hall", _st._grained(Color("aeb09a"), "plaster", 5.0), _st._grained(Color("6d7168"), "speck", 2.2))
	_batten("hall light", Vector2(-0.4, r.get_center().y), 1.24, true, 0.62, 5.5)
	_st._build_switch("hall light")
	_st._build_door(_st._on_wall(Vector3(r.end.x, 0, r.get_center().y), -PI * 0.5))

	# Two lockers at the far end.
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

	# Coats on a rail by the way out, with boots under them on a mat.
	var rail := _st._on_wall(Vector3(1.7, 0, r.position.y), 0.0)
	_st._box(Vector3(1.0, 0.09, 0.02), Vector3(0, 1.72, 0.01), _wood[0], rail, 0.004)
	for i in 5:
		var x := (i - 2) * 0.21
		_st._mesh(Shapes.tube([Vector3(x, 1.73, 0.015), Vector3(x, 1.725, 0.06), Vector3(x, 1.75, 0.085)], 0.006, 4, 7), _steel, Vector3.ZERO, rail)
	for coat: Array in [[-0.42, Color("3d4a38"), 1.02], [-0.21, Color("8a3b2c"), 0.86], [0.21, Color("2c3a4c"), 0.94]]:
		var long: float = coat[2]
		var fold := func(v: Vector3) -> Vector3:
			var down := 0.5 - v.y / long
			return Vector3(v.x * lerpf(0.42, 1.0, smoothstep(0.0, 0.22, down)), v.y, v.z * lerpf(0.7, 1.0, down) + 0.010 * sin(v.x * 48.0 + down * 2.0) * down)
		_st._mesh(Shapes.cushion(Vector2(0.36, long), 0.06, [[0.08, 0.115], [0.04, 0.110], [0.015, 0.09], [0.0, 0.06], [0.01, 0.03], [0.04, 0.02]], fold),
			_st._mat(coat[1]), Vector3(coat[0], 1.74 - long * 0.5, 0.0), rail)
	_st._box(Vector3(0.95, 0.012, 0.32), Vector3(0, 0.006, 0.19), _st._mat(Color("2b2c2b")), rail, 0.004)
	for pair: Array in [[-0.30, Color("38432f")], [0.18, Color("4a3524")]]:
		for s in [-0.055, 0.055]:
			var leather := _st._mat(pair[1], 0.5)
			_st._mesh(Shapes.lathe([[0.044, 0.0], [0.046, 0.02], [0.042, 0.10], [0.050, 0.27], [0.044, 0.272], [0.036, 0.12], [0.0, 0.10]], 18), leather, Vector3(pair[0] + s, 0.012, 0.13), rail)
			_st._mesh(Shapes.loft([[0.062, 0.034, 0.016, 0.10, -0.020], [0.088, 0.062, 0.030, 0.06, -0.006], [0.092, 0.080, 0.036, 0.0, 0.003], [0.086, 0.080, 0.036, -0.06, 0.003]], true, true, true),
				leather, Vector3(pair[0] + s, 0.050, 0.20), rail)


# --- the bedroom ---

func _build_bedroom() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	_shell("bedroom", _st._grained(Color("b5ab90"), "plaster", 5.0), _st._grained(Color("5d5a50"), "carpet", 3.4))
	_batten("bedroom light", Vector2(-1.9, 7.55), 1.24, false, 0.70, 5.0)
	_st._build_switch("bedroom light")
	_st._build_bed()
	_st._build_night_stand()
	# What the lamp by the bed throws back off the walls. Without it, the pillows lose
	# their colour as they are turned away from the lamp.
	var bounce := _st._omni(Vector3(-2.4, 1.3, 7.1), Color("ffbe80"), 0.36, 2.8)
	bounce.omni_attenuation = 0.5
	bounce.light_specular = 0.0
	_st._switched("bed lamp", bounce)

	# A wardrobe at the foot of the bed, with one door not quite shut.
	var n := _st._on_wall(Vector3(r.position.x, 0, 6.70), PI * 0.5)
	var dark := _st._mat(Color("38281c"), 0.6)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	_st._box(Vector3(0.96, 0.07, 0.50), Vector3(0, 0.035, 0.26), dark, n, 0.0)
	_st._box(Vector3(1.0, 1.86, 0.54), Vector3(0, 1.0, 0.27), _wood[1], n, 0.004)
	_st._box(Vector3(1.04, 0.03, 0.58), Vector3(0, 1.945, 0.285), _wood[1], n, 0.006)
	_st._box(Vector3(0.95, 1.80, 0.004), Vector3(0, 1.0, 0.541), dark, n, 0.0)
	for s in [-1.0, 1.0]:
		var leaf := Node3D.new()
		n.add_child(leaf)
		leaf.position = Vector3(s * 0.485, 1.0, 0.545)
		leaf.rotation.y = 0.06 if s > 0.0 else 0.0
		_st._box(Vector3(0.478, 1.80, 0.018), Vector3(-s * 0.240, 0, 0.009), _wood[1], leaf, 0.003)
		_st._box(Vector3(0.36, 1.62, 0.005), Vector3(-s * 0.240, 0, 0.0195), _wood[1], leaf, 0.002)
		_st._ball(0.014, Vector3(-s * 0.450, 0, 0.032), brass, leaf, 12)
	_st._shadow(Vector2(0.72, 1.16), Vector3(r.position.x + 0.30, 0.003 - Station.TOP, 6.70))

	# A chest of drawers, with a radio on it and a mirror over it.
	n = _st._on_wall(Vector3(r.end.x, 0, 8.075), -PI * 0.5)
	_st._box(Vector3(0.86, 0.07, 0.36), Vector3(0, 0.035, 0.19), dark, n, 0.0)
	_st._box(Vector3(0.90, 0.72, 0.38), Vector3(0, 0.43, 0.19), _wood[2], n, 0.004)
	_st._box(Vector3(0.95, 0.024, 0.42), Vector3(0, 0.802, 0.21), _wood[2], n, 0.006)
	for i in 4:
		var y := 0.17 + i * 0.176
		_st._box(Vector3(0.865, 0.172, 0.003), Vector3(0, y, 0.3805), dark, n, 0.0)
		_st._box(Vector3(0.850, 0.162, 0.016), Vector3(0, y, 0.388), _wood[2], n, 0.004)
		for x in [-0.25, 0.25]:
			_st._ball(0.012, Vector3(x, y, 0.405), brass, n, 12)
	_st._box(Vector3(0.30, 0.17, 0.085), Vector3(-0.22, 0.90, 0.17), _st._mat(Color("4a2f22"), 0.5), n, 0.012)
	_st._box(Vector3(0.16, 0.13, 0.002), Vector3(-0.27, 0.90, 0.2130), _st._mat(Color("b59f72")), n, 0.0)
	for i in 9:
		_st._box(Vector3(0.155, 0.004, 0.003), Vector3(-0.27, 0.846 + i * 0.0135, 0.2140), dark, n, 0.0)
	for y in [0.87, 0.93]:
		_st._cylinder(0.016, 0.014, Vector3(-0.125, y, 0.218), brass, n, -1.0, 16).rotation.x = PI * 0.5
	_st._rod(Vector3(-0.10, 0.98, 0.15), Vector3(0.02, 1.28, 0.13), 0.002, _steel, n)
	var y := 0.814
	for b: Array in [[Color("5b6b3c"), 0.030, 0.1], [Color("7a3d33"), 0.024, -0.12], [Color("38506b"), 0.036, 0.04]]:
		y = _st._book(b[0], Vector3(0.20, b[1], 0.145), Vector3(0.24, y, 0.20), b[2], n)
	_mirror(Vector2(0.50, 0.70), Vector3(0, 1.52, 0), n, _wood[2])
	_st._shadow(Vector2(0.56, 1.06), Vector3(r.end.x - 0.22, 0.003 - Station.TOP, 8.075))

	# The curtains are drawn: at this hour there is nothing to see but the dark.
	n = _st._on_wall(Vector3(-1.62, 0, r.end.y), PI)
	_st._rod(Vector3(-0.78, 2.12, 0.07), Vector3(0.78, 2.12, 0.07), 0.011, brass, n)
	for s in [-1.0, 1.0]:
		_st._ball(0.020, Vector3(s * 0.79, 2.12, 0.07), brass, n, 12)
		_st._rod(Vector3(s * 0.72, 2.12, 0.0), Vector3(s * 0.72, 2.12, 0.07), 0.007, brass, n)
		_curtain(0.72, 1.28, Vector3(s * 0.362, 1.46, 0.07), 7.0, _st._grained(Color("6d4038"), "speck", 4.0), n)
	_st._mesh(Shapes.moulding(PackedVector2Array([Vector2(0, -0.03), Vector2(0.06, -0.03), Vector2(0.066, -0.015), Vector2(0.06, 0.0), Vector2(0, 0.0)]), 1.46), _trim, Vector3(0, 0.80, 0), n)


## Cloth that hangs in folds.
func _curtain(wide: float, tall: float, at: Vector3, folds: float, m: Material, parent: Node3D) -> void:
	var wave := PackedVector2Array()
	var count := int(folds * 10.0)
	for i in count + 1:
		var k := float(i) / count
		wave.append(Vector2(0.024 * sin(k * folds * TAU) + 0.008 * sin(k * folds * 2.3 + 1.0), (k - 0.5) * wide))
	# Down one side and up the other, so that it can be seen from both.
	for i in range(count, -1, -1):
		wave.append(wave[i] - Vector2(0.004, 0.0))
	_st._mesh(Shapes.moulding(wave, tall), m, at, parent).rotation.z = PI * 0.5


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


# --- the bathroom ---

func _build_bathroom() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var tiles := _st._grained(Color("c9cfc6"), "tiles", 1.0)
	tiles.roughness = 0.35
	tiles.uv1_scale = Vector3.ONE / 1.2
	var slabs := _st._grained(Color("6f8a88"), "tiles", 1.0)
	slabs.roughness = 0.45
	slabs.uv1_scale = Vector3.ONE / 0.8
	_shell("bathroom", tiles, slabs, false)
	_batten("bathroom light", Vector2(r.get_center().x, 7.2), 0.64, true, 0.62, 4.0)
	_st._build_switch("bathroom light")
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)

	# The toilet.
	var n := _st._on_wall(Vector3(-0.25, 0, r.end.y), PI)
	var oval := func(profile: Array, at: Vector3, m: Material) -> void:
		_st._mesh(Shapes.turned(profile, 36), m, at, n).scale = Vector3(1.0, 1.0, 1.28)
	oval.call([[0.115, 0.0], [0.110, 0.03], [0.092, 0.12], [0.098, 0.20], [0.140, 0.30], [0.172, 0.365], [0.176, 0.39], [0.168, 0.40], [0.0, 0.40]], Vector3(0, 0, 0.43), china)
	oval.call([[0.180, 0.0], [0.184, 0.008], [0.182, 0.018], [0.0, 0.021]], Vector3(0, 0.402, 0.43), white)
	oval.call([[0.182, 0.0], [0.185, 0.008], [0.178, 0.020], [0.10, 0.026], [0.0, 0.027]], Vector3(0, 0.425, 0.43), white)
	_st._box(Vector3(0.20, 0.40, 0.26), Vector3(0, 0.20, 0.15), china, n, 0.03)
	_st._box(Vector3(0.38, 0.34, 0.17), Vector3(0, 0.60, 0.095), china, n, 0.022)
	_st._box(Vector3(0.40, 0.035, 0.19), Vector3(0, 0.785, 0.10), china, n, 0.010)
	_st._cylinder(0.022, 0.010, Vector3(0, 0.806, 0.10), chrome, n, -1.0, 20)
	_st._shadow(Vector2(0.54, 0.88), Vector3(-0.25, 0.003 - Station.TOP, r.end.y - 0.40))

	# The paper, on the wall beside it.
	var holder := _st._on_wall(Vector3(r.position.x, 0.72, 7.85), PI * 0.5)
	_st._rod(Vector3(-0.07, 0.03, 0.0), Vector3(-0.07, 0.03, 0.062), 0.005, chrome, holder)
	_st._rod(Vector3(-0.07, 0.03, 0.060), Vector3(0.065, 0.03, 0.060), 0.005, chrome, holder)
	_st._cylinder(0.050, 0.10, Vector3(0, 0.0, 0.060), _st._mat(Color("e4e2d8")), holder, -1.0, 24).rotation.z = PI * 0.5
	_st._box(Vector3(0.10, 0.12, 0.001), Vector3(0, -0.06, 0.110), _st._mat(Color("e4e2d8")), holder, 0.0)

	# The basin, its tap, and a mirror with a shelf under it.
	n = _st._on_wall(Vector3(r.end.x, 0, 7.225), -PI * 0.5)
	_st._mesh(Shapes.turned([[0.075, 0.0], [0.066, 0.05], [0.060, 0.40], [0.085, 0.70]], 28), china, Vector3(0, 0, 0.17), n)
	var bowl := _st._mesh(Shapes.turned([[0.07, 0.68], [0.15, 0.72], [0.225, 0.80], [0.243, 0.845], [0.240, 0.855], [0.226, 0.855], [0.205, 0.82], [0.13, 0.755], [0.02, 0.745], [0.0, 0.745]], 40), china, Vector3(0, 0, 0.215), n)
	bowl.scale.z = 0.84
	_st._box(Vector3(0.40, 0.06, 0.09), Vector3(0, 0.825, 0.045), china, n, 0.014)
	_st._cylinder(0.018, 0.002, Vector3(0, 0.748, 0.215), chrome, n, -1.0, 18)
	_st._cylinder(0.020, 0.07, Vector3(0, 0.888, 0.055), chrome, n, 0.017, 18)
	_st._mesh(Shapes.tube([Vector3(0, 0.905, 0.055), Vector3(0, 0.930, 0.09), Vector3(0, 0.928, 0.15), Vector3(0, 0.905, 0.165)], 0.010, 5, 10), chrome, Vector3.ZERO, n)
	_st._rod(Vector3(0, 0.925, 0.05), Vector3(0, 0.960, 0.012), 0.006, chrome, n)
	_st._box(Vector3(0.075, 0.022, 0.05), Vector3(0.16, 0.866, 0.05), _st._mat(Color("b9c7a4"), 0.4), n, 0.008)
	_mirror(Vector2(0.44, 0.58), Vector3(0, 1.56, 0), n, chrome)
	_st._box(Vector3(0.46, 0.012, 0.11), Vector3(0, 1.18, 0.06), white, n, 0.003)
	_st._mesh(Shapes.lathe([[0.032, 0.0], [0.035, 0.09], [0.032, 0.09], [0.030, 0.008], [0.0, 0.008]], 20), _st._mat(Color("4f7a74"), 0.3), Vector3(-0.14, 1.186, 0.06), n)
	for brush: Array in [[Color("b8463a"), 0.35], [Color("3a6a9a"), -0.25]]:
		_st._rod(Vector3(-0.14, 1.20, 0.06), Vector3(-0.14 + brush[1] * 0.12, 1.36, 0.052), 0.004, _st._mat(brush[0], 0.4), n)
	_st._mesh(Shapes.lathe([[0.022, 0.0], [0.024, 0.09], [0.012, 0.105], [0.012, 0.125], [0.0, 0.126]], 18), _st._mat(Color("3e5f46"), 0.3), Vector3(0.13, 1.186, 0.055), n)

	# A towel on a rail next to it.
	var rail := _st._on_wall(Vector3(r.end.x, 0, 6.62), -PI * 0.5)
	_st._rod(Vector3(-0.24, 1.20, 0.06), Vector3(0.24, 1.20, 0.06), 0.008, chrome, rail)
	for s in [-1.0, 1.0]:
		_st._rod(Vector3(s * 0.235, 1.20, 0.0), Vector3(s * 0.235, 1.20, 0.06), 0.007, chrome, rail)
	var towel := PackedVector2Array([Vector2(0.074, -0.56), Vector2(0.076, -0.05), Vector2(0.072, 0.006), Vector2(0.060, 0.014), Vector2(0.048, 0.006), Vector2(0.044, -0.42)])
	_st._mesh(Shapes.moulding(towel, 0.34), _st._grained(Color("b7764f"), "carpet", 5.0), Vector3(0, 1.20, 0), rail)

	# The shower, in the corner behind a curtain that is pulled half aside.
	var tray := Vector3(0.675, 0, 8.125)
	_st._box(Vector3(0.85, 0.10, 0.85), tray + Vector3(0, 0.05, 0), china, null, 0.012)
	_st._box(Vector3(0.75, 0.002, 0.75), tray + Vector3(0, 0.1005, 0), _st._mat(Color("b9bbb2"), 0.3), null, 0.0)
	_st._cylinder(0.035, 0.003, tray + Vector3(0, 0.103, 0), chrome, null, -1.0, 20)
	var post := Vector3(0.25, 2.02, 7.70)
	_st._rod(post, Vector3(r.end.x, 2.02, 7.70), 0.010, chrome)
	_st._rod(post, Vector3(0.25, 2.02, r.end.y), 0.010, chrome)
	_st._ball(0.014, post, chrome, null, 10)
	var cloth := _st._mat(Color("a9bdb4"), 0.5)
	_curtain(0.44, 1.84, Vector3(0.88, 1.09, 7.70), 8.0, cloth, _st._here)
	var side := Node3D.new()
	_st._here.add_child(side)
	side.position = Vector3(0.25, 1.09, 8.125)
	side.rotation.y = -PI * 0.5
	_curtain(0.83, 1.84, Vector3.ZERO, 9.0, cloth, side)
	n = _st._on_wall(Vector3(0.72, 0, r.end.y), PI)
	_st._rod(Vector3(0, 1.12, 0.035), Vector3(0, 1.95, 0.035), 0.008, chrome, n)
	_st._rod(Vector3(0, 1.94, 0.035), Vector3(0, 1.97, 0.14), 0.008, chrome, n)
	_st._mesh(Shapes.lathe([[0.012, 0.0], [0.020, 0.012], [0.050, 0.030], [0.050, 0.040], [0.0, 0.040]], 24), chrome, Vector3(0, 1.98, 0.15), n).rotation.x = PI * 0.78
	_st._cylinder(0.022, 0.24, Vector3(0, 1.10, 0.045), chrome, n, -1.0, 18).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		_st._cylinder(0.026, 0.04, Vector3(s * 0.135, 1.10, 0.045), white, n, -1.0, 18).rotation.z = PI * 0.5
	_st._box(Vector3(0.62, 0.014, 0.42), Vector3(-0.12, 0.007, 7.35), _st._grained(Color("b7a68a"), "carpet", 5.0), null, 0.005)


# --- the archive ---

func _build_archive() -> void:
	var r: Rect2 = FloorPlan.ROOMS.archive
	_shell("archive", _st._grained(Color("a9a88f"), "plaster", 5.0), _st._grained(Color("736a58"), "speck", 2.2))
	_batten("archive light", Vector2(r.get_center().x, 7.85), 1.24, false, 0.80, 5.5)
	_st._build_switch("archive light")
	_build_shelves(Vector3(r.end.x, 0, 7.85))
	_build_rolls(Vector3(r.position.x, 0, 8.05))
	_build_cabinet(Vector3(2.6, 0, r.end.y))
	# Two more charts, on the wall over the cabinet.
	for i in 2:
		_hang(i + 2, _st._on_wall(Vector3(3.08 - i * 1.02, 1.64, r.end.y), PI))


## A chart from CHARTS on the wall, between two rails.
func _hang(chart: int, n: Node3D) -> void:
	_st._mesh(Shapes.halo(Vector2(0.80, 0.89), 0.03, 0.8), _st._blob, Vector3(0, -0.012, 0.0012), n)
	var lift := func(x: float, y: float) -> float:
		return 0.006 * (1.0 - y * y) + 0.002 * x * x
	_st._mesh(Shapes.sheet(Vector2(0.81, 0.90), _on_sheet(_chart_at(chart)), lift), _paper, Vector3(0, 0, 0.006), n)
	for y in [-0.45, 0.45]:
		_st._mesh(Shapes.loft([[0.84, 0.022, 0.004, 0.017], [0.846, 0.028, 0.006, 0.013], [0.846, 0.028, 0.006, 0.001]], true, false), _st._mat(Color("6b4a2e"), 0.5), Vector3(0, y, 0), n)


static func _chart_at(chart: int) -> Rect2:
	return Rect2(Vector2(chart % 2, chart / 2) * CHART_SIZE, CHART_SIZE)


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


## The cabinet for charts that lie flat: wide, shallow drawers, sorted by the part of the sky.
func _build_cabinet(at: Vector3) -> void:
	var n := _st._on_wall(at, PI)
	const W := 1.32
	const D := 0.90
	const STEP := 0.088
	var paint := _st._mat(Color("7d8a80"), 0.5)
	var front := _st._mat(Color("8d998d"), 0.5)
	var dark := _st._mat(Color("26302c"))
	var top := 0.12 + DRAWERS.size() * STEP
	_st._box(Vector3(W - 0.06, 0.10, D - 0.08), Vector3(0, 0.05, D * 0.5 - 0.02), dark, n, 0.0)
	_st._box(Vector3(W, top - 0.09, D - 0.02), Vector3(0, (top + 0.09) * 0.5, D * 0.5 - 0.01), paint, n, 0.004)
	_st._box(Vector3(W - 0.03, top - 0.12, 0.002), Vector3(0, (top + 0.10) * 0.5, D - 0.0195), dark, n, 0.0)
	_st._box(Vector3(W + 0.03, 0.028, D + 0.02), Vector3(0, top + 0.014, (D + 0.02) * 0.5), _wood[0], n, 0.006)
	for i in DRAWERS.size():
		var y := top - 0.004 - (i + 0.5) * STEP
		# One wasn't pushed in all the way.
		var z := D - 0.012 + (0.05 if i == 5 else 0.0)
		_st._box(Vector3(W - 0.036, STEP - 0.007, 0.07), Vector3(0, y, z - 0.026), front, n, 0.003)
		for s in [-1.0, 1.0]:
			_st._mesh(_st._cup_pull(), _st._mat(Color("85867f"), 0.25), Vector3(s * 0.42, y - 0.012, z + 0.009), n)
		_st._box(Vector3(0.262, 0.056, 0.004), Vector3(0, y, z + 0.010), _steel, n, 0.0015)
		_st._mesh(Shapes.sheet(Vector2(0.250, 0.0497), _on_sheet(Rect2(Vector2(i % 4, i / 4) * LABEL + Vector2(0, LABELS_AT), LABEL)), _st._level, 1),
			_paper, Vector3(0, y, z + 0.0126), n)
	# A chart lies on it, held down by two weights, next to a magnifier on its rim.
	var flat := Node3D.new()
	n.add_child(flat)
	flat.position = Vector3(0.14, top + 0.029, 0.46)
	flat.rotation = Vector3(-PI * 0.5, 0, 0)
	var curl := func(x: float, y: float) -> float:
		return 0.0015 + 0.022 * pow(absf(x), 9.0) + 0.002 * y * y
	_st._mesh(Shapes.sheet(Vector2(0.72, 0.80), _on_sheet(_chart_at(1)), curl, 14), _paper, Vector3(0, 0, 0), flat)
	for p in [Vector2(-0.30, 0.33), Vector2(0.29, -0.32)]:
		_st._mesh(Shapes.lathe([[0.026, 0.0], [0.028, 0.004], [0.028, 0.022], [0.024, 0.026], [0.008, 0.028], [0.008, 0.040], [0.0, 0.042]], 22), _st._mat(Color("a08a52"), 0.3),
			Vector3(p.x, p.y, 0.004), flat).rotation.x = PI * 0.5
	var ring := []
	for i in 25:
		ring.append(Vector3(cos(i * TAU / 24.0) * 0.042, sin(i * TAU / 24.0) * 0.042, 0.010))
	_st._mesh(Shapes.tube(ring, 0.005, 1, 7), _st._mat(Station.BLACK, 0.4), Vector3(-0.50, 0.05, 0), flat)
	_st._rod(Vector3(-0.50, 0.005, 0.009), Vector3(-0.505, -0.11, 0.009), 0.008, _st._mat(Station.BLACK, 0.4), flat)
	_st._shadow(Vector2(W + 0.18, D + 0.18), Vector3(at.x, 0.003 - Station.TOP, at.z - D * 0.5))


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
	for i in CHARTS.size():
		c.draw_set_transform(_chart_at(i).position)
		_draw_chart(c, CHARTS[i][0], CHARTS[i][1])
	c.draw_set_transform(Vector2.ZERO)
	var ink := Color("2a2f33")
	for i in DRAWERS.size():
		var at := Vector2(i % 4, i / 4) * LABEL + Vector2(0, LABELS_AT)
		_st._centred(c, DRAWERS[i], at.y + 38, LABEL.x, 22, ink, at.x)
	for i in 24:
		var at := Vector2(i % 12, i / 12) * SPINE + Vector2(0, SPINES_AT)
		c.draw_rect(Rect2(at + Vector2(3, 3), SPINE - Vector2(6, 6)), Color("8c3a30"), false, 2.0)
		_st._centred(c, SPINES[i % SPINES.size()], at.y + 32, SPINE.x, 14, ink, at.x)
		_st._centred(c, str(1971 + (i * 7) % 24), at.y + 60, SPINE.x, 24, ink, at.x)


## Five hours of the sky, to the same scale as the chart in the control room (see
## Station._draw_chart()), with every star down to FAINTEST.
func _draw_chart(c: Control, title: String, from: float) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, CHART_SIZE), Color("16283f"))
	var ink := Color("9db8ca")
	var star := Color("ece6cd")
	var warm := Color("e0b878")
	var box := Rect2(74, 26, 502, 502)
	c.draw_rect(box, Color("1b3250"))
	# Hours count on past 24, from the right edge to the left.
	var at := func(ra: float, dec: float) -> Vector2:
		return box.position + Vector2(1.0 - fposmod(ra - from, 24.0) / 5.0, (60.0 - dec) / 67.0) * box.size
	for i in 6:
		var x := box.end.x - i * box.size.x / 5.0
		c.draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y + 7), Color(ink, 0.4), 1.4, true)
		_st._centred(c, "%dh" % (int(from + i) % 24), box.end.y + 28, 60, 22, star, x - 30)
	for dec in range(0, 61, 10):
		var y: float = at.call(from, dec).y
		c.draw_line(Vector2(box.position.x - 7, y), Vector2(box.end.x, y), Color(ink, 0.4), 1.4, true)
		c.draw_string(c.get_theme_default_font(), Vector2(10, y + 8), "+%d" % dec if dec else "0", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, star)
	_st._centred(c, "RA", box.end.y + 52, box.size.x, 22, warm, box.position.x)
	c.draw_string(c.get_theme_default_font(), Vector2(10, at.call(from, 35.0).y + 8), "DEC", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, warm)

	for figure: Array in FIGURES:
		var last := Vector2.INF
		for i in range(0, figure.size(), 2):
			var p: Vector2 = at.call(figure[i], figure[i + 1])
			if not box.has_point(p):
				p = Vector2.INF
			elif last.is_finite():
				c.draw_line(last, p, ink, 2.0, true)
			last = p
	var data := Marshalls.base64_to_raw(Stars.DATA)
	for i in Stars.COUNT:
		var k := i * 6
		var bright := data[k + 4] / 25.0 - 2.0
		if bright > FAINTEST:
			break  # they are in order
		var p: Vector2 = at.call(data.decode_u16(k) * 24.0 / 65536.0, data.decode_u16(k + 2) * 180.0 / 65535.0 - 90.0)
		if box.grow(-4.0).has_point(p):
			c.draw_circle(p, clampf(5.2 - bright, 1.0, 6.5), star, true, -1.0, true)
	c.draw_rect(box, ink, false, 2.0)
	for word: String in WORDS:
		var p: Vector2 = at.call(WORDS[word][0], WORDS[word][1])
		if box.has_point(p):
			var x := clampf(p.x - 90, box.position.x + 2, box.end.x - 182)
			_st._centred(c, word, p.y + 7, 180, 19, ink, x)
	c.draw_line(Vector2(12, 594), Vector2(CHART_SIZE.x - 12, 594), Color(ink, 0.7), 1.4)
	_st._write(c, title, Vector2(28, 632), 30, star)
	_st._write(c, "R.R.O.   Epoch 2000.0   East is to the left", Vector2(29, 653), 14, ink)
