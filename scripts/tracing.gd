class_name Tracing
extends RefCounted
## What you see in the sky when you have a star chart with you. Read the chart out under the open sky, and
## your eyes trace its figures from star to star, all that are on that chart (see Charts.read()). They stay
## for a moment after you roll it up again. Nothing up there says what they are called: the chart does.
##
## When a star has gone, the line to it goes only part of the way, and stops at nothing.

const LINE := Color("bccbd6")
const FAINT := 0.40        ## How clear the figures are that you don't look at.
const CLEAR := 0.95        ## And the one you do.
const WIDE := 0.28         ## Of a line, in degrees. It is soft, so it looks about half of that.
const GAP := 0.65          ## Between a line and its star, in degrees.
const NEAR := 9.0          ## This close to a figure, in degrees, you look at it.
const DRAW_SEC := 2.4      ## To trace a figure.
const BROKEN_SEC := 3.6    ## You slow down on the way to a star that isn't there,
const REACHED := 0.55      ## and stop after this much of the line.
const LINGER_SEC := 5.0    ## How long you still see them after you look away from the chart.
const FADE_SEC := 1.2
const LETS_GO := 4.0       ## At the end, how many degrees the dark goes on past a star while its lines fade.

var front := 0.0           ## How far the dark has spread at the end, in degrees from where the missing star was.
var aimed := ""            ## The figure you look at, or "".

var _st: Station
var _sky: Node3D
var _soft: Texture2D
var _chart := Charts.NONE  ## The one whose figures these are.
var _figures := {}         ## Each has its `lines`, as pairs of directions; its `node` and `mat`; how `bright` it is, 0 to 1; and the `count` of lines and the `front` its mesh was made for.
var _nest: Vector3         ## Where the missing star was.
var _is_lost := false      ## Whether it is gone,
var _broken := ""          ## and the figure here that it was in, or "".
var _t := 0.0              ## Seconds since you began to trace.
var _left := 0.0           ## Seconds until they fade.
var _on := 0.0             ## How clear all of it is, 0 to 1.


func _init(station: Station) -> void:
	_st = station


func build() -> void:
	_sky = Node3D.new()
	_st.sky.add_child(_sky)
	_soft = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.3)
	_nest = _st.sky.place(Charts.STARS[Console.MISSING][0], Charts.STARS[Console.MISSING][1])
	_take(Charts.NEEDED)  # so that its shaders are compiled with the others


## Makes the figures of another chart.
func _take(chart: int) -> void:
	for figure: String in _figures:
		_figures[figure].node.queue_free()
	_figures.clear()
	_chart = chart
	_broken = ""
	var figures := Charts.figures_on(chart)
	for figure: String in figures:
		var pairs: Array[PackedVector3Array] = []
		for line: Array in figures[figure].slice(1):
			for i in range(2, line.size(), 2):
				pairs.append(PackedVector3Array([_st.sky.place(line[i - 2], line[i - 1]), _st.sky.place(line[i], line[i + 1])]))
		if _is_lost:
			var path := _path_to_lost(pairs)
			if path:
				_broken = figure
				pairs = path
		var m := _st._flat(LINE)
		m.albedo_texture = _soft
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var it := MeshInstance3D.new()
		it.mesh = _strips(pairs, pairs.size())
		it.material_override = m
		it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_sky.add_child(it)
		_figures[figure] = {"lines": pairs, "node": it, "mat": m, "bright": 0.0, "count": -1.0, "front": 0.0}


## The lines of a figure that has lost its star: first those between the others, and last one that goes towards
## where it was. Empty if the star was never in it.
func _path_to_lost(pairs: Array[PackedVector3Array]) -> Array[PackedVector3Array]:
	var others: Array[PackedVector3Array] = []
	var broken: Array[PackedVector3Array] = []
	for pair in pairs:
		var at := 0 if _is_nest(pair[0]) else 1 if _is_nest(pair[1]) else -1
		if at < 0:
			others.push_front(PackedVector3Array([pair[1], pair[0]]))
		else:
			broken.append(PackedVector3Array([pair[1 - at], pair[at]]))
	if broken.is_empty():
		return []
	# Of the lines to it, the one that goes on from the others.
	var last := broken[0]
	for line in broken:
		if others.any(func(o: PackedVector3Array) -> bool: return line[0] in o):
			last = line
	others.append(last)
	return others


func _is_nest(way: Vector3) -> bool:
	return way.angle_to(_nest) < 0.002


## The lines, up to a number of them: 2.5 is two and a half.
func _strips(pairs: Array[PackedVector3Array], count: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	for i in ceili(count):
		var a := pairs[i][0]
		var b := pairs[i][1]
		var near := rad_to_deg(minf(a.angle_to(_nest), b.angle_to(_nest)))
		var clear := 1.0 - clampf((front - near) / LETS_GO, 0.0, 1.0)
		if clear == 0.0:
			continue
		var part := minf(deg_to_rad(GAP) / a.angle_to(b), 0.3)
		var from := a.slerp(b, part)
		var to := a.slerp(b, lerpf(part, 1.0 - part, minf(1.0, count - i)))
		var side := a.cross(b).normalized() * deg_to_rad(WIDE) * 0.5
		var corners := [from - side, from + side, to + side, to - side]
		for k: int in [0, 1, 2, 0, 2, 3]:
			verts.append(corners[k] * (NightSky.RADIUS - 2.0))
			uvs.append(Vector2(0.5, 1.0 if k in [1, 2] else 0.0))
			colors.append(Color(1, 1, 1, clear))
	var mesh := ArrayMesh.new()
	if verts:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_COLOR] = colors
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## A star goes out.
func lose(star: String) -> void:
	assert(star == Console.MISSING)
	_is_lost = true
	_chart = Charts.NONE


## `chart` is the one you read now, or Charts.NONE, and `is_out` whether you are under the open sky.
func run(delta: float, chart: int, is_out: bool, eyes: Transform3D) -> void:
	if chart != Charts.NONE:
		if chart != _chart or _on == 0.0:
			if chart != _chart:
				_take(chart)
			_t = 0.0
		_left = LINGER_SEC
	_left = maxf(0.0, _left - delta) if is_out else 0.0
	_on = move_toward(_on, float(_left > 0.0), delta / FADE_SEC)
	_sky.visible = _on > 0.0 or not _st.warm
	aimed = _find_aimed(-eyes.basis.z) if _on > 0.0 else ""
	if _on == 0.0:
		return
	_t += delta
	for figure: String in _figures:
		var f: Dictionary = _figures[figure]
		var count: float = (f.lines.size() - (1.0 - REACHED if figure == _broken else 0.0)) * _traced(figure)
		if count != f.count or front != f.front:  # it stands still most of the time
			f.count = count
			f.front = front
			(f.node as MeshInstance3D).mesh = _strips(f.lines, count)
		f.bright = move_toward(f.bright, float(figure == aimed), delta * 4.0)
		(f.mat as StandardMaterial3D).albedo_color = Color(LINE, lerpf(FAINT, CLEAR, f.bright) * _on)


## How much of a figure you have traced, 0 to 1: fast at first, and slower and slower.
func _traced(figure: String) -> float:
	var k := minf(1.0, _t / (BROKEN_SEC if figure == _broken else DRAW_SEC))
	return 1.0 - (1.0 - k) * (1.0 - k)


## Whether you look at the place where a line has stopped at nothing.
func is_wrong(eyes: Transform3D) -> bool:
	return _on == 1.0 and _broken != "" and front == 0.0 and _traced(_broken) == 1.0 and (-eyes.basis.z).angle_to(_nest) < deg_to_rad(NEAR)


## The figure nearest to the middle of your view, or "".
func _find_aimed(ahead: Vector3) -> String:
	var best := ""
	var least := deg_to_rad(NEAR)
	for figure: String in _figures:
		for pair: PackedVector3Array in _figures[figure].lines:
			var near := Geometry3D.get_closest_point_to_segment(ahead, pair[0], pair[1])
			var off := ahead.angle_to(near)
			if off < least and _st.skyline.is_clear(near.normalized()):
				least = off
				best = figure
	return best
