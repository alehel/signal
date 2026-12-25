class_name Entrance
extends RefCounted
## The entrance, which goes round the corner of the hall: its walls, its lamp, and where things stand. The
## things are in models/.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.entrance
	var wall := _st._grained(Color("aeb09a"), "plaster", 5.0)
	var nook := FloorPlan.NOOK
	for part in [r, nook]:
		_q._slabs(part, _st._grained(Color("6d7168"), "speck", 2.2))
	# Six walls, since it goes round the corner of the hall.
	_q._wall_of(r, 0, Quarters.HEIGHT, wall)
	_q._wall_of(r, 1, Quarters.HEIGHT, wall)
	_q._wall_of(Rect2(r.position, Vector2(nook.position.x - r.position.x, r.size.y)), 2, Quarters.HEIGHT, wall, true, -1)
	_q._wall_of(nook, 1, Quarters.HEIGHT, wall, true, 1)
	_q._wall_of(nook, 2, Quarters.HEIGHT, wall)
	_q._wall_of(r.merge(nook), 3, Quarters.HEIGHT, wall)
	_q._batten("entrance light", Vector2(r.get_center().x, 2.4), 1.24, false, 0.66, 5.5)
	_st._build_switch("entrance light")
	Bench.new(_st).build(_st._on_wall(Vector3(r.position.x, 0, 3.0), PI * 0.5))

	var rail := _st._on_wall(Vector3(r.position.x, 0, 1.0), PI * 0.5)
	CoatRail.new(_st).build(rail)
	BootMat.new(_st).build(rail)
	# As their owners stepped out of them, with their backs to the wall.
	Boots.new(_st, Boots.RUBBER).build(_st._on(rail, Vector3(-0.236, 0.0070, 0)))
	Boots.new(_st, Boots.LEATHER).build(_st._on(rail, Vector3(0.2375, 0.0070, 0)))

	var d: Dictionary = FloorPlan.DOORS["front door"]
	_st._exit_sign(_st._on_wall(Vector3(d.x, 0, r.position.y), 0.0))
	DoorNotices.new(_st).build(_st._on_wall(Vector3(d.x + 0.675, 0, r.position.y), 0.0))
	DoorMat.new(_st).build(_st._on_wall(Vector3(d.x, 0, d.z + 0.45), 0.0))
	# The door is seen from outside too, so it is not a part of the room.
	_st.enter_room("front door", Quarters.ENTRANCE | Quarters.ROOF)
	var doorway := _st._on_wall(Vector3(d.x, 0, d.z), 0.0)
	var hung := _st.add_door("front door")
	hung.position = doorway.position + FrontDoor.HINGE
	_st.front_door = FrontDoor.new(_st)
	_st.front_door.build(doorway, hung)
