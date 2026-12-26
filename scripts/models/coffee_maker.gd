class_name CoffeeMaker
extends RefCounted
## A filter machine that brews a litre: a tower of brushed aluminium with the water on top, a flat arm that
## the hot water runs out through, and a jug on a hot plate. It is made after a real one:
## reference/props/coffee_maker/README.md has its measures, how it works, and pictures of this model.
## It stands at y = 0. press() is its switch, and run() makes it brew, while it has_power.

const BREW_SEC := 90.0  ## For the whole litre. The real one takes five or six minutes.
const HEAT_SEC := 4.0   ## From the switch until the first water comes up.
const BURST_SEC := 0.9  ## The water comes in bursts, this far apart,
const FLOWS := 0.6      ## and runs for this part of the time.

const TOWER := -0.083   ## The middle of the tower, and that of the jug and the filter.
const POT := 0.055
const FACE := 0.0625    ## How far forward the front of the base is.
const TANK := [[0.109, 0.138, 0.022, 0.2320], [0.125, 0.158, 0.027, 0.3350]]  ## Width, depth, corner and height, at the bottom and the top.
const FILLED := 0.310   ## The water, at the mark for a litre,
const DRY := 0.2375     ## and when the float cuts the boiler.
const PLATE := 0.0550   ## What the jug stands on.
const GLASS := [[0.0450, 0.0], [0.0540, 0.003], [0.0595, 0.010], [0.0615, 0.022], [0.0615, 0.045], [0.0605, 0.065], [0.0580, 0.084], [0.0520, 0.098], [0.0475, 0.107], [0.0470, 0.137]]
const FULL := 0.080     ## How high the coffee stands in it in the end. The grounds keep some of the water.

const PX := 8.0         ## Pixels to a millimetre on the sheet of lettering.
const SHEET := Vector2i(840, 532)
const SWITCHES := Rect2(0, 0, 840, 192)
const NAME := Rect2(0, 200, 680, 80)
const BADGE := Rect2(0, 290, 288, 240)
const VALVE := Rect2(300, 290, 64, 176)
const SEAL := Rect2(380, 290, 240, 240)
const SCALE := Vector2i(208, 400)
const INK := Color("1c1d1f")

var is_on := false
var has_power := true   ## Without it, nothing happens and the lamp is dark, whatever the switch says.
var brewed := 0.0       ## How much of the water has gone through, 0 to 1.

var _ws: Workshop
var _t := 0.0           ## Seconds since it was switched on.
var _lamp: StandardMaterial3D
var _rocker: Node3D
var _water: MeshInstance3D
var _coffee: MeshInstance3D
var _streams: MeshInstance3D
var _drip: MeshInstance3D
var _grounds: MeshInstance3D
var _soaked: MeshInstance3D  ## The same once they are wet. It rises while the water stands in the filter.
var _shown := -1.0      ## The level that the water and the coffee were last drawn at.


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	sheet.roughness = 0.4
	sheet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ws._quad(Vector2(0.42, 0.24), Vector3(0, 0.0010, 0), _ws._blob, n).rotation.x = -PI * 0.5
	_build_base(n, sheet)
	_build_tower(n, sheet)
	_build_tank(n)
	_build_filter(n, sheet)
	_build_jug(_ws._on(n, Vector3(POT, PLATE, 0)))
	show_state()


# --- what it does ---

## Turns it on or off. Returns whether it is on now.
func press() -> bool:
	is_on = not is_on
	_t = 0.0
	show_state()
	return is_on


## Brews, if it is on and there is water left. Returns true when another burst of water comes up.
func run(delta: float) -> bool:
	if not is_on or not has_power or brewed >= 1.0:
		return false
	var before := _burst()
	_t += delta
	if _t > HEAT_SEC:
		brewed = minf(1.0, brewed + delta / BREW_SEC)
	show_state()
	return _burst() > before


## For when you have been away: what was brewing is done.
func finish() -> void:
	if is_on:
		brewed = 1.0
		show_state()


## For the viewer.
func show_brewed(part: float) -> void:
	is_on = true
	brewed = part
	_t = HEAT_SEC + 0.1
	show_state()


## Shows what it is doing now.
func show_state() -> void:
	_rocker.rotation.y = 0.13 if is_on else -0.13
	_lamp.emission_energy_multiplier = float(is_on and has_power)
	var runs := is_on and has_power and brewed < 1.0 and _t > HEAT_SEC
	_streams.visible = runs and fposmod(_t - HEAT_SEC, BURST_SEC) < BURST_SEC * FLOWS
	_drip.visible = runs and brewed > 0.02
	_grounds.visible = brewed == 0.0
	_soaked.visible = not _grounds.visible
	_soaked.position.y = 0.020 * smoothstep(0.0, 0.12, brewed) * (1.0 - smoothstep(0.93, 1.0, brewed))
	# Half a millimetre at a time is as smooth as anyone can see.
	var step := snappedf(brewed, 0.006) if brewed < 1.0 else 1.0
	_water.visible = step < 1.0
	_coffee.visible = step > 0.0
	if step == _shown:
		return
	_shown = step
	_water.mesh = _solid(_water_at(lerpf(FILLED, DRY, step)))
	_coffee.mesh = _solid(_coffee_at(FULL * step))


func _burst() -> int:
	return floori((_t - HEAT_SEC) / BURST_SEC) if _t > HEAT_SEC else -1


# --- building it ---

func _build_base(n: Node3D, sheet: Material) -> void:
	var black := _black()
	var gap := _ws._mat(Color("101113"))
	# One bent sheet, between two black ends that are hollow.
	var profile := PackedVector2Array([Vector2(FACE, 0.0115)])
	profile.append_array(Shapes.arc(Vector2(FACE - 0.008, 0.040), 0.008, 0.0, 1.0))
	profile.append_array(Shapes.arc(Vector2(0.008 - FACE, 0.040), 0.008, 1.0, 2.0))
	profile.append(Vector2(-FACE, 0.0115))
	_brushed(Shapes.moulding(profile, 0.294), Vector3.ZERO, Basis.IDENTITY, 1.2, n)
	_ws._box(Vector3(0.290, 0.003, 0.122), Vector3(0, 0.0125, 0), gap, n, 0.0)
	for side: float in [-1.0, 1.0]:
		_ws._mesh(Shapes.loft([[0.114, 0.026, 0.004, -0.0100], [0.118, 0.030, 0.006, 0.0], [0.128, 0.040, 0.009, 0.0], [0.131, 0.043, 0.010, -0.0015], [0.131, 0.043, 0.010, -0.0190]], true, false), _ws._mat(Color("212325"), 0.75),
			Vector3(side * 0.163, 0.0300, 0), n).rotation.y = side * PI * 0.5
		_ws._box(Vector3(0.022, 0.012, 0.120), Vector3(side * 0.128, 0.0060, 0), black, n, 0.002)
	# The hot plate, with a rim that keeps the jug in place.
	_standing([[0.104, 0.092, 0.024, PLATE - 0.0008], [0.108, 0.096, 0.026, 0.0570], [0.115, 0.103, 0.028, 0.0570], [0.121, 0.109, 0.030, 0.0550], [0.123, 0.111, 0.031, 0.0475]],
		_ws._mat(Color("1d1f21"), 0.25), Vector3(POT, 0, 0), n)

	# On the front: the switch, one for how warm the plate is, a lamp for lime, and the name.
	var strip := Vector3(-0.0695, 0.0265, FACE + 0.0003)
	_ws._facing(Vector2(0.105, 0.024), strip, sheet, SWITCHES, SHEET, n)
	_ws._facing(Vector2(0.085, 0.010), Vector3(0.090, 0.0265, FACE + 0.0003), sheet, NAME, SHEET, n)
	for i in 2:
		var at := strip + Vector3(-0.0525 + [0.0235, 0.0510][i], 0, 0)
		_ws._mesh(Shapes.loft([[0.0200, 0.0105, 0.0010, 0.0006], [0.0205, 0.0110, 0.0012, 0.0016], [0.0240, 0.0145, 0.0016, 0.0016], [0.0250, 0.0155, 0.0020, 0.0]], true, false), black, at, n)
		var rocker := _ws._on(n, at + Vector3(0, 0, 0.0014))
		_ws._box(Vector3(0.0190, 0.0095, 0.0050), Vector3.ZERO, _ws._mat(Color("2a2c2f"), 0.35), rocker, 0.0008)
		if i == 0:
			_rocker = rocker
			_ws._moving.append(rocker)
			_lamp = _ws._glow(Workshop.RED)
			_ws._box(Vector3(0.0062, 0.0062, 0.0008), Vector3(-0.0052, 0, 0.0024), _lamp, rocker, 0.0)
		else:
			rocker.rotation.y = 0.13
	_ws._box(Vector3(0.0040, 0.0060, 0.0014), strip + Vector3(0.0325, 0, 0), _ws._mat(Color("6e1f1a"), 0.3), n, 0.0004)


func _build_tower(n: Node3D, sheet: Material) -> void:
	var gap := _ws._mat(Color("101113"))
	_brushed(Shapes.loft([[0.089, 0.108, 0.013, 0.2310], [0.089, 0.108, 0.013, 0.0480]], true, false), Vector3(TOWER, 0, 0), Basis(Vector3.RIGHT, -PI * 0.5), 5.0, n)
	_standing([[0.092, 0.111, 0.0145, 0.0505], [0.092, 0.111, 0.0145, 0.0475]], gap, Vector3(TOWER, 0, 0), n)
	# Its sides are ribbed, except in the middle.
	for side: float in [-1.0, 1.0]:
		for i in 12:
			var z := (i - 5.5) * 0.0056 + (0.007 if i > 5 else -0.007)
			_brushed(Shapes.lathe([[0.0018, 0.0505], [0.0018, 0.2300]], 8), Vector3(TOWER + side * 0.0441, 0, z), Basis.IDENTITY, 0.0, n)
	_ws._facing(Vector2(0.036, 0.030), Vector3(TOWER, 0.0850, 0.0543), sheet, BADGE, SHEET, n)
	var seal := _ws._mesh(Shapes.disc(0.0150, _ws._portion(SEAL, SHEET)), sheet, Vector3(TOWER, 0.1900, 0.0543), n)
	seal.scale.x = 0.66


func _build_tank(n: Node3D) -> void:
	var black := _black()
	var steel := _steel()
	var at := Vector3(TOWER, 0, 0)
	_water = _part(n, _pane(Color(0.42, 0.55, 0.57, 0.42)), at)
	_water.sorting_offset = -0.2  # it is behind the wall of the tank
	_standing([TANK[1], TANK[0]], _pane(Color(0.80, 0.83, 0.78, 0.20)), at, n)
	# The bottom has gone yellow with age. In it is the lid of the float, and out of it comes the pipe.
	_standing([[0.104, 0.133, 0.020, 0.2362], [0.112, 0.141, 0.023, 0.2362], [0.113, 0.142, 0.0235, 0.2345], [0.111, 0.140, 0.0225, 0.2300]], _ws._mat(Color("7f7c6d"), 0.35), at, n)
	_ws._mesh(Shapes.loft([[0.060, 0.036, 0.008, 0.0050], [0.064, 0.040, 0.010, 0.0035], [0.064, 0.040, 0.010, 0.0]], true, false), steel, at + Vector3(0.006, 0.2362, -0.036), n).rotation.x = -PI * 0.5
	_ws._cylinder(0.0085, 0.086, at + Vector3(0, 0.2790, 0), _ws._mat(Color("a9aca3"), 0.2), n, -1.0, 16)
	_ws._cylinder(0.0120, 0.018, at + Vector3(0, 0.3260, 0), black, n, -1.0, 18)
	var marks := _ws._drawn(SCALE, _draw_scale)
	marks.roughness = 0.5
	marks.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var lean := atan2((TANK[1][1] - TANK[0][1]) * 0.5, TANK[1][3] - TANK[0][3])
	var scale_ := _ws._mesh(Shapes.sheet(Vector2(0.026, 0.050), Rect2(0, 0, 1, 1), _ws._level, 1), marks, at + Vector3(-0.022, 0.2950, _wall(0.2950) + 0.0006), n)
	scale_.rotation.x = lean

	_standing([[0.092, 0.126, 0.018, 0.3560], [0.095, 0.129, 0.019, 0.3575], [0.101, 0.135, 0.022, 0.3575], [0.104, 0.138, 0.024, 0.3555], [0.107, 0.141, 0.025, 0.3385],
		[0.126, 0.160, 0.0275, 0.3380], [0.128, 0.162, 0.0285, 0.3365], [0.128, 0.162, 0.0285, 0.3325]], black, at, n)
	# The arm goes in under the lid. Nine holes in its underside, over the filter.
	var arm := Vector3(0.0, 0.3445, 0)
	_ws._mesh(Shapes.loft([[0.0270, 0.0110, 0.0022, 0.0720], [0.0270, 0.0110, 0.0022, -0.0350]], true, false), steel, arm, n).rotation.y = PI * 0.5
	_ws._mesh(Shapes.loft([[0.0200, 0.0055, 0.0010, 0.0745], [0.0215, 0.0070, 0.0014, 0.0800], [0.0275, 0.0115, 0.0024, 0.0800], [0.0280, 0.0120, 0.0026, 0.0790], [0.0280, 0.0120, 0.0026, 0.0715]], true, false), black, arm, n).rotation.y = PI * 0.5
	for at_: Vector2 in _holes():
		_ws._box(Vector3(0.0022, 0.0004, 0.0022), Vector3(at_.x, 0.3389, at_.y), _ws._mat(Color("101113")), n, 0.0)


static func _holes() -> Array[Vector2]:
	var at: Array[Vector2] = []
	for i in 9:
		at.append(Vector2(POT - 0.016 + i * 0.0040, [-0.006, 0.0, 0.006][i * 2 % 3]))
	return at


## How far forward the front of the tank is at a height.
static func _wall(high: float) -> float:
	return lerpf(TANK[0][1], TANK[1][1], inverse_lerp(TANK[0][3], TANK[1][3], high)) * 0.5


func _build_filter(n: Node3D, sheet: Material) -> void:
	var black := _black()
	var matt := _ws._mat(Color("212325"), 0.6)
	# The bracket that carries it, out from the tower.
	_ws._mesh(Shapes.loft([[0.026, 0.008, 0.002, 0.016, 0.2240], [0.028, 0.010, 0.003, -0.010, 0.2225], [0.030, 0.022, 0.004, -0.024, 0.2150], [0.032, 0.044, 0.004, -0.0345, 0.2025], [0.032, 0.044, 0.004, -0.0390, 0.2025]]),
		black, Vector3.ZERO, n).rotation.y = PI * 0.5
	_ws._mesh(Shapes.turned([[0.0360, 0.2200], [0.0465, 0.2212], [0.0480, 0.2225], [0.0480, 0.2275], [0.0468, 0.2288], [0.0420, 0.2288]], 40), black, Vector3(POT, 0, 0), n)

	var holder := _ws._on(n, Vector3(POT, 0, 0), -0.45)
	_ws._mesh(Shapes.turned([[0.0050, 0.2108], [0.0110, 0.2108], [0.0125, 0.2135], [0.0300, 0.2170], [0.0400, 0.2235], [0.0420, 0.2290], [0.0420, 0.2560]], 40), black, Vector3.ZERO, holder)
	_ws._mesh(Shapes.turned([[0.0420, 0.2560], [0.0440, 0.2590], [0.0660, 0.3180]], 40), matt, Vector3.ZERO, holder)
	_ws._mesh(Shapes.turned([[0.0660, 0.3180], [0.0685, 0.3185], [0.0690, 0.3200], [0.0690, 0.3305], [0.0680, 0.3320], [0.0660, 0.3320], [0.0640, 0.3180], [0.0420, 0.2590]], 40), black, Vector3.ZERO, holder)
	var ear := _ws._on(holder, Vector3.ZERO)
	ear.scale.z = 2.4
	_ws._mesh(Shapes.tube([Vector3(0.0650, 0.3140, 0), Vector3(0.0800, 0.3140, 0), Vector3(0.0870, 0.3100, 0), Vector3(0.0880, 0.2960, 0), Vector3(0.0830, 0.2850, 0), Vector3(0.0660, 0.2750, 0), Vector3(0.0460, 0.2630, 0)], 0.0025, 4, 8), black, Vector3.ZERO, ear)
	# A slide in front that lets the coffee through: all of it, half of it or none.
	_ws._mesh(Shapes.printed(Shapes.around([[0.0423, 0.2290], [0.0423, 0.2560]], PI * 0.5 + 0.34, 0.19, 0.2310, 0.2530), Vector2i(4, 1), _ws._portion(VALVE, SHEET)), sheet, Vector3.ZERO, holder)
	_ws._box(Vector3(0.0170, 0.0070, 0.0040), Vector3(0, 0.2330, 0.0402), _ws._mat(Color("0c0d0e")), holder, 0.0)
	_ws._box(Vector3(0.0180, 0.0180, 0.0050), Vector3(0, 0.2445, 0.0415), black, holder, 0.0008)
	_ws._box(Vector3(0.0180, 0.0020, 0.0090), Vector3(0, 0.2535, 0.0450), black, holder, 0.0006)

	# A brown filter in it, with coffee for a litre.
	_ws._mesh(Shapes.turned([[0.0640, 0.3240], [0.0628, 0.3335], [0.0620, 0.3336], [0.0590, 0.3140], [0.0440, 0.2700]], 32), _ws._mat(Color("9a7448")), Vector3(POT, 0, 0), n)
	var heap := [[0.0500, 0.2830], [0.0440, 0.2790], [0.0250, 0.2770], [0.0, 0.2760]]
	_grounds = _part(n, _ws._mat(Color("4a2f1d")), Vector3(POT, 0, 0))
	_grounds.mesh = _solid(Shapes.turned(heap, 32))
	_soaked = _part(n, _ws._mat(Color("2a1a10"), 0.4), Vector3(POT, 0, 0))
	_soaked.mesh = _solid(Shapes.turned([[0.0560, 0.2850], [0.0470, 0.2810], [0.0250, 0.2770], [0.0, 0.2750]], 32))
	var jets := []
	for at: Vector2 in _holes():
		jets.append(Vector3(at.x - POT, 0, at.y))
	_streams = _part(n, _pane(Color(0.62, 0.70, 0.70, 0.55)), Vector3(POT, 0, 0))
	_streams.mesh = _jets(jets, 0.2800, 0.3390, 0.0008)
	_drip = _part(n, _ws._mat(Color("3a1f10"), 0.25), Vector3(POT, 0, 0))
	_drip.mesh = _jets([Vector3.ZERO], 0.1980, 0.2115, 0.0016)


func _build_jug(jug: Node3D) -> void:
	var black := _black()
	var steel := _steel()
	_coffee = _part(jug, _ws._mat(Color.WHITE, 0.25), Vector3(0, 0.0012, 0))
	var glass := _pane(Color(0.70, 0.80, 0.76, 0.16))
	_ws._mesh(Shapes.turned([[0.0, 0.0002]] + GLASS, 44), glass, Vector3.ZERO, jug)
	# The lip on the left, to pour from.
	_ws._mesh(Shapes.loft([[0.0100, 0.0025, 0.0010, 0.0620, 0.1400], [0.0180, 0.0060, 0.0025, 0.0560, 0.1370], [0.0320, 0.0130, 0.0050, 0.0430, 0.1310]], true, false, true), glass, Vector3.ZERO, jug).rotation.y = -PI * 0.5
	# The light on the near side: a tall window of it, and a thin line where the glass turns away.
	var shine := _pane(Color(0.86, 0.92, 0.88, 0.34))
	var out := GLASS.map(func(q: Array) -> Array: return [q[0] + 0.0006, q[1]])
	for streak: Array in [[2.05, 0.16, 0.0300, 0.0880], [1.84, 0.04, 0.0300, 0.0880], [0.60, 0.05, 0.0220, 0.0920]]:
		_ws._mesh(Shapes.printed(Shapes.around(out, streak[0], streak[1], streak[2], streak[3]), Vector2i(2, 6), Rect2()), shine, Vector3.ZERO, jug)

	# A band of steel holds the handle. The lid has a tube that leads the coffee to the bottom, so that it mixes.
	_ws._mesh(Shapes.turned([[0.0476, 0.1080], [0.0484, 0.1088], [0.0484, 0.1232], [0.0476, 0.1240]], 40), steel, Vector3.ZERO, jug)
	_ws._mesh(Shapes.turned([[0.0440, 0.1260], [0.0455, 0.1370], [0.0500, 0.1375], [0.0505, 0.1390], [0.0505, 0.1415], [0.0490, 0.1430], [0.0460, 0.1435], [0.0455, 0.1490], [0.0425, 0.1490], [0.0415, 0.1450], [0.0160, 0.1420], [0.0110, 0.1390], [0.0, 0.1385]], 40), black, Vector3.ZERO, jug)
	_ws._mesh(Shapes.turned([[0.0, 0.0100], [0.0048, 0.0100], [0.0085, 0.1400]], 18), black, Vector3.ZERO, jug)
	var section := func(along: float, round_: float) -> Vector2:
		var way := Vector2.from_angle(round_ * TAU - PI * 0.5)
		var square := Vector2(signf(way.x) * pow(absf(way.x), 0.45), signf(way.y) * pow(absf(way.y), 0.45))
		return Vector2.ZERO if along == 1.0 else square * Vector2(lerpf(0.0105, 0.0085, along), lerpf(0.0085, 0.0050, along))
	_ws._mesh(Shapes.swept([Vector3(0, 0.1160, 0.0460), Vector3(0, 0.1190, 0.0640), Vector3(0, 0.1205, 0.0790), Vector3(0, 0.1140, 0.0875), Vector3(0, 0.0950, 0.0915), Vector3(0, 0.0680, 0.0965), Vector3(0, 0.0450, 0.1005)], 5, 16, section),
		black, Vector3.ZERO, _ws._on(jug, Vector3.ZERO, PI * 0.5 - 0.35))


## Brushed aluminium. Nothing in the station reflects, so each point gets the brightness of what it would show to
## someone standing in front. `across` is how much darker it gets for each metre to the right.
func _brushed(arrays: Array, at: Vector3, turn: Basis, across: float, n: Node3D) -> void:
	var eye := Vector3(0.0, 0.35, 1.0).normalized()
	var shine := PackedColorArray()
	for i in arrays[Mesh.ARRAY_VERTEX].size():
		var up: Vector3 = (turn * arrays[Mesh.ARRAY_NORMAL][i]).normalized()
		var spot: Vector3 = turn * arrays[Mesh.ARRAY_VERTEX][i]
		var to := up * up.dot(eye) * 2.0 - eye
		var k := to.y - 0.45 * to.x - across * spot.x - 0.5 * spot.y
		shine.append(Color("535657").lerp(Color("7a7d7c"), smoothstep(-0.95, -0.25, k)).lerp(Color("979a98"), smoothstep(-0.15, 0.6, k)))
	arrays[Mesh.ARRAY_COLOR] = shine
	_ws._mesh(arrays, _ws._mat(Color.WHITE, 0.4), at, n).basis = turn


func _black() -> StandardMaterial3D:
	return _ws._mat(Color("1f2123"), 0.3)


func _steel() -> StandardMaterial3D:
	return _ws._mat(Color("8f9394"), 0.2)


## Clear plastic or glass. Only its near side is drawn.
func _pane(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.08
	_ws._share(m)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


## Something that changes while it brews, so it isn't merged with the rest.
func _part(parent: Node3D, m: Material, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.material_override = m
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	part.position = at
	return part


static func _solid(arrays: Array) -> ArrayMesh:
	return Shapes.join([[arrays, Transform3D.IDENTITY, Color.WHITE]])


static func _jets(at: Array, low: float, high: float, r: float) -> ArrayMesh:
	var parts := []
	for p: Vector3 in at:
		parts.append([Shapes.lathe([[r, low], [r, high]], 6), Transform3D(Basis.IDENTITY, p), Color.WHITE])
	return Shapes.join(parts)


## The water in the tank, up to a height.
static func _water_at(high: float) -> Array:
	var ring := func(y: float) -> PackedVector3Array:
		var k := inverse_lerp(TANK[0][3], TANK[1][3], y)
		var pts := PackedVector3Array()
		for p: Vector2 in Shapes.rounded(Vector2(lerpf(TANK[0][0], TANK[1][0], k), lerpf(TANK[0][1], TANK[1][1], k)) - Vector2(0.003, 0.003), 0.021):
			pts.append(Vector3(p.x, y, -p.y))
		return pts
	var rings: Array[PackedVector3Array] = [ring.call(0.2364), ring.call(high)]
	return Shapes.hull(rings, [1])


## The coffee in the jug, up to a height. It is lighter where it meets the glass.
static func _coffee_at(high: float) -> Array:
	const DARK := Color("1d100a")
	var inside: Array[Vector2] = []
	for q: Array in GLASS:
		var p := Vector2(q[0] - 0.0012, q[1])
		if p.y >= high:
			var last := inside[-1] if inside else Vector2(p.x, 0.0)
			inside.append(last.lerp(p, inverse_lerp(last.y, p.y, high)) if p.y > last.y else last)
			break
		inside.append(p)
	var rim := inside[-1]
	var profile := []
	for p in inside:
		profile.append([p.x, p.y])
	var parts := [[Shapes.turned(profile, 40), Transform3D.IDENTITY, DARK],
		[Shapes.turned([[rim.x, rim.y], [rim.x - 0.0022, rim.y - 0.0004]], 40), Transform3D.IDENTITY, Color("6a3a1a")],
		[Shapes.turned([[rim.x - 0.0022, rim.y - 0.0004], [0.0, rim.y - 0.0004]], 40), Transform3D.IDENTITY, DARK]]
	if profile.size() < 2:  # the first drops, on the bottom
		parts = [[Shapes.turned([[0.040, 0.0004], [0.0, 0.0005]], 40), Transform3D.IDENTITY, DARK]]
	return Shapes.join(parts).surface_get_arrays(0)


## Something of a rounded shape that stands up: a loft whose sections go from the top down, with
## their depth for a height, and how high they are for a z.
func _standing(sections: Array, m: Material, at: Vector3, parent: Node3D) -> void:
	_ws._mesh(Shapes.loft(sections, true, false), m, at, parent).rotation.x = -PI * 0.5


# --- what is printed on it. It is equipment, so only the seal is translated. ---

static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var font := c.get_theme_default_font()
	c.draw_string(font, Vector2(20, 109), "ON", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, INK)
	c.draw_string(font, Vector2(712, 109), "CALC", HORIZONTAL_ALIGNMENT_LEFT, -1, 36, INK)
	# Low and high, for the hot plate.
	_pie(c, Vector2(552, 96), 22.0, 0.75)
	_pie(c, Vector2(612, 96), 22.0, 1.0)
	c.draw_string(font, NAME.position + Vector2(0, 62), "NORTRAKT", HORIZONTAL_ALIGNMENT_CENTER, NAME.size.x, 74, INK)

	# The maker's mark: a flat hexagon, open above and below.
	var mid := BADGE.position + Vector2(144, 78)
	for side: float in [-1.0, 1.0]:
		var line := PackedVector2Array()
		for p: Vector2 in [Vector2(16, -62), Vector2(112, -40), Vector2(126, -26), Vector2(126, 26), Vector2(112, 40), Vector2(16, 62)]:
			line.append(mid + p * Vector2(side, 1.0))
		c.draw_polyline(line, INK, 6.0, true)
	for i in 2:
		c.draw_string(font, mid + Vector2(-120, [-4, 38][i]), ["NOR", "TRAKT"][i], HORIZONTAL_ALIGNMENT_CENTER, 240, 44, INK)
	Workshop.scrawl(c, "Brewline", BADGE.position + Vector2(52, 214), 40, INK)

	c.draw_rect(VALVE, Color("1f2123"))
	var white := Color("d4d1c4")
	for i in 3:
		var at := VALVE.position + Vector2(32, 30 + i * 58)
		c.draw_arc(at, 20.0, 0.0, TAU, 32, white, 4.0, true)
		if i == 1:
			_pie(c, at, 20.0, 0.5, white)
		elif i == 2:
			for way: Vector2 in [Vector2(14, 14), Vector2(14, -14)]:
				c.draw_line(at - way, at + way, white, 4.0, true)

	c.draw_rect(SEAL, Color("b39a4e"))
	var middle := SEAL.get_center()
	c.draw_arc(middle, 108.0, 0.0, TAU, 64, INK, 4.0, true)
	c.draw_circle(middle + Vector2(0, -52), 26.0, INK)
	c.draw_circle(middle + Vector2(0, -58), 15.0, Color("b39a4e"))
	ws._centred(c, "APPROVED", middle.y + 22, SEAL.size.x, 40, INK, SEAL.position.x)
	c.draw_line(middle + Vector2(-60, 38), middle + Vector2(60, 38), INK, 3.0)
	for i in 2:
		c.draw_line(middle + Vector2(-44 + i * 14, 54 + i * 16), middle + Vector2(44 - i * 14, 54 + i * 16), INK, 5.0)


## A disc filled by `part`, with a ring round it.
static func _pie(c: Control, at: Vector2, r: float, part: float, ink := INK) -> void:
	c.draw_arc(at, r - 2.0, 0.0, TAU, 32, ink, 4.0, true)
	var slice := PackedVector2Array([at] if part < 1.0 else [])
	for i in 33:
		slice.append(at + Vector2.from_angle(PI * (2.0 * part * i / 33.0)) * (r - 1.0))
	c.draw_colored_polygon(slice, ink)


## Marks on the tank, for a litre and less.
static func _draw_scale(c: Control) -> void:
	for i in 3:
		var y := 80.0 + i * 136.0
		c.draw_rect(Rect2(132, y - 5, 70, 10), INK)
		c.draw_string(c.get_theme_default_font(), Vector2(0, y + 15), ["1/1 L", "3/4 L", "1/2 L"][i], HORIZONTAL_ALIGNMENT_RIGHT, 122, 44, INK)
