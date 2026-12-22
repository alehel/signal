class_name Charts
extends RefCounted
## The star charts: where each of them is, and the one you carry.
##
## The hook in the control room is empty at first. The chart that you need is in the archive, and
## any of them can go on the hook: only by reading it do you find out whether it is the right one.
##
## A chart can be in any of the `spots`: on a hook, on top of the cabinet in the archive, or in one
## of its drawers. Using a spot takes the chart that is there, puts down the one you carry, or
## swaps the two. A drawer has to be opened first, by its front. Only one is open at a time, and it
## closes when you use its front again, open another, or walk away.

## What is written on them, and the right ascension at the right edge. Each is five hours wide,
## but for the one around the pole.
const CHARTS := [["THE POLAR SKY", -1.0], ["THE SPRING SKY", 8.0], ["THE EARLY SUMMER SKY", 13.0], ["THE SUMMER SKY", 17.0],
	["THE AUTUMN SKY", 22.0], ["THE WINTER SKY", 3.0]]
const NEEDED := 3  ## The one with the signal on it.
## Where they are at first. The numbers of the drawers are those of Quarters.DRAWERS.
const START := ["in drawer 0", "left hook", "right hook", "in drawer 3", "in drawer 4", "cabinet"]
const HOOK := "hook"  ## The one in the control room.
const NONE := -1

const SIZE := Vector2(0.9, 1.0)     ## Of the paper, in metres. The rails stick out a little.
const PIXELS := Vector2(604, 671)
const COLUMNS := 3                  ## They are drawn side by side.
const DRAWER_OUT := 0.66            ## How far a drawer comes out.
const DRAWER_SEC := 0.55
const LEAVE := 1.7                  ## This far from the cabinet, it closes.
const FAINTEST := 5.0               ## The faintest stars on them, in magnitudes.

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
const POLAR_FIGURES := [
	[2.53, 89.3, 17.54, 86.6, 16.77, 82.0, 15.73, 77.8, 14.85, 74.2, 15.35, 71.8, 16.29, 75.8, 15.73, 77.8],  # Ursa Minor
	[21.31, 62.6, 21.48, 70.6, 23.66, 77.6, 22.83, 66.2, 21.31, 62.6],  # Cepheus
	[11.50, 69.3, 12.56, 69.8, 14.07, 64.4], [16.40, 61.5, 17.15, 65.7, 19.21, 67.7],  # Draco
	[0.95, 60.7, 1.91, 63.7],  # Cassiopeia
]
## Where names go: right ascension and declination.
const WORDS := {
	"PEGASUS": [23.6, 21.5], "ANDROMEDA": [1.5, 46.0], "THE RAM": [2.0, 17.0], "ORION": [5.1, 1.5], "THE BULL": [4.2, 23.0],
	"THE CHARIOTEER": [5.6, 50.5], "THE TWINS": [6.9, 34.5], "PERSEUS": [3.65, 53.0], "Procyon": [7.3, 2.0], "THE LION": [10.9, 8.5],
	"THE PLOUGH": [11.9, 49.0], "THE HERDSMAN": [14.6, 45.0], "Arcturus": [14.0, 15.5], "THE CROWN": [15.7, 21.5], "HERCULES": [16.9, 26.5],
}
const POLAR_WORDS := {"THE LITTLE BEAR": [13.2, 78.5], "CEPHEUS": [22.1, 74.0], "THE DRAGON": [17.6, 71.5], "Polaris": [6.0, 87.0]}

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
	var sheet := Vector2i(Vector2(COLUMNS, ceili(float(CHARTS.size()) / COLUMNS)) * PIXELS)
	var paper := _st._drawn(sheet, _draw, true, 2)  # sharp enough to read
	var wood := _st._mat(Color("6b4a2e"), 0.5)
	var lift := func(x: float, y: float) -> float:
		return 0.006 * (1.0 - y * y) + 0.002 * x * x
	for i in CHARTS.size():
		# A poster between two wooden rails, on a string.
		var n := _node(_st)
		_st._mesh(Shapes.sheet(SIZE, _st._portion(_place(i), sheet), lift), paper, Vector3(0, 0, 0.006), n)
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


## After the station has merged its parts: the charts are whole now.
func settle() -> void:
	for i in CHARTS.size():
		_put(i, START[i])
	_hand.visible = false


func nodes() -> Array[Node3D]:
	return _nodes + [_hand]


func drawers() -> Array:
	return _drawers.values().map(func(d: Dictionary): return d.node)


func _node(parent: Node3D) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	_st._moving.append(n)
	return n


static func _place(chart: int) -> Rect2:
	return Rect2(Vector2(chart % COLUMNS, chart / COLUMNS) * PIXELS, PIXELS)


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
		_tag.text = CHARTS[held][0]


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


## Shows the chart you carry, seen from your `eyes`, in the light of the room you are in.
func carry(eyes: Transform3D, shown: bool) -> void:
	_hand.visible = shown and held != NONE
	if _hand.visible:
		_hand.transform = eyes
		if _tag.layers != Quarters.LAYERS[_st.room]:
			_set_layer(_hand, Quarters.LAYERS[_st.room])


# --- what is printed ---

func _draw(c: Control) -> void:
	for i in CHARTS.size():
		c.draw_set_transform(_place(i).position)
		if i == NEEDED:
			_st._draw_chart(c, PIXELS)
		elif CHARTS[i][1] < 0.0:
			_draw_polar(c, CHARTS[i][0])
		else:
			_draw_hours(c, CHARTS[i][0], CHARTS[i][1])
	c.draw_set_transform(Vector2.ZERO)


const INK := Color("9db8ca")
const STAR := Color("ece6cd")
const WARM := Color("e0b878")
const FRAME := Rect2(74, 26, 502, 502)


## The paper, the frame and the name at the bottom.
func _draw_blank(c: Control, title: String) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, PIXELS), Color("16283f"))
	c.draw_rect(FRAME, Color("1b3250"))
	c.draw_line(Vector2(12, 594), Vector2(PIXELS.x - 12, 594), Color(INK, 0.7), 1.4)
	_st._write(c, title, Vector2(28, 632), 30, STAR)
	_st._write(c, "R.R.O.   Epoch 2000.0   East is to the left", Vector2(29, 653), 14, INK)


## The figures, the names, and every star down to FAINTEST. `at` gives the place for a right
## ascension and declination, or INF if it isn't on the chart.
func _draw_sky(c: Control, at: Callable, figures: Array, words: Dictionary) -> void:
	for figure: Array in figures:
		var last := Vector2.INF
		for i in range(0, figure.size(), 2):
			var p: Vector2 = at.call(figure[i], figure[i + 1])
			if p.is_finite() and last.is_finite():
				c.draw_line(last, p, INK, 2.0, true)
			last = p
	var data := Marshalls.base64_to_raw(Stars.DATA)
	for i in Stars.COUNT:
		var k := i * 6
		var bright := data[k + 4] / 25.0 - 2.0
		if bright > FAINTEST:
			break  # they are in order
		var p: Vector2 = at.call(data.decode_u16(k) * 24.0 / 65536.0, data.decode_u16(k + 2) * 180.0 / 65535.0 - 90.0)
		if FRAME.grow(-4.0).has_point(p):
			c.draw_circle(p, clampf(5.2 - bright, 1.0, 6.5), STAR, true, -1.0, true)
	c.draw_rect(FRAME, INK, false, 2.0)
	for word: String in words:
		var p: Vector2 = at.call(words[word][0], words[word][1])
		if p.is_finite():
			_st._centred(c, word, p.y + 7, 180, 19, INK, clampf(p.x - 90, FRAME.position.x + 2, FRAME.end.x - 182))


## Five hours of the sky, to the same scale as the one that is needed (see Station._draw_chart()).
func _draw_hours(c: Control, title: String, from: float) -> void:
	_draw_blank(c, title)
	# Hours count on past 24, from the right edge to the left.
	var at := func(ra: float, dec: float) -> Vector2:
		var p := FRAME.position + Vector2(1.0 - fposmod(ra - from, 24.0) / 5.0, (60.0 - dec) / 67.0) * FRAME.size
		return p if FRAME.has_point(p) else Vector2.INF
	for i in 6:
		var x := FRAME.end.x - i * FRAME.size.x / 5.0
		c.draw_line(Vector2(x, FRAME.position.y), Vector2(x, FRAME.end.y + 7), Color(INK, 0.4), 1.4, true)
		_st._centred(c, "%dh" % (int(from + i) % 24), FRAME.end.y + 28, 60, 22, STAR, x - 30)
	for dec in range(0, 61, 10):
		var y := FRAME.position.y + (60.0 - dec) / 67.0 * FRAME.size.y
		c.draw_line(Vector2(FRAME.position.x - 7, y), Vector2(FRAME.end.x, y), Color(INK, 0.4), 1.4, true)
		c.draw_string(c.get_theme_default_font(), Vector2(10, y + 8), "+%d" % dec if dec else "0", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, STAR)
	_st._centred(c, "RA", FRAME.end.y + 52, FRAME.size.x, 22, WARM, FRAME.position.x)
	c.draw_string(c.get_theme_default_font(), Vector2(10, FRAME.position.y + 25.0 / 67.0 * FRAME.size.y + 8), "DEC", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, WARM)
	_draw_sky(c, at, FIGURES, WORDS)


## The sky around the pole, down to +60.
func _draw_polar(c: Control, title: String) -> void:
	_draw_blank(c, title)
	const PER_DEGREE := 7.2
	var pole := FRAME.get_center()
	var at := func(ra: float, dec: float) -> Vector2:
		return _st._sky_at(ra, dec, pole, PER_DEGREE, 0.0) if dec >= 60.0 else Vector2.INF
	for h in range(0, 24, 2):
		c.draw_line(at.call(h, 85.0), at.call(h, 60.0), Color(INK, 0.4), 1.4, true)
		var p := _st._sky_at(h, 57.3, pole, PER_DEGREE, 0.0)
		_st._centred(c, "%dh" % h, p.y + 7, 60, 18, STAR, p.x - 30)
	for dec in [60, 70, 80]:
		c.draw_arc(pole, (90 - dec) * PER_DEGREE, 0, TAU, 90, Color(INK, 0.4), 1.4, true)
		_st._write(c, "+%d" % dec, at.call(1.0, dec) + Vector2(3, -3), 16, WARM)
	_draw_sky(c, at, POLAR_FIGURES, POLAR_WORDS)
