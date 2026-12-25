class_name WallClock
extends RefCounted
## The clock on the wall. Only the second hand moves.

const SHEET := Vector2i(340, 340)

var _seconds: Node3D
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	_ws._mesh(Shapes.halo(Vector2(0.17, 0.17), 0.075, 0.6), _ws._blob, Vector3(-0.006, -0.018, 0.0012), n)
	var rim := _ws._mat(Color("2b2d2f"), 0.4)
	_ws._mesh(Shapes.lathe([[0.139, 0.0], [0.147, 0.003], [0.1505, 0.010], [0.1510, 0.018], [0.1495, 0.026], [0.1455, 0.0325], [0.1405, 0.0360],
		[0.1365, 0.0365], [0.1335, 0.0345], [0.1322, 0.0300], [0.1320, 0.0150]], 56), rim, Vector3.ZERO, n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.lathe([[0.1320, 0.0180], [0.1308, 0.0192], [0.1290, 0.0170]], 56), _ws._mat(Color("8f938c"), 0.3), Vector3.ZERO, n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.disc(0.1315, Rect2(0, 0, 1, 1), 56), sheet, Vector3(0, 0, 0.0165), n)
	# Seven minutes past ten in the evening. The signal is up at that hour in October; see Console.POSTS.
	var ink := _ws._mat(Color("202224"), 0.4)
	_clock_hand([[0.0052, 0.072], [0.0100, 0.062], [0.0088, 0.0], [0.0100, -0.022]], 7.0 / 60.0 + 10.0, 12.0, 0.0205, ink, n)
	_clock_hand([[0.0030, 0.108], [0.0066, 0.098], [0.0060, 0.0], [0.0076, -0.026]], 7.0, 60.0, 0.0235, ink, n)
	_ws._mesh(Shapes.lathe([[0.0085, 0.0165], [0.0085, 0.0250], [0.0, 0.0250]], 20), ink, Vector3.ZERO, n).rotation.x = PI * 0.5
	_seconds = Node3D.new()
	n.add_child(_seconds)
	_ws._moving.append(_seconds)
	var red := _ws._mat(Color("a92f25"), 0.4)
	_clock_hand([[0.0012, 0.114], [0.0018, 0.0], [0.0024, -0.012], [0.0056, -0.018], [0.0056, -0.036]], 0.0, 60.0, 0.0270, red, _seconds)
	_ws._mesh(Shapes.lathe([[0.0056, 0.0255], [0.0056, 0.0285], [0.0044, 0.0295], [0.0, 0.0298]], 20), red, Vector3.ZERO, _seconds).rotation.x = PI * 0.5


## `t` is in seconds. The hand goes one step at a time.
func tick(t: float) -> void:
	_seconds.rotation.z = -floorf(t) * TAU / 60.0


## A flat hand from a list of [width, distance from the centre], tip first, pointing
## at `value` on a dial that has `of` steps.
func _clock_hand(shape: Array, value: float, of: float, z: float, m: Material, parent: Node3D) -> void:
	var a := value / of * TAU
	var along := Vector3(sin(a), cos(a), 0)
	var hand := _ws._mesh(Shapes.loft(shape.map(func(s): return [s[0], 0.0012, 0.0004, s[1]])), m, Vector3(0, 0, z), parent)
	hand.basis = Basis(Vector3.BACK.cross(along), Vector3.BACK, along)


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var d := c.size
	c.draw_rect(Rect2(Vector2.ZERO, d), Workshop.SIGN_WHITE)
	var o := d * 0.5
	var ink := Color("2a2c2e")
	c.draw_circle(o, 170, Color("dfdccd"))
	c.draw_arc(o, 163, 0, TAU, 90, Color("c3c0b0"), 8.0, true)  # the shade under the rim
	for i in 60:
		var dir := Vector2.from_angle(i * TAU / 60.0)
		c.draw_line(o + dir * (137 if i % 5 == 0 else 146), o + dir * 154, ink, 6.0 if i % 5 == 0 else 2.2, true)
	var font := c.get_theme_default_font()
	for h in range(1, 13):
		var at := o + Vector2.from_angle(h * TAU / 12.0 - PI * 0.5) * 113
		var w := font.get_string_size(str(h), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		ws._write(c, str(h), at + Vector2(-w * 0.5, 14), 40, ink)
	ws._centred(c, "CORVAL", o.y + 56, d.x, 15, ink)
	ws._centred(c, "QUARTZ", o.y + 73, d.x, 12, Color(ink, 0.8))
	# A reflection in the glass.
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(-118, 62), o + Vector2(-130, 26), o + Vector2(26, -130), o + Vector2(62, -118)]), Color(1, 1, 1, 0.10))
