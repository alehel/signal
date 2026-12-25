class_name HardHat
extends RefCounted
## A hard hat, for going up to the dishes. The front is at +Z.

const SHEET := Vector2i(128, 68)
const BADGE := Rect2(4, 4, 120, 60)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var prints := _ws._drawn(SHEET, _draw_sheet)
	var shell := _ws._mat(Color("b08a30"), 0.5)
	# A ridge along the middle, and a lower one on each side.
	var dome := func(q: Vector2) -> Vector3:
		var a := q.x * TAU
		var up := q.y * PI * 0.5
		var out := Vector3(sin(a) * sin(up) * 0.104, cos(up) * 0.128, cos(a) * sin(up) * 0.126)
		var bump := 0.0065 * (smoothstep(0.017, 0.011, absf(out.x)) + 0.6 * smoothstep(0.008, 0.003, absf(absf(out.x) - 0.040)))
		return out * (1.0 + bump * smoothstep(1.0, 0.72, q.y) / 0.128) + Vector3(0, 0.012, 0)
	_ws._mesh(Shapes.printed(dome, Vector2i(72, 12), Rect2()), shell, Vector3.ZERO, n)
	# The brim: from under the shell out over the edge, longest in front.
	var brim := func(q: Vector2) -> Vector3:
		var a := q.x * TAU
		var ring: Array = [[0.0, 0.014], [0.25, 0.0115], [0.85, 0.0075], [1.0, 0.0060], [1.0, 0.0030], [0.9, 0.0015]][roundi(q.y * 5)]
		var peak := pow(maxf(0.0, cos(a)), 2.0)
		var reach: float = ring[0] * lerpf(0.011, 0.040, peak)
		return Vector3(sin(a) * (0.1035 + reach), ring[1] - 0.004 * peak * ring[0] + 0.002, cos(a) * (0.1255 + reach))
	_ws._mesh(Shapes.printed(brim, Vector2i(48, 5), Rect2()), shell, Vector3.ZERO, n)
	var badge := func(q: Vector2) -> Vector3:
		var x := (q.x - 0.5) * 0.050
		var y := 0.066 - (q.y - 0.5) * 0.025
		return Vector3(x, y, 0.1345 * sqrt(1.0 - pow(x / 0.110, 2.0) - pow((y - 0.012) / 0.134, 2.0)))
	_ws._mesh(Shapes.printed(badge, Vector2i(6, 3), _ws._portion(BADGE, SHEET)), prints, Vector3.ZERO, n)


static func _draw_sheet(c: Control) -> void:
	var card := Color("d3cfb8")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("2c4a66"))
	c.draw_rect(BADGE.grow(-4), card, false, 2.0)
	c.draw_string(c.get_theme_default_font(), BADGE.position + Vector2(0, 42), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, BADGE.size.x, 34, card)
