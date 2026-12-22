class_name Glyphs
extends RefCounted
## The alien alphabet.
##
## Every glyph is a list of strokes on a 100×100 grid, drawn in order, so a
## glyph can be "written" on screen by drawing a growing share of its length.
## To add a word to the language: add its strokes to strokes_for(), then give
## it a place in ORDER, a MEANING and a PITCH.

## Every glyph, in the order they are learned.
const ORDER: Array[String] = ["n0", "n1", "n2", "n3", "n4", "n5", "plus", "eq", "yes", "no", "q", "me", "you", "home", "them"]

## What a glyph means (the tooltip on its key, once it is learned). What is written on
## the paper is in sheet.gd.
const MEANING := {
	"n0": "zero, nothing", "n1": "one", "n2": "two", "n3": "three", "n4": "four", "n5": "five",
	"plus": "and, plus", "eq": "is, makes", "yes": "true, yes", "no": "false, no",
	"q": "unknown, who?", "me": "I, me: the signal", "you": "you",
	"home": "home, a world", "them": "them: the ones who consume worlds",
}

## Each glyph's voice, in Hz.
const PITCH := {
	"n0": 196.0, "n1": 220.0, "n2": 246.9, "n3": 293.7, "n4": 329.6, "n5": 392.0,
	"plus": 164.8, "eq": 261.6, "yes": 440.0, "no": 138.6, "me": 174.6, "you": 349.2, "q": 311.1,
	"home": 233.1, "them": 123.5,
}

static var _cache := {}
static var _meshes := {}


## Stroke definitions. Kinds:
##   ["line", from, to]
##   ["quad", from, control, to]
##   ["arc", center, radius, start_deg, end_deg]   (0° = right, 90° = down)
##   ["circle", center, radius]                    (drawn from the top, clockwise)
##   ["spiral", center, inner_radius, outer_radius, turns]
##   ["dot", center, radius]                       (filled; fades in as the glyph finishes)
static func strokes_for(key: String) -> Array:
	match key:
		"n0":
			return [["circle", Vector2(50, 34), 14.0], ["line", Vector2(50, 48), Vector2(50, 86)]]
		"plus":
			return [
				["quad", Vector2(30, 22), Vector2(52, 50), Vector2(30, 78)],
				["quad", Vector2(70, 22), Vector2(48, 50), Vector2(70, 78)],
				["line", Vector2(38, 50), Vector2(62, 50)],
			]
		"eq":
			return [["line", Vector2(14, 66), Vector2(86, 66)], ["quad", Vector2(30, 66), Vector2(50, 22), Vector2(70, 66)]]
		"yes":
			return [["circle", Vector2(50, 50), 26.0], ["dot", Vector2(50, 50), 6.0]]
		"no":
			return [
				["arc", Vector2(50, 50), 26.0, -152.0, -28.0],
				["arc", Vector2(50, 50), 26.0, 28.0, 152.0],
				["line", Vector2(37, 66), Vector2(63, 34)],
			]
		"me":
			return [["dot", Vector2(50, 50), 7.0], ["arc", Vector2(50, 50), 24.0, 135.0, 405.0]]
		"you":
			return [["dot", Vector2(50, 50), 7.0], ["arc", Vector2(50, 50), 24.0, 225.0, -45.0]]
		"q":
			return [["spiral", Vector2(50, 50), 3.0, 24.0, 2.0]]
		"home":
			# A ringed world.
			return [["circle", Vector2(50, 52), 21.0], ["line", Vector2(12, 62), Vector2(88, 42)]]
		"them":
			# Teeth.
			return [
				["line", Vector2(14, 30), Vector2(30, 72)], ["line", Vector2(30, 72), Vector2(42, 38)],
				["line", Vector2(42, 38), Vector2(50, 80)], ["line", Vector2(50, 80), Vector2(58, 38)],
				["line", Vector2(58, 38), Vector2(70, 72)], ["line", Vector2(70, 72), Vector2(86, 30)],
			]
	if key.length() == 2 and key[0] == "n":
		return _number(int(key[1]))
	return []


## Numbers are a stem with one tick per unit, alternating left and right.
static func _number(n: int) -> Array:
	var out: Array = [["line", Vector2(50, 14), Vector2(50, 86)]]
	for i in n:
		var y := 30.0 + i * 12.0
		var x := 66.0 if i % 2 == 1 else 34.0
		out.append(["line", Vector2(50, y), Vector2(x, y - 9.0)])
	return out


## Strokes turned into polylines, with their lengths. Cached per glyph.
static func geometry(key: String) -> Dictionary:
	if _cache.has(key):
		return _cache[key]
	var lines: Array[PackedVector2Array] = []
	var lengths: Array[float] = []
	var dots: Array = []
	var total := 0.0
	for st in strokes_for(key):
		var kind: String = st[0]
		if kind == "dot":
			dots.append([st[1], st[2]])
			continue
		var pts := PackedVector2Array()
		if kind == "line":
			pts.append(st[1])
			pts.append(st[2])
		elif kind == "quad":
			var a: Vector2 = st[1]
			var c: Vector2 = st[2]
			var b: Vector2 = st[3]
			for i in 25:
				var t := i / 24.0
				pts.append(a * (1.0 - t) * (1.0 - t) + c * 2.0 * (1.0 - t) * t + b * t * t)
		elif kind == "arc" or kind == "circle":
			var center: Vector2 = st[1]
			var r: float = st[2]
			var a0: float = -90.0 if kind == "circle" else float(st[3])
			var a1: float = 270.0 if kind == "circle" else float(st[4])
			var n := maxi(8, int(absf(a1 - a0) / 5.0))
			for i in n + 1:
				var ang := deg_to_rad(lerpf(a0, a1, float(i) / n))
				pts.append(center + Vector2(cos(ang), sin(ang)) * r)
		elif kind == "spiral":
			var center: Vector2 = st[1]
			var r0: float = st[2]
			var r1: float = st[3]
			var turns: float = st[4]
			for i in 121:
				var t := i / 120.0
				var th := t * turns * TAU
				pts.append(center + Vector2(cos(th), sin(th)) * lerpf(r0, r1, t))
		var length := 0.0
		for i in range(1, pts.size()):
			length += pts[i - 1].distance_to(pts[i])
		lines.append(pts)
		lengths.append(length)
		total += length
	var g := {"lines": lines, "lengths": lengths, "dots": dots, "total": total}
	_cache[key] = g
	return g


## Draws a glyph into a square at `origin` with side `size`.
## `progress` 0..1 is how much of it has been written.
static func draw(ci: CanvasItem, key: String, origin: Vector2, size: float, progress: float, color: Color) -> void:
	if key == "" or color.a <= 0.002:
		return
	if progress >= 1.0:
		ci.draw_mesh(_finished(key, size), null, Transform2D(0.0, origin), color)
		return
	var g := geometry(key)
	var k := size / 100.0
	var budget: float = clampf(progress, 0.0, 1.0) * float(g.total)
	var halo := Color(color, color.a * 0.14)
	var lines: Array = g.lines
	var lengths: Array = g.lengths
	for pass_i in 2:
		var w := (14.0 if pass_i == 0 else 5.0) * k
		var c := halo if pass_i == 0 else color
		var remaining := budget
		for i in lines.size():
			if remaining <= 0.0:
				break
			var seg_len: float = lengths[i]
			var part := _partial(lines[i], minf(remaining, seg_len))
			remaining -= seg_len
			if part.size() < 2:
				continue
			for j in part.size():
				part[j] = origin + part[j] * k
			ci.draw_polyline(part, c, w, true)
			if pass_i == 1:
				ci.draw_circle(part[0], w * 0.5, c, true, -1.0, true)
				ci.draw_circle(part[part.size() - 1], w * 0.5, c, true, -1.0, true)
	var da := clampf((progress - 0.7) / 0.3, 0.0, 1.0)
	if da > 0.0:
		for d in g.dots:
			var p: Vector2 = origin + d[0] * k
			var r: float = d[1]
			ci.draw_circle(p, (r + 4.5) * k, Color(halo, halo.a * da), true, -1.0, true)
			ci.draw_circle(p, r * k, Color(color, color.a * da), true, -1.0, true)


## A fully written glyph as one white mesh, cached per size. Drawing it is a
## single call, tinted with the colour.
static func _finished(key: String, size: float) -> ArrayMesh:
	var id := "%s/%.1f" % [key, size]
	if _meshes.has(id):
		return _meshes[id]
	if _meshes.size() > 200:  # sizes left over from resizing the window
		_meshes.clear()
	var g := geometry(key)
	var k := size / 100.0
	var halo := Color(1, 1, 1, 0.14)
	var brush := Brush.new()
	for pass_i in 2:
		var w := (14.0 if pass_i == 0 else 5.0) * k
		for line in g.lines:
			var pts: PackedVector2Array = Transform2D(0.0, Vector2(k, k), 0.0, Vector2.ZERO) * line
			brush.polyline(pts, halo if pass_i == 0 else Color.WHITE, w)
			if pass_i == 1:
				brush.circle(pts[0], w * 0.5, Color.WHITE, true)
				brush.circle(pts[-1], w * 0.5, Color.WHITE, true)
	for d in g.dots:
		brush.circle(d[0] * k, (d[1] + 4.5) * k, halo, true)
		brush.circle(d[0] * k, d[1] * k, Color.WHITE, true)
	_meshes[id] = brush.mesh()
	return _meshes[id]


static func _partial(pl: PackedVector2Array, length: float) -> PackedVector2Array:
	var out := PackedVector2Array([pl[0]])
	var acc := 0.0
	for i in range(1, pl.size()):
		var seg := pl[i - 1].distance_to(pl[i])
		if acc + seg >= length:
			var t := (length - acc) / seg if seg > 0.0 else 0.0
			out.append(pl[i - 1].lerp(pl[i], t))
			return out
		out.append(pl[i])
		acc += seg
	return out
