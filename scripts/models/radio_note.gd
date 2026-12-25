class_name RadioNote
extends RefCounted
## Where the stations are on FM, on a sheet from a squared pad that has been folded once.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const SIZE := Vector2(0.084, 0.108)
	_ws._quad(SIZE + Vector2(0.014, 0.014), Vector3(0, 0.0004, 0), _ws._blob, n).rotation.x = -PI * 0.5
	# It rises a little to the fold across the middle, and at the corner furthest away.
	var lift := func(x: float, y: float) -> float:
		return 0.0009 + 0.0022 * exp(-absf(y - 0.04) * 5.0) + 0.0045 * pow(maxf(0.0, (x + y) * 0.5 - 0.35) / 0.65, 2.0)
	_ws._mesh(Shapes.sheet(SIZE, Rect2(0, 0, 1, 1), lift, 14), _ws._drawn(Vector2i(504, 648), _draw_sheet), Vector3.ZERO, n).rotation.x = -PI * 0.5


## What NRK and P4 sent on in Tromsø, some ten kilometres away. P2 is from
## NRK's own list of February 1995. The others are from lists of 2001 to 2003, the oldest that were
## found, by NRK, P4 and Norkring, who ran the transmitters. That of P3 opens the gate (Grounds.CODE). Names and numbers, so nothing to translate.
static func _draw_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("d6cfb8"))
	for i in range(1, 28):  # squares of 4 mm
		c.draw_line(Vector2(i * 24, 0), Vector2(i * 24, 648), Color(0.36, 0.46, 0.56, 0.26), 1.5)
		c.draw_line(Vector2(0, i * 24), Vector2(504, i * 24), Color(0.36, 0.46, 0.56, 0.26), 1.5)
	c.draw_rect(Rect2(0, 306, 504, 5), Color(0.25, 0.20, 0.12, 0.20))
	c.draw_rect(Rect2(0, 311, 504, 4), Color(1.0, 0.97, 0.88, 0.35))
	# [name, where it begins, the number, where that begins], each line as straight as it happened to be
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for line: Array in [["NRK P1", Vector2(50, 122), "91,2", 322], ["NRK P2", Vector2(43, 244), "87,6", 331], ["NRK P3", Vector2(54, 392), "102,6", 312], ["P4", Vector2(47, 518), "104,0", 317]]:
		var slope := rng.randf_range(0.0, 0.012)
		Workshop.scrawl(c, line[0], line[1], 48.0, Color("2a3a70"), 999, slope)
		Workshop.scrawl(c, line[2], Vector2(line[3], line[1].y - slope * (line[3] - line[1].x) + rng.randf_range(-2, 2)), 48.0, Color("2a3a70"), 999, slope)
