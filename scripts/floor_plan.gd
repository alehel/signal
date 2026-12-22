class_name FloorPlan
extends RefCounted
## Which rooms the station has, the doors between them, and where in them you can walk.
##
## Everything is seen from above, in metres: x and z. Walking uses Godot's navigation: a mesh
## of the floor, with the furniture and the walls cut out of it, made again whenever a
## doorway opens or closes.

const WALL := 0.1  ## How thick the walls between the rooms are.
const ROOMS := {
	"control": Rect2(-2.6, -0.75, 5.2, 5.4),
	"hall": Rect2(-3.6, 4.75, 6.2, 1.3),
	"bedroom": Rect2(-3.6, 6.15, 2.8, 3.2),
	"bathroom": Rect2(-0.7, 6.15, 1.8, 2.4),
	"archive": Rect2(1.2, 6.15, 3.4, 3.6),
	"stairs": Rect2(2.7, 4.85, Rooftop.EXIT - WALL * 0.5 - 2.7, 1.1),
}
## Each door joins the hall to a `room`. `x` is the middle of the doorway and `z` the middle of
## the wall. `hinge` is the side it hangs on (-1: the left on a map, 1: the right), `way` where it
## opens to (-1 or 1 along z), and `far` how far, in degrees. One in a wall that runs along z is
## `turned` a quarter: what is said of x is then so of -z, and what is said of z of x.
const DOORS := {
	"control door": {"room": "control", "x": -1.35, "z": 4.7, "hinge": -1, "way": 1, "far": 172.0},
	"bedroom door": {"room": "bedroom", "x": -1.35, "z": 6.1, "hinge": 1, "way": 1, "far": 84.0},
	"bathroom door": {"room": "bathroom", "x": -0.15, "z": 6.1, "hinge": -1, "way": 1, "far": 84.0},
	"archive door": {"room": "archive", "x": 1.75, "z": 6.1, "hinge": -1, "way": 1, "far": 84.0},
	"stair door": {"room": "stairs", "x": 2.65, "z": 5.4, "hinge": -1, "way": 1, "far": 88.0, "turned": true},
}
const DOORWAY := Vector2(0.9, 2.05)
const PIVOT := 0.035       ## How far the hinges stand out from the wall.
const SWING_SEC := 0.9
const PASSABLE := 1.15     ## A door that is open further than this lets you through, in radians.

const BODY := 0.3          ## How close to things the middle of you gets.
const ELBOW := 0.24        ## A door stops against you at this distance.
const CHAIR := Vector2(0.0, 0.98)
const CHAIR_ROOM := 0.56   ## How close to the middle of the chair you can get.
const CABINET := Rect2(1.94, 8.63, 1.32, 1.12)  ## For the charts, in the archive.
## What stands on the floor. The bed and the rest of the bedroom are in quarters.gd too.
const FURNITURE: Array[Rect2] = [
	Rect2(-2.6, -0.75, 5.2, 1.15),  # the desk, and the cabinet and the rack beside it
	Rect2(0.5, 3.8, 1.6, 0.85),     # the table for charts
	Rect2(-2.6, 2.0, 0.88, 1.8), Rect2(-2.6, 3.91, 0.44, 0.68),     # the sofa, and the cupboard for coffee
	Rect2(2.3, 2.74, 0.3, 0.92), Rect2(-0.5, 4.54, 0.94, 0.11),     # the bookcase, and the radiator by the door
	Rect2(-3.6, 4.85, 0.45, 1.1),   # the lockers in the hall
	Rect2(1.2, 4.75, 1.0, 0.1),     # the coat rail, and the boots
	Rect2(-3.6, 7.34, 0.96, 2.01), Rect2(-2.64, 8.98, 0.45, 0.37),  # the bed and the night stand
	Rect2(-3.6, 6.2, 0.58, 1.0), Rect2(-1.22, 7.6, 0.42, 0.95),     # the wardrobe and the chest of drawers
	Rect2(-0.45, 7.83, 0.40, 0.72), Rect2(0.68, 6.95, 0.42, 0.55), Rect2(0.25, 7.7, 0.85, 0.85),  # toilet, basin and shower
	Rect2(4.18, 6.35, 0.42, 3.0), Rect2(1.2, 7.4, 0.5, 1.3), CABINET,  # shelves, rolls and the chart cabinet
]
const TURN := 6.9          ## Halfway up the stairs: from here on (x), you walk on the plan of the roof.
const CM := 100.0  ## The navigation is in centimetres: it counts in whole cells of 1.

## Each of DOORS: whether it is to be `open`, and how far on the way it is (`part`, 0 to 1).
var doors := {}

## Whether a drawer of the cabinet is open, and takes up the floor in front of it.
var is_drawer_out := false:
	set(v):
		if v != is_drawer_out:
			is_drawer_out = v
			_bake()

## Whether you are upstairs. The roof lies over the rooms, so it has a plan of its own. Both have
## the stairs on them.
var is_up := false

var _map: RID
var _region: RID
var _roof_map: RID
var _roof_region: RID
var _passable := {}


func _init() -> void:
	for door in DOORS:
		var ajar: bool = door in ["control door", "bedroom door"]
		doors[door] = {"open": ajar, "part": float(ajar)}
	_map = _new_map()
	_region = _new_region(_map)
	_bake()
	_roof_map = _new_map()
	_roof_region = _new_region(_roof_map)
	_bake_roof()


static func _new_map() -> RID:
	var map := NavigationServer2D.map_create()
	NavigationServer2D.map_set_cell_size(map, 1.0)
	NavigationServer2D.map_set_active(map, true)
	# It is small, and you should be able to walk through a door as soon as it is open.
	NavigationServer2D.map_set_use_async_iterations(map, false)
	return map


static func _new_region(map: RID) -> RID:
	var region := NavigationServer2D.region_create()
	NavigationServer2D.region_set_use_async_iterations(region, false)
	NavigationServer2D.region_set_map(region, map)
	return region


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for rid in [_region, _map, _roof_region, _roof_map]:
			NavigationServer2D.free_rid(rid)


# --- doors ---

## How far a door is open, in radians.
func angle(door: String) -> float:
	return smoothstep(0.0, 1.0, doors[door].part) * deg_to_rad(DOORS[door].far)


func is_passable(door: String) -> bool:
	return angle(door) > PASSABLE


## Whether every door is where it is to be.
func is_still() -> bool:
	return doors.values().all(func(d: Dictionary): return d.part == float(d.open))


## The doorway seen from above, from one room to the other.
static func doorway(door: String) -> Rect2:
	var d: Dictionary = DOORS[door]
	var size := Vector2(WALL, DOORWAY.x) if d.has("turned") else Vector2(DOORWAY.x, WALL)
	return Rect2(Vector2(d.x, d.z) - size * 0.5, size)


## How a door is turned when it is shut, in radians.
static func facing(door: String) -> float:
	return PI * 0.5 if DOORS[door].has("turned") else 0.0


static func hinge_at(door: String) -> Vector2:
	var d: Dictionary = DOORS[door]
	return Vector2(d.x, d.z) + Vector2(d.hinge * DOORWAY.x * 0.5, d.way * (WALL * 0.5 + PIVOT)).rotated(-facing(door))


## Where the free edge of a door is when it is `open` that many radians.
static func edge_at(door: String, open: float) -> Vector2:
	var d: Dictionary = DOORS[door]
	return hinge_at(door) + Vector2(-d.hinge * cos(open), d.way * sin(open)).rotated(-facing(door)) * DOORWAY.x


## Moves the doors that are on their way. One that meets you, standing at `you`, waits until
## you step aside. Returns those that just closed.
func swing(delta: float, you: Vector2) -> Array[String]:
	var shut: Array[String] = []
	for door: String in doors:
		var d: Dictionary = doors[door]
		var before: float = d.part
		var to := float(d.open)
		if before == to:
			continue
		var near := _gap(door, you)
		d.part = move_toward(before, to, delta / SWING_SEC)
		var after := _gap(door, you)
		if after < ELBOW and after < near:
			d.part = before
		elif d.part == 0.0:
			shut.append(door)
	for door: String in doors:
		if _passable[door] != is_passable(door):
			_bake()
			break
	return shut


## How far a door is from a place on the floor.
func _gap(door: String, at: Vector2) -> float:
	return at.distance_to(Geometry2D.get_closest_point_to_segment(at, hinge_at(door), edge_at(door, angle(door))))


# --- walking ---

## Works out where you can walk.
func _bake() -> void:
	var around := NavigationMeshSourceGeometryData2D.new()
	for room: Rect2 in ROOMS.values():
		around.add_traversable_outline(_outline(room))
	for door: String in DOORS:
		_passable[door] = is_passable(door)
		if _passable[door]:
			var gap := doorway(door)
			around.add_traversable_outline(_outline(gap.grow_individual(0.02, 0.0, 0.02, 0.0) if DOORS[door].has("turned") else gap.grow_individual(0.0, 0.02, 0.0, 0.02)))
			# The open door itself.
			var a := hinge_at(door)
			var b := edge_at(door, deg_to_rad(DOORS[door].far))
			var side := (b - a).normalized().orthogonal() * 0.03
			around.add_obstruction_outline(PackedVector2Array([(a + side) * CM, (b + side) * CM, (b - side) * CM, (a - side) * CM]))
	for thing in FURNITURE:
		around.add_obstruction_outline(_outline(thing))
	if is_drawer_out:
		around.add_obstruction_outline(_outline(CABINET.grow_side(SIDE_TOP, Charts.DRAWER_OUT)))
	var chair := PackedVector2Array()
	for i in 24:
		chair.append((CHAIR + Vector2.from_angle(i * TAU / 24.0) * (CHAIR_ROOM - BODY)) * CM)
	around.add_obstruction_outline(chair)
	_lay(_region, around)


## The same for the roof: all of it but the walls of the stairhouse, which you enter through its door.
func _bake_roof() -> void:
	var around := NavigationMeshSourceGeometryData2D.new()
	around.add_traversable_outline(_outline(Rooftop.EDGE.grow(-Rooftop.PARAPET.x)))
	for wall in Rooftop.house_walls():
		around.add_obstruction_outline(_outline(wall))
	_lay(_roof_region, around)


static func _lay(region: RID, around: NavigationMeshSourceGeometryData2D) -> void:
	var mesh := NavigationPolygon.new()
	mesh.cell_size = 1.0
	mesh.agent_radius = BODY * CM
	NavigationServer2D.bake_from_source_geometry_data(mesh, around)
	NavigationServer2D.region_set_navigation_polygon(region, mesh)


static func _outline(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position * CM, Vector2(r.end.x, r.position.y) * CM, r.end * CM, Vector2(r.position.x, r.end.y) * CM])


## Whether the floor is known yet. That takes until the first physics frame.
func is_ready() -> bool:
	return NavigationServer2D.map_get_iteration_id(_map) > 0 and NavigationServer2D.map_get_iteration_id(_roof_map) > 0


## The nearest place to `p` where there is room to stand, upstairs or down.
func clear(p: Vector2, up := is_up) -> Vector2:
	return NavigationServer2D.map_get_closest_point(_roof_map if up else _map, p * CM) / CM if is_ready() else p


## Notices when you go up or down the stairs. Returns the room you are in.
func follow(you: Vector2) -> String:
	if (ROOMS.stairs as Rect2).has_point(you):
		is_up = you.x > TURN
	return where(you, is_up)


## The room that a place is in, or "roof".
static func where(p: Vector2, up: bool) -> String:
	return "roof" if up and not (ROOMS.stairs as Rect2).has_point(p) else room_at(p)


## Where to head for first, to get from one place to another. If there is no way, it leads to
## the nearest place that there is one to. `up` is whether that place is upstairs.
func way(from: Vector2, to: Vector2, up := is_up) -> Vector2:
	if not is_ready():
		return from
	if up != is_up:
		to = Vector2(TURN + (0.1 if up else -0.1), (ROOMS.stairs as Rect2).get_center().y)
	for corner in NavigationServer2D.map_get_path(_roof_map if is_up else _map, from * CM, to * CM, true):
		if from.distance_to(corner / CM) > 0.02:
			return corner / CM
	return from


# --- looking ---

## The room that a place is in. A doorway counts as the hall.
static func room_at(p: Vector2) -> String:
	for room: String in ROOMS:
		if (ROOMS[room] as Rect2).has_point(p):
			return room
	return "hall"


## The last place you can see from `from`, in the direction of `to`: that itself, or where a wall
## or a closed door is in the way.
func sight(from: Vector2, to: Vector2) -> Vector2:
	var steps := ceili(from.distance_to(to) / 0.02)
	var last := from
	for i in range(1, steps + 1):
		var p := from.lerp(to, float(i) / steps)
		if not is_open(p):
			return last
		last = p
	return to


func is_open(p: Vector2) -> bool:
	for room: Rect2 in ROOMS.values():
		if room.has_point(p):
			return true
	for door: String in DOORS:
		if is_passable(door) and doorway(door).grow(0.001).has_point(p):
			return true
	return false


## The rooms that can be in view from `room`: through its door the hall, and from there every
## room with an open door. The roof only shows from the hall and the stairs.
func in_view(room: String) -> Array[String]:
	if room == "roof":
		return in_view("stairs")
	var seen: Array[String] = [room]
	if room == "stairs" or room == "hall" and doors["stair door"].part > 0.0:
		seen.append("roof")
	var ajar := {}
	for door: String in DOORS:
		ajar[DOORS[door].room] = doors[door].part > 0.0
	if room != "hall":
		if not ajar[room]:
			return seen
		seen.append("hall")
	for other: String in ajar:
		if ajar[other] and other != room:
			seen.append(other)
	return seen
