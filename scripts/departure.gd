class_name Departure
extends RefCounted
## The one who has mended the big dish drives home, in the service van, just as you come down to answer the phone:
## from the dish, through the gate, round a tight bend, and out on the road to the coast. It waits until you can see
## it from the window of the control room, but no longer than until you are on the phone.
##
## Both gates stand open until the van is through, and then fall shut behind it. They are hung so that they do. From
## then on they are as they are for the rest of the game: see grounds.gd. The van is back at the dish when the power
## fails there, since the spare fuses are in it: see power.gd.
##
## Places are where things really are, seen from above: x and z. The wheels don't turn, as you are never close.

const START := Vector2(-20.5, -90.5)     ## Where it stands to begin with, and which way,
const START_TURN := -0.87                ## with its nose towards the gate.
const BEND := Vector2(-17.0, -68.0)      ## It swings out over the grass here, or it would not get round. That also takes it into view.
const PANE := Rect2(-1.10, 1.45, 2.2, 0.8)  ## The window of the control room, from the inside: x and y,
const PANE_AT := -0.75                   ## and its z.
const AHEAD := 0.6                       ## You see it if it is no further than this from the middle of your view, in radians.
const LAST := 0.76                       ## How far along the road to the coast you can see it.
const FADE := 14.0                       ## Its lamps go out of sight over this many metres before that.
const WAIT := 2.0                        ## Seconds from when its lamps come on until it drives,
const FASTEST := 7.5                     ## in metres per second,
const GRIP := 1.3                        ## and how hard it brakes, speeds up and corners, in metres per second squared.
const BEHIND := 4.5                      ## How far past a gate its middle is when that begins to fall shut.

var state := "parked"                    ## "parked" by the dish, "ready" to leave, "driving" or "gone".

var _st: Station
var _path := Curve2D.new()
var _speeds := PackedFloat32Array()      ## The most it can do, for every metre.
var _gates := [0.0, 0.0]                 ## How far along the path they are: the one to the dishes, and the farm gate.
var _gone := 0.0                         ## Metres along the path,
var _speed := 0.0
var _t := 0.0


func _init(station: Station) -> void:
	_st = station


## It is about to leave: at the start of a new game.
func prepare() -> void:
	if _path.point_count == 0:
		_plan()
	state = "ready"
	_gone = 0.0
	_speed = 0.0
	_t = 0.0
	_st.grounds.prop_open(true, true)
	_show(true)
	_place()


## Whether you see it through the window, from the control room.
func in_sight(eyes: Transform3D) -> bool:
	var to := _st.van.body.position + Vector3(0, 1.0, 0) - eyes.origin
	var at := eyes.origin + to * ((PANE_AT - eyes.origin.z) / to.z)
	return PANE.has_point(Vector2(at.x, at.y)) and (-eyes.basis.z).angle_to(to) < AHEAD


## Off it goes, unless it already has.
func begin() -> void:
	if state == "ready":
		state = "driving"
		_st.van.lights.visible = true


## It has left, whether you saw it or not.
func finish() -> void:
	state = "gone"
	_st.grounds.prop_open(false, false)
	_show(false)


## It stands by the dish, as it does from when the power fails there.
func come_back() -> void:
	state = "parked"
	_st.grounds.prop_open(false, false)
	_show(true)
	_st.settle_van(Station.VAN_AT, Station.VAN_TURN)


func run(delta: float) -> void:
	if state != "driving":
		return
	_t += delta
	if _t > WAIT:
		var most := _speeds[mini(int(_gone), _speeds.size() - 1)]
		_speed = minf(most, _speed + GRIP * delta)
		_gone += _speed * delta
	if _gone >= _path.get_baked_length():
		finish()
		return
	_st.grounds.prop_open(_gone < _gates[0] + BEHIND, _gone < _gates[1] + BEHIND)
	_place()


func _show(on: bool) -> void:
	_st.van.body.visible = on
	_st.van.lights.visible = false
	_st.power.show_tray(on)
	if not on:
		_st.wilds.shade_van(Vector2.INF, 0.0, 0.0)


func _place() -> void:
	var at := _path.sample_baked(_gone, true)
	var way := _path.sample_baked(_gone + 0.4, true) - _path.sample_baked(maxf(_gone - 0.4, 0.0), true)
	var lit := smoothstep(0.0, FADE, _path.get_baked_length() - _gone) if state == "driving" else 0.0
	_st.van.dim(lit)
	_st.settle_van(at, atan2(way.x, way.y) if _gone > 0.0 else START_TURN, lit)


# --- the way it takes ---

## A curve from one place to the next. Each is [place, which way it goes there], and `pull` says how wide the bends are.
func _bend(from: Array, to: Array, pull: float) -> void:
	var far: float = from[0].distance_to(to[0]) * pull
	if _path.point_count == 0:
		_path.add_point(from[0])
	_path.set_point_out(_path.point_count - 1, from[1] * far)
	_path.add_point(to[0], -to[1] * far)


func _plan() -> void:
	_path.bake_interval = 0.2
	var posts := Grounds.gate_posts()
	var gate := [(posts[0] + posts[1]) * 0.5, Vector2(sin(0.35), cos(0.35))]
	var farm := [Station._road_out(Grounds.FARM_GATE), (Station._road_out(Grounds.FARM_GATE + 0.01) - Station._road_out(Grounds.FARM_GATE - 0.01)).normalized()]
	_bend([START, Vector2(sin(START_TURN), cos(START_TURN))], gate, 0.4)
	_gates[0] = _path.get_baked_length()
	var round_ := [BEND, Vector2(sin(0.35), cos(0.35))]
	_bend(gate, round_, 0.5)
	_bend(round_, farm, 0.5)
	_gates[1] = _path.get_baked_length()
	for i in range(1, 21):
		_path.add_point(Station._road_out(lerpf(Grounds.FARM_GATE, LAST, i / 20.0)))
	# As fast as the bends allow, with time to brake before each.
	var long := ceili(_path.get_baked_length()) + 1
	for i in long:
		var a := _path.sample_baked(maxf(i - 1.5, 0.0), true)
		var b := _path.sample_baked(maxf(i, 1.5), true)
		var c := _path.sample_baked(maxf(i, 1.5) + 1.5, true)
		var turn := absf((b - a).angle_to(c - b)) / 1.5  # in radians per metre
		_speeds.append(minf(FASTEST, sqrt(GRIP / maxf(turn, 0.001))))
	for i in range(long - 2, -1, -1):
		_speeds[i] = minf(_speeds[i], sqrt(_speeds[i + 1] * _speeds[i + 1] + 2.0 * GRIP))
