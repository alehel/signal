class_name Floppies
extends RefCounted
## Floppy disks: a copy of Doom, with three in a pile and one leaning on it with its back up, which
## shows the hub.

const SHEET := Vector2i(242, 490)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	const HIGH := 0.0037  # from one to the next
	const LEAN := 0.098
	var pile := Vector3(0, 0.0004, 0)
	for i in 3:
		var at := pile + Vector3([0.007, -0.008, 0.0][i], i * HIGH, [-0.007, 0.003, 0.0][i])
		var turn := Basis(Vector3.UP, [0.42, -0.26, 0.12][i])
		_floppy(Transform3D(turn, at), sheet, 2 - i, n)
		# Where it lies close to what is under it.
		_ws._mesh(Shapes.halo(Vector2(0.088, 0.092), 0.007, 0.95), _ws._blob, Vector3.ZERO, n).transform = Transform3D(turn * Basis(Vector3.RIGHT, -PI * 0.5), at + Vector3(0, 0.0008 if i == 0 else 0.0001, 0))
	var way := Basis(Vector3.UP, -0.42)
	var beside := pile + Vector3(0.105, 0.0, 0.010)
	_floppy(Transform3D(Basis(Vector3.BACK, -LEAN) * way, beside + Vector3(0, 0.0605 * sin(LEAN), 0)), sheet, -1, n)
	_ws._mesh(Shapes.halo(Vector2(0.078, 0.082), 0.016, 0.9), _ws._blob, Vector3.ZERO, n).transform = Transform3D(way * Basis(Vector3.RIGHT, -PI * 0.5), beside + Vector3(0, 0.0008, 0))


## Where the label of a floppy disk is on the sheet.
static func _label(n: int) -> Rect2:
	return Rect2(4, 4 + n * 162, 234, 158)


## One 3.5-inch disk, 90 by 94 mm, with its shutter away from you, and label `n`. If that is -1, its back is up.
func _floppy(at: Transform3D, sheet: StandardMaterial3D, n: int, parent: Node3D) -> void:
	const FACE := 0.0035    # how high the face is,
	const FLOOR := 0.0028   # and the bottom of what is sunk into it
	var over := n < 0
	var f := Node3D.new()
	parent.add_child(f)
	f.transform = at
	var red := Color("8f3a32")
	var shell := _ws._mat(red, 0.38)
	var dark := _ws._mat(red.darkened(0.45), 0.5)
	var steel := _ws._mat(Color("a4a6a6"), 0.45)
	# Two halves, with a seam between them.
	_ws._mesh(Shapes.loft([[0.0886, 0.0926, 0.0022, FACE], [0.0897, 0.0937, 0.0026, 0.0031], [0.0900, 0.0940, 0.0027, 0.0026], [0.0900, 0.0940, 0.0027, 0.0020], [0.0892, 0.0932, 0.0024, 0.0019]], false, false),
		shell, Vector3.ZERO, f).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.0890, 0.0930, 0.0024, 0.0020], [0.0890, 0.0930, 0.0024, 0.0014]], false, false), dark, Vector3.ZERO, f).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.0892, 0.0932, 0.0024, 0.0015], [0.0900, 0.0940, 0.0027, 0.0014], [0.0900, 0.0940, 0.0027, 0.0008], [0.0886, 0.0926, 0.0022, 0.0]], false, true),
		shell, Vector3.ZERO, f).rotation.x = -PI * 0.5
	# The track that the shutter slides in, and the place for the label.
	var track := Rect2(-0.027, -0.0463, 0.062, 0.0298)
	if over:
		track.position.x = -track.end.x
	var sunk: Array[Rect2] = [track]
	if not over:
		sunk.append(Rect2(-0.0360, -0.0040, 0.0720, 0.0490))
	_ws._mesh(Shapes.sunken(Vector2(0.0888, 0.0928), 0.0023, sunk, FACE, FLOOR), shell, Vector3.ZERO, f)
	_ws._box(Vector3(track.size.x - 0.001, 0.0004, track.size.y - 0.001), Vector3(track.get_center().x, FLOOR, track.get_center().y), dark, f, 0.0)
	# The shutter is folded round the edge. Its window lines up with the disk.
	var middle := -0.002 if over else 0.002
	_ws._box(Vector3(0.049, 0.0043, 0.0300), Vector3(middle, 0.00175, -0.0324), steel, f, 0.0006)
	_ws._box(Vector3(0.0105, 0.0004, 0.0215), Vector3(middle + 0.010, 0.0038, -0.0315), _ws._mat(Workshop.BLACK), f, 0.0)
	_ws._box(Vector3(0.0004, 0.0003, 0.0290), Vector3(middle - 0.0165, 0.0039, -0.0324), _ws._mat(Color("5e6161"), 0.4), f, 0.0)
	# The hole for write protection has its tab shut; the one opposite says it is high density.
	for x in [-0.0403, 0.0403]:
		_ws._box(Vector3(0.0042, 0.0004, 0.0046), Vector3(x, FACE - 0.0001, 0.0405), _ws._mat(Workshop.BLACK), f, 0.0)
	_ws._box(Vector3(0.0034, 0.0004, 0.0024), Vector3(-0.0403, FACE, 0.0412), dark, f, 0.0)
	if over:
		# The steel hub, with the hole and slot that the drive grips.
		_ws._mesh(Shapes.turned([[0.0156, 0.0], [0.0148, 0.0005], [0.0136, 0.0005], [0.0134, 0.0001]], 28), dark, Vector3(0, FACE - 0.0001, 0.0040), f)
		_ws._mesh(Shapes.turned([[0.0126, 0.0], [0.0120, 0.0007], [0.0, 0.0007]], 28), steel, Vector3(0, FACE - 0.0001, 0.0040), f)
		_ws._box(Vector3(0.0040, 0.0004, 0.0040), Vector3(0, FACE + 0.0005, 0.0040), _ws._mat(Workshop.BLACK), f, 0.0)
		_ws._box(Vector3(0.0060, 0.0004, 0.0026), Vector3(0.0055, FACE + 0.0005, 0.0085), _ws._mat(Workshop.BLACK), f, 0.0).rotation.y = -0.6
	else:
		_ws._box(Vector3(0.0712, 0.0002, 0.0482), Vector3(0, FLOOR, 0.0205), dark, f, 0.0)
		_ws._sticker(Vector2(0.0694, 0.0466), Vector3(0, FLOOR + 0.0003, 0.0205), sheet, _label(n), f, SHEET)


## Somebody has copied a game. The full Doom 1.2, of February 1994, came on four. The last one lies with its
## back up.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.DESK_PAPER)
	for n in 3:
		var r := _label(n)
		c.draw_rect(r, Color("c4c0ae"))
		c.draw_rect(Rect2(r.position, Vector2(r.size.x, 26)), Color("8f3a32"))
		ws._write(c, "HELION  2HD", r.position + Vector2(10, 20), 17, Color("d8d3c0"))
		for i in 4:
			c.draw_line(r.position + Vector2(10, 62 + i * 28), r.position + Vector2(224, 62 + i * 28), Color("85949c"), 1.5)
		Workshop.scrawl(c, "DOOM", r.position + Vector2(18, 100), 52.0, Color("8a1f18"))
		Workshop.scrawl(c, "1.2", r.position + Vector2(24, 148), 32.0, Color("8a1f18"))
		Workshop.scrawl(c, "%d/4" % (n + 1), r.position + Vector2(158, 146), 28.0, Workshop.PEN)
