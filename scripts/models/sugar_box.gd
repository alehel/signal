class_name SugarBox
extends RefCounted
## Lumps of sugar in a flat box, with the lid folded back and a few already gone.

const SHEET := Vector2i(424, 168)
const PRINT := Rect2(4, 4, 416, 160)  ## What is printed, 4 pixels to a millimetre or so.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	sheet.roughness = 0.5
	const W := 0.104
	const H := 0.040
	const D := 0.068
	var card := _ws._mat(Color("33567c"), 0.6)
	var inside := _ws._mat(Color("9c9684"))
	var lump := _ws._mat(Color("d6d3c6"), 0.6)
	_ws._box(Vector3(W - 0.002, 0.002, D - 0.002), Vector3(0, 0.0012, 0), inside, n, 0.0)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(W, H, 0.0014), Vector3(0, H * 0.5, side * (D * 0.5 - 0.0007)), card, n, 0.0)
		_ws._box(Vector3(W - 0.0030, H - 0.0006, 0.0008), Vector3(0, H * 0.5, side * (D * 0.5 - 0.0020)), inside, n, 0.0)
		_ws._box(Vector3(0.0014, H, D), Vector3(side * (W * 0.5 - 0.0007), H * 0.5, 0), card, n, 0.0)
	_ws._facing(Vector2(W - 0.0004, H - 0.0004), Vector3(0, H * 0.5, D * 0.5 + 0.0006), sheet, PRINT, SHEET, n)
	_ws._box(Vector3(W - 0.001, 0.0012, 0.046), Vector3(0, H + 0.0215, -D * 0.5 - 0.0070), _ws._mat(Color("8a6f4b")), n, 0.0).rotation.x = 1.30
	for i in 5:
		for j in 3:
			var gone: bool = [i, j] in [[3, 2], [4, 2], [4, 1]]
			_ws._box(Vector3(0.0180, 0.0115, 0.0195), Vector3(-0.0395 + i * 0.0196, 0.0200 if gone else 0.0318, -0.0212 + j * 0.0212), lump, n, 0.0014).rotation.y = 0.05 * sin(i * 5.0 + j * 3.0)
	_ws._quad(Vector2(0.16, 0.12), Vector3(0, 0.0010, 0), _ws._blob, n).rotation.x = -PI * 0.5


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var d := PRINT.size
	c.draw_set_transform(PRINT.position)
	var blue := Color("33567c")
	var white := Color("d6d3c6")
	c.draw_rect(Rect2(Vector2.ZERO, d), blue)
	c.draw_rect(Rect2(10, 10, d.x - 20, d.y - 20), white, false, 5.0)
	ws._centred(c, "SUGAR", 84, d.x, 62, white)
	ws._centred(c, "IN LUMPS  500 g", 126, d.x, 28, white)
