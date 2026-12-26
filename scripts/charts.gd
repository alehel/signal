class_name Charts
extends RefCounted
## The star charts: where each of them is, and the one you carry.
##
## The hook in the control room is empty at first. The chart that you need is in the archive. The
## people on the bulletin board name three stars, and the catalogue in the computer says which
## charts each of them is on: only one chart has all three. Any chart can go on the hook, though.
## Those with two of the three stars don't have all the figures that the people mention.
##
## A chart can be in any of the `spots`: on a hook, on top of the cabinet in the archive, or in one
## of its drawers. Using a spot takes the chart that is there, puts down the one you carry, or
## swaps the two. A drawer has to be opened first, by its front. Only one is open at a time, and it
## closes when you use its front again, open another, or walk away.
##
## Under the open sky you can unroll the one you carry, and trace its figures there; see tracing.gd.

## The part of the sky on each: right ascension at the right edge and how many hours it goes on
## from there, then declination at the bottom and how many degrees up. The first goes around the
## pole, and the next eight around it. Then come two of what is high up in the north, and five of the
## south, all the way round. Some of that never rises here. Chart 1 is the first here.
const CHARTS := [[0.0, 24.0, 60.0, 30.0], [21.5, 5.5, -7.0, 67.0], [2.5, 5.5, -7.0, 67.0], [7.5, 5.5, -7.0, 67.0], [12.5, 5.5, -7.0, 67.0],
	[13.95, 6.0, -7.0, 67.0], [17.0, 5.0, -7.0, 67.0], [17.4, 4.5, 30.0, 42.0], [19.6, 5.0, -7.0, 67.0],
	[10.1, 4.6, 30.0, 42.0], [23.0, 5.1, 28.0, 42.0],
	[20.1, 4.9, -33.0, 67.0], [23.2, 4.2, -27.0, 67.0], [3.9, 4.3, -32.0, 67.0], [8.1, 5.7, -27.0, 67.0], [14.7, 4.9, -47.0, 67.0]]
const NEEDED := 6  ## The one with the signal on it, which is chart 7.
## Where they are at first. Each has its own drawer.
const START := ["in drawer 0", "in drawer 1", "cabinet", "left hook", "right hook", "in drawer 5", "in drawer 6", "in drawer 7", "in drawer 8",
	"in drawer 9", "in drawer 10", "in drawer 11", "in drawer 12", "in drawer 13", "in drawer 14", "in drawer 15"]
const HOOK := "hook"  ## The one in the control room.
const NONE := -1

const SIZE := Vector2(0.9, 1.0)     ## Of the paper, in metres. The rails stick out a little.
const PIXELS := Vector2(604, 671)
const COLUMNS := 3                  ## They are drawn side by side,
const TOGETHER := 9                 ## and this many on one sheet. Not every computer can have a larger one.
const DRAWER_OUT := 0.66            ## How far a drawer comes out.
const DRAWER_SEC := 0.55
const LEAVE := 1.7                  ## This far from the cabinet, it closes.
const OPEN_SEC := 0.55              ## To unroll the one you carry.
const OPEN_SIZE := 0.31             ## How large it is then, at most. It is small and close to your eyes, so that it doesn't reach into the walls.
const OPEN_AT := Vector3(0.055, -0.022, -0.45)  ## The middle of its left edge. What you look at in the sky is beside it.
const OPEN_TURN := -0.22            ## It faces you.
const OPEN_FROM := Vector3(0.05, -0.34, 0.08)  ## It comes from down here, as seen from there.
const TORCH := Color(1.0, 0.66, 0.56)  ## You read it by a red light, which leaves your eyes used to the dark.
const FAINTEST := 5.0               ## The faintest stars on them, in magnitudes.

## The figures around the signal, on the charts and on the small map on the corkboard, as lines through stars: right ascension
## in hours, declination. The people on the bulletin board go by these; see Console.POSTS.
const AROUND := {
	"THE SWAN": [[20.69, 45.3, 20.37, 40.3, 19.94, 35.1, 19.51, 28.0], [21.22, 30.2, 20.77, 34.0, 20.37, 40.3, 19.75, 45.1, 19.28, 53.4]],
	"THE HARP": [[18.62, 38.8, 18.75, 37.6, 18.83, 33.4, 18.98, 32.7, 18.90, 36.9, 18.75, 37.6]],
	"THE EAGLE": [[19.77, 10.6, 19.85, 8.9, 19.92, 6.4], [19.09, 13.9, 19.85, 8.9, 19.42, 3.1, 19.10, -4.9], [19.42, 3.1, 20.19, -0.8]],
	"THE ARROW": [[19.67, 18.0, 19.79, 18.5, 19.98, 19.5], [19.68, 17.5, 19.79, 18.5]],
}
## The other figures: where the name goes, and then the lines through its stars.
## A chart only shows a figure if all of it is on there.
const FIGURES := {
	"PEGASUS": [[23.6, 21.5], [0.14, 29.1, 23.06, 28.1, 23.08, 15.2, 0.22, 15.2, 0.14, 29.1], [23.08, 15.2, 22.69, 10.8, 22.17, 6.2, 21.74, 9.9]],
	"ANDROMEDA": [[1.5, 46.0], [0.14, 29.1, 0.66, 30.9, 1.16, 35.6, 2.07, 42.3]],
	"THE RAM": [[2.0, 17.0], [2.12, 23.5, 1.91, 20.8]],
	"ORION": [[5.0, 1.5], [5.92, 7.4, 5.68, -1.9, 5.60, -1.2, 5.53, -0.3, 5.42, 6.35, 5.92, 7.4]],  # as far as his belt
	"THE BULL": [[4.2, 23.0], [5.63, 21.1, 4.60, 16.5, 4.33, 15.6, 4.48, 19.2, 5.44, 28.6]],
	"THE CHARIOTEER": [[5.6, 50.5], [5.28, 46.0, 5.99, 44.9, 5.99, 37.2, 5.44, 28.6, 4.95, 33.2, 5.28, 46.0]],
	"THE TWINS": [[6.6, 36.5], [7.58, 31.9, 6.73, 25.1, 6.38, 22.5], [6.63, 16.4, 7.34, 22.0, 7.76, 28.0, 7.58, 31.9]],
	"PERSEUS": [[3.8, 54.5], [3.14, 41.0, 3.41, 49.9, 3.72, 47.8, 3.96, 40.0, 3.90, 31.9]],
	"THE LITTLE DOG": [[7.25, 11.5], [7.66, 5.2, 7.45, 8.3]],
	"THE LION": [[10.9, 8.5], [9.76, 23.8, 9.88, 26.0, 10.28, 23.4, 10.33, 19.8, 10.12, 16.8, 10.14, 12.0, 11.24, 15.4, 11.82, 14.6, 11.24, 20.5, 10.33, 19.8]],
	"THE HERDSMAN": [[14.6, 45.0], [14.26, 19.2, 14.75, 27.1, 15.26, 33.3, 15.03, 40.4, 14.53, 38.3, 14.53, 30.4, 14.26, 19.2]],
	"THE CROWN": [[16.05, 21.5], [15.46, 29.1, 15.58, 26.7, 15.71, 26.3, 15.83, 26.1, 15.96, 26.9]],
	"HERCULES": [[16.9, 26.5], [16.71, 38.9, 16.69, 31.6, 17.00, 30.9, 17.25, 36.8, 16.71, 38.9]],
	"THE LITTLE BEAR": [[13.2, 78.5], [2.53, 89.3, 17.54, 86.6, 16.77, 82.0, 15.73, 77.8, 14.85, 74.2, 15.35, 71.8, 16.29, 75.8, 15.73, 77.8]],
	"CEPHEUS": [[22.1, 74.0], [21.31, 62.6, 21.48, 70.6, 23.66, 77.6, 22.83, 66.2, 21.31, 62.6]],
	"THE DRAGON": [[17.6, 71.5], [11.50, 69.3, 12.56, 69.8, 14.07, 64.4], [16.40, 61.5, 17.15, 65.7, 19.21, 67.7]],
	"THE GREAT BEAR": [[12.4, 64.5], [13.79, 49.3, 13.40, 54.9, 12.90, 56.0, 12.26, 57.0, 11.90, 53.7, 11.03, 56.4, 11.06, 61.75, 12.26, 57.0]],
	"CASSIOPEIA": [[1.0, 66.0], [0.15, 59.15, 0.675, 56.5, 0.945, 60.7, 1.43, 60.2, 1.91, 63.7]],
	"THE TRIANGLE": [[2.4, 37.3], [1.88, 29.6, 2.16, 35.0, 2.29, 33.8, 1.88, 29.6]],
	"THE DOLPHIN": [[21.15, 6.5], [20.55, 11.3, 20.63, 14.6, 20.66, 15.9, 20.78, 16.1, 20.72, 15.1, 20.63, 14.6]],
	"THE WATER CARRIER": [[22.75, -5.0], [21.53, -5.6, 22.10, -0.3, 22.36, -1.4, 22.48, 0.0, 22.59, -0.1]],
	"THE FISHES": [[0.7, 3.5], [23.67, 5.6, 23.47, 6.4, 23.29, 3.3, 23.45, 1.3, 23.70, 1.8, 23.67, 5.6, 23.99, 6.9, 0.81, 7.6, 1.05, 7.9, 1.50, 6.1, 1.69, 5.5, 2.03, 2.8, 1.76, 9.2, 1.52, 15.3]],
	"THE WHALE": [[1.7, -15.5], [3.04, 4.1, 2.72, 3.2, 2.66, 0.33, 2.32, -3.0, 1.86, -10.3, 1.14, -10.2, 0.32, -8.8, 0.73, -18.0]],
	"HUNTING DOGS": [[12.75, 34.5], [12.93, 38.3, 12.56, 41.4]],
	"THE SEA GOAT": [[21.1, -29.0], [20.29, -12.5, 20.35, -14.8, 20.77, -25.3, 21.44, -22.4, 21.78, -16.1, 21.37, -16.8, 20.35, -14.8]],
	"THE HARE": [[5.45, -26.5], [5.22, -16.2, 5.55, -17.8, 5.47, -20.8, 5.09, -22.4, 5.22, -16.2]],
	"THE GREAT DOG": [[7.65, -20.0], [6.38, -18.0, 6.75, -16.7, 7.05, -23.8, 7.14, -26.4, 7.40, -29.3], [7.14, -26.4, 6.98, -29.0]],
	"THE CRAB": [[9.05, 32.0], [8.78, 28.8, 8.72, 21.5, 8.74, 18.2, 8.97, 11.9], [8.74, 18.2, 8.28, 9.2]],
	"THE VIRGIN": [[12.2, -6.0], [11.84, 1.8, 12.33, -0.7, 12.69, -1.4, 12.93, 3.4, 13.04, 10.96], [12.69, -1.4, 13.17, -5.5, 13.42, -11.2, 13.58, -0.6, 12.93, 3.4]],
	"THE CROW": [[12.4, -26.0], [12.26, -17.5, 12.50, -16.5, 12.57, -23.4, 12.17, -22.6, 12.26, -17.5]],
	"THE SCALES": [[15.35, -5.5], [15.07, -25.3, 14.85, -16.0, 15.28, -9.4, 15.59, -14.8, 14.85, -16.0]],
	"THE SCORPION": [[16.0, -37.0], [16.09, -19.8, 16.00, -22.6, 15.98, -26.1], [16.00, -22.6, 16.49, -26.4, 16.60, -28.2, 16.84, -34.3, 16.86, -38.0, 16.91, -42.4, 17.20, -43.2, 17.62, -43.0, 17.79, -40.1, 17.56, -37.1]],
	"THE ARCHER": [[18.6, -38.5], [18.10, -30.4, 18.35, -29.8, 18.40, -34.4, 18.10, -30.4], [18.35, -29.8, 18.47, -25.4, 18.76, -27.0, 18.35, -29.8], [18.76, -27.0, 18.92, -26.3, 19.12, -27.7, 19.04, -29.9, 18.76, -27.0], [19.04, -29.9, 18.40, -34.4]],
	"THE SNAKE HOLDER": [[18.65, -2.0], [17.58, 12.6, 17.72, 4.6, 17.17, -15.7, 16.62, -10.6, 16.24, -3.7, 16.96, 9.4, 17.58, 12.6]],
}
## Those that some charts only have a part of, as in FIGURES: all of it, for the charts with room for that.
const WHOLE := {
	"ORION": [[4.75, -5.0], [5.92, 7.4, 5.68, -1.9, 5.80, -9.7, 5.24, -8.2, 5.53, -0.3, 5.42, 6.35, 5.92, 7.4], [5.68, -1.9, 5.60, -1.2, 5.53, -0.3]],
}
## Where the names of AROUND go. The beak is where the signal is.
const WORDS := {"THE SWAN": [20.55, 52.0], "THE HARP": [18.0, 33.5], "THE ARROW": [20.68, 18.0], "THE EAGLE": [18.4, 2.0]}
const BEAK := [19.88, 26.6]
const TRIANGLE := ["Vega", "Deneb", "Altair"]
## The stars in the computer's catalogue, whose names are also on the charts: right ascension,
## declination, and what they are part of.
const STARS := {
	"Aldebaran": [4.60, 16.5, "THE BULL (TAURUS)"], "Alderamin": [21.31, 62.6, "CEPHEUS"], "Algenib": [0.22, 15.2, "PEGASUS"],
	"Algol": [3.14, 41.0, "PERSEUS"], "Alhena": [6.63, 16.4, "THE TWINS (GEMINI)"], "Alioth": [12.90, 56.0, "THE GREAT BEAR (URSA MAJOR)"],
	"Alkaid": [13.79, 49.3, "THE GREAT BEAR (URSA MAJOR)"], "Almach": [2.07, 42.3, "ANDROMEDA"], "Alphecca": [15.58, 26.7, "THE CROWN (CORONA BOREALIS)"],
	"Alpheratz": [0.14, 29.1, "ANDROMEDA"], "Altair": [19.85, 8.9, "THE EAGLE (AQUILA)"], "Antares": [16.49, -26.4, "THE SCORPION (SCORPIUS)"], "Arcturus": [14.26, 19.2, "THE HERDSMAN (BOOTES)"],
	"Bellatrix": [5.42, 6.35, "ORION"], "Betelgeuse": [5.92, 7.4, "ORION"], "Capella": [5.28, 46.0, "THE CHARIOTEER (AURIGA)"],
	"Castor": [7.58, 31.9, "THE TWINS (GEMINI)"], "Deneb": [20.69, 45.3, "THE SWAN (CYGNUS)"], "Denebola": [11.82, 14.6, "THE LION (LEO)"],
	"Dubhe": [11.06, 61.75, "THE GREAT BEAR (URSA MAJOR)"], "Elnath": [5.44, 28.6, "THE BULL (TAURUS)"], "Eltanin": [17.94, 51.5, "THE DRAGON (DRACO)"],
	"Enif": [21.74, 9.9, "PEGASUS"], "Fomalhaut": [22.96, -29.6, "THE SOUTHERN FISH (PISCIS AUSTRINUS)"], "Hamal": [2.12, 23.5, "THE RAM (ARIES)"],
	"Kochab": [14.85, 74.2, "THE LITTLE BEAR (URSA MINOR)"], "Markab": [23.08, 15.2, "PEGASUS"], "Menkar": [3.04, 4.1, "THE WHALE (CETUS)"],
	"Merak": [11.03, 56.4, "THE GREAT BEAR (URSA MAJOR)"], "Mirach": [1.16, 35.6, "ANDROMEDA"], "Mirfak": [3.41, 49.9, "PERSEUS"],
	"Mizar": [13.40, 54.9, "THE GREAT BEAR (URSA MAJOR)"], "Polaris": [2.53, 89.3, "THE LITTLE BEAR (URSA MINOR)"], "Pollux": [7.76, 28.0, "THE TWINS (GEMINI)"],
	"Procyon": [7.66, 5.2, "THE LITTLE DOG (CANIS MINOR)"], "Rasalhague": [17.58, 12.6, "THE SNAKE HOLDER (OPHIUCHUS)"], "Regulus": [10.14, 12.0, "THE LION (LEO)"],
	"Rigel": [5.24, -8.2, "ORION"], "Scheat": [23.06, 28.1, "PEGASUS"], "Sirius": [6.75, -16.7, "THE GREAT DOG (CANIS MAJOR)"], "Spica": [13.42, -11.2, "THE VIRGIN (VIRGO)"], "Thuban": [14.07, 64.4, "THE DRAGON (DRACO)"], "Vega": [18.62, 38.8, "THE HARP (LYRA)"],
	"Vindemiatrix": [13.04, 10.96, "THE VIRGIN (VIRGO)"],
}
const NAMES_LEFT := ["Deneb", "Altair", "Aldebaran", "Betelgeuse", "Mizar", "Thuban", "Alderamin"]  ## The others go to the right of the star.

## The chart you carry, or NONE.
var held := NONE
## Each has the `chart` in it, or NONE; the node that is its `parent`, where a chart lies in there
## (`at`), its `layer`, and whether it is `hung` there. Hooks and the cabinet have a `box` to click on.
var spots := {}

var _st: Station
var _nodes: Array[Node3D] = []
var _strings: Array[Node3D] = []  ## What only shows on a wall: the string and the shadow.
var _hand: Node3D
var _tag: Label3D
var _sheets: Array[StandardMaterial3D] = []  ## What the charts are printed on, TOGETHER on each.
var _unrolled: Node3D    ## The one you carry, when you read it.
var _reading: StandardMaterial3D
var _raised := 0.0       ## How far it is unrolled, 0 to 1.
var _drawers := {}  ## How far each is out (`part`, 0 to 1), its `node`, and the box of its front when `shut`. The spot is called "in " and its name.
var _open := ""


func _init(station: Station) -> void:
	_st = station


# --- building ---

func add_hook(spot: String, n: Node3D, layer: int) -> void:
	_st._screw(Vector3(0, 0.6, 0.004), 0.006, n)
	var box: AABB = n.transform * AABB(Vector3(-SIZE.x * 0.5, -SIZE.y * 0.5, 0.0), Vector3(SIZE.x, SIZE.y + 0.12, 0.03))
	spots[spot] = {"chart": NONE, "parent": n, "at": Transform3D.IDENTITY, "layer": layer, "hung": true, "box": box}


## A flat place for a chart, with its near edge towards you.
func add_shelf(spot: String, n: Node3D, at: Vector3, layer: int) -> void:
	var lying := Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), at)
	var size := Vector3(SIZE.x, 0.05, SIZE.y)
	spots[spot] = {"chart": NONE, "parent": n, "at": lying, "layer": layer, "hung": false,
		"box": n.transform * AABB(at - Vector3(size.x, 0, size.z) * 0.5, size)}


## `node` moves out along its z. `shut` is the front, seen from the cabinet `n`.
func add_drawer(drawer: String, n: Node3D, node: Node3D, at: Vector3, shut: AABB, layer: int) -> void:
	add_shelf("in " + drawer, node, at, layer)
	_drawers[drawer] = {"part": 0.0, "node": node, "shut": shut, "cabinet": n}


## Makes the charts and puts them in their places, once all the spots are there.
func build() -> void:
	for first in range(0, CHARTS.size(), TOGETHER):
		_sheets.append(_st._drawn(Vector2i(_sheet_size(first)), _draw.bind(first), true, 2))  # sharp enough to read
	var wood := _st._mat(Color("6b4a2e"), 0.5)
	var lift := func(x: float, y: float) -> float:
		return 0.006 * (1.0 - y * y) + 0.002 * x * x
	for i in CHARTS.size():
		# A poster between two wooden rails, on a string.
		var n := _node(_st)
		_st._mesh(Shapes.sheet(SIZE, _st._portion(_place(i), Vector2i(_sheet_size(i))), lift), _sheets[i / TOGETHER], Vector3(0, 0, 0.006), n)
		for y in [-0.5, 0.5]:
			_st._mesh(Shapes.loft([[0.93, 0.022, 0.004, 0.017], [0.936, 0.028, 0.006, 0.013], [0.936, 0.028, 0.006, 0.001]], true, false), wood, Vector3(0, y, 0), n)
		_nodes.append(n)
		var string := _node(n)
		_st._mesh(Shapes.halo(Vector2(0.89, 0.99), 0.03, 0.8), _st._blob, Vector3(0, -0.012, 0.0012), string)
		for x in [-1.0, 1.0]:
			_st._rod(Vector3(x * 0.3, 0.513, 0.008), Vector3(0, 0.6, 0.008), 0.0012, _st._mat(Station.PAPER), string)
		_strings.append(string)
	# The one in your hand is rolled up, with its name on the outside. It is small and close to
	# your eyes, so that it doesn't reach into the walls.
	_hand = _node(_st)
	var roll := Node3D.new()
	_hand.add_child(roll)
	roll.position = Vector3(0.150, -0.080, -0.27)
	roll.rotation = Vector3(0.30, 0, -0.16)
	var white := _st._mat(Color("d2cdb8"))
	_st._cylinder(0.021, 0.24, Vector3.ZERO, white, roll)
	for y in [-0.121, 0.121]:
		_st._cylinder(0.007, 0.012, Vector3(0, y, 0), wood, roll, -1.0, 12)
	_st._mesh(Shapes.lathe([[0.0213, -0.004], [0.0218, 0.0], [0.0213, 0.004]], 24), _st._mat(Color("a8604a")), Vector3(0, -0.055, 0), roll)
	_tag = _st._text("", Vector3(0, 0.030, 0.0216), 0.0098, Color("23272b"), roll)
	_tag.rotation.z = PI * 0.5
	# Unrolled, it has a light of its own, so it is as clear on the darkest night.
	_unrolled = _node(_st)
	_reading = _st._flat(TORCH)
	_st._mesh(Shapes.sheet(SIZE, Rect2(0, 0, 1, 1), lift), _reading, Vector3(0, 0, 0.006), _unrolled)
	for y in [-0.5, 0.5]:
		_st._cylinder(0.012, 0.95, Vector3(0, y, 0.004), _st._flat(Color("35211a")), _unrolled).rotation.z = PI * 0.5


## After the station has merged its parts: the charts are whole now.
func settle() -> void:
	for i in CHARTS.size():
		_put(i, START[i])
	_hand.visible = false
	_unrolled.visible = false


func nodes() -> Array[Node3D]:
	return _nodes + [_hand, _unrolled]


func drawers() -> Array:
	return _drawers.values().map(func(d: Dictionary): return d.node)


func _node(parent: Node3D) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	_st._moving.append(n)
	return n


static func title(chart: int) -> String:
	return "CHART %d" % (chart + 1)


## The numbers of the charts that a star of the catalogue is on, as printed on them.
static func with_star(star: String) -> Array:
	return range(CHARTS.size()).filter(func(i: int) -> bool: return _shows(i, STARS[star][0], STARS[star][1])) \
		.map(func(i: int) -> int: return i + 1)


static func _shows(chart: int, ra: float, dec: float) -> bool:
	var part: Array = CHARTS[chart]
	return fposmod(ra - part[0], 24.0) <= part[1] and dec >= part[2] and dec <= part[2] + part[3]


## Every figure that is whole on a chart: where its name goes, and then its lines.
static func figures_on(chart: int) -> Dictionary:
	var figures := FIGURES.duplicate()
	for figure: String in AROUND:
		figures[figure] = [WORDS[figure]] + AROUND[figure]
	for figure: String in WHOLE:
		if _is_whole(chart, WHOLE[figure]):
			figures[figure] = WHOLE[figure]
	for figure: String in figures.keys():
		if not _is_whole(chart, figures[figure]):
			figures.erase(figure)
	return figures


static func _is_whole(chart: int, figure: Array) -> bool:
	return figure.slice(1).all(func(line: Array) -> bool:
		return range(0, line.size(), 2).all(func(i: int) -> bool: return _shows(chart, line[i], line[i + 1])))


## Where it is on its sheet.
static func _place(chart: int) -> Rect2:
	var i := chart % TOGETHER
	return Rect2(Vector2(i % COLUMNS, i / COLUMNS) * PIXELS, PIXELS)


## How large the sheet is that a chart is on.
static func _sheet_size(chart: int) -> Vector2:
	var count := mini(TOGETHER, CHARTS.size() - chart / TOGETHER * TOGETHER)
	return Vector2(COLUMNS, ceili(float(count) / COLUMNS)) * PIXELS


# --- using them ---

## Everything here that can be used now.
func things() -> Array:
	return _drawers.keys() + spots.keys().filter(_is_usable)


func has(thing: String) -> bool:
	return _drawers.has(thing) or spots.has(thing)


## The box to click on.
func box(thing: String) -> AABB:
	if _drawers.has(thing):
		var d: Dictionary = _drawers[thing]
		var front: AABB = d.shut
		front.position.z += _out(d)
		return (d.cabinet as Node3D).transform * front
	if thing.begins_with("in "):
		# As much of the chart as sticks out of the cabinet.
		var d: Dictionary = _drawers[thing.trim_prefix("in ")]
		var front: AABB = d.shut
		return (d.cabinet as Node3D).transform * AABB(front.position + Vector3(0.03, 0.01, 0.0), Vector3(front.size.x - 0.06, 0.03, maxf(_out(d) - 0.02, 0.001)))
	return spots[thing].box


## Whether its box is so close to others that it can't be made bigger.
func is_exact(thing: String) -> bool:
	return _drawers.has(thing) or thing.begins_with("in ")


static func _out(drawer: Dictionary) -> float:
	return smoothstep(0.0, 1.0, drawer.part) * DRAWER_OUT


## Whether there is a chart to take from a spot, or one in your hand to put there. The inside of
## an open drawer always counts, or you would reach through it to the drawers below.
func _is_usable(spot: String) -> bool:
	if spot.begins_with("in "):
		return _drawers[spot.trim_prefix("in ")].part > 0.0
	return held != NONE or spots[spot].chart != NONE


## Uses a spot or the front of a drawer.
func use(thing: String) -> void:
	if _drawers.has(thing):
		_open = "" if _open == thing else thing
		return
	var there: int = spots[thing].chart
	if there == NONE and held == NONE:
		_open = ""  # an empty drawer
		return
	if there != NONE:
		_nodes[there].visible = false
	spots[thing].chart = NONE
	if held != NONE:
		_put(held, thing)
	held = there
	if held != NONE:
		_tag.text = title(held)


func _put(chart: int, spot: String) -> void:
	var s: Dictionary = spots[spot]
	var n := _nodes[chart]
	s.chart = chart
	n.reparent(s.parent, false)
	n.transform = s.at
	n.visible = true
	_strings[chart].visible = s.hung
	_set_layer(n, s.layer)


static func _set_layer(n: Node3D, layer: int) -> void:
	for g: VisualInstance3D in n.find_children("*", "VisualInstance3D", true, false):
		g.layers = layer


## Moves the drawers. `you` is where you stand. Returns whether one just closed.
func slide(delta: float, you: Vector2) -> bool:
	if _open and you.distance_to(you.clamp(FloorPlan.CABINET.position, FloorPlan.CABINET.end)) > LEAVE:
		_open = ""
	var shut := false
	for drawer: String in _drawers:
		var d: Dictionary = _drawers[drawer]
		var to := float(drawer == _open)
		if d.part == to:
			continue
		d.part = move_toward(d.part, to, delta / DRAWER_SEC)
		(d.node as Node3D).position.z = _out(d)
		shut = shut or d.part == 0.0
	_st.plan.is_drawer_out = _open != ""
	return shut


## Unrolls the chart you carry in front of your `eyes`, or rolls it up again. `half` is half of how wide your view
## is, for each metre away. Returns whether it is open.
func read(delta: float, eyes: Transform3D, open: bool, half := 0.83) -> bool:
	open = open and held != NONE
	if open and _raised == 0.0:
		var size := _sheet_size(held)
		_reading.albedo_texture = _sheets[held / TOGETHER].albedo_texture
		_reading.uv1_offset = Vector3(_place(held).position.x / size.x, _place(held).position.y / size.y, 0.0)
		_reading.uv1_scale = Vector3(PIXELS.x / size.x, PIXELS.y / size.y, 1.0)
		_set_layer(_unrolled, Quarters.LAYERS[_st.room])
	_raised = move_toward(_raised, float(open), delta / OPEN_SEC)
	_unrolled.visible = _raised > 0.0
	if _unrolled.visible:
		var k := smoothstep(0.0, 1.0, _raised)
		var wide := minf(OPEN_SIZE, half * -OPEN_AT.z - OPEN_AT.x - 0.01)  # in a narrow window there is less room
		var turned := Basis(Vector3.UP, OPEN_TURN).scaled_local(Vector3(1.0, lerpf(0.06, 1.0, k), 1.0) * wide)
		_unrolled.transform = eyes * Transform3D(turned, OPEN_AT + Vector3(wide * 0.48, 0, 0) + OPEN_FROM * (1.0 - k))
	return open and _raised == 1.0


## Shows the chart you carry, seen from your `eyes`, in the light of the room you are in.
func carry(eyes: Transform3D, shown: bool) -> void:
	_hand.visible = shown and held != NONE and _raised == 0.0
	if _hand.visible:
		_hand.transform = eyes
		if _tag.layers != Quarters.LAYERS[_st.room]:
			_set_layer(_hand, Quarters.LAYERS[_st.room])


# --- what is printed ---

## The sheet that begins with the chart `first`.
func _draw(c: Control, first: int) -> void:
	for i in range(first, mini(first + TOGETHER, CHARTS.size())):
		c.draw_set_transform(_place(i).position)
		_draw_blank(c, title(i))
		if CHARTS[i][1] < 24.0:
			_draw_hours(c, i)
		else:
			_draw_polar(c, i)
	c.draw_set_transform(Vector2.ZERO)


const INK := Color("9db8ca")
const STAR := Color("ece6cd")
const WARM := Color("e0b878")
const FRAME := Rect2(74, 26, 502, 502)


## The paper, the frame and the name at the bottom.
func _draw_blank(c: Control, name_: String) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, PIXELS), Color("16283f"))
	c.draw_rect(FRAME, Color("1b3250"))
	c.draw_line(Vector2(12, 594), Vector2(PIXELS.x - 12, 594), Color(INK, 0.7), 1.4)
	_st._write(c, name_, Vector2(28, 632), 30, STAR)
	_st._write(c, "R.R.O.   Epoch 2000.0   East is to the left", Vector2(29, 653), 14, INK)


## The figures, the names, and every star down to FAINTEST. `at` gives the place for a right
## ascension and declination.
func _draw_sky(c: Control, chart: int, at: Callable) -> void:
	var words := {}
	var figures := figures_on(chart)
	for figure: String in figures:
		words[figure] = figures[figure][0]
		for line: Array in figures[figure].slice(1):
			var pts := PackedVector2Array()
			for i in range(0, line.size(), 2):
				pts.append(at.call(line[i], line[i + 1]))
			c.draw_polyline(pts, INK, 2.0, true)
	if "THE SWAN" in words:
		words["beak"] = BEAK
	if TRIANGLE.all(func(n: String) -> bool: return _shows(chart, STARS[n][0], STARS[n][1])):
		for i in 3:
			var a: Array = STARS[TRIANGLE[i]]
			var b: Array = STARS[TRIANGLE[(i + 1) % 3]]
			c.draw_dashed_line(at.call(a[0], a[1]), at.call(b[0], b[1]), Color(WARM, 0.75), 1.8, 8.0)
	var data := Marshalls.base64_to_raw(Stars.DATA)
	for i in Stars.COUNT:
		var k := i * 6
		var bright := data[k + 4] / 25.0 - 2.0
		if bright > FAINTEST:
			break  # they are in order
		var ra := data.decode_u16(k) * 24.0 / 65536.0
		var dec := data.decode_u16(k + 2) * 180.0 / 65535.0 - 90.0
		if _shows(chart, ra, dec):
			c.draw_circle(at.call(ra, dec), clampf(5.2 - bright, 1.0, 6.5), STAR, true, -1.0, true)
	c.draw_rect(FRAME, INK, false, 2.0)
	for word: String in words:
		var p: Vector2 = at.call(words[word][0], words[word][1])
		var wide := c.get_theme_default_font().get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 2.0
		_st._centred(c, word, maxf(p.y + 7, FRAME.position.y + 22), wide, 19, INK, clampf(p.x - wide * 0.5, FRAME.position.x + 4, FRAME.end.x - wide - 4))
	var font := c.get_theme_default_font()
	for star: String in STARS:
		if _shows(chart, STARS[star][0], STARS[star][1]):
			var p: Vector2 = at.call(STARS[star][0], STARS[star][1])
			var wide := font.get_string_size(star, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
			var left := star in NAMES_LEFT and p.x - wide - 10 > FRAME.position.x or p.x + wide + 12 > FRAME.end.x
			_st._write(c, star, p + Vector2(-wide - 9 if left else 9.0, -5), 17, STAR)


## Some hours of the sky.
func _draw_hours(c: Control, chart: int) -> void:
	var from: float = CHARTS[chart][0]
	var hours: float = CHARTS[chart][1]
	var top: float = CHARTS[chart][2] + CHARTS[chart][3]
	# Hours count on past 24, from the right edge to the left.
	var at := func(ra: float, dec: float) -> Vector2:
		return FRAME.position + Vector2(1.0 - fposmod(ra - from, 24.0) / hours, (top - dec) / CHARTS[chart][3]) * FRAME.size
	for h in range(ceili(from), floori(from + hours) + 1):
		var x := FRAME.end.x - (h - from) * FRAME.size.x / hours
		c.draw_line(Vector2(x, FRAME.position.y), Vector2(x, FRAME.end.y + 7), Color(INK, 0.4), 1.4, true)
		_st._centred(c, "%dh" % (h % 24), FRAME.end.y + 28, 60, 22, STAR, x - 30)
	var font := c.get_theme_default_font()
	for dec in range(ceili(CHARTS[chart][2] / 10.0) * 10, int(top) + 1, 10):
		var y: float = at.call(from, dec).y
		c.draw_line(Vector2(FRAME.position.x - 7, y), Vector2(FRAME.end.x, y), Color(INK, 0.4), 1.4, true)
		c.draw_string(font, Vector2(10, y + 8), "%+d" % dec if dec else "0", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, STAR)
	_st._centred(c, "RA", FRAME.end.y + 52, FRAME.size.x, 22, WARM, FRAME.position.x)
	c.draw_string(font, Vector2(10, at.call(from, floorf(top / 20.0) * 10.0 + 5.0).y + 8), "DEC", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, WARM)
	_draw_sky(c, chart, at)


## Where a star falls on a map with the pole at `pole`, east to the left as in the sky.
static func sky_at(ra: float, dec: float, pole: Vector2, per_degree: float, turn: float) -> Vector2:
	return pole + Vector2.from_angle(turn - ra * TAU / 24.0) * (90.0 - dec) * per_degree


## The sky around the pole.
func _draw_polar(c: Control, chart: int) -> void:
	const PER_DEGREE := 7.2
	var pole := FRAME.get_center()
	var at := func(ra: float, dec: float) -> Vector2:
		return sky_at(ra, dec, pole, PER_DEGREE, 0.0)
	for h in range(0, 24, 2):
		c.draw_line(at.call(h, 85.0), at.call(h, 60.0), Color(INK, 0.4), 1.4, true)
		var p: Vector2 = at.call(h, 57.3)
		_st._centred(c, "%dh" % h, p.y + 7, 60, 18, STAR, p.x - 30)
	for dec in [60, 70, 80]:
		c.draw_arc(pole, (90 - dec) * PER_DEGREE, 0, TAU, 90, Color(INK, 0.4), 1.4, true)
		_st._write(c, "+%d" % dec, at.call(1.0, dec) + Vector2(3, -3), 16, WARM)
	_draw_sky(c, chart, at)
