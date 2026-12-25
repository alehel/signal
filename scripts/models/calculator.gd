class_name Calculator
extends RefCounted
## A calculator with solar cells. It stands on two feet at the back.

const SHEET := Vector2i(444, 204)  ## The keys, and beside them the display, the name and the solar cells.
const KEY_STONE := Color("a3a298")
const KEY_SLATE := Color("6d7278")
const KEY_RUST := Color("a5583a")

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var body := Node3D.new()
	n.add_child(body)
	body.rotation.x = 0.035  # It stands on two feet at the back.
	body.position.y = 0.0032
	var black := _ws._mat(Workshop.BLACK, 0.4)
	_ws._mesh(Shapes.loft([[0.0740, 0.1340, 0.0055, 0.0112], [0.0775, 0.1375, 0.0065, 0.0100], [0.0785, 0.1385, 0.0070, 0.0060], [0.0785, 0.1385, 0.0070, 0.0054]], true, false),
		_ws._mat(Color("3a3f46"), 0.5), Vector3.ZERO, body).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.0778, 0.1378, 0.0070, 0.0054], [0.0760, 0.1360, 0.0070, 0.0004]], false, false), _ws._mat(Color("23262a"), 0.5), Vector3.ZERO, body).rotation.x = -PI * 0.5
	for x in [-0.028, 0.028]:
		_ws._cylinder(0.004, 0.004, Vector3(x, 0.0018, -0.056), black, n, -1.0, 10)
	var y := 0.0112
	# A brushed plate with the maker's name, the solar cells, and the display under a lens.
	_ws._box(Vector3(0.0685, 0.0006, 0.0425), Vector3(0, y, -0.0425), black, body, 0.0)
	_ws._sticker(Vector2(0.0665, 0.0095), Vector3(0, y + 0.0008, -0.0575), sheet, Rect2(202, 94, 240, 34), body, SHEET)
	_ws._box(Vector3(0.0660, 0.0016, 0.0240), Vector3(0, y + 0.0004, -0.0375), _ws._mat(Color("16181a"), 0.25), body, 0.0)
	_ws._sticker(Vector2(0.0600, 0.0175), Vector3(0, y + 0.0016, -0.0372), sheet, Rect2(202, 2, 240, 70), body, SHEET)
	for i in 20:
		var column := i % 4
		var row := i / 4
		var at := Vector3(-0.0246 + column * 0.0164, y + 0.0012, -0.0125 + row * 0.0162)
		_ws._box(Vector3(0.0136, 0.0010, 0.0118), at - Vector3(0, 0.0010, 0), black, body, 0.0)
		var key := KEY_RUST if i == 0 else (KEY_SLATE if column == 3 else KEY_STONE)
		_ws._box(Vector3(0.0126, 0.0040, 0.0108), at, _ws._mat(key, 0.5), body, 0.0011)
		_ws._sticker(Vector2(0.0102, 0.0084), at + Vector3(0, 0.0022, 0), sheet, Rect2(4 + column * 48, 4 + row * 40, 44, 36), body, SHEET)
	_ws._quad(Vector2(0.14, 0.2), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.DESK_PAPER)
	for i in 20:
		var column := i % 4
		var r := Rect2(2 + column * 48, 2 + i / 4 * 40, 48, 40)
		c.draw_rect(r, KEY_RUST if i == 0 else (KEY_SLATE if column == 3 else KEY_STONE))
		var sign: String = ["C", "√", "%", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "0", ".", "±", "="][i]
		c.draw_string(font, r.position + Vector2(0, 31), sign, HORIZONTAL_ALIGNMENT_CENTER, 48, 31, Color("e2dfd2") if i == 0 or column == 3 else Color("2a2c30"))
	c.draw_rect(Rect2(200, 0, 244, 76), Color("87937a"))
	_draw_digits(c, "1420.4057", Vector2(220, 14), Vector2(17, 23), Color("20281d"))
	c.draw_rect(Rect2(200, 92, 244, 38), Workshop.BLACK)
	ws._write(c, "NUMERA", Vector2(206, 118), 21, Color("cfccbe"))
	c.draw_rect(Rect2(322, 97, 116, 28), Color("3a2a26"))
	for i in 3:
		c.draw_line(Vector2(351 + i * 29, 97), Vector2(351 + i * 29, 125), Color("6e5a4e"), 2.0)


## Digits made of seven bars, as on a liquid crystal display.
static func _draw_digits(c: Control, s: String, at: Vector2, size: Vector2, ink: Color) -> void:
	var bars := [[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 1, 2], [0, 2, 1, 2], [0, 1, 0, 2], [0, 0, 0, 1], [0, 1, 1, 1]]
	var lit := ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcfgd"]
	for ch in s:
		if ch == ".":
			c.draw_circle(at + Vector2(-4, size.y * 2.0), 2.6, ink, true, -1.0, true)
			continue
		for i in 7:
			if "abcdefg"[i] in lit[int(ch)]:
				var a := Vector2(bars[i][0], bars[i][1]) * size
				var b := Vector2(bars[i][2], bars[i][3]) * size
				var trim := (b - a).normalized() * 1.8
				c.draw_line(at + a + trim, at + b - trim, ink, 3.8)
		at.x += size.x + 9
