class_name Power
extends RefCounted
## The cabinet at the foot of the big dish, where its power comes in, from a supply that the station is not on. When that fails, you have to
## put it right: find a fuse for each of the three that blew, and then start everything up again,
## in the right order. All you need to know is on the two cards inside. The spare fuses are not there: the tray
## with them is on a shelf in the utility room of the station, next to the fuse box. You carry it here.
##
## It stands on the gravel in front of the dish; how you get there is in grounds.gd. In here, x and y
## are along its front and up from the ground, and +Z leads out of it, towards you.

signal restored

const AT := Vector2(-25.0, -91.6)       ## The middle of its front: x and z.
const SHELF := Vector3(8.5, 1.12, 6.55) ## The shelf with the spares: the middle of its back, on the end wall of the utility room.
const OPEN := 2.05                      ## How far its two doors open, in radians.
const OPEN_SEC := 0.9

## What hangs on each fuse, in amperes. The smallest that carries the sum is the right one.
const LOADS := [["Cooler", [["compressor", 7], ["fan", 5]]], ["Receiver", [["amplifier", 4], ["clock", 3], ["heater", 2]]], ["Drives", [["turning", 11], ["tipping", 6]]]]
const SPARES := [10, 16, 20, 25]
const LEVERS := ["DRIVES", "RECEIVER", "MAIN", "BRAKE", "COOLER"]  ## From left to right,
const ORDER := ["MAIN", "COOLER", "RECEIVER", "BRAKE", "DRIVES"]   ## and in the order that works.
const HAND := -1           ## Places for a spare fuse: in your hand, in the tray,
const IN_TRAY := -2        ## or the number of a socket.
const WARN_SEC := 2.5


var is_on := true:
	set(v):
		is_on = v
		_show_lamps()
var is_open := false
var held := IN_TRAY        ## The number of the spare in your hand, or IN_TRAY for none.
var tray := "shelf"        ## Where the tray with the spares is: "shelf", "hand" or "cabinet".
var places := [IN_TRAY, IN_TRAY, IN_TRAY, IN_TRAY]
var up: Array[String] = []  ## The levers that are up, in the order you put them there.

var _st: Station
var _root: Node3D
var _cabinet: PowerCabinet
var _part := 0.0
var _layer := 0           ## The render layer of the tray.
var _warned := 0.0        ## Seconds that the lamps still show which fuse is wrong,
var _wrong: Array[int] = []  ## and which.


func _init(station: Station) -> void:
	_st = station


func nodes() -> Array[Node3D]:
	return [_root]


# --- building it ---

func build() -> void:
	_root = Node3D.new()
	_st.add_child(_root)
	_root.position = Vector3(AT.x, _st.height_at(AT), AT.y)
	_cabinet = PowerCabinet.new(_st)
	_cabinet.build(_root)
	Grounds.show_outside(_root)
	Grounds.lamp(_st, _root.position + PowerCabinet.ARM + Vector3(-0.22, 0.10, 0.80), 0.95, 5.5)
	_show_lamps()


## Puts the tray on its shelf, once the rooms are built.
func settle() -> void:
	_place_fuses()


# --- the state of it ---

## The power fails: three fuses are gone, and every lever has dropped.
func fail() -> void:
	is_open = false
	_part = 0.0
	held = IN_TRAY
	tray = "shelf"
	places = [IN_TRAY, IN_TRAY, IN_TRAY, IN_TRAY]
	up.clear()
	_warned = 0.0
	for old in _cabinet.blown:
		old.visible = true
	is_on = false
	_place_fuses()


## Everything as it should be, without you.
func mend() -> void:
	for old in _cabinet.blown:
		old.visible = false
	places = [1, 0, 2, IN_TRAY]
	tray = "cabinet"
	up.assign(ORDER)
	is_on = true
	_place_fuses()


static func load_on(socket: int) -> int:
	return LOADS[socket][1].reduce(func(sum: int, it: Array) -> int: return sum + it[1], 0)


## The number of the spare that belongs in a socket.
static func right_spare(socket: int) -> int:
	for i in SPARES.size():
		if SPARES[i] >= load_on(socket):
			return i
	return -1


func _in_socket(socket: int) -> int:
	return places.find(socket)


## Where the tray is, seen from what it hangs in. Its back leans against the wall behind the shelf.
static func _on_shelf() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, PI * 0.5), SHELF) * Transform3D(Basis(Vector3.RIGHT, -0.32), Vector3(0, 0.063, 0.055))


## The tray and the spares belong to the room they are in, and get their light from its lamps.
func _hang(parent: Node3D, layer: int) -> void:
	if _cabinet.tray.get_parent() == parent and _layer == layer:
		return
	_layer = layer
	for n: Node3D in [_cabinet.tray] + _cabinet.spares:
		n.reparent(parent, false)
		for g: VisualInstance3D in n.find_children("*", "VisualInstance3D", true, false):
			g.layers = layer


func _place_fuses() -> void:
	match tray:
		"shelf":
			_hang(_st._rooms.utility, Quarters.UTILITY)
			_cabinet.tray.transform = _on_shelf()
		"cabinet":
			_hang(_root, Station.OUTSIDE)
			_cabinet.tray.transform = Transform3D(Basis.IDENTITY, PowerCabinet.tray_place())
	for i in _cabinet.spares.size():
		if places[i] == IN_TRAY:
			_cabinet.spares[i].transform = _cabinet.tray.transform.translated_local(PowerCabinet.in_tray(i))
		elif places[i] != HAND:
			_cabinet.spares[i].transform = Transform3D(Basis.IDENTITY, PowerCabinet.in_socket(places[i]))


func _show_lamps() -> void:
	for i in _cabinet.fuse_lamps.size():
		var m := _cabinet.fuse_lamps[i]
		var c := Station.RED if i in _wrong else Color("5fe87c")
		m.albedo_color = c * 0.3
		m.emission = c
		m.emission_energy_multiplier = 1.4 if _warned > 0.0 or "MAIN" in up else 0.05
	for lever: String in _cabinet.lever_lamps:
		_cabinet.lever_lamps[lever].emission_energy_multiplier = 1.4 if lever in up else 0.05


# --- using it ---

func things() -> Array:
	if is_on:
		return []
	var all := ["fuse tray"] if tray == "shelf" else []
	if not is_open:
		return all + ["cabinet doors"]
	if tray != "cabinet":
		all.append("tray place")
	for i in PowerCabinet.SOCKETS.size():
		all.append("socket %d" % i)
	for i in SPARES.size() if tray == "cabinet" else 0:
		all.append("spare %d" % i)
	for lever: String in LEVERS:
		all.append("lever " + lever)
	return all


func has(thing: String) -> bool:
	return thing in ["cabinet doors", "fuse tray", "tray place"] or thing.begins_with("socket ") or thing.begins_with("spare ") or thing.begins_with("lever ")


func box(thing: String) -> AABB:
	if thing == "fuse tray":
		return _on_shelf() * AABB(Vector3(-0.23, -0.07, 0.0), Vector3(0.46, 0.14, 0.05))
	var at := Vector3(0, PowerCabinet.FOOT + PowerCabinet.SIZE.y * 0.5, 0.03)
	var half := Vector3(PowerCabinet.SIZE.x * 0.5, PowerCabinet.SIZE.y * 0.5, 0.03)
	if thing.begins_with("lever "):
		at = Vector3((LEVERS.find(thing.trim_prefix("lever ")) - 2) * 0.205, PowerCabinet.LEVER_Y, PowerCabinet.PLATE + 0.045)
		half = Vector3(0.065, 0.105, 0.03)
	elif thing == "tray place":
		at = PowerCabinet.tray_place() + Vector3(0, 0, 0.02)
		half = Vector3(0.225, 0.065, 0.02)
	elif thing != "cabinet doors":
		var spot: Vector2 = (PowerCabinet.SOCKETS if thing.begins_with("socket ") else PowerCabinet.TRAY)[int(thing[-1])]
		# Not as deep as they are, or one would be in front of the next, seen from the side.
		at = Vector3(spot.x, spot.y, PowerCabinet.PLATE + 0.03)
		half = Vector3(0.050, 0.065, 0.01)
	return AABB(_root.position + at - half, half * 2.0)


## Uses one of them. Returns what happened: "doors", "take", "put", "stuck", "lever", "trip" or "on".
func use(thing: String) -> String:
	if thing == "cabinet doors":
		is_open = true
		return "doors"
	if thing.begins_with("lever "):
		return _pull(thing.trim_prefix("lever "))
	if thing == "fuse tray":
		tray = "hand"
		return "take"
	if thing == "tray place":
		if tray != "hand":
			return "stuck"
		tray = "cabinet"
		_place_fuses()
		return "put"
	if tray == "hand":
		return "stuck"  # your hands are full
	if up:
		# Not with the power on. But the one in your hand can still go back.
		if thing.begins_with("spare ") and held != IN_TRAY:
			_put_back()
			return "put"
		return "stuck"
	var i := int(thing[-1])
	if thing.begins_with("spare "):
		if places[i] == IN_TRAY:
			_put_back()
			_take(i)
			return "take"
		if held == IN_TRAY:
			return "stuck"  # that clip is empty, and so is your hand
		_put_back()
		return "put"
	var here := _in_socket(i)
	if held != IN_TRAY:
		_cabinet.blown[i].visible = false
		places[held] = i
		held = IN_TRAY
		if here >= 0:
			_take(here)
		_place_fuses()
		return "put"
	if here >= 0:
		_take(here)
		return "take"
	if _cabinet.blown[i].visible:
		_cabinet.blown[i].visible = false  # into your pocket
		return "take"
	return "stuck"


func _take(i: int) -> void:
	held = i
	places[i] = HAND
	_place_fuses()


func _put_back() -> void:
	if held != IN_TRAY:
		places[held] = IN_TRAY
		held = IN_TRAY
		_place_fuses()


## A lever goes up if it is its turn, and otherwise all of them drop.
func _pull(lever: String) -> String:
	if lever in up or lever != ORDER[up.size()]:
		up.clear()
		_show_lamps()
		return "trip"
	if lever == "MAIN":
		_wrong.clear()
		for i in PowerCabinet.SOCKETS.size():
			if _in_socket(i) != right_spare(i):
				_wrong.append(i)
		if _wrong:
			_warned = WARN_SEC
			_show_lamps()
			return "trip"
	up.append(lever)
	_show_lamps()
	if up.size() < ORDER.size():
		return "lever"
	_put_back()  # there is nothing to use here after this, so you would never get rid of it
	is_on = true
	restored.emit()
	return "on"


## Moves what is on its way. `eyes` is where you look from: what is in your hands goes with you, and is `shown` while you walk around.
func run(delta: float, eyes: Transform3D, shown := true) -> void:
	_part = move_toward(_part, float(is_open), delta / OPEN_SEC)
	var far := smoothstep(0.0, 1.0, _part) * OPEN
	if _cabinet.doors[0].rotation.y != -far:
		_cabinet.swing(far)
	for lever: String in _cabinet.handles:
		_cabinet.handles[lever].rotation.x = lerpf(_cabinet.handles[lever].rotation.x, -0.62 if lever in up else 0.62, 1.0 - exp(-16.0 * delta))
	if _warned > 0.0:
		_warned -= delta
		if _warned <= 0.0:
			_wrong.clear()
			_show_lamps()
	if tray == "hand":
		_hang(_st, Station.OUTSIDE if _st.room == "outside" else Quarters.LAYERS[_st.room])
		_cabinet.tray.transform = eyes * Transform3D(Basis.from_euler(Vector3(-0.60, 0.0, 0.0)), Vector3(-0.05, -0.250, -0.64))
		_place_fuses()
	for n: Node3D in [_cabinet.tray] + _cabinet.spares:
		n.visible = shown or tray != "hand"
	if held != IN_TRAY:
		_cabinet.spares[held].transform = _root.transform.affine_inverse() * eyes * Transform3D(Basis.from_euler(Vector3(0.35, -0.25, 0.0)), Vector3(0.13, -0.125, -0.34))
