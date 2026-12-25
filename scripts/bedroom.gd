class_name Bedroom
extends RefCounted
## The bedroom: its walls, its lamps, and where things stand. The things are in models/.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	_q._shell("bedroom", _st._grained(Color("b5ab90"), "plaster", 5.0), _st._grained(Color("5d5a50"), "carpet", 3.4))
	_q._batten("bedroom light", Vector2(-0.9, 8.85), 1.24, false, 0.70, 5.0)
	_st._build_switch("bedroom light")
	Photos.hang(_st, "orion", 0.52, _q._wood[1], _st._on_wall(Vector3(r.position.x, 1.62, 9.70), PI * 0.5))
	# What the lamp by the bed throws back off the walls. Without it, the pillows lose
	# their colour as they are turned away from the lamp.
	var bounce := _st._omni(Vector3(-1.4, 1.3, 8.6), Color("ffbe80"), 0.36, 2.8)
	bounce.omni_attenuation = 0.5
	bounce.light_specular = 0.0
	_st._switched("bed lamp", bounce)

	_st.bed = Bed.new(_st)
	_st.bed.build(_st._on_wall(Vector3(-2.12, 0, 9.83), 0.0))
	NightStand.new(_st).build(_st._on_wall(Vector3(-1.40, 0, r.end.y - 0.03), PI))
	Rug.new(_st).build(_st._on_wall(Vector3(-1.22, 0, 9.50), 0.05))

	# At the foot of the bed.
	var wardrobe := _st._on_wall(Vector3(r.position.x, 0, 7.80), PI * 0.5)
	Wardrobe.new(_st).build(wardrobe)
	Suitcase.new(_st).build(_on(wardrobe, Vector3(0, 1.960, 0.300)))

	var chest := _st._on_wall(Vector3(r.end.x, 0, 9.575), -PI * 0.5)
	ChestOfDrawers.new(_st).build(chest)
	Runner.new(_st).build(_on(chest, Vector3(-0.215, 0.814, 0.222)))
	Radio.new(_st).build(_on(chest, Vector3(-0.215, 0.8165, 0.212), 0.09))
	Books.new(_st).build(_on(chest, Vector3(0.245, 0.8142, 0.215)))
	RadioNote.new(_st).build(_on(chest, Vector3(0.074, 0.8142, 0.292), 0.13))
	_q._mirror(Vector2(0.50, 0.70), Vector3(0, 1.52, 0), chest, _q._wood[2])

	Curtains.new(_st).build(_st._on_wall(Vector3(-0.62, 0, r.end.y), PI))


## A place for something that stands on `under`.
func _on(under: Node3D, at: Vector3, turn := 0.0) -> Node3D:
	var n := Node3D.new()
	under.add_child(n)
	n.position = at
	n.rotation.y = turn
	return n
