class_name Printer
extends RefCounted
## A wide 24-pin printer, fed with fan-folded paper by its tractors. The page with the thread comes out of it.

const PAGE_OUT := 0.37    ## How far the printed page comes out of the printer.
const PAGE_EDGE := 0.014  ## And how far the paper sticks out when there is nothing on it.
const SHEET := Vector2i(372, 684)

var _page: Node3D  ## What has been printed.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var beige := _ws._mat(Workshop.BEIGE, 0.55)
	var lower := _ws._mat(Color("c2b798"), 0.55)
	var trim := _ws._mat(Workshop.BEIGE_DARK, 0.6)
	var line := _ws._mat(Color("4d483b"))
	var black := _ws._mat(Workshop.BLACK, 0.4)
	var smoke := _ws._mat(Color("3b3730"), 0.25)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	for x in [-0.21, 0.21]:
		for z in [-0.13, 0.13]:
			_ws._cylinder(0.014, 0.008, Vector3(x, 0.004, z), _ws._mat(Workshop.BLACK), n, -1.0, 14)
	# The lower case, a seam, and the upper case with its sloping front.
	_ws._mesh(Shapes.loft([[0.500, 0.340, 0.018, 0.047], [0.500, 0.340, 0.018, 0.016], [0.488, 0.328, 0.016, 0.007]]), lower, Vector3.ZERO, n).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.496, 0.336, 0.016, 0.050], [0.496, 0.336, 0.016, 0.046]], false, false), line, Vector3.ZERO, n).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.478, 0.212, 0.012, 0.106, 0.050], [0.486, 0.222, 0.015, 0.103, 0.050], [0.498, 0.334, 0.018, 0.057, 0.002],
		[0.501, 0.341, 0.019, 0.053, 0.0], [0.501, 0.341, 0.019, 0.049, 0.0]]), beige, Vector3.ZERO, n).rotation.x = -PI * 0.5

	# Under the smoked lid is the print head. The platen turns in the opening behind.
	_ws._mesh(Shapes.loft([[0.420, 0.046, 0.010, 0.133, 0.012], [0.428, 0.060, 0.013, 0.130, 0.007], [0.436, 0.088, 0.014, 0.112, -0.002], [0.438, 0.092, 0.014, 0.105, -0.002]]),
		smoke, Vector3.ZERO, n).rotation.x = -PI * 0.5
	_ws._box(Vector3(0.060, 0.003, 0.006), Vector3(0, 0.1125, 0.046), black, n, 0.001)
	_ws._box(Vector3(0.440, 0.001, 0.090), Vector3(0, 0.1065, -0.095), _ws._mat(Color("1d1e1c")), n, 0.0)
	_ws._mesh(Shapes.lathe([[0.0, -0.215], [0.020, -0.215], [0.020, 0.215], [0.0, 0.215]], 24), _ws._mat(Color("2f302f"), 0.6), Vector3(0, 0.110, -0.078), n).rotation.z = PI * 0.5
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.010, 0.030, 0.092), Vector3(side * 0.225, 0.116, -0.094), beige, n, 0.003)
		# Bail arms, and the tractors with their flip-up covers and sprocket pins.
		_ws._rod(Vector3(side * 0.196, 0.108, -0.074), Vector3(side * 0.196, 0.140, -0.050), 0.0022, steel, n)
		_ws._box(Vector3(0.036, 0.020, 0.052), Vector3(side * 0.158, 0.114, -0.122), trim, n, 0.003)
		_ws._box(Vector3(0.032, 0.005, 0.048), Vector3(side * 0.158, 0.1285, -0.122), beige, n, 0.002)
	_ws._rod(Vector3(-0.198, 0.140, -0.050), Vector3(0.198, 0.140, -0.050), 0.0024, steel, n)
	for x in [-0.105, 0.0, 0.105]:
		_ws._mesh(Shapes.lathe([[0.0, -0.009], [0.0055, -0.009], [0.0066, -0.007], [0.0066, 0.007], [0.0055, 0.009], [0.0, 0.009]], 14), black, Vector3(x, 0.140, -0.050), n).rotation.z = PI * 0.5
	# The platen knob, ribbed for the fingers.
	var knob := Node3D.new()
	n.add_child(knob)
	knob.position = Vector3(0.243, 0.098, -0.078)
	knob.rotation.z = -PI * 0.5
	_ws._mesh(Shapes.lathe([[0.010, -0.004], [0.010, 0.006], [0.0185, 0.007], [0.0190, 0.009], [0.0190, 0.026], [0.0170, 0.029], [0.0110, 0.029], [0.0100, 0.027], [0.0, 0.027]], 24), black, Vector3.ZERO, knob)
	for i in 16:
		var rib := _ws._box(Vector3(0.0022, 0.0165, 0.0030), Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0)) * 0.0192 + Vector3(0, 0.0175, 0), black, knob, 0.0)
		rib.rotation.y = -i * TAU / 16.0

	# The sloping front: maker's plate, and the control panel.
	var slope := Node3D.new()
	n.add_child(slope)
	slope.position = Vector3(0, 0.080, 0.1130)
	slope.rotation.x = 0.4115
	_ws._box(Vector3(0.128, 0.003, 0.0205), Vector3(-0.155, 0.0002, 0.022), trim, slope, 0.001)
	_ws._sticker(Vector2(0.124, 0.0175), Vector3(-0.155, 0.0027, 0.022), sheet, Rect2(0, 646, 248, 35), slope, SHEET)
	_ws._mesh(Shapes.loft([[0.186, 0.056, 0.005, 0.0012], [0.190, 0.060, 0.006, -0.001]]), trim, Vector3(0.126, 0, 0), slope).rotation.x = -PI * 0.5
	_ws._sticker(Vector2(0.178, 0.048), Vector3(0.126, 0.0024, 0), sheet, Rect2(4, 540, 356, 96), slope, SHEET)
	for i in 3:
		_ws._led(Vector3(0.064 + i * 0.026, 0.0024, -0.0100), Workshop.GREEN if i < 2 else Workshop.AMBER, 0.0 if i else 3.0, slope)
	for i in 4:
		_ws._box(Vector3(0.024, 0.006, 0.0095), Vector3(0.0635 + i * 0.0415, 0.0035, 0.0055), _ws._mat(Color("a9aaa5") if i else Color("8fa08a"), 0.5), slope, 0.0015)

	# On the right: slots for air, and the power switch by the front.
	for i in 9:
		_ws._box(Vector3(0.0015, 0.020, 0.004), Vector3(0.2502, 0.031, -0.105 + i * 0.010), line, n, 0.0)
	_ws._box(Vector3(0.002, 0.022, 0.030), Vector3(0.2505, 0.031, 0.105), line, n, 0.0005)
	_ws._box(Vector3(0.006, 0.016, 0.012), Vector3(0.2510, 0.031, 0.0985), black, n, 0.001).rotation.y = 0.16
	_ws._box(Vector3(0.006, 0.016, 0.012), Vector3(0.2510, 0.031, 0.1105), black, n, 0.001).rotation.y = -0.16
	# The printer cable leaves at the back and drops behind the cabinet.
	_ws._box(Vector3(0.050, 0.016, 0.024), Vector3(0.150, 0.032, -0.180), _ws._mat(Color("8f8a79"), 0.55), n, 0.002)
	_ws._mesh(Shapes.tube([Vector3(0.150, 0.032, -0.190), Vector3(0.170, 0.020, -0.225), Vector3(0.225, 0.006, -0.262), Vector3(0.265, 0.004, -0.300),
		Vector3(0.270, -0.030, -0.349), Vector3(0.262, -0.20, -0.350)], 0.0042), _ws._mat(Color("8f8a79"), 0.55), Vector3.ZERO, n)
	_build_fanfold(n, sheet)
	# The end of that paper, with the thread on it. It rises out of the slot; see feed().
	_page = Node3D.new()
	n.add_child(_page)
	_ws._moving.append(_page)
	var page := _ws._drawn(Vector2i(Sheet.PAGE), func(c: Control) -> void:
		Sheet.draw_paper(c)
		Sheet.draw_thread(c))
	# The last of it, which is blank, stays inside: there is a shelf above.
	var dims := Vector2(0.36, 0.36 * Sheet.PAGE.y / Sheet.PAGE.x)
	_ws._mesh(Shapes.sheet(dims, Rect2(0, 0, 1, 1), func(_x: float, y: float) -> float: return -0.025 * maxf(y, 0.0) * y), page,
		Vector3(0, 0.110 + PAGE_OUT - dims.y * 0.5, -0.0567), _page)
	feed(0.0)


## The page with the thread, `part` of the way out of the printer. At 0 only the blank edge
## of the paper shows, ready for what comes next.
func feed(part: float) -> void:
	_page.position.y = lerpf(PAGE_EDGE - PAGE_OUT, 0.0, minf(part, 1.0))


## The blank paper: up from the pile behind, over the tractors and down to the platen. What
## has been printed comes out in front of that; see feed().
func _build_fanfold(n: Node3D, sheet: StandardMaterial3D) -> void:
	var sheets := [
		[Vector2(-0.0850, 0.1310), Vector2(-0.1300, 0.1330), Vector2(-0.1950, 0.1550), Vector2(-0.2300, 0.1050)],
		[Vector2(-0.2300, 0.1050), Vector2(-0.2280, 0.070), Vector2(-0.2300, 0.035), Vector2(-0.1950, 0.016)]]
	var from := Rect2(4, 0, 360, 528)
	var v := 0.0
	for s in sheets:
		var path := PackedVector3Array()
		var length := 0.0
		for i in 11:
			var p: Vector2 = (s[0] as Vector2).bezier_interpolate(s[1], s[2], s[3], i / 10.0)
			path.append(Vector3(0, p.y, p.x))
			if i:
				length += path[i].distance_to(path[i - 1])
		var pixels := minf(length / 0.36 * from.size.x, from.size.y - v)
		var cut := Rect2(from.position.x, from.end.y - v - pixels, from.size.x, pixels)
		_ws._mesh(Shapes.ribbon(path, 0.36, _ws._portion(cut, SHEET)), sheet, Vector3.ZERO, n)
		v += pixels
	var paper := _ws._mat(Workshop.PAPER)
	for i in 6:
		_ws._box(Vector3(0.36, 0.0022, 0.130), Vector3([0.0, 0.002, -0.001, 0.001, -0.002, 0.0][i], 0.002 + i * 0.0028, -0.255), paper, n, 0.0)


## Listing paper with nothing on it yet, the control panel and the maker's plate.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.PAPER)
	# Green bars and sprocket holes.
	for i in 22:
		var y := i * 24.0
		c.draw_rect(Rect2(24, y, 320, 12), Color("c3d6bd"))
		for x in [14.0, 354.0]:
			for k in 2:
				c.draw_circle(Vector2(x, y + 6 + k * 12), 3.2, Color("77735f"), true, -1.0, true)
	for x in [24.0, 344.0]:
		c.draw_line(Vector2(x, 0), Vector2(x, 528), Color("b3af9b"), 1.0)

	c.draw_rect(Rect2(0, 536, 364, 104), Color("3a3b3a"))
	for i in 3:
		c.draw_string(font, Vector2(30 + i * 52, 552), ["POWER", "READY", "PAPER"][i], HORIZONTAL_ALIGNMENT_CENTER, 56, 13, Workshop.PAPER)
	c.draw_string(font, Vector2(198, 566), "24 PIN", HORIZONTAL_ALIGNMENT_CENTER, 150, 18, Color("b8c4a8"))
	for i in 4:
		c.draw_string(font, Vector2(12 + i * 83, 624), ["ON LINE", "LINE", "PAGE", "FONT"][i], HORIZONTAL_ALIGNMENT_CENTER, 90, 15, Workshop.PAPER)

	c.draw_rect(Rect2(0, 644, 252, 40), Color("3a3b3a"))
	c.draw_rect(Rect2(5, 651, 25, 25), Color("4d5a78"))
	ws._write(c, "H", Vector2(10, 671), 21, Color("e4e2d4"))
	ws._write(c, "HELION", Vector2(38, 672), 23, Color("e4e2d4"))
	ws._write(c, "Tracer 24", Vector2(142, 672), 21, Color("b8c4a8"))
