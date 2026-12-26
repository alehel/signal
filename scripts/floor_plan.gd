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
	"hall": Rect2(-2.6, 4.75, 6.2, 2.4),
	"bedroom": Rect2(-2.6, 7.25, 2.8, 3.6),
	"bathroom": Rect2(0.3, 7.25, 1.8, 3.6),
	"archive": Rect2(2.2, 7.25, 3.4, 3.6),
	"entrance": Rect2(2.7, -0.75, 3.0, 5.4),
	"garage": Rect2(5.8, -0.75, 6.6, 6.6),
	"stairs": Rect2(3.7, 6.0, TURN + 0.8 - 3.7, 1.1),  # only the lower part: the upper one is over the utility room
	"utility": Rect2(8.5, 5.95, 3.9, 1.2),
}
## The rest of the entrance, which goes round the corner of the hall. There is no wall in between.
const NOOK := Rect2(3.7, 4.65, 2.0, 1.2)
## All of the stairs.
const STAIRWELL := Rect2(3.7, 6.0, Rooftop.EXIT - WALL * 0.5 - 3.7, 1.1)
## Each door joins the hall, or the room it is `from`, to a `room`. `x` is the middle of the doorway and `z` the middle of
## the wall. `hinge` is the side it hangs on (-1: the left on a map, 1: the right), `way` where it
## opens to (-1 or 1 along z), and `far` how far, in degrees. One in a wall that runs along z is
## `turned` a quarter: what is said of x is then so of -z, and what is said of z of x.
const DOORS := {
	"control door": {"room": "control", "x": -1.35, "z": 4.7, "hinge": -1, "way": 1, "far": 172.0},
	"bedroom door": {"room": "bedroom", "x": -0.35, "z": 7.2, "hinge": 1, "way": 1, "far": 84.0},
	"bathroom door": {"room": "bathroom", "x": 0.85, "z": 7.2, "hinge": -1, "way": 1, "far": 84.0},
	"archive door": {"room": "archive", "x": 2.75, "z": 7.2, "hinge": -1, "way": 1, "far": 84.0},
	"stair door": {"room": "stairs", "x": 3.65, "z": 6.55, "hinge": -1, "way": 1, "far": 88.0, "turned": true},
	"entrance door": {"room": "entrance", "x": 3.65, "z": 5.3, "hinge": -1, "way": 1, "far": 88.0, "turned": true},
	"garage door": {"room": "garage", "from": "entrance", "x": 5.75, "z": 3.0, "hinge": -1, "way": 1, "far": 172.0, "turned": true},
	"utility door": {"room": "utility", "from": "garage", "x": 10.6, "z": 5.9, "hinge": -1, "way": -1, "far": 172.0},
	"front door": {"room": "outside", "from": "entrance", "x": 4.2, "z": -0.8, "hinge": -1, "way": -1, "far": 88.0},
}
const FRONT := -0.8        ## Beyond this z you are "outside". Where you can walk there is in grounds.gd.
const DOORWAY := Vector2(0.9, 2.05)
const WINDOW: PackedVector2Array = [Vector2(-1.2, -0.8), Vector2(1.2, -0.8)]  ## The one in the control room.
const SLACK := 0.2         ## in_sight() takes openings to be this much wider to each side: walls are thick, and doors have frames.
const PIVOT := 0.035       ## How far the hinges stand out from the wall.
const SWING_SEC := 0.9
const PASSABLE := 1.15     ## A door that is open further than this lets you through, in radians.

const BODY := 0.3          ## How close to things the middle of you gets.
const ELBOW := 0.24        ## A door stops against you at this distance.
const CHAIR := Vector2(0.0, 0.98)
const CHAIR_ROOM := 0.56   ## How close to the middle of the chair you can get.
const CABINET := Rect2(2.94, 9.73, 1.32, 1.12)  ## For the charts, in the archive.
## What stands on the floor. The things themselves are placed in the script of each room.
const FURNITURE: Array[Rect2] = [
	Rect2(-2.6, -0.75, 5.2, 1.15),  # the desk, and the cabinet and the rack beside it
	Rect2(0.5, 3.8, 1.6, 0.85),     # the table for charts
	Rect2(-2.6, 2.0, 0.88, 1.8), Rect2(-2.6, 3.91, 0.44, 0.68),     # the sofa, and the cupboard for coffee
	Rect2(2.3, 2.74, 0.3, 0.92), Rect2(-0.5, 4.54, 0.94, 0.11),     # the bookcase, and the radiator by the door
	Rect2(-2.6, 5.4, 0.45, 1.1), Rect2(0.85, 4.75, 1.3, 0.38),     # the lockers and the bench in the hall
	Rect2(2.7, 0.5, 0.1, 1.0), Rect2(2.7, 2.35, 0.38, 1.3),         # the coat rail with the boots, and the bench by the front door
	Rect2(8.24, 0.12, 1.72, 4.53),  # the terrain car in the garage
	Rect2(8.5, 6.42, 0.98, 0.73), Rect2(11.68, 6.43, 0.72, 0.72),   # the bags, and the tank for hot water
	Rect2(-2.6, 8.84, 0.96, 2.01), Rect2(-1.64, 10.48, 0.45, 0.37),  # the bed and the night stand
	Rect2(-2.6, 7.3, 0.58, 1.0), Rect2(-0.22, 9.1, 0.42, 0.95),     # the wardrobe and the chest of drawers
	Rect2(0.55, 10.13, 0.40, 0.72), Rect2(1.68, 8.05, 0.42, 0.55), Rect2(1.25, 10.0, 0.85, 0.85),  # toilet, basin and shower
	Rect2(0.3, 8.26, 0.62, 0.62),   # the washing machine
	Rect2(5.18, 7.45, 0.42, 3.0), Rect2(2.2, 8.5, 0.5, 1.3), CABINET,  # shelves, rolls and the chart cabinet
]
const TURN := 7.2          ## Halfway up the stairs: from here on (x), you walk on the plan of the roof.
const CM := 100.0  ## The navigation is in centimetres: it counts in whole cells of 1.

## Each of DOORS: whether it is to be `open`, and how far on the way it is (`part`, 0 to 1).
var doors := {}

## Whether a drawer of the cabinet is open, and takes up the floor in front of it.
var is_drawer_out := false:
	set(v):
		if v != is_drawer_out:
			is_drawer_out = v
			_bake()

## Whether the gate to the dishes is open.
var is_gate_open := false:
	set(v):
		if v != is_gate_open:
			is_gate_open = v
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
		var ajar: bool = door in ["control door", "bedroom door", "entrance door"]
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
	for room: Rect2 in ROOMS.values() + [NOOK.grow_side(SIDE_TOP, 0.05)]:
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
	around.add_traversable_outline(_in_cm(Grounds.outline()))
	for block in Grounds.blocks(is_gate_open):
		around.add_obstruction_outline(_in_cm(block))
	_lay(_region, around)


## The same for the roof: all of it but the walls of the stairhouse, which you enter through its door.
func _bake_roof() -> void:
	var around := NavigationMeshSourceGeometryData2D.new()
	around.add_traversable_outline(PackedVector2Array(Array(Rooftop.inside()).map(func(p: Vector2): return p * CM)))
	for wall in Rooftop.house_walls():
		around.add_obstruction_outline(_outline(wall))
	_lay(_roof_region, around)


static func _lay(region: RID, around: NavigationMeshSourceGeometryData2D) -> void:
	var mesh := NavigationPolygon.new()
	mesh.cell_size = 1.0
	mesh.agent_radius = BODY * CM
	NavigationServer2D.bake_from_source_geometry_data(mesh, around)
	NavigationServer2D.region_set_navigation_polygon(region, mesh)


static func _in_cm(points: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(p * CM)
	return out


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
	if is_up:
		is_up = not (_is_under_house(you) and you.x < TURN)
	else:
		is_up = (ROOMS.stairs as Rect2).has_point(you) and you.x > TURN
	return where(you, is_up)


## Whether a place upstairs is on the stairs. The lowest steps have the roof over them, where you can walk too.
static func _is_under_house(p: Vector2) -> bool:
	return STAIRWELL.has_point(p) and p.x > Rooftop.HOUSE.position.x


## The room that a place is in, or "roof".
static func where(p: Vector2, up: bool) -> String:
	if up:
		return "stairs" if _is_under_house(p) else "roof"
	return room_at(p)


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

## The room that a place is in, or "outside". A doorway counts as the room its door leads from: the hall,
## for most of them.
static func room_at(p: Vector2) -> String:
	for room: String in ROOMS:
		if (ROOMS[room] as Rect2).has_point(p):
			return room
	if p.y < FRONT:
		return "outside"
	if NOOK.has_point(p):
		return "entrance"
	for door: String in DOORS:
		if DOORS[door].has("from") and doorway(door).grow(0.001).has_point(p):
			return DOORS[door].from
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
	if p.y < FRONT - WALL * 0.5:
		return true
	for room: Rect2 in ROOMS.values() + [NOOK]:
		if room.has_point(p):
			return true
	for door: String in DOORS:
		if is_passable(door) and doorway(door).grow(0.001).has_point(p):
			return true
	return false


## The two rooms that a door joins.
static func sides(door: String) -> Array:
	return [DOORS[door].get("from", "hall"), DOORS[door].room]


## The rooms that can be in view from `room`: all that you can get to through open doors. The roof
## only shows from the hall, the entrance and the stairs, and from outside, and out of the front
## door, since the rest of the outside of the house goes with it. From outside you see no further than the rooms next to
## the entrance. The windows are only painted on, on that side.
func in_view(room: String) -> Array[String]:
	if room == "roof":
		return in_view("stairs")
	var seen: Array[String] = [room]
	if room == "outside":
		seen.append("roof")
		if doors["front door"].part > 0.0:
			seen.append("entrance")
			for door in ["entrance door", "garage door"]:
				if doors[door].part > 0.0:
					seen.append("hall" if door == "entrance door" else "garage")
		return seen
	for next in seen:  # it grows on the way
		for door: String in DOORS:
			var both := sides(door)
			if doors[door].part > 0.0 and next in both:
				var other: String = both[1 - both.find(next)]
				if not other in seen:
					seen.append(other)
	if "outside" in seen or room == "stairs" or room in ["hall", "entrance"] and "stairs" in seen:
		seen.append("roof")
	return seen


## Those of in_view() that you can really see from `eye`: a straight line has to lead there through the doorways. It may
## say too much, but never too little. `cone` is where you look: the middle of it, and how far you see to either side, as
## angles. "window" is in it if you can see out of the window of the control room, and "roof" if you can see out at the
## top of the stairs.
func in_sight(room: String, eye: Vector2, cone := Vector2(0.0, PI)) -> Array[String]:
	var may := in_view(room)
	var seen: Array[String] = [room]
	if room == "outside":
		seen.append("roof")
	if room == "roof":
		# In through the door at the top of the stairs.
		var into := _narrow(eye, _across(Rooftop.EXIT, STAIRWELL.get_center().y, Rooftop.DOOR.x), cone)
		if into.y > 0.0:
			seen.append("stairs")
			_look("stairs", eye, into, may, seen, [])
	else:
		_look(room, eye, cone, may, seen, [])
	if "roof" in may and not "roof" in seen and ("outside" in seen or "stairs" in seen and (room == "stairs" or _sees_up(eye))):
		seen.append("roof")
	return seen


## Adds what can be seen from `eye` through the doors of `room`. `cone` is how much of the view leads into that room: the
## middle of it, and how far it goes to either side, as angles.
func _look(room: String, eye: Vector2, cone: Vector2, may: Array[String], seen: Array[String], through: Array) -> void:
	if room == "control" and not "window" in seen and _narrow(eye, WINDOW, cone).y > 0.0:
		seen.append("window")
	for door: String in DOORS:
		var both := sides(door)
		if doors[door].part <= 0.0 or door in through or not room in both:
			continue
		var other: String = both[1 - both.find(room)]
		if not other in may:
			continue
		var d: Dictionary = DOORS[door]
		var way := _across(d.x, d.z, DOORWAY.x) if d.has("turned") else PackedVector2Array([Vector2(d.x - DOORWAY.x * 0.5, d.z), Vector2(d.x + DOORWAY.x * 0.5, d.z)])
		var rest := _narrow(eye, way, cone)
		if rest.y <= 0.0:
			continue
		if not other in seen:
			seen.append(other)
		_look(other, eye, rest, may, seen, through + [door])


static func _across(x: float, z: float, wide: float) -> PackedVector2Array:
	return [Vector2(x, z - wide * 0.5), Vector2(x, z + wide * 0.5)]


## The part of `cone` that passes through an opening between two points. The second number is 0 if there is none.
static func _narrow(eye: Vector2, opening: PackedVector2Array, cone: Vector2) -> Vector2:
	if eye.distance_to(Geometry2D.get_closest_point_to_segment(eye, opening[0], opening[1])) < SLACK * 2.0:
		return cone
	var along := (opening[1] - opening[0]).normalized() * SLACK
	var a := wrapf((opening[0] - along - eye).angle() - cone.x, -PI, PI)
	var b := wrapf((opening[1] + along - eye).angle() - cone.x, -PI, PI)
	var from := minf(a, b)
	var to := maxf(a, b)
	if to - from > PI:  # it is behind you, on both sides of straight back
		return cone if to < cone.y or from > -cone.y else Vector2.ZERO
	from = maxf(from, -cone.y)
	to = minf(to, cone.y)
	return Vector2(cone.x + (from + to) * 0.5, (to - from) * 0.5) if to > from else Vector2.ZERO


## Whether you can see out at the top of the stairs from down here. The door is low, so you have to stand close to it.
static func _sees_up(eye: Vector2) -> bool:
	const ABOVE := 0.9  # from your eyes to the top of the door, and more, as they aren't always at the same height
	var to_door := maxf(0.0, Rooftop.DOOR_AT.x - eye.x)
	return to_door * (Rooftop.HEIGHT - 1.64) / (Rooftop.EXIT - eye.x) < ABOVE


## Where a camera looks, for in_sight(). Looking steeply up or down, it sees to every side.
static func cone_of(camera: Camera3D) -> Vector2:
	var ahead := -camera.global_basis.z
	var size := camera.get_viewport().get_visible_rect().size
	var high := tan(deg_to_rad(camera.fov) * 0.5)
	var wide := high * size.x / size.y
	if absf(asin(clampf(ahead.y, -1.0, 1.0))) + atan(high) > deg_to_rad(80.0):
		return Vector2(0.0, PI)
	var middle := Vector2(ahead.x, ahead.z).angle()
	var side := 0.0
	for x: float in [-wide, wide]:
		for y: float in [-high, high]:
			var corner := camera.global_basis * Vector3(x, y, -1.0)
			side = maxf(side, absf(wrapf(Vector2(corner.x, corner.z).angle() - middle, -PI, PI)))
	return Vector2(middle, minf(side + 0.05, PI))
