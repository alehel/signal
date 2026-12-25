class_name BoxShelves
extends RefCounted
## Three bays of steel shelving, full of boxes of papers. The wall is at z = 0.

const SPINES := ["SCANS", "TAPE LOGS", "LETTERS", "REPORTS", "SKY SURVEY", "ACCOUNTS", "WEATHER", "REPAIRS"]
const SPINE := Vector2(100, 76)  ## The label of a box, in pixels: 12 in a row.
const SHEET := Vector2i(1200, 152)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var paper := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var steel := _ws._mat(Color("7f867f"), 0.5)
	var dice := RandomNumberGenerator.new()
	dice.seed = 1967
	for i in 4:
		for z in [0.02, 0.40]:
			_ws._box(Vector3(0.035, 2.10, 0.035), Vector3((i - 1.5) * 0.99, 1.05, z), steel, n, 0.002)
	var colors := [Color("9b8a66"), Color("8f8465"), Color("6d7a78"), Color("a39776"), Color("7b5f4a")]
	for bay in 3:
		for level in 5:
			var y := 0.10 + level * 0.41
			_ws._box(Vector3(0.96, 0.022, 0.41), Vector3((bay - 1) * 0.99, y, 0.21), steel, n, 0.003)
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
				_ws._box(Vector3(w - 0.004, h, 0.30), middle + Vector3(0, 0, out - 0.15), _ws._mat(c, 0.8), n, 0.003)
				var spine := dice.randi() % 24
				_ws._mesh(Shapes.sheet(Vector2(0.076, 0.058), _ws._portion(Rect2(Vector2(spine % 12, spine / 12) * SPINE, SPINE), SHEET), _ws._level, 1),
					paper, middle + Vector3(0, 0.055, out + 0.0008), n)
				_ws._mesh(Shapes.lathe([[0.013, 0.0], [0.013, 0.002], [0.009, 0.002], [0.009, 0.0004], [0.0, 0.0004]], 14), _ws._mat(Color("3a3a36")), middle + Vector3(0, -0.075, out), n).rotation.x = PI * 0.5
	# What didn't fit went on top.
	for box: Array in [[-1.05, 0.42, 0.22, 0.05], [-0.30, 0.36, 0.26, -0.08], [0.95, 0.44, 0.20, 0.10]]:
		_ws._box(Vector3(box[1], box[2], 0.32), Vector3(box[0], 1.752 + box[2] * 0.5, 0.21), _ws._mat(Color("a08256"), 0.9), n, 0.003).rotation.y = box[3]
	_ws._quad(Vector2(3.14, 0.60), Vector3(0, 0.0042, 0.24), _ws._blob, n).rotation.x = -PI * 0.5


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e0dcc8"))
	var ink := Color("2a2f33")
	for i in 24:
		var at := Vector2(i % 12, i / 12) * SPINE
		c.draw_rect(Rect2(at + Vector2(3, 3), SPINE - Vector2(6, 6)), Color("8c3a30"), false, 2.0)
		ws._centred(c, SPINES[i % SPINES.size()], at.y + 32, SPINE.x, 14, ink, at.x)
		ws._centred(c, str(1971 + (i * 7) % 24), at.y + 60, SPINE.x, 24, ink, at.x)
