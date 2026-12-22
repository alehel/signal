class_name Coats
extends RefCounted
## The coats on the rail in the hall: a long green one of wool on a hanger, and a quilted red jacket
## and a dark blue pea coat that hang by the loop in the neck.
##
## The shapes come from models/coats.glb. They were cut from flat patterns, sewn, and left to hang
## in Blender's cloth simulation, by tools/coats. The materials are made here, with the grain that
## everything else in the station has: those in the file are only names.

const MODEL := preload("res://models/coats.glb")
const HEIGHT := 1.725  ## The trough of a hook: where the coats in the file hang from.
const HANGER := 1.667  ## The same for the one on a hanger, whose own hook is above it.

var _st: Station


func _init(station: Station) -> void:
	_st = station


## Hangs them on the rail: `hooks` are the places along it.
func build(rail: Node3D, hooks: Array) -> void:
	var file := MODEL.instantiate()
	var horn := _st._mat(Color("2a211b"), 0.4)
	_hang(file, "wool", Vector3(hooks[0], HANGER, 0), rail, {
		"cloth": _st._grained(Color("5c6b4c"), "carpet", 6.0),
		"lining": _st._mat(Color("4a3f33"), 0.5),
		"thread": _st._mat(Color("3c4632")),
		"button": horn,
		"wood": _st._mat(Color("a9763f"), 0.4),
		"steel": _st._mat(Color("a4a6a6"), 0.25),
	})
	_hang(file, "quilt", Vector3(hooks[1], HEIGHT, 0), rail, {
		"cloth": _st._mat(Color("8a4334"), 0.55),
		"lining": _st._mat(Color("3a3432"), 0.7),
		"trim": _st._mat(Color("37302e"), 0.7),
	})
	_hang(file, "pea", Vector3(hooks[2], HEIGHT, 0), rail, {
		"cloth": _st._grained(Color("445673"), "carpet", 6.0),
		"lining": _st._mat(Color("6b5548"), 0.5),
		"thread": _st._mat(Color("2b3850")),
		"button": _st._mat(Color("8a7440"), 0.35),
	})
	file.free()


func _hang(file: Node, coat: String, at: Vector3, rail: Node3D, materials: Dictionary) -> void:
	var mesh := (file.find_child(coat) as MeshInstance3D).mesh
	for i in mesh.get_surface_count():
		_st._mesh(mesh.surface_get_arrays(i), materials[mesh.surface_get_material(i).resource_name], at, rail)
