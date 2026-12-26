class_name Outhouse
extends RefCounted
## The garage and the utility room behind it: their walls, their lamps, and where things stand. The things
## themselves are in models/.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


## The terrain car stands with its nose to the big door, which is shut. The small car is outside: see grounds.gd.
func build_garage() -> void:
	var r: Rect2 = FloorPlan.ROOMS.garage
	_q._shell("garage", _st._grained(Color("a5a598"), "plaster", 3.0), _st._grained(Color("77776f"), "speck", 1.6), false)
	_q._batten("garage light", r.get_center(), 1.54, true, 0.95, 8.0)
	_st._build_switch("garage light")
	_st._exit_sign(_st._on_wall(Vector3(r.position.x, 0, FloorPlan.DOORS["garage door"].z), PI * 0.5))
	GarageDoor.new(_st).build(_st._on_wall(Vector3(r.get_center().x, 0, r.position.y), 0.0))
	EngineHeater.new(_st).build(_st._on_wall(Vector3(r.get_center().x + 2.45, 0, r.position.y), 0.0))

	var drain := Vector2(r.get_center().x, r.position.y + ParkingBay.DRAIN)
	const HOLE := FloorDrain.WIDE
	# The floor was cast in four fields, which slope to the drain. The joints are filled with tar.
	var tar := _st._mat(Color("353836"), 0.9)
	for x: Array in [[r.position.x, drain.x - HOLE * 0.5], [drain.x + HOLE * 0.5, r.end.x]]:
		_st._box(Vector3(x[1] - x[0], 0.001, 0.018), Vector3((x[0] + x[1]) * 0.5, 0.0010, drain.y), tar, null, 0.0)
	for z: Array in [[r.position.y, drain.y - HOLE * 0.5], [drain.y + HOLE * 0.5, r.end.y]]:
		_st._box(Vector3(0.018, 0.001, z[1] - z[0]), Vector3(drain.x, 0.0010, (z[0] + z[1]) * 0.5), tar, null, 0.0)
	var middle := Vector3(drain.x, 0, drain.y)
	FloorDrain.new(_st).build(_st._on_wall(middle, 0.0))
	ParkingBay.new(_st).build(_st._on_wall(middle, 0.0))
	# Its front wheels stand on the marks. Its nose is to the door.
	var place := _st._on_wall(middle + Vector3(0, 0, ParkingBay.FRONT - TerrainCar.AXLES[0] + TerrainCar.LONG * 0.5), PI)
	_st.terrain_car = TerrainCar.new(_st)
	_st.terrain_car.build(place)
	_st._quad(Vector2(2.2, 4.9), Vector3(0, 0.0075, 0), _st._blob, place).rotation.x = -PI * 0.5


# --- the utility room ---

## Under the top of the stairs, behind the garage: the fuse box, the tank for hot water, what
## goes on the ice outside, and the spare fuses for the dish.
func build_utility() -> void:
	var r: Rect2 = FloorPlan.ROOMS.utility
	_q._shell("utility", _st._grained(Color("b0ae9c"), "plaster", 4.0), _st._grained(Color("77776f"), "speck", 1.6), false, Quarters.LOW)
	_q._batten("utility light", Vector2(10.5, r.get_center().y), 0.64, true, 0.55, 4.0, Quarters.LOW)
	_st._build_switch("utility light")
	FuseBox.new(_st).build(_st._on_wall(Vector3(10.6, 0, r.end.y), PI))
	WaterHeater.new(_st).build(_st._on_wall(Vector3(r.end.x, 0, 6.79), -PI * 0.5))
	# Bags of grit and of salt, on two piles.
	for i in 4:
		Bag.new(_st, Bag.GRIT).build(_st._on_wall(Vector3(8.75, i * 0.115, 6.79 + 0.015 * sin(i * 2.3)), 0.03 * sin(i * 1.7)))
	for i in 3:
		Bag.new(_st, Bag.SALT).build(_st._on_wall(Vector3(9.23, i * 0.115, 6.79 + 0.015 * sin(i * 1.9 + 1.0)), 0.04 * sin(i * 2.9 + 0.6)))
	# Over them, the shelf with the spare fuses for the dish: see power.gd.
	WallShelf.new(_st).build(_st._on_wall(Power.SHELF, PI * 0.5))
	_st._quad(Vector2(1.14, 0.86), Vector3(8.99, 0.0042, 6.79), _st._blob).rotation.x = -PI * 0.5
