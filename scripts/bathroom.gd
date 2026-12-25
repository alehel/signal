class_name Bathroom
extends RefCounted
## The bathroom: its tiles, its lamp, and where things stand. The things themselves are in models/.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var tiles := _st._grained(Color("c9cfc6"), "tiles", 1.0)
	tiles.roughness = 0.35
	tiles.uv1_scale = Vector3.ONE / 1.2
	var slabs := _st._grained(Color("6f8a88"), "tiles", 1.0)
	slabs.roughness = 0.45
	slabs.uv1_scale = Vector3.ONE / 0.8
	_q._shell("bathroom", tiles, slabs, false)
	_q._batten("bathroom light", Vector2(r.get_center().x, 8.9), 0.64, true, 0.62, 4.0)
	_st._build_switch("bathroom light")
	Toilet.new(_st).build(_st._on_wall(Vector3(0.75, 0, r.end.y), PI))
	ToiletPaper.new(_st).build(_st._on_wall(Vector3(r.position.x, 0.72, 10.15), PI * 0.5))
	Basin.new(_st).build(_st._on_wall(Vector3(r.end.x, 0, 8.325), -PI * 0.5))
	BasinShelf.new(_st).build(_st._on_wall(Vector3(r.end.x, 1.186, 8.325), -PI * 0.5))
	Towel.new(_st).build(_st._on_wall(Vector3(r.end.x, 1.20, 7.72), -PI * 0.5))
	Shower.new(_st).build(_st._on_wall(Vector3(r.end.x, 0, r.end.y), PI))
	BathMat.new(_st).build(_st._on_wall(Vector3(1.36, 0, 9.715), 0.07))
	Washer.new(_st).build(_st._on_wall(Vector3(r.position.x, 0, 8.57), PI * 0.5))
