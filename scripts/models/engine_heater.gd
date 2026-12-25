class_name EngineHeater
extends RefCounted
## The timer for the heater in the engine, which goes on two hours before you drive off, and its cable. The
## supply comes down from the ceiling. The wall is at z = 0.

const HIGH := 1.42  ## The middle of the timer, over the floor.
const DARK := Color("1f2221")
const SHEET := Vector2i(512, 256)
const DIAL := Rect2(0, 0, 256, 256)
const LABEL := Rect2(256, 0, 256, 84)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var ivory := _ws._mat(Color("b9b6a4"), 0.5)
	var dark := _ws._mat(DARK, 0.5)
	var b := Node3D.new()
	n.add_child(b)
	b.position.y = HIGH
	_ws._mesh(Shapes.halo(Vector2(0.12, 0.25), 0.03, 0.7), _ws._blob, Vector3(0.0, -0.010, 0.0012), b)
	# The back, a seam, and the cover.
	_ws._mesh(Shapes.loft([[0.146, 0.266, 0.010, 0.026], [0.146, 0.266, 0.010, 0.0]]), ivory, Vector3.ZERO, b)
	_ws._mesh(Shapes.loft([[0.140, 0.260, 0.008, 0.030], [0.140, 0.260, 0.008, 0.024]]), dark, Vector3.ZERO, b)
	_ws._mesh(Shapes.loft([[0.132, 0.252, 0.010, 0.068], [0.142, 0.262, 0.014, 0.063], [0.146, 0.266, 0.012, 0.050], [0.146, 0.266, 0.012, 0.029]]), ivory, Vector3.ZERO, b)
	# The dial goes round once a day, past a mark at the top, in a collar with teeth to push in.
	var dial := Vector3(0, 0.058, 0.068)
	_ws._turned([[0.054, 0.0], [0.054, 0.003], [0.051, 0.005], [0.049, 0.005], [0.049, 0.001]], dial, dark, b, 28)
	for i in 24:
		var a := i * TAU / 24.0
		var is_on := i in [4, 5, 6]
		_ws._box(Vector3(0.008, 0.007, 0.007), dial + Vector3(sin(a), cos(a), 0) * (0.0435 if is_on else 0.0455) + Vector3(0, 0, 0.004), _ws._mat(Color("8c2f2a"), 0.5) if is_on else _ws._mat(Color("8a8877"), 0.5), b, 0.0).rotation.z = -a
	_ws._mesh(Shapes.disc(0.0405, _ws._portion(DIAL, SHEET), 32), prints, dial + Vector3(0, 0, 0.0062), b)
	_ws._turned([[0.012, 0.006], [0.011, 0.013], [0.009, 0.015], [0.0, 0.015]], dial, ivory, b, 16)
	_ws._box(Vector3(0.005, 0.009, 0.002), dial + Vector3(0, 0.0605, 0.0008), _ws._mat(Color("8c2f2a"), 0.5), b, 0.0)
	_ws._mesh(Shapes.sheet(Vector2(0.108, 0.0354), _ws._portion(LABEL, SHEET), _ws._level, 1), prints, Vector3(0, -0.026, 0.0692), b)
	# The outlet, under a lid that is held up by the plug in it.
	var outlet := Vector3(0, -0.084, 0.068)
	_ws._turned([[0.031, 0.0], [0.031, 0.004], [0.029, 0.006], [0.025, 0.006], [0.0245, 0.001], [0.0, 0.001]], outlet, dark, b, 18)
	_ws._turned([[0.0, 0.0], [0.0215, 0.001], [0.0215, 0.016], [0.017, 0.024], [0.011, 0.036], [0.0095, 0.040], [0.0, 0.040]], outlet, dark, b, 14)
	for y in [0.118, -0.121]:
		_ws._bolt(Vector3(0.056, y, 0.0665), 0.0045, b)
		_ws._bolt(Vector3(-0.056, y, 0.0665), 0.0045, b)
	# Its supply comes down from the ceiling in a pipe.
	var up := Quarters.HEIGHT - HIGH
	_ws._barrel(Vector3(0, 0.150, 0.014), Vector3(0, up, 0.014), 0.009, ivory, b, 10)
	_ws._barrel(Vector3(0, 0.130, 0.014), Vector3(0, 0.156, 0.014), 0.0135, dark, b, 10)
	for y: float in [0.36, 0.72, up - 0.06]:
		_ws._box(Vector3(0.032, 0.016, 0.025), Vector3(0, y, 0.0125), ivory, b, 0.003)
	# The cable hangs in a coil on a hook under it.
	var orange := _ws._mat(Color("9c5226"), 0.5)
	var hook := Vector3(0.0, -0.235, 0.0)
	_ws._box(Vector3(0.030, 0.060, 0.004), hook + Vector3(0, 0, 0.002), dark, b, 0.0015)
	_ws._mesh(Shapes.tube([hook + Vector3(0, -0.010, 0.002), hook + Vector3(0, -0.014, 0.040), hook + Vector3(0, -0.006, 0.070), hook + Vector3(0, 0.020, 0.076)], 0.006, 3, 6), dark, Vector3.ZERO, b)
	_coil(hook + Vector3(0, -0.006, 0.036), Vector2(0.105, 0.36), 5, 0.0052, 0.042, orange, b)
	_ws._mesh(Shapes.tube([outlet + Vector3(0, 0, 0.038), outlet + Vector3(0.002, -0.006, 0.056), outlet + Vector3(0.034, -0.050, 0.060), outlet + Vector3(0.088, -0.150, 0.010), outlet + Vector3(0.104, -0.270, -0.030), outlet + Vector3(0.095, -0.400, -0.034), outlet + Vector3(0.050, -0.485, -0.034)],
		0.0052, 4, 6), orange, Vector3.ZERO, b)
	var plug := hook + Vector3(-0.060, -0.430, 0.040)
	_ws._mesh(Shapes.tube([hook + Vector3(-0.030, -0.030, 0.026), hook + Vector3(-0.100, -0.180, 0.036), hook + Vector3(-0.090, -0.300, 0.050), plug + Vector3(0.002, 0.050, 0.004), plug], 0.0052, 4, 6), orange, Vector3.ZERO, b)
	_ws._mesh(Shapes.turned([[0.0, -0.062], [0.013, -0.062], [0.014, -0.058], [0.014, -0.030], [0.017, -0.028], [0.017, -0.020], [0.012, -0.014], [0.008, 0.010], [0.0, 0.011]], 16), dark, plug, b).rotation.z = 0.05


## Turns of cable that hang from a point: `size` is how far they reach to the side and down.
func _coil(at: Vector3, size: Vector2, turns: int, thick: float, deep: float, m: Material, parent: Node3D) -> void:
	const STEPS := 17
	var path := []
	for i in turns * STEPS + 1:
		var a := i * TAU / STEPS
		var k := float(i) / (turns * STEPS)
		# No two turns are as long. They hang from the same place, and spread on the way down.
		var long := size.y * (1.0 - 0.10 * (0.5 + 0.5 * sin(k * turns * 2.4)))
		var down := 0.5 - 0.5 * cos(a)
		path.append(at + Vector3(sin(a) * size.x * pow(down, 0.25) * (1.0 - 0.12 * sin(k * turns * 3.1)) if down > 0.0 else 0.0, -down * long + thick,
			(k - 0.5) * deep + 0.004 * sin(k * turns * 5.0)))
	_ws._mesh(Shapes.tube(path, thick, 1, 6), m, Vector3.ZERO, parent)


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, SHEET), Color("cfccbc"))
	# The dial: a day, with the night dark.
	var mid := DIAL.get_center()
	c.draw_arc(mid, 84, PI * 0.5, PI * 1.5, 40, Color("a9a898"), 72.0)
	var font := c.get_theme_default_font()
	for i in 24:
		var out := Vector2.UP.rotated(i * TAU / 24.0)
		c.draw_line(mid + out * 122, mid + out * (100 if i % 3 == 0 else 110), ink, 4.0, true)
		if i % 3 == 0:
			c.draw_string(font, mid + out * 78 + Vector2(-20, 10), str(i), HORIZONTAL_ALIGNMENT_CENTER, 40, 28, ink)
	var o := LABEL.position
	c.draw_rect(LABEL, Color("35566b"))
	ws._centred(c, "ENGINE HEATER", o.y + 38, LABEL.size.x, 25, Color("dcd8c8"), o.x)
	ws._centred(c, "230 V  10 A", o.y + 66, LABEL.size.x, 20, Color("dcd8c8"), o.x)
