class_name Station
extends Workshop
## The control room of a radio observatory at night, some time in the 1990s:
## beige plastic, wood laminate, a corkboard, one working fluorescent tube, and
## green fields and mountains outside the window. Built in code, like everything else;
## the mesh recipes are in shapes.gd. The rooms behind it are in quarters.gd, and
## floor_plan.gd says where the rooms and the doors are. The stairs and the roof are in rooftop.gd,
## and what is at the back of the control room in lounge.gd. Many of the things are in models/.
##
## Used only by the intro. Units are metres; the desk faces +Z, towards you.
## Everything that doesn't move is merged by material at the end of _ready(),
## which keeps hundreds of small parts cheap to draw.

## The monitor's glass: centre and size. The camera ends up right in front of it.
const SCREEN_AT := Vector3(0.0, 1.175, -0.2)
const SCREEN_SIZE := Monitor.SCREEN_SIZE

## What the player can use, as boxes to click on. The first is the thing itself.
const USABLE := {
	"phone": [AABB(Vector3(-0.66, 0.74, -0.15), Vector3(0.28, 0.11, 0.28))],
	"bed": [AABB(Vector3(-2.58, 0.25, 8.84), Vector3(0.92, 0.50, 1.98))],
	"computer": [AABB(Vector3(-0.29, 0.74, -0.65), Vector3(0.58, 0.69, 0.52)), AABB(Vector3(-0.24, 0.74, -0.13), Vector3(0.48, 0.05, 0.32))],
	"desk lamp": [AABB(Vector3(-0.86, 1.15, -0.30), Vector3(0.22, 0.18, 0.23)), AABB(Vector3(-1.06, 0.74, -0.44), Vector3(0.20, 0.38, 0.18))],
	"bed lamp": [AABB(Vector3(-1.59, 0.56, 10.57), Vector3(0.23, 0.33, 0.23))],
	"printer": [AABB(Vector3(-2.12, 1.12, -0.56), Vector3(0.58, 0.40, 0.46))],
}
## The lights. The first one of each room is on the ceiling and has a switch by the door.
const ROOM_LIGHTS := {
	"control": ["ceiling light", "desk lamp"], "hall": ["hall light"], "bedroom": ["bedroom light", "bed lamp"],
	"bathroom": ["bathroom light"], "archive": ["archive light"],
	"entrance": ["entrance light"], "garage": ["garage light"], "utility": ["utility light"]}
const LIGHTS := ["ceiling light", "desk lamp", "hall light", "bedroom light", "bed lamp", "bathroom light", "archive light", "entrance light", "garage light", "utility light"]
const LEFT_OFF := ["bathroom light", "archive light", "garage light", "utility light"]  ## Those that nobody left on.
## Where the switches are, on the wall, and how far that is turned: 0 faces away from the window, and PI towards it.
const SWITCHES := {
	"ceiling light": [Vector3(-0.64, 1.2, 4.65), PI], "hall light": [Vector3(-1.06, 1.2, 7.15), PI],
	"bedroom light": [Vector3(-1.06, 1.2, 7.25), 0.0], "bathroom light": [Vector3(1.56, 1.2, 7.25), 0.0],
	"archive light": [Vector3(3.46, 1.2, 7.25), 0.0], "entrance light": [Vector3(5.0, 1.2, 5.85), PI],
	"garage light": [Vector3(5.8, 1.2, 2.32), PI * 0.5], "utility light": [Vector3(11.26, 1.2, 5.95), 0.0]}
const STRIKE_SEC := 1.2    ## From the click of the switch to a steady ceiling light.
const REST_COLOR := Color("8fb0d8")
const REST := 0.42         ## How bright the light from the rest of the sky is,
const HAZE := Color("23465a")  ## and the colour of the haze in it.
const NIGHT_AMBIENT := 0.07  ## What is left of the light from everywhere when all of them are off.

## The cushion on the floor: part of the bed until it is picked up.
const CUSHION := AABB(Vector3(-1.70, 0.0, 10.04), Vector3(0.42, 0.12, 0.42))

const OUTSIDE := 2  ## Render layer of the world beyond the window.
const OVERHEAD := 4  ## Render layer of the ceiling, which the tube doesn't light directly.
const TOP := 0.74   ## Height of the desk.

const PHONE_AT := Vector3(-0.52, TOP, -0.01)
const PHONE_TURN := PI * 16.0 / 180.0
const DRAWER_SHEET := Vector2i(272, 376)  ## Pixels in the sheet for the cards and the tag on the desk.

const SHELF := 1.737  ## Height of the shelf above the filing cabinet.

const SKY := 280.0  ## How far away the clouds are. The stars are further out; see night_sky.gd.
const DOORSTEP := -0.35  ## Height of the ground by the walls,
const RISE := 36.0       ## and how far from them it is down on the plain.
const DISH_AT := Vector2(-30.5, -99.5)  ## The big radio telescope, seen from above: x and z.
const DISH := 11.5       ## The radius of its dish.
const DISHES: Array[Vector2] = [Vector2(-12.7, -111), Vector2(-54, -98)]  ## The two small ones,
const SMALL: Array[float] = [7.5, 6.5]  ## and their radii.
const CAR_AT := Vector2(-20.0, -91.0)
const CAR_TURN := 0.62
const EYES := 1.64  ## As in intro.gd: from this height the outside is drawn as it really looks.
const SCALE := 0.4  ## The land is drawn this small, so that all of the valley fits in the window. What stands on it is at full size.
const TREES: Array[Vector2] = [Vector2(-39, -64), Vector2(-46, -76), Vector2(-49, -70), Vector2(22, -52), Vector2(27, -61)]  ## Birches that were left standing in the clearing, clear of the dishes and the fjord.
const FIELD_FAR := 118.0  ## Beyond this there is only the picture in skyline.gd.
const FLAT := Vector2(-0.92, 0.78)  ## Between these x per metre of distance the ground lies straight ahead. Beyond them it curves around you; see _bend().
const LOT := Vector2(10.5, -5.0)  ## The middle of the gravel in front of the station, where the road ends.
const LOT_SIZE := Vector2(5.0, 4.4)


## The inside of a ceiling fitting, lit by its tube: a point light can't stand in for a long
## tube this close. It adds up the light from the whole tube, as far as the louvre lets it
## through, and mirrors the tube in the metal. Everything is in room space.
const FITTING_SHADER := """
shader_type spatial;
uniform vec3 paint : source_color;
uniform float gloss = 0.1;  // how clearly the tube is mirrored
uniform vec3 tube_at;       // the middle of the tube, which runs along Z
uniform vec3 middle;        // the middle of the fitting, at the height of the ceiling
uniform float level = 0.0;  // how bright the tube is
uniform float reach;        // half the length of the tube
uniform float cell;         // from one blade to the next
uniform float blade_top;    // how far up the louvre goes
uniform float depth;        // how far up the fitting goes
const vec3 TINT = vec3(0.90, 1.0, 0.90);
varying vec3 at;
varying vec3 facing;
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	vec3 n = normalize(facing);
	float up = at.y - middle.y;
	float inside = smoothstep(-0.004, 0.012, up);
	// Which cell of the louvre this is in, stepping off the face of the blade.
	vec3 p = at + n * 0.006;
	float mid = (floor((p.z - middle.z) / cell) + 0.5) * cell + middle.z;
	float side = sign(p.x - middle.x);
	float below = max(blade_top - up, 0.0) / max(tube_at.y - at.y, 0.001);
	// The part of the tube that is seen from here, as distances along it. Further down in
	// the louvre, the blades on both sides hide more of it.
	vec2 seen = vec2(-reach, reach) + tube_at.z - at.z;
	vec2 span = seen;
	if (below > 0.0) {
		vec2 gate = (mid + vec2(-0.5, 0.5) * cell - p.z) / below;
		span = vec2(max(seen.x, gate.x), min(seen.y, gate.y));
	}
	// And only what is in front of the surface.
	vec2 to = tube_at.xy - at.xy;
	float facing_it = dot(n.xy, to);
	if (abs(n.z) > 0.001) {
		float edge = -facing_it / n.z;
		span = n.z > 0.0 ? vec2(max(span.x, edge), span.y) : vec2(span.x, min(span.y, edge));
	} else if (facing_it < 0.0) {
		span = vec2(0.0);
	}
	span.y = max(span.x, span.y);
	// The light from that part of a glowing line, exactly.
	float r2 = dot(to, to) + 0.0001;
	float r = sqrt(r2);
	vec2 d2 = r2 + span * span;
	vec2 even = span / (2.0 * r2 * d2) + atan(span / r) / (2.0 * r2 * r);
	vec2 slant = -0.5 / d2;
	float direct = r * (facing_it * (even.y - even.x) + n.z * (slant.y - slant.x)) * 0.034;
	// The spine keeps it from the other side.
	direct *= mix(1.0, smoothstep(-0.01, 0.01, (p.x + to.x * below - middle.x) * side), step(0.001, below));
	// What the white inside throws around, less of it away from the tube.
	float away = abs(at.x - tube_at.x);
	float fill = inside * mix(0.60, 0.19, smoothstep(0.04, 0.34, away)) * (0.7 + 0.3 * smoothstep(0.0, depth, up));
	// The tube mirrored in the metal, softly: how close the mirrored view passes it.
	vec3 eye = normalize(at - CAMERA_POSITION_WORLD);
	vec3 ray = reflect(eye, n);
	vec2 off = tube_at.xy - at.xy;
	vec2 way = ray.xy / max(length(ray.xy), 0.001);
	float miss = abs(off.x * way.y - off.y * way.x) / 0.022;
	float mirrored = exp(-miss * miss) * step(0.0, dot(off, way)) * step(0.0, side * (tube_at.x - middle.x)) * inside;
	ALBEDO = paint * mix(1.0, 0.42, smoothstep(0.0, depth, up));
	ROUGHNESS = 0.6;
	SPECULAR = 0.2;
	// Rolled off at the top, so that the tube itself still stands out against the white.
	vec3 lit = paint * (direct + fill) * 1.7 + gloss * mirrored;
	EMISSION = TINT * level * 0.9 * (1.0 - exp(-lit / 0.9));
}
"""

## The office chair. 0 faces the desk.
var chair: Node3D

var _glass: ShaderMaterial
var _fitting_mats: Array[ShaderMaterial] = []  ## The insides of the ceiling light that works.

var bed: Bed  ## Which knows how far you have made it.

## What the phone is doing: "ringing", "call" (you are holding the handset) or "idle".
var phone := "ringing":
	set(v):
		phone = v

## How strongly the signal beats right now, 0 to 1. The meters on the rack follow it.
var beat := 0.0

var dishes: Array[Node3D] = []  ## The towers of all three. The first is the big one.
var _dish: Node3D       ## The tower of the big dish, which turns, and
var _dish_head: Node3D  ## the part that tips.
var _printer: Printer
var _telephone: Telephone
var _rang := -10.0  ## When it last rang.
var _leds: Array[Dictionary] = []
## Each of LIGHTS: whether it is `on`, how bright it is now (`level`), when it was last
## `flipped`, its `lights` with their full energy, and the things that glow (see _shine()).
var _lights := {}
var _lit := 1.0  ## How bright the light from everywhere is.
var _switches := {}  ## For the ceiling lights, by the names in LIGHTS.
var _env: Environment
var plan := FloorPlan.new()  ## Where the rooms are, and which doors are open.
## The room you are in. Only what can be in view from there is drawn.
var room := "control"
var charts := Charts.new(self)
var goggles := Goggles.new(self)
var photos := {}  ## The boxes to click on for those on the walls, by their names in Photos.ALL.
var _quarters: Quarters
## How much your eyes are used to the dark outside, 0 to 1.
var outdoors := 0.0
var _seen_outdoors := 0.0
var _land: Array[Node3D] = []  ## What is outside: seen from the window and from the roof.
var _rooms := {}           ## The rooms behind the control room, as nodes to show and hide.
var _control: Array[Node3D] = []  ## Everything in the control room, for the same.
var _leaves := {}          ## The doors.
var _heights := Marshalls.base64_to_raw(Valley.GROUND)
var _woods := Marshalls.base64_to_raw(Valley.WOODS)
var sky := NightSky.new()  ## What is up there, and where.
var grounds := Grounds.new(self)  ## The way to the big dish,
var power := Power.new(self)      ## and where that gets its power.
var front_door: FrontDoor
var wilds := Wilds.new(self)  ## The ground close by, and what grows on it.
var skyline := Skyline.new(sky)  ## The land against it.
var _moon: DirectionalLight3D
var _rest: DirectionalLight3D  ## The light of the rest of the sky.
var _clouds: StandardMaterial3D
## How much of the light outside is left, 0 to 1. It only goes at the end; see nightfall.gd.
var daylight := 1.0
var _seen_daylight := 1.0
var blaze := 0.0               ## And how much light there is from the fires then; see ruin.gd.
var _seen_blaze := 0.0
var is_dead := false           ## Whether the station has lost its power for good.
var _rack: ReceiverRack
var _clock: WallClock
var _exits := ExitSign.new(self)  ## All of the fire exit signs.
var _t := 0.0
var _rng := RandomNumberGenerator.new()
var _way_out := PackedVector2Array()  ## Points along _road_out().


func _ready() -> void:
	super()
	_rng.seed = 1420
	_quarters = Quarters.new(self)
	for light: String in LIGHTS:
		var on := not light in LEFT_OFF
		# All of them start bright, and _dim() turns down those that are off.
		_lights[light] = {"on": on, "level": 1.0, "flipped": -10.0, "lights": [], "glows": []}
	Grounds.dig(land_at)
	_build_room()
	enter_room("roof", Quarters.ROOF)  # the land behind the station goes with it
	enter_room("", 1)
	_build_outside()
	_build_desk()
	_build_monitor()
	ComputerKeyboard.new(self).build(_on_wall(Vector3(-0.015, TOP, 0.085), 0.0))
	ComputerMouse.new(self).build(_on_wall(Vector3(0.42, TOP, 0.16), 0.0))
	DesktopComputer.new(self).build(_on_wall(Vector3(0, TOP, -0.142), 0.0))
	_build_phone()
	_build_clutter()
	chair = _on_wall(Vector3(0, 0, 0.98), 0.0)
	_moving.append(chair)
	OfficeChair.new(self).build(chair)
	_rack = ReceiverRack.new(self)
	_rack.build(_on_wall(Vector3(1.75, 0, -0.35), deg_to_rad(-22)))
	var cabinet := _on_wall(Vector3(-1.85, 0, -0.38), deg_to_rad(18))
	FilingCabinet.new(self).build(cabinet)
	_printer = Printer.new(self)
	_printer.build(_on(cabinet, Vector3(0, FilingCabinet.HEIGHT, 0.05)))
	WallShelf.new(self).build(_on_wall(Vector3(-2.0, SHELF, -0.749), 0.0))
	Binders.new(self).build(_on_wall(Vector3(-2.455, SHELF, -0.606), 0.0))
	Globe.new(self).build(_on_wall(Vector3(-1.655, SHELF, -0.6), 0.0))
	_build_walls()
	_quarters.build()
	Lounge.new(self).build()
	charts.build()
	goggles.build()
	Rooftop.new(self).build()
	_build_lights()
	_merge()
	for part in get_children():
		if part is Node3D and not part is Part and not part is Light3D and not part in charts.nodes() + goggles.nodes() + grounds.nodes() + power.nodes() and not part in _rooms.values():
			var is_land: bool = part == sky or part is Skyline or part in dishes or part is GeometryInstance3D and part.layers == OUTSIDE
			(_land if is_land else _control).append(part)
	_land.append_array(grounds.nodes() + power.nodes())
	charts.settle()
	_settle_papers()
	_warm_up()


## For computers that can't keep up: the same room without shadows.
func lighten() -> void:
	for l: Light3D in find_children("*", "Light3D", true, false):
		l.shadow_enabled = false
	# Without shadows, the walls don't stop light from falling into the next room.
	for light: String in ["ceiling light", "hall light"]:
		_lights[light].lights[0][0].light_cull_mask = 1 if light == "ceiling light" else Quarters.HALL
	wilds.lighten()


## Turns one of LIGHTS on or off. Returns whether it is on now.
func flip(light: String) -> bool:
	var l: Dictionary = _lights[light]
	if is_dead:
		return false
	l.on = not l.on
	l.flipped = _t
	if _switches.has(light):
		_switches[light].press(l.on)
	return l.on


## Opens or closes a door. Returns whether it is to be open now.
func use_door(door: String) -> bool:
	plan.doors[door].open = not plan.doors[door].open
	return plan.doors[door].open


## Moves the doors that are on their way, past you at `you`. Returns those that just closed.
func swing_doors(delta: float, you: Vector2) -> Array[String]:
	var shut := plan.swing(delta, you if not plan.is_up else Vector2.INF)
	for door: String in _leaves:
		var d: Dictionary = FloorPlan.DOORS[door]
		var turn: float = FloorPlan.facing(door) + d.hinge * d.way * plan.angle(door)
		if _leaves[door].rotation.y != turn:  # or its lamps would draw their shadows again
			_leaves[door].rotation.y = turn
			if door == "front door":
				front_door.move_closer(plan.angle(door))
	return shut


## Where a door is now, as a box to click on.
func door_box(door: String) -> AABB:
	var a := FloorPlan.hinge_at(door)
	var b := FloorPlan.edge_at(door, plan.angle(door))
	return AABB(Vector3(a.x, 0.0, a.y), Vector3.ZERO).expand(Vector3(b.x, FloorPlan.DOORWAY.y, b.y)).grow(0.03)


## The box to click on for the switch of a ceiling light.
static func switch_box(light: String) -> AABB:
	return Transform3D(Basis(Vector3.UP, SWITCHES[light][1]), SWITCHES[light][0]) * AABB(Vector3(-0.04, -0.06, 0.0), Vector3(0.08, 0.12, 0.02))


## Hides the rooms that can't be in view.
func _show_rooms() -> void:
	var seen := plan.in_view(room)
	for r: String in FloorPlan.ROOMS:
		if r != "control":
			_rooms[r].visible = r in seen
	_rooms.roof.visible = "roof" in seen
	for part in _land:
		part.visible = "control" in seen or "roof" in seen or "outside" in seen
	for part in _control:
		part.visible = "control" in seen


## How bright the ceiling light is, `t` seconds after it is switched on. The tube tries once
## before it catches: one dim flash, dark again, and then on. No faster: flicker can
## trigger seizures.
static func strike(t: float) -> float:
	if t < 0.6:
		return 0.45 if t > 0.15 and t < 0.24 else 0.0
	return lerpf(0.65, 1.0, smoothstep(0.6, STRIKE_SEC, t))


## Brings the lights to where they were switched. They are dimmed to nothing and not
## hidden, since other sets of lights need other shaders, and compiling those would freeze
## the game for a moment.
func _dim(delta: float) -> void:
	var changed := false
	for light in LIGHTS:
		var l: Dictionary = _lights[light]
		var level: float = move_toward(l.level, float(l.on), delta * 12.0)
		if _switches.has(light) and l.on:
			level = strike(_t - l.flipped)
		if level == l.level:
			continue
		l.level = level
		changed = true
		for source: Array in l.lights:
			source[0].light_energy = source[1] * level
		for g: Dictionary in l.glows:
			g.mat.emission_energy_multiplier = g.energy * level
			g.mat.albedo_color = (g.off as Color).lerp(g.on, level)
	# The light from everywhere is that of the room you are in.
	var own: Array = ROOM_LIGHTS.get(room, [])
	var lit: float = _lights[own[0]].level if own else 0.0 if is_dead else 1.0 - outdoors  # the lamps on the stairs are always on
	if own.size() > 1:
		lit = lit * 0.75 + _lights[own[1]].level * 0.25
	if outdoors != _seen_outdoors:
		_seen_outdoors = outdoors
		sky.adapt(outdoors)
	if lit != _lit or daylight != _seen_daylight or blaze != _seen_blaze:
		_seen_daylight = daylight
		_seen_blaze = blaze
		_lit = move_toward(_lit, lit, delta * 4.0) if warm else lit
		_env.ambient_light_energy = lerpf(NIGHT_AMBIENT * lerpf(0.12, 1.0, daylight), 0.2, _lit)
		# The landscape gets that light too. More moon makes up for it, as if your eyes adapt.
		_moon.light_energy = lerpf(1.2, 0.95, _lit) * daylight
		_rest.light_energy = REST * daylight + 0.75 * blaze
		_rest.light_color = REST_COLOR.lerp(Ruin.FIRE, minf(1.0, blaze * 1.5))
		_env.fog_light_color = Color.BLACK.lerp(HAZE, daylight).lerp(Color("5e1c08"), blaze * 0.8)
		grounds.water.set_shader_parameter("light", daylight)
	if not changed:
		return
	var tube: float = _lights["ceiling light"].level
	var lamp: float = _lights["desk lamp"].level
	_glass.set_shader_parameter("tube", tube)
	for m in _fitting_mats:
		m.set_shader_parameter("level", tube)
	_glass.set_shader_parameter("lamp", lamp)


## Makes a glowing material go on and off with one of LIGHTS. `off` is its colour then.
func _shine(light: String, m: StandardMaterial3D, off: Color) -> StandardMaterial3D:
	_lights[light].glows.append({"mat": m, "energy": m.emission_energy_multiplier, "on": m.albedo_color, "off": off})
	return m


## The phone's lamps go with one ring.
func ring() -> void:
	_rang = _t


## Puts the handset on its way from the phone (0) to your ear (1). `eyes` is where you
## look from: your end of the cord follows you.
func hold_handset(eyes: Transform3D, lift: float) -> void:
	_telephone.hold(eyes, lift)


## What the monitor shows.
func show_on_screen(picture: Texture2D) -> void:
	_glass.set_shader_parameter("tex", picture)


## Turns the big dish to a place in the sky: right ascension in hours, declination in degrees.
func aim_dish(at: Vector2) -> void:
	_aim(_dish, _dish_head, at)


## Turns a telescope to a place in the sky: right ascension in hours and declination.
func _aim(tower: Node3D, head: Node3D, at: Vector2) -> void:
	var way := sky.place(at.x, at.y)
	tower.rotation.y = atan2(way.x, way.z)
	head.rotation.x = minf(acos(way.y), deg_to_rad(86.0))  # it can't look into the ground


## The page with the thread, `part` of the way out of the printer. At 0 only the blank edge
## of the paper shows, ready for what comes next.
func feed(part: float) -> void:
	_printer.feed(part)


## You have sat down for good: the phone is quiet and on its hook, and the monitor
## no longer shows anything by itself.
func leave_be() -> void:
	phone = "idle"
	room = "control"
	outdoors = 0.0
	hold_handset(Transform3D.IDENTITY, 0.0)
	charts.carry(Transform3D.IDENTITY, false)
	goggles.carry(INF, Transform3D.IDENTITY, false)
	show_on_screen(null)


## A star goes out, for the goggles too.
func lose_star(star: String) -> void:
	var way := sky.place(Charts.STARS[star][0], Charts.STARS[star][1])
	var gone := sky.lose(way)
	assert(gone > 0, "%s wasn't there" % star)
	goggles.lose(way)


## Puts more outside, that you see from the same places as the rest of the land.
func add_land(part: Node3D) -> void:
	add_child(part)
	_land.append(part)


## The end: the clouds go as the dark has spread `front` degrees; see nightfall.gd.
func fade_clouds(front: float) -> void:
	_clouds.albedo_color.a = Skyline._thin(front)


## The power goes, and doesn't come back: every lamp in the house and at the dish.
func black_out() -> void:
	is_dead = true
	for light: String in LIGHTS:
		_lights[light].on = false
	for lamp: Light3D in find_children("*", "Light3D", true, false):
		lamp.light_energy = 0.0
	for part: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		var m := part.material_override as StandardMaterial3D
		if m and m.emission_enabled:
			m.emission_energy_multiplier = 0.0
	_exits.face.albedo_color = Color.BLACK


func set_glass_fade(v: float) -> void:
	_glass.set_shader_parameter("fade", v)


func _process(delta: float) -> void:
	_t += delta
	_dim(delta)
	if warm:
		_show_rooms()
	# Its lamps flicker with each ring, and blink slowly during a call.
	var lit := fmod(_t, 0.9) < 0.45 if phone == "call" else phone == "ringing" and _t - _rang < 1.1 and fmod(_t - _rang, 0.18) < 0.11
	_telephone.lamp.emission_energy_multiplier = 1.4 if lit else 0.1
	for led in _leds:
		var is_off: bool = is_dead or led.has("needs_power") and not power.is_on
		led.mat.emission_energy_multiplier = 0.0 if is_off else 1.0 if sin(_t * led.rate + led.phase) > -0.2 else 0.1
	_rack.sway(maxf(0.15, beat), _t, delta)
	_clock.tick(_t)


# --- the room ---

func _build_room() -> void:
	var wall := _grained(Color("b3b196"), "plaster", 5.0)
	# The wall behind the desk, around a window 2.4 m wide.
	_box(Vector3(5.3, 1.36, 0.1), Vector3(0, 0.68, -0.8), wall, null, 0.0)
	_box(Vector3(5.3, 0.4, 0.1), Vector3(0, 2.5, -0.8), wall, null, 0.0)
	_box(Vector3(1.45, 0.94, 0.1), Vector3(-1.925, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(1.45, 0.94, 0.1), Vector3(1.925, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(0.1, 2.7, 5.55), Vector3(-2.65, 1.35, 1.925), wall, null, 0.0)
	_box(Vector3(0.05, 2.7, 5.55), Vector3(2.625, 1.35, 1.925), wall, null, 0.0)
	_quarters.build_wall("control", 2, 2.7, wall)

	_along_walls(_skirting(), 0.0, _mat(Color("6b6250"), 0.6))

	# The panes and the water stain: coloured per vertex, and see-through.
	var film := _flat(Color.WHITE)
	film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_build_window(film)
	_build_blinds()
	_build_trunking()
	_build_carpet()
	var first := _parts.size()
	_build_ceiling(film)
	for i in range(first, _parts.size()):
		_parts[i].layers = OVERHEAD
	_build_radiator(_on_wall(Vector3(-0.08, 0, -0.75), 0.0))


## Skirting: a board with a moulded top.
func _skirting() -> PackedVector2Array:
	var board := PackedVector2Array([Vector2(0.018, 0.0), Vector2(0.018, 0.07), Vector2(0.0145, 0.073)])
	board.append_array(Shapes.arc(Vector2(0.0145, 0.083), 0.007, -1.0, -2.0))
	board.append_array([Vector2(0.006, 0.089), Vector2(0.004, 0.094), Vector2(0.0, 0.096)])
	return board


## Runs a moulding along the wall behind the desk and both side walls.
func _along_walls(profile: PackedVector2Array, y: float, m: Material) -> void:
	_mesh(Shapes.moulding(profile, 5.2), m, Vector3(0, y, -0.75))
	for side in [-1.0, 1.0]:
		_mesh(Shapes.moulding(profile, 5.4), m, Vector3(side * 2.6, y, 1.95)).rotation.y = -side * PI * 0.5


func _build_window(film: Material) -> void:
	var trim := _mat(Color("6b6250"), 0.6)
	var paint := _mat(Color("8b8370"), 0.5)
	var seal := _mat(Color("2b2a26"), 0.6)
	var steel := _mat(Color("b9b6a8"), 0.3)
	# The lining of the opening, and the post in the middle.
	for x in [-1.2, 1.2]:
		_box(Vector3(0.022, 0.96, 0.12), Vector3(x, 1.83, -0.795), trim)
	_box(Vector3(2.4, 0.022, 0.12), Vector3(0, 2.302, -0.795), trim)
	_box(Vector3(0.03, 0.94, 0.09), Vector3(0, 1.83, -0.808), trim, null, 0.005)

	# Moulded casing on the wall: a bead by the opening, a hollow, and a raised back band.
	var casing := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.008, 0.0)])
	casing.append_array(Shapes.arc(Vector2(0.008, 0.006), 0.006, -1.0, 1.0, 5))
	casing.append_array([Vector2(0.01, 0.014), Vector2(0.011, 0.03), Vector2(0.015, 0.044), Vector2(0.021, 0.052)])
	casing.append_array(Shapes.arc(Vector2(0.021, 0.056), 0.004, 0.0, 1.0, 3))
	casing.append_array([Vector2(0.023, 0.062), Vector2(0.023, 0.072), Vector2(0.019, 0.076), Vector2(0.0, 0.076)])
	_mesh(Shapes.moulding(casing, 2.384, Vector2.ONE), trim, Vector3(0, 2.292, -0.75))
	for side in [-1.0, 1.0]:
		var jamb := _mesh(Shapes.moulding(casing, 0.912, Vector2(0, 1) if side < 0 else Vector2(1, 0)), trim,
			Vector3(side * 1.192, 1.836, -0.75))
		jamb.rotation.z = -side * PI * 0.5

	# The sill, with a rounded nose, on a small moulding.
	var sill := PackedVector2Array([Vector2(-0.12, -0.03), Vector2(0.112, -0.03)])
	sill.append_array(Shapes.arc(Vector2(0.112, -0.015), 0.015, -1.0, 1.0, 8))
	sill.append(Vector2(-0.12, 0.0))
	_mesh(Shapes.moulding(sill, 2.62), trim, Vector3(0, 1.38, -0.7))
	var apron := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.013, 0.0), Vector2(0.017, 0.004), Vector2(0.017, 0.036), Vector2(0.013, 0.04)])
	apron.append_array(Shapes.arc(Vector2(0.033, 0.04), 0.02, 2.0, 1.0))
	apron.append(Vector2(0.033, 0.063))
	_mesh(Shapes.moulding(apron, 2.54), trim, Vector3(0, 1.288, -0.75))

	# Two sashes: a rubber seal in the gap around each, and a sloping bead that holds the glass.
	var glass := Vector2(1.1, 0.87)
	var sash := PackedVector2Array([Vector2(0.0, 0.0125), Vector2(0.0, 0.031), Vector2(-0.002, 0.033), Vector2(-0.03, 0.033)])
	var bead := PackedVector2Array([Vector2(-0.03, 0.0), Vector2(-0.016, 0.0), Vector2(-0.0045, 0.009), Vector2(-0.0045, 0.0105)])
	var gap := PackedVector2Array([Vector2(-0.007, 0.009), Vector2(-0.007, 0.014)])
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.6, 1.83, -0.78)
		_frame(glass, at, sash, paint)
		_frame(glass, at, bead, _mat(Color("7c7564"), 0.5))
		_frame(glass, at, gap, seal)
		_frame(glass, at, PackedVector2Array([Vector2(-0.012, 0.032), Vector2(-0.012, 0.038)]), seal)
		# The glass: the room is reflected very faintly, more so towards one corner.
		var pane := _quad(glass, at + Vector3(0, 0, -0.022), film)
		var sheen := PackedColorArray()
		for v: Vector3 in pane.arrays[Mesh.ARRAY_VERTEX]:
			var k := 0.5 + v.x / glass.x * 0.6 + v.y / glass.y * 0.4
			sheen.append(Color(0.62, 0.7, 0.66, 0.012 + 0.06 * k * k))
		pane.arrays[Mesh.ARRAY_COLOR] = sheen
		# A handle on the inner side of each, turned down: shut.
		var handle := at + Vector3(side * -0.5665, -0.02, 0)
		_mesh(Shapes.loft([[0.018, 0.074, 0.008, 0.005], [0.02, 0.076, 0.009, 0.0035], [0.02, 0.076, 0.009, 0.0]], true, false), steel, handle)
		for y in [-0.029, 0.029]:
			_cylinder(0.0028, 0.002, handle + Vector3(0, y, 0.005), _mat(Color("8d8a7e"), 0.3), null, -1.0, 8).rotation.x = PI * 0.5
		_mesh(Shapes.lathe([[0.0085, 0.0], [0.0085, 0.012], [0.0075, 0.02], [0.004, 0.022], [0.0, 0.022]], 16), steel, handle + Vector3(0, 0.004, 0.005)).rotation.x = PI * 0.5
		_mesh(Shapes.loft([[0.0085, 0.074, 0.0035, 0.027, -0.034], [0.0115, 0.077, 0.005, 0.025, -0.034], [0.0115, 0.077, 0.005, 0.019, -0.034], [0.009, 0.0745, 0.0038, 0.017, -0.034]]), steel, handle)


## A Venetian blind, pulled all the way up, so that you can see the sky: the slats lie stacked on the bottom rail.
func _build_blinds() -> void:
	var cream := _mat(BEIGE, 0.5)
	var shade := _mat(BEIGE_DARK, 0.5)
	var cord := _mat(PAPER)
	const Z := -0.727
	var rail := PackedVector2Array([Vector2(-0.024, -0.016), Vector2(0.02, -0.016), Vector2(0.024, -0.013), Vector2(0.024, 0.009),
		Vector2(0.02, 0.012), Vector2(0.018, 0.016), Vector2(-0.024, 0.016)])
	_mesh(Shapes.moulding(rail, 2.35), cream, Vector3(0, 2.274, Z))
	for x in [-1.172, 1.172]:
		_box(Vector3(0.01, 0.036, 0.051), Vector3(x, 2.274, Z), shade)

	# Each slat is thin sheet metal that arches a little from front to back.
	var slat := PackedVector2Array()
	for i in 5:
		var k := 1.0 - i * 0.5
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k)))
	for i in 5:
		var k := i * 0.5 - 1.0
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k) - 0.0011))
	slat.append(slat[0])
	var arrays := Shapes.moulding(slat, 2.34)
	var y := 2.246
	for i in 18:
		_mesh(arrays, shade if i % 2 else cream, Vector3((i * 7 % 5 - 2) * 0.0008, y, Z)).rotation.x = 0.04
		y -= 0.0018
	_mesh(Shapes.loft([[0.05, 0.012, 0.005, -1.17], [0.05, 0.012, 0.005, 1.17]]), cream, Vector3(0, y - 0.005, Z)).rotation.y = PI * 0.5

	# Ladder cords hold the slats.
	for x in [-0.98, -0.34, 0.34, 0.98]:
		for z in [-0.0245, 0.0252]:
			_box(Vector3(0.0022, 2.258 - y, 0.0016), Vector3(x, (2.258 + y) * 0.5, Z + z), cord, null, 0.0)
		_box(Vector3(0.014, 0.007, 0.003), Vector3(x, y - 0.005, Z + 0.025), shade)

	# The wand that tilts the slats, on the left, and the pull cords on the right.
	_box(Vector3(0.012, 0.014, 0.012), Vector3(-1.09, 2.258, Z + 0.028), shade)
	_mesh(Shapes.tube([Vector3(-1.09, 2.262, Z + 0.034), Vector3(-1.09, 2.246, Z + 0.038), Vector3(-1.09, 2.232, Z + 0.036)], 0.0014, 3, 5), _mat(Color("b9b6a8"), 0.3))
	_rod(Vector3(-1.09, 2.236, Z + 0.036), Vector3(-1.086, 1.72, Z + 0.034), 0.0035, _mat(Color("c9c6b4"), 0.3))
	_rod(Vector3(-1.086, 1.735, Z + 0.034), Vector3(-1.0855, 1.69, Z + 0.034), 0.005, _mat(Color("c9c6b4"), 0.3), null, 0.0042)
	_box(Vector3(0.02, 0.008, 0.006), Vector3(1.08, 2.262, Z + 0.026), shade)
	for d in [-0.004, 0.004]:
		_mesh(Shapes.tube([Vector3(1.08 + d, 2.264, Z + 0.029), Vector3(1.083 + d * 1.4, 1.95, Z + 0.036), Vector3(1.08, 1.6, Z + 0.036)], 0.0014, 5, 5), cord)
	_mesh(Shapes.lathe([[0.004, 0.0], [0.0085, 0.002], [0.0088, 0.008], [0.006, 0.026], [0.0035, 0.036], [0.0, 0.037]], 14), cream, Vector3(1.08, 1.566, Z + 0.036))


## Plastic cable trunking behind the desk, painted over with the wall, with sockets in
## it. It ends behind the cabinet and the rack.
func _build_trunking() -> void:
	const Y := 0.9
	var body := _mat(Color("8f8e76"), 0.6)
	var seam := _mat(Color("5e5b4d"), 0.6)
	var middle := Vector3(-0.15, Y, -0.75)
	const LONG := 3.9
	var half := PackedVector2Array([Vector2(0.03, 0.03), Vector2(0.03, 0.033), Vector2(0.036, 0.033), Vector2(0.036, 0.046), Vector2(0.032, 0.05), Vector2(0.0, 0.05)])
	var lid := PackedVector2Array([Vector2(0.03, -0.03), Vector2(0.038, -0.03), Vector2(0.041, -0.027), Vector2(0.041, 0.027), Vector2(0.038, 0.03), Vector2(0.03, 0.03)])
	var profile := PackedVector2Array()
	for i in half.size():
		var q := half[half.size() - 1 - i]
		profile.append(Vector2(q.x, -q.y))
	profile.append_array(lid.slice(1))
	profile.append_array(half.slice(1))
	_mesh(Shapes.moulding(profile, LONG), body, middle)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.006, 0.104, 0.044), middle + Vector3(side * LONG * 0.5, 0, 0.022), body, null, 0.002)
	for y in [-0.0315, 0.0315]:
		_mesh(Shapes.moulding(PackedVector2Array([Vector2(0.0306, y - 0.0015), Vector2(0.0306, y + 0.0015)]), LONG), seam, middle)

	for x in [-0.6585, -0.5815, 0.6215, 0.6985]:
		_socket(Vector3(x, Y, -0.709), self)
	# A single one low on the wall, for the power strip under the desk.
	_box(Vector3(0.082, 0.078, 0.008), Vector3(0.62, 0.32, -0.746), _mat(Color("a7a28a"), 0.5), null, 0.002)
	_socket(Vector3(0.62, 0.32, -0.746), self)
	# Two network outlets beside the desk sockets, one with its shutter pushed in.
	var net := Vector3(0.792, Y, -0.709)
	_box(Vector3(0.074, 0.07, 0.008), net + Vector3(0, 0, 0.003), _mat(Color("bdb89f"), 0.5), null, 0.0025)
	for x in [-0.016, 0.016]:
		_box(Vector3(0.022, 0.024, 0.003), net + Vector3(x, -0.004, 0.0075), _mat(Color("a7a28a"), 0.5))
		_box(Vector3(0.014, 0.011, 0.001), net + Vector3(x, -0.005, 0.0092), _mat(BLACK, 0.6), null, 0.0)
	_box(Vector3(0.05, 0.008, 0.0012), net + Vector3(0, 0.022, 0.0075), _mat(PAPER), null, 0.0)
	# Something is plugged in; its lead drops behind the desk.
	var plug := Vector3(0.6985, Y, -0.6985)
	_mesh(Shapes.lathe([[0.0165, 0.0], [0.0175, 0.003], [0.017, 0.012], [0.012, 0.018], [0.0, 0.019]], 20), _mat(BLACK, 0.4), plug).rotation.x = PI * 0.5
	_mesh(Shapes.tube([plug + Vector3(0, -0.01, 0.012), plug + Vector3(0.001, -0.03, 0.012), plug + Vector3(0.006, -0.09, 0.006), plug + Vector3(-0.004, -0.26, 0.004)], 0.0035, 5), _mat(BLACK, 0.6))


## Carpet tiles, laid with the nap turned a quarter from one to the next.
func _build_carpet() -> void:
	_box(Vector3(5.4, 0.1, 5.6), Vector3(0, -0.0525, 1.95), _mat(Color("252b32")), null, 0.0)
	var naps := [_grained(Color("56616d"), "carpet", 3.4), _grained(Color("525d69"), "carpet", 3.4)]
	naps[0].uv1_scale.x = 2.0
	naps[1].uv1_scale.z = 2.0
	var tile := Shapes.tile(Vector2(0.4975, 0.4975), 0.002)
	var cut := Shapes.tile(Vector2(0.3975, 0.4975), 0.002)  # or it would show in the entrance, on the other side of the wall
	for i in 11:
		for j in 11:
			_mesh(tile if i < 10 else cut, naps[(i + j) % 2], Vector3(-2.5 + i * 0.5 - (0.0 if i < 10 else 0.05), 0, -0.5 + j * 0.5))


## A suspended ceiling: mineral-fibre tiles that hang a little below a metal grid.
func _build_ceiling(film: Material) -> void:
	var metal := _mat(Color("b3b0a0"), 0.5)
	# The dark above the tiles, with openings for the light fittings.
	for r: Rect2 in [Rect2(-3.0, -1.0, 6.0, 1.9), Rect2(-3.0, 2.1, 6.0, 2.9), Rect2(-3.0, 0.9, 1.5, 1.2), Rect2(-0.9, 0.9, 1.8, 1.2), Rect2(1.5, 0.9, 1.5, 1.2)]:
		var mid := r.get_center()
		_box(Vector3(r.size.x, 0.1, r.size.y), Vector3(mid.x, 2.763, mid.y), _mat(Color("4b4a42")), null, 0.0)
	# Whole tiles in the middle, cut ones along the walls.
	var xs := [-2.6, -2.1, -1.5, -0.9, -0.3, 0.3, 0.9, 1.5, 2.1, 2.6]
	var zs := [-0.75, -0.3, 0.3, 0.9, 1.5, 2.1, 2.7, 3.3, 3.9, 4.65]
	for x in xs.slice(1, -1):
		_box(Vector3(0.024, 0.004, 5.4), Vector3(x, 2.7118, 1.95), metal, null, 0.0)
	for z in zs.slice(1, -1):
		# The one at 1.5 stops at the light fittings.
		for run in ([[-2.6, -1.5], [-0.9, 0.9], [1.5, 2.6]] if z == 1.5 else [[-2.6, 2.6]]):
			_box(Vector3(run[1] - run[0], 0.004, 0.024), Vector3((run[0] + run[1]) * 0.5, 2.7115, z), metal, null, 0.0)
	var fibre := _grained(Color("c9c6b4"), "speck", 4.5)
	# Where the light fittings and the vent take the place of tiles.
	var taken := [Vector2i(2, 3), Vector2i(2, 4), Vector2i(6, 3), Vector2i(6, 4), Vector2i(3, 1)]
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			if Vector2i(i, j) in taken:
				continue
			var size := Vector2(xs[i + 1] - xs[i], zs[j + 1] - zs[j])
			_mesh(Shapes.tile(size - Vector2(0.03, 0.03), 0.007), fibre,
				Vector3(xs[i] + size.x * 0.5, 2.702, zs[j] + size.y * 0.5)).rotation.x = PI
	# An angle runs round the walls to carry the edges.
	_along_walls(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.002, 0.0), Vector2(0.002, 0.018), Vector2(0.02, 0.018), Vector2(0.02, 0.022)]), 2.688, metal)

	_light_fitting(Vector3(1.2, 2.712, 1.5), true)
	_light_fitting(Vector3(-1.2, 2.712, 1.5), false)
	_water_stain(Vector3(-0.72, 2.7008, 0.385), film)

	# Air vent: a pressed frame with slanting blades over a dark duct.
	var vent := Node3D.new()
	add_child(vent)
	vent.position = Vector3(-0.6, 2.712, 0.0)
	vent.rotation.x = PI * 0.5
	var pressed := PackedVector2Array([Vector2(-0.001, 0.0), Vector2(0.012, 0.0), Vector2(0.018, 0.006), Vector2(0.018, 0.012), Vector2(0.012, 0.05), Vector2(0.01, 0.054), Vector2(0.0, 0.054)])
	_frame(Vector2(0.46, 0.46), Vector3.ZERO, pressed, _mat(Color("bdbaaa"), 0.5), vent)
	_quad(Vector2(0.47, 0.47), Vector3(0, 0, 0.0025), _mat(Color("191a19")), vent)
	for i in 13:
		_box(Vector3(0.46, 0.03, 0.0016), Vector3(0, -0.21 + i * 0.035, 0.009), _mat(Color("9d9a8b"), 0.5), vent, 0.0).rotation.x = 0.42
	for x in [-0.115, 0.115]:
		_box(Vector3(0.004, 0.46, 0.004), Vector3(x, 0, 0.0165), _mat(Color("bdbaaa"), 0.5), vent, 0.0)
	for x in [-0.255, 0.255]:
		_cylinder(0.005, 0.002, Vector3(x, 0, 0.0165), _mat(Color("8d8a7e"), 0.3), vent, -1.0, 10).rotation.x = PI * 0.5

	# A smoke detector, and a sprinkler head.
	var white := _mat(Color("d5d3c6"), 0.5)
	var alarm := _mesh(Shapes.lathe([[0.056, 0.0], [0.056, 0.01], [0.053, 0.013], [0.05, 0.013], [0.05, 0.017], [0.053, 0.0175],
		[0.051, 0.028], [0.043, 0.036], [0.024, 0.039], [0.022, 0.0375], [0.02, 0.039], [0.0, 0.04]], 24), white, Vector3(0.6, 2.702, 0.0))
	alarm.rotation.x = PI
	_mesh(Shapes.lathe([[0.0505, 0.0], [0.0505, 0.005]], 32), _mat(Color("3a3a36"), 0.6), Vector3(0.6, 2.6895, 0.0)).rotation.x = PI
	_box(Vector3(0.006, 0.003, 0.006), Vector3(0.6, 2.6645, 0.034), _mat(Color("b3261e"), 0.3))
	var brass := _mat(Color("a08a52"), 0.3)
	var head := Vector3(-1.8, 2.702, 0.0)
	_mesh(Shapes.lathe([[0.036, 0.0], [0.034, 0.004], [0.016, 0.007], [0.009, 0.007], [0.009, 0.02], [0.0, 0.021]], 24), white, head).rotation.x = PI
	for x in [-0.009, 0.009]:
		_rod(head + Vector3(x, -0.018, 0), head + Vector3(x * 0.5, -0.045, 0), 0.0018, brass)
	_rod(head + Vector3(0, -0.02, 0), head + Vector3(0, -0.044, 0), 0.0022, _mat(Color("b3261e"), 0.3))
	_cylinder(0.014, 0.002, head + Vector3(0, -0.046, 0), brass, null, -1.0, 16)


## A fluorescent fitting, set into the ceiling in place of two tiles: a white tray with a
## trough over each of two tubes, and an aluminium louvre flush with the tiles.
## In the working one only a single tube still burns.
func _light_fitting(at: Vector3, works: bool) -> void:
	const INSIDE := Vector2(0.54, 1.14)
	const DEEP := 0.115
	const BLADE := 0.045  # how tall the louvre is
	const CELLS := 8
	const TUBE_X := 0.135
	const TUBE_Z := -0.082
	const TUBE_LONG := 1.06
	var fit := Node3D.new()
	add_child(fit)
	fit.position = at
	fit.rotation.x = PI * 0.5  # x across, y along the tubes, z down

	var shader := Shader.new()
	shader.code = FITTING_SHADER
	var coats: Array[ShaderMaterial] = []
	for coat in [[Color("dcdbd0"), 0.06], [Color("c6c8c4"), 0.42]]:
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("paint", coat[0])
		m.set_shader_parameter("gloss", coat[1])
		m.set_shader_parameter("middle", at)
		m.set_shader_parameter("tube_at", at + Vector3(-TUBE_X, -TUBE_Z, 0))
		m.set_shader_parameter("level", 1.0 if works else 0.0)
		m.set_shader_parameter("reach", TUBE_LONG * 0.5)
		m.set_shader_parameter("cell", INSIDE.y / CELLS)
		m.set_shader_parameter("blade_top", BLADE)
		m.set_shader_parameter("depth", DEEP)
		coats.append(m)
	if works:
		_fitting_mats = coats
	var enamel := coats[0]
	var metal := coats[1]

	# The sides, and the narrow rim that shows between the louvre and the grid.
	_frame(INSIDE, Vector3.ZERO, PackedVector2Array([Vector2(-DEEP, 0.0), Vector2(0.003, 0.0), Vector2(0.006, 0.003),
		Vector2(0.006, 0.014), Vector2(0.002, 0.017)]), enamel, fit)
	# A trough over each tube, with a ridge between them.
	var troughs := PackedVector2Array()
	for i in 49:
		var x := i / 48.0 * 2.0 - 1.0
		troughs.append(Vector2(-DEEP + 0.055 * pow(absf(absf(x) * 2.0 - 1.0), 2.2), x * INSIDE.x * 0.5))
	_mesh(Shapes.moulding(troughs, INSIDE.y), enamel, Vector3.ZERO, fit).rotation.z = PI * 0.5

	var dead := _mat(Color("b9bdb4"), 0.3)
	var glow := dead
	if works:
		glow = _glow(Color("e4f7e6"))
		glow.emission_energy_multiplier = 1.4
		_shine("ceiling light", glow, Color("a3a79e"))
	for side in [-1.0, 1.0]:
		var x: float = side * TUBE_X
		var lit: bool = works and side < 0.0
		_cylinder(0.013, TUBE_LONG, Vector3(x, 0, TUBE_Z), glow if lit else dead, fit, -1.0, 20)
		for end in [-1.0, 1.0]:
			if not lit:  # burnt dark at the ends
				_cylinder(0.0132, 0.05, Vector3(x, end * 0.505, TUBE_Z), _mat(Color("55564f"), 0.3), fit, -1.0, 20)
			_cylinder(0.0137, 0.018, Vector3(x, end * 0.537, TUBE_Z), _mat(Color("a4a6a6"), 0.25), fit, -1.0, 20)
			_box(Vector3(0.036, 0.022, 0.05), Vector3(x, end * 0.558, TUBE_Z), enamel, fit)

	# The louvre: blades that taper towards the bottom, and a spine.
	var blade := PackedVector2Array([Vector2(-BLADE, -0.005), Vector2(-0.028, -0.0034), Vector2(-0.012, -0.0022), Vector2(0.002, -0.0016),
		Vector2(0.002, 0.0016), Vector2(-0.012, 0.0022), Vector2(-0.028, 0.0034), Vector2(-BLADE, 0.005)])
	for i in range(1, CELLS):
		_mesh(Shapes.moulding(blade, INSIDE.x), metal, Vector3(0, (float(i) / CELLS - 0.5) * INSIDE.y, 0), fit)
	_mesh(Shapes.moulding(blade, INSIDE.y), metal, Vector3(0, 0, 0.0005), fit).rotation.z = PI * 0.5


## An old leak that spread from the edge of a tile: pale, with a tide line where it dried.
func _water_stain(at: Vector3, m: Material) -> void:
	const R := 0.15
	var stain := Shapes.lathe([[R, 0.0], [R * 0.93, 0.0], [R * 0.8, 0.0], [R * 0.55, 0.0], [0.0, 0.0]], 40)
	var verts: PackedVector3Array = stain[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	for i in verts.size():
		var k := Vector2(verts[i].x, verts[i].z).length() / R
		var a := atan2(verts[i].z, verts[i].x)
		colors.append(Color(0.24, 0.18, 0.09, 0.0 if k > 0.98 else (0.3 if k > 0.9 else (0.11 if k > 0.6 else 0.15))))
		verts[i] *= 1.0 + 0.12 * sin(a * 2.0 + 0.6) + 0.06 * sin(a * 3.0) + 0.02 * sin(a * 7.0 + 1.0)
		verts[i].z = minf(verts[i].z, 0.055)  # it stops at the edge of the tile
	stain[Mesh.ARRAY_VERTEX] = verts
	stain[Mesh.ARRAY_COLOR] = colors
	_mesh(stain, m, at).rotation.x = PI


## A steel panel radiator under the window, with its valve and pipes.
func _build_radiator(n: Node3D) -> void:
	var enamel := _mat(Color("b9b5a2"), 0.5)
	var shade := _mat(Color("8f8b7a"), 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	var at := Vector3(0, 0.33, 0.095)
	# Flutes are pressed into the panel, fading out towards the flat rim.
	var rows: Array[PackedVector3Array] = []
	for r in [[-0.21, -0.012, 0.0], [-0.206, -0.002, 0.0], [-0.178, 0.0, 0.0], [-0.16, 0.0, 1.0],
			[0.16, 0.0, 1.0], [0.178, 0.0, 0.0], [0.206, -0.002, 0.0], [0.21, -0.012, 0.0]]:
		var row := PackedVector3Array()
		for i in 18 * 4 + 1:
			var wave := 1.0 if i % 4 > 1 else 0.0
			row.append(Vector3(-0.48 + i / 72.0 * 0.96, float(r[1]) - 0.009 * wave * float(r[2]), r[0]))
		rows.append(row)
	_mesh(Shapes.grid(rows), enamel, at, n).rotation.x = PI * 0.5
	_box(Vector3(0.958, 0.41, 0.012), at + Vector3(0, 0, -0.056), shade, n)
	# Covers at the sides.
	for side in [-1.0, 1.0]:
		_box(Vector3(0.004, 0.4, 0.066), at + Vector3(side * 0.481, 0, -0.033), enamel, n, 0.0015)
	# Valve with a numbered head on the left, bleed screw on the right, pipes into the floor.
	for side in [-1.0, 1.0]:
		var x: float = at.x + side * 0.51
		_rod(Vector3(at.x + side * 0.48, 0.15, at.z - 0.03), Vector3(x, 0.15, at.z - 0.03), 0.009, chrome, n)
		_rod(Vector3(x, 0.0, at.z - 0.03), Vector3(x, 0.165, at.z - 0.03), 0.0075, enamel, n)
		_cylinder(0.013, 0.026, Vector3(x, 0.15, at.z - 0.03), chrome, n, -1.0, 6)
		_mesh(Shapes.lathe([[0.02, 0.0], [0.019, 0.004], [0.009, 0.006]], 16), enamel, Vector3(x, 0.0, at.z - 0.03), n)
	_mesh(Shapes.lathe([[0.012, 0.0], [0.017, 0.004], [0.019, 0.01], [0.019, 0.042], [0.016, 0.047], [0.0, 0.048]], 20), _mat(PAPER, 0.5), Vector3(at.x - 0.51, 0.165, at.z - 0.03), n)
	_cylinder(0.0194, 0.003, Vector3(at.x - 0.51, 0.18, at.z - 0.03), _mat(Color("4d4b44"), 0.6), n, -1.0, 20)
	_cylinder(0.006, 0.012, at + Vector3(0.49, 0.18, -0.03), chrome, n, -1.0, 6).rotation.z = PI * 0.5


# --- beyond the window ---
# Ravnmoen, a plain above a fjord, on a scale of 2 : 5. The place is invented: tools/make_valley.py
# shapes it, and the view beyond it.

## Height of the ground, where _bend() moves this place to.
func _field(x: float, z: float) -> float:
	var at := _bend(Vector3(x, 0, z))
	return height_at(Vector2(at.x, at.z))


## The same for where a place really is.
func height_at(at: Vector2) -> float:
	return Grounds.carve(at, land_at(at))


## And without the river.
func land_at(at: Vector2) -> float:
	# The house stands on a low rise, so that you step out of the door and not off a cliff.
	var gap := INF
	for wing in Rooftop.WINGS:
		gap = minf(gap, at.distance_to(at.clamp(wing.position, wing.end)))
	var land := EYES - Valley.EYES * SCALE + _ground_at(Skyline.on_map(at.x, at.y)) * SCALE \
		+ sin(at.x * 0.17 - at.y * 0.13 + 2.0) * 0.10 + sin(at.x * 0.31 + at.y * 0.23) * 0.06
	return lerpf(DOORSTEP, land, smoothstep(1.0, RISE, gap))


## The height of a place at full size, in metres above the ground at the station. Smooth between the points.
func _ground_at(at: Vector2) -> float:
	var x := clampf(at.x / Valley.SPACE + Valley.GRID, 1.0, Valley.GRID * 2 - 1.0)
	var y := clampf(-at.y / Valley.SPACE + Valley.GRID, 1.0, Valley.GRID * 2 - 1.0)
	var i := roundi(x)
	var j := roundi(y)
	var u := x - i
	var v := y - j
	var across := [0.5 * (0.5 - u) * (0.5 - u), 0.75 - u * u, 0.5 * (0.5 + u) * (0.5 + u)]
	var down := [0.5 * (0.5 - v) * (0.5 - v), 0.75 - v * v, 0.5 * (0.5 + v) * (0.5 + v)]
	var sum := 0.0
	for k in 3:
		var row := (clampi(j + k - 1, 0, Valley.GRID * 2) * (Valley.GRID * 2 + 1) + i - 1) * 2
		sum += down[k] * (across[0] * _heights.decode_s16(row) + across[1] * _heights.decode_s16(row + 2) + across[2] * _heights.decode_s16(row + 4))
	return sum * 0.01


## Whether woods grow in a place.
func _is_wood(x: float, z: float) -> bool:
	var at := Skyline.on_map(x, z) / Valley.SPACE
	var i := clampi(roundi(at.x) + Valley.GRID, 0, Valley.GRID * 2)
	var j := clampi(roundi(-at.y) + Valley.GRID, 0, Valley.GRID * 2)
	return _woods[j * (Valley.GRID * 2 + 1) + i] > 0


## How far a place is outside the clearing, or less than 0 for inside it.
func _from_clearing(at: Vector2) -> float:
	var gap := INF
	# [from, to, how far it reaches to either side]
	for part in [[Vector2(2, -18), Vector2(-12, -52), 19.0], [Vector2(-12, -52), DISH_AT, 14.0], [DISH_AT, DISHES[0], 8.0], [DISH_AT, DISHES[1], 8.0], [DISHES[0], DISHES[0], 11.0], [DISHES[1], DISHES[1], 10.0]]:
		gap = minf(gap, at.distance_to(Geometry2D.get_closest_point_to_segment(at, part[0], part[1])) - part[2])
	gap += 2.2 * sin(at.x * 0.23 + 1.0) + 1.8 * sin(at.y * 0.31 + at.x * 0.1)
	return minf(gap, _from_road_out(at) - 4.0)


func _build_outside() -> void:
	_build_sky()
	add_child(skyline)
	wilds.build()
	var first := _parts.size()
	_build_dish(DISH_AT, DISH, true)
	for i in DISHES.size():
		_build_dish(DISHES[i], SMALL[i], false)
	_build_car(CAR_AT, CAR_TURN)
	grounds.build()
	power.build()
	for i in range(first, _parts.size()):
		_parts[i].layers = OUTSIDE

	# Moonlight, for the landscape only.
	var moon := DirectionalLight3D.new()
	_moon = moon
	moon.light_color = Color("b4cdea")
	moon.light_energy = 0.95
	moon.light_cull_mask = OUTSIDE | Quarters.ROOF
	moon.basis = Basis.looking_at(-sky.moon)
	add_child(moon)
	# The moon is on the far side of everything you see, so what faces you gets its light from the
	# rest of the sky.
	var rest := DirectionalLight3D.new()
	rest.light_color = REST_COLOR
	rest.light_energy = REST
	_rest = rest
	rest.light_cull_mask = OUTSIDE | Quarters.ROOF
	rest.basis = Basis.looking_at(Vector3(0.45, -0.75, -0.6))
	add_child(rest)


func _build_sky() -> void:
	# The stars, the planets, the moon and the Milky Way.
	add_child(sky)
	var face := _drawn(Vector2i(96, 96), sky.draw_moon, false)
	face.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	face.render_priority = 1
	sky.hang_moon(face)
	_rng.state = 648950743191014450  # the rest of the room follows on from here

	# Thin clouds, made of blurred spots.
	var soft := _flat(Color.WHITE)
	_clouds = soft
	soft.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.4)
	soft.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var dust := RandomNumberGenerator.new()
	dust.state = -7679215858106198982
	var moon_x := sky.moon.x / -sky.moon.z * SKY
	# [x, y, length, how many wisps]
	for bank in [[34, 23.5, 50, 9], [-14, 31.5, 36, 6], [-120, 30, 70, 11], [-196, 23, 60, 8], [96, 33, 70, 9], [-60, 20.5, 40, 6]]:
		for i in int(bank[3]):
			var k := dust.randf_range(-0.5, 0.5)
			var at := Vector3(bank[0] + k * bank[2], bank[1] + 11.0 + k * 1.5 + dust.randfn(0.0, 0.7), 11 - SKY + i * 0.02)
			var lit := exp(-absf(at.x - moon_x) / 38.0)
			_soft(soft, Vector2(bank[2] * dust.randf_range(0.3, 0.75), dust.randf_range(0.9, 2.4)), at,
				Color(0.3, 0.42, 0.52, 0.16).lerp(Color(0.72, 0.82, 0.88, 0.26), lit))
	var more := RandomNumberGenerator.new()
	more.seed = 14
	for bank in [[-330, 27, 70, 9], [-430, 21, 60, 8], [-500, 33, 60, 7], [270, 24, 60, 8], [370, 31, 70, 9], [460, 22, 50, 6]]:
		for i in int(bank[3]):
			var at := Vector3(bank[0] + more.randf_range(-0.5, 0.5) * bank[2], bank[1] + 11.0 + more.randfn(0.0, 0.8), 11 - SKY + i * 0.02)
			_soft(soft, Vector2(bank[2] * more.randf_range(0.3, 0.75), more.randf_range(0.9, 2.4)), at, Color(0.3, 0.42, 0.52, 0.16))


func _soft(m: Material, dims: Vector2, at: Vector3, c: Color, turn := 0.0) -> void:
	var spot := _quad(dims, _bend(at), m)
	spot.rotation = Vector3(0, -_bend_turn(at), turn)
	_paint(spot, c)


func _paint(part: Part, c: Color) -> void:
	var colors := PackedColorArray()
	colors.resize((part.arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	colors.fill(c)
	part.arrays[Mesh.ARRAY_COLOR] = colors


## Everything outside is laid out as if the valley went straight on to both sides. Walking to
## the side of the room shows you a lot of that, at a steep angle. So beyond FLAT it is bent
## around the room, and what is there stays as far away as it is ahead.
static func _bend(at: Vector3) -> Vector3:
	var turn := _bend_turn(at)
	if turn == 0.0:
		return at
	var edge := FLAT.x if turn < 0.0 else FLAT.y
	var way := atan(edge) + turn
	var far := -at.z * sqrt(1.0 + edge * edge)
	return Vector3(sin(way) * far, at.y, -cos(way) * far)


## How far around that turns something, in radians: 0 for what is ahead.
static func _bend_turn(at: Vector3) -> float:
	if at.z > -1.0:
		return 0.0
	var line := at.x / -at.z
	var edge := clampf(line, FLAT.x, FLAT.y)
	return (line - edge) / (1.0 + edge * edge)


## The other way: where what is at a place in the end was before it was bent. Both are x and z.
static func _unbend(at: Vector2) -> Vector2:
	var way := atan2(at.x, -at.y)
	var edge := tan(clampf(way, atan(FLAT.x), atan(FLAT.y)))
	var ahead := at.length() / sqrt(1.0 + edge * edge)
	return Vector2(edge + (way - atan(edge)) * (1.0 + edge * edge), -1.0) * ahead


func _on_ground(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, _field(at.x, at.y) + up, at.y)


## A radio telescope with a dish of radius `r`. They all aim at the same spot in the sky.
## `fine` is for the big one near you: smoother, with a full frame, a railing and a lamp.
func _build_dish(at: Vector2, r: float, fine: bool) -> void:
	var white := _mat(Color("e6eaea"))
	var grey := _mat(Color("a9b2b6"))
	var dark := _mat(Color("6d787e"))
	var segs := 48 if fine else 24
	# Everything below is for a dish of radius 1.
	var tower := Node3D.new()
	add_child(tower)
	dishes.append(tower)
	tower.position = _on_ground(at, -0.05)
	tower.scale = Vector3.ONE * r
	_mesh(Shapes.lathe([[0.46, -0.1], [0.46, 0.05], [0.43, 0.07], [0.0, 0.07]], segs), dark, Vector3.ZERO, tower)
	_mesh(Shapes.lathe([[0.3, 0.07], [0.3, 0.1], [0.21, 0.22], [0.18, 0.58], [0.25, 0.62], [0.25, 0.67], [0.0, 0.67]], segs), white, Vector3.ZERO, tower)
	# Two arms carry the axle that the dish tips on.
	for x in [-0.2, 0.2]:
		_box(Vector3(0.05, 0.1, 0.34), Vector3(x, 0.71, 0), grey, tower, 0.01)
		for z in [-0.15, 0.15]:
			_rod(Vector3(x, 0.72, z), Vector3(x, 1.1, 0), 0.032, white, tower)
		var hub := _cylinder(0.075, 0.09, Vector3(x, 1.1, 0), grey, tower, -1.0, 16)
		hub.rotation.z = PI * 0.5
	var head := Node3D.new()
	tower.add_child(head)
	head.position = Vector3(0, 1.1, 0)
	_aim(tower, head, Console.TARGET)
	var axle := _cylinder(0.04, 0.44, Vector3.ZERO, dark, head, -1.0, 10)
	axle.rotation.z = PI * 0.5
	_mesh(Shapes.lathe([[0.0, -0.06], [0.15, -0.06], [0.24, 0.1], [0.24, 0.16]], 20), grey, Vector3.ZERO, head)
	for x in [-0.09, 0.09]:
		_box(Vector3(0.05, 0.34, 0.07), Vector3(x, -0.2, -0.04), grey, head, 0.01)
	_box(Vector3(0.28, 0.13, 0.16), Vector3(0, -0.4, -0.04), dark, head, 0.02)

	# The bowl: panels in slightly different whites, with dark seams between the rings of them.
	var base := 0.16
	var curve := func(k: float) -> float: return base + k * k * 0.29
	var rings := [1.0, 0.8, 0.79, 0.58, 0.57, 0.34, 0.33, 0.12, 0.0]
	var bowl := Shapes.lathe(rings.map(func(k: float) -> Array: return [k, curve.call(k)]), segs)
	var tones := PackedColorArray()
	for k in rings.size() - 1:
		for i in segs:
			var c := Color("9aa3a6") if k % 2 else Color("f2f4f2").darkened(0.045 * ((i / 2 + k / 2) % 2) + 0.03 * ((i * 7 + k * 5) % 3) * 0.5)
			c = c.darkened(0.1 + 0.1 * cos(i * TAU / segs - 2.2))  # a little rounder than the moon alone makes it
			for v in 6:
				tones.append(c)
	bowl[Mesh.ARRAY_COLOR] = tones
	_mesh(bowl, _mat(Color.WHITE), Vector3.ZERO, head)
	_mesh(Shapes.lathe([[0.2, base - 0.01], [0.5, curve.call(0.5) - 0.03], [0.78, curve.call(0.78) - 0.03], [1.0, curve.call(1.0) - 0.03],
		[1.012, curve.call(1.0) - 0.025], [1.012, curve.call(1.0) + 0.004], [1.0, curve.call(1.0)]], segs), grey, Vector3.ZERO, head)
	# Behind it, a frame of ribs and rings.
	var ribs := 16 if fine else 8
	var spoke := func(i: int, k: float, y: float) -> Vector3:
		return Vector3(cos(i * TAU / ribs) * k, y, sin(i * TAU / ribs) * k)
	for i in ribs:
		var knee: Vector3 = spoke.call(i, 0.58, curve.call(0.58) - 0.19)
		_rod(spoke.call(i, 0.2, base - 0.12), knee, 0.011, white, head)
		_rod(knee, spoke.call(i, 0.95, curve.call(0.95) - 0.04), 0.011, white, head)
		if fine:
			_rod(knee, spoke.call(i, 0.58, curve.call(0.58) - 0.03), 0.009, white, head)
			_rod(knee, spoke.call(i + 1, 0.58, curve.call(0.58) - 0.19), 0.009, white, head)
	# Four legs hold the receiver where the bowl focuses.
	for i in 4:
		var a := (i + 0.5) * PI * 0.5
		_rod(Vector3(cos(a) * 0.6, curve.call(0.6), sin(a) * 0.6), Vector3(cos(a) * 0.06, 0.96, sin(a) * 0.06), 0.017, white, head)
	_cylinder(0.075, 0.12, Vector3(0, 0.98, 0), white, head, -1.0, 14)
	_mesh(Shapes.lathe([[0.0, 0.86], [0.05, 0.86], [0.1, 0.92]], 14), grey, Vector3.ZERO, head)
	_mesh(Shapes.lathe([[0.05, 0.16], [0.09, 0.2], [0.06, 0.36], [0.0, 0.36]], 14), grey, Vector3.ZERO, head)
	if not fine:
		_moving.append(tower)
	else:
		_dish = tower
		_dish_head = head
		_moving.append_array([tower, head])
		# The red lamp that warns aircraft, on top of the receiver. It blinks slowly.
		var red := _glow(RED)
		_ball(0.028, Vector3(0, 1.07, 0), red, head, 10)
		_leds.append({"mat": red, "rate": 1.6, "phase": 0.0, "needs_power": true})
		# A door and a small light window in the tower, and a railing round the platform.
		for d in [[0.07, 0.23, 0.13, 0.235], [0.05, 0.05, 0.47, 0.19]]:
			var side := Vector3(-0.42, 0, 0.9).normalized()
			_box(Vector3(d[0] * 1.3, d[1], 0.06), side * (d[3] - 0.005) + Vector3(0, d[2] + d[1] * 0.35, 0), dark, tower, 0.0).rotation.y = atan2(side.x, side.z)
		for i in 12:
			var p := Vector3(cos(i * TAU / 12) * 0.25, 0.67, sin(i * TAU / 12) * 0.25)
			var q := Vector3(cos((i + 1) * TAU / 12) * 0.25, 0.76, sin((i + 1) * TAU / 12) * 0.25)
			_rod(p, Vector3(p.x, 0.76, p.z), 0.006, white, tower)
			_rod(Vector3(p.x, 0.76, p.z), q, 0.006, white, tower)


## Somebody's estate car. `turn` 0 has its nose towards you.
func _build_car(at: Vector2, turn: float) -> void:
	var car := Node3D.new()
	add_child(car)
	car.position = _on_ground(at)
	car.rotation.y = turn
	car.scale = Vector3.ONE / SCALE  # modelled at the scale of the land
	var paint := _mat(Color("8a4d45"))
	var glass := _mat(Color("3a4c5a"))
	var black := _mat(Color("2a2d2f"))
	# [width, height, corner, z, y of the middle]
	_mesh(Shapes.loft([[0.6, 0.13, 0.04, 0.92, 0.2], [0.68, 0.2, 0.05, 0.86, 0.225], [0.7, 0.25, 0.05, 0.4, 0.245], [0.7, 0.27, 0.05, -0.84, 0.255], [0.64, 0.2, 0.05, -0.9, 0.24]]), paint, Vector3.ZERO, car)
	_mesh(Shapes.loft([[0.62, 0.02, 0.009, 0.42, 0.37], [0.56, 0.2, 0.05, 0.12, 0.46], [0.56, 0.21, 0.05, -0.74, 0.465], [0.6, 0.02, 0.009, -0.87, 0.38]]), glass, Vector3.ZERO, car)
	_box(Vector3(0.5, 0.025, 0.88), Vector3(0, 0.572, -0.32), paint, car, 0.01)
	for x in [-1.0, 1.0]:
		for z in [0.1, -0.2, -0.5, -0.78]:
			_rod(Vector3(x * 0.335, 0.37, z + (0.2 if z > 0.0 else 0.0)), Vector3(x * 0.265, 0.565, z), 0.015, paint, car)
		_rod(Vector3(x * 0.21, 0.61, 0.0), Vector3(x * 0.21, 0.61, -0.68), 0.01, black, car)
		_box(Vector3(0.05, 0.04, 0.05), Vector3(x * 0.38, 0.4, 0.26), black, car, 0.0)
		_box(Vector3(0.012, 0.025, 1.5), Vector3(x * 0.352, 0.22, 0.0), black, car, 0.0)
		for z in [0.56, -0.56]:
			for part in [[0.13, 0.1, 0.0, black], [0.075, 0.104, 0.0, _mat(Color("a9b2b6"))]]:
				var wheel := _cylinder(part[0], part[1], Vector3(x * 0.305, 0.13, z), part[3], car, -1.0, 14)
				wheel.rotation.z = PI * 0.5
		_box(Vector3(0.14, 0.07, 0.08), Vector3(x * 0.22, 0.24, 0.91), _mat(Color("dfe5e2")), car, 0.0)
		_box(Vector3(0.08, 0.13, 0.02), Vector3(x * 0.27, 0.27, -0.9), _mat(Color("8f2f28")), car, 0.0)
	_box(Vector3(0.26, 0.06, 0.08), Vector3(0, 0.24, 0.92), black, car, 0.0)
	_box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, 0.92), black, car, 0.01)
	_box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, -0.91), black, car, 0.01)
	_box(Vector3(0.2, 0.045, 0.05), Vector3(0, 0.155, 0.98), _mat(Color("dcdac8")), car, 0.0)


## The gravel road, from the field in front of the window to the dish: k runs from 0 to 1.
static func _road(k: float) -> Vector2:
	return Vector2(6, -24).bezier_interpolate(Vector2(2, -44), Vector2(-34, -44), DISH_AT + Vector2(3, 9), k)


## Halfway to the dish another road branches off, to the coast: this far on it leaves the plain. It
## goes on from the same place in ROADS in tools/make_valley.py.
static func _road_out(k: float) -> Vector2:
	return _road(0.5).bezier_interpolate(Vector2(-29, -61), Vector2(-66, -84), Vector2(-92, -118), k)


## How far a place is from that.
func _from_road_out(at: Vector2) -> float:
	if at.x > 0.0:
		return INF
	if _way_out.is_empty():
		for i in 11:
			_way_out.append(_road_out(i / 10.0))
	var gap := INF
	for i in 10:
		gap = minf(gap, at.distance_to(Geometry2D.get_closest_point_to_segment(at, _way_out[i], _way_out[i + 1])))
	return gap


## Points along the road, from the station to the edge of the plain.
func _road_from_station() -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 24:
		points.append(LOT.bezier_interpolate(Vector2(10, -13), Vector2(8, -14), _road(0.0), i / 24.0))
	for i in 20:
		points.append(_road(i / 40.0))
	for i in 61:
		points.append(_road_out(i / 60.0))
	return points


# --- the desk and what is on it ---

func _build_desk() -> void:
	# 1.1 m deep: a tube monitor needs that much to stand at a comfortable distance.
	# The laminate lies in a band of dark plastic that goes round the edge.
	var laminate := _grained(Color("966844"), "wood", 1.0)
	laminate.albedo_texture = Shapes.laminate()
	laminate.roughness = 0.5
	laminate.uv1_scale = Vector3(1 / 2.4, 1 / 1.2, 1 / 1.2)
	laminate.uv1_offset = Vector3(0.5, 0.5, 0.6)
	var steel := _mat(Color("605d52"), 0.5)
	var fold := _mat(Color("716d60"), 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	var edge := _mat(Color("38281c"), 0.6)
	var flat := Vector3(-PI * 0.5, 0, 0)
	_mesh(Shapes.loft([[2.293, 1.105, 0.0165, 0.0], [2.293, 1.105, 0.0165, -0.004]], true, false), laminate, Vector3(0, TOP, -0.119)).rotation = flat
	_mesh(Shapes.loft([[2.293, 1.105, 0.0165, -0.0006], [2.297, 1.109, 0.0185, -0.0006], [2.300, 1.112, 0.020, -0.0028], [2.300, 1.112, 0.020, -0.0365],
		[2.296, 1.108, 0.018, -0.0395]], false), edge, Vector3(0, TOP, -0.119)).rotation = flat

	# Steel under it: a panel at each end, between two posts on levelling feet.
	for x: float in [-1.1, 1.1]:
		for z: float in [-0.6, 0.35]:
			_box(Vector3(0.05, 0.673, 0.05), Vector3(x, 0.3635, z), steel, null, 0.009)
			_mesh(Shapes.lathe([[0.021, 0.0], [0.021, 0.006], [0.017, 0.011], [0.006, 0.012]], 14), _mat(BLACK, 0.5), Vector3(x, 0, z))
			_cylinder(0.006, 0.02, Vector3(x, 0.02, z), chrome, null, -1.0, 10)
		_box(Vector3(0.026, 0.60, 0.91), Vector3(x, 0.375, -0.125), steel)
		_box(Vector3(0.042, 0.05, 0.91), Vector3(x, 0.075, -0.125), fold, null, 0.005)
		_box(Vector3(0.042, 0.04, 0.91), Vector3(x, 0.679, -0.125), fold, null, 0.005)
	# The rail under the front, and the modesty panel with its folded lower edge.
	_box(Vector3(1.735, 0.04, 0.022), Vector3(-0.2125, 0.679, 0.352), fold)
	_box(Vector3(2.15, 0.35, 0.014), Vector3(0, 0.525, -0.555), steel, null, 0.002)
	_box(Vector3(2.15, 0.014, 0.03), Vector3(0, 0.352, -0.545), fold, null, 0.003)
	for x: float in [-0.72, 0.0, 0.52]:
		_box(Vector3(0.05, 0.32, 0.012), Vector3(x, 0.525, -0.546), fold, null, 0.004)
		for y: float in [0.40, 0.65]:
			_mesh(Shapes.lathe([[0.006, 0.0], [0.005, 0.002], [0.0, 0.0026]], 10), chrome, Vector3(x, y, -0.540)).rotation.x = PI * 0.5
	_build_pedestal(steel, fold, chrome)
	_build_grommet()
	_build_bin()
	_build_power_strip()
	# Nothing casts a shadow right at the floor, so the feet get a soft one of their own.
	for s in [[-1.1, 0.35, 0.16, 0.16], [0.86, -0.12, 0.62, 1.16], [-0.82, 0.1, 0.36, 0.36], [0.25, -0.45, 0.48, 0.18], [0.0, 0.98, 0.86, 0.86]]:
		_shadow(Vector2(s[2], s[3]), Vector3(s[0], 0.0024 - TOP, s[1]))


## The drawers: a steel case with the fronts set back a little inside it.
func _build_pedestal(steel: Material, fold: Material, chrome: Material) -> void:
	var putty := _mat(Color("b6ab8c"), 0.5)
	var pale := _mat(Color("c2b89a"), 0.5)
	var dark := _mat(Color("24231f"))
	var sheet := _drawn(DRAWER_SHEET, _draw_drawer_sheet)
	_box(Vector3(0.36, 0.05, 0.88), Vector3(0.86, 0.025, -0.14), dark, null, 0.0)
	_box(Vector3(0.40, 0.64, 0.92), Vector3(0.86, 0.37, -0.13), dark, null, 0.0)
	for x: float in [-0.204, 0.204]:
		_box(Vector3(0.012, 0.65, 0.97), Vector3(0.86 + x, 0.37, -0.113), steel, null, 0.003)
	_box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.051, -0.105), steel, null, 0.003)
	_box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.689, -0.105), steel, null, 0.003)
	# A pressed panel in the side towards your knees.
	_box(Vector3(0.004, 0.53, 0.78), Vector3(0.6495, 0.37, -0.12), fold, null, 0.0015)
	var y := 0.6805
	for i in 3:
		var h: float = [0.148, 0.148, 0.312][i]
		y -= h * 0.5
		_mesh(Shapes.loft([[0.378, h - 0.010, 0.004, 0.0], [0.386, h - 0.002, 0.006, -0.006], [0.386, h - 0.002, 0.006, -0.024]], true, false),
			putty, Vector3(0.86, y, 0.367))
		var top := y + h * 0.5
		# A cup to pull it by, in a shallow pressing, and a card in a frame.
		_mesh(Shapes.loft([[0.128, 0.040, 0.010, 0.0012], [0.132, 0.044, 0.012, 0.0]], true, false), pale, Vector3(0.86, top - 0.093, 0.367))
		_mesh(_cup_pull(), _mat(Color("85867f"), 0.25), Vector3(0.86, top - 0.103, 0.368))
		_box(Vector3(0.076, 0.028, 0.004), Vector3(0.86, top - 0.036, 0.367), chrome, null, 0.0015)
		_card(Vector2(0.068, 0.020), Vector3(0.86, top - 0.036, 0.3702), 0.0, sheet, Rect2(0, i * 80, 272, 80))
		y -= h * 0.5 + 0.005
	# The lock, with its key left in.
	var lock := Vector3(1.012, 0.642, 0.367)
	_mesh(Shapes.lathe([[0.0125, 0.0], [0.0125, 0.002], [0.0105, 0.004], [0.008, 0.004], [0.008, 0.0032], [0.0, 0.0032]], 20), chrome, lock).rotation.x = PI * 0.5
	_box(Vector3(0.0022, 0.007, 0.012), lock + Vector3(0, 0, 0.009), chrome).rotation.z = 0.7
	_box(Vector3(0.0030, 0.019, 0.015), lock + Vector3(0, 0, 0.021), chrome, null, 0.0013).rotation.z = 0.7
	_card(Vector2(0.068, 0.034), Vector3(0.647, 0.60, 0.21), -PI * 0.5, sheet, Rect2(0, 240, 272, 136))


## A card standing up, showing the part of a drawn sheet inside `cut`. It faces you, or
## to the side when turned by `yaw`.
func _card(dims: Vector2, at: Vector3, yaw: float, sheet: StandardMaterial3D, cut: Rect2) -> void:
	var stand := Node3D.new()
	add_child(stand)
	stand.position = at
	stand.rotation = Vector3(PI * 0.5, yaw, 0)
	_sticker(dims, Vector3.ZERO, sheet, cut, stand, DRAWER_SHEET)


## The hole in the desk behind the computer, where its cables go down.
func _build_grommet() -> void:
	var plastic := _mat(Color("2c231c"), 0.5)
	var at := Vector3(0.40, TOP, -0.50)
	_mesh(Shapes.lathe([[0.037, 0.0], [0.037, 0.0015], [0.0345, 0.0032], [0.030, 0.0032], [0.028, 0.0012]], 24), plastic, at)
	_mesh(Shapes.lathe([[0.029, 0.0011], [0.0, 0.0011]], 24), _mat(Color("0c0b0a")), at)
	# The lid covers all but a slot at the back.
	var lid := _mesh(Shapes.loft([[0.053, 0.036, 0.012, 0.0032], [0.055, 0.038, 0.013, 0.0014]], true, false), _mat(Color("3a3027"), 0.5), at + Vector3(0, 0, 0.0075))
	lid.rotation.x = -PI * 0.5
	for i in 2:
		_mesh(Shapes.tube([Vector3(0.10 + i * 0.05, 0.80, -0.55), Vector3(0.14 + i * 0.05, 0.775, -0.60), Vector3(0.25 + i * 0.03, TOP + 0.005, -0.605 + i * 0.02),
			Vector3(0.355 + i * 0.015, TOP + 0.006, -0.565 + i * 0.01), Vector3(0.394 + i * 0.012, TOP + 0.013, -0.527), Vector3(0.396 + i * 0.012, TOP - 0.01, -0.517)], 0.0036, 4, 5),
			_mat([BLACK, Color("8f8a7a")][i], 0.6))


## The cards on the three drawers, and below them the tag with the desk's number.
func _draw_drawer_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	for i in 3:
		c.draw_string(font, Vector2(0, 56 + i * 80), tr(["FORMS", "TAPE LOGS", "MANUALS"][i]), HORIZONTAL_ALIGNMENT_CENTER, 272, 42, ink)
	c.draw_rect(Rect2(0, 240, 272, 136), Color("a9aba6"))
	c.draw_rect(Rect2(8, 248, 256, 120), Color("4b4f50"), false, 3.0)
	c.draw_string(font, Vector2(0, 288), tr("R.R.O. PROPERTY"), HORIZONTAL_ALIGNMENT_CENTER, 272, 23, Color("33373a"))
	c.draw_string(font, Vector2(0, 340), tr("No. 0417"), HORIZONTAL_ALIGNMENT_CENTER, 272, 42, Color("33373a"))


## A waste bin with a rolled rim, and paper that was thrown at it.
func _build_bin() -> void:
	var tin := _mat(Color("3a4148"), 0.5)
	var at := Vector3(-0.82, 0, 0.1)
	_mesh(Shapes.lathe([[0.096, 0.0], [0.1, 0.004], [0.1, 0.012], [0.098, 0.016], [0.1245, 0.225], [0.1275, 0.228], [0.130, 0.272]], 36), tin, at)
	_mesh(Shapes.lathe([[0.130, 0.271], [0.1335, 0.272], [0.1355, 0.2755], [0.1345, 0.280], [0.131, 0.282], [0.1270, 0.2795], [0.1262, 0.272]], 36), _mat(Color("525a62"), 0.4), at)
	_mesh(Shapes.lathe([[0.1272, 0.276], [0.095, 0.01], [0.0, 0.01]], 36), _mat(Color("2a2f35"), 0.6), at)
	for i in 5:
		var out := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.045 if i < 4 else 0.01)
		_crumple(at + out + Vector3(_rng.randf_range(-0.01, 0.01), 0.215 + i * 0.013, _rng.randf_range(-0.01, 0.01)), 0.043, i)
	_crumple(Vector3(-0.58, 0.033, 0.34), 0.037, 5)


## Sockets on the floor for the computer, the monitor, the phone and the lamp. One is free.
func _build_power_strip() -> void:
	var white := _mat(Color("c9c0a6"), 0.5)
	var grey := _mat(BEIGE_DARK, 0.5)
	var black := _mat(BLACK, 0.5)
	var hole := _mat(Color("0c0b0a"))
	var strip := Node3D.new()
	add_child(strip)
	strip.position = Vector3(0.25, 0, -0.45)
	var flat := Vector3(-PI * 0.5, 0, 0)
	_mesh(Shapes.loft([[0.352, 0.052, 0.010, 0.038], [0.358, 0.058, 0.012, 0.035], [0.362, 0.062, 0.013, 0.016]], true, false), white, Vector3.ZERO, strip).rotation = flat
	_mesh(Shapes.loft([[0.358, 0.058, 0.012, 0.016], [0.358, 0.058, 0.012, 0.0]], false, false), grey, Vector3.ZERO, strip).rotation = flat
	# The switch, tipped to "on".
	_box(Vector3(0.024, 0.003, 0.034), Vector3(-0.152, 0.0385, 0), black, strip, 0.001)
	_box(Vector3(0.017, 0.008, 0.027), Vector3(-0.152, 0.040, 0), _mat(Color("a23b32"), 0.4), strip, 0.0015).rotation.x = 0.14
	for i in 5:
		var x := -0.105 + i * 0.058
		_mesh(Shapes.lathe([[0.0245, 0.037], [0.0235, 0.0402], [0.020, 0.0385]], 18), grey, Vector3(x, 0, 0), strip)
		_mesh(Shapes.lathe([[0.0205, 0.0386], [0.0, 0.0386]], 14), hole, Vector3(x, 0, 0), strip)
		if i == 2:
			continue
		_mesh(Shapes.lathe([[0.0185, 0.0385], [0.0185, 0.048], [0.0155, 0.052], [0.0145, 0.066], [0.0075, 0.074], [0.0055, 0.086]], 14), black, Vector3(x, 0, 0), strip)
		# The cables gather behind the strip and go up together to the hole in the desk.
		var o := Vector3((i % 3 - 1) * 0.0085, 0, (i / 3) * 0.0085)
		_mesh(Shapes.tube([Vector3(0.25 + x, 0.082, -0.45), Vector3(0.25 + x, 0.125, -0.455), Vector3(lerpf(0.25 + x, 0.36, 0.55), 0.185 + i * 0.006, -0.49),
			Vector3(0.36, 0.27, -0.525) + o, Vector3(0.375, 0.45, -0.525) + o, Vector3(0.395, 0.62, -0.515) + o, Vector3(0.40, 0.705, -0.50) + o], 0.004, 4, 5), _mat(BLACK, 0.6))
	for p: Vector3 in [Vector3(0.3605, 0.285, -0.521), Vector3(0.379, 0.50, -0.519)]:
		_mesh(Shapes.loft([[0.029, 0.021, 0.008, 0.003], [0.029, 0.021, 0.008, -0.003]]), _mat(Color("c9c0a6"), 0.5), p).rotation = flat
	# Its own cable, to the socket in the wall.
	_mesh(Shapes.tube([Vector3(0.428, 0.018, -0.45), Vector3(0.475, 0.012, -0.45), Vector3(0.545, 0.0065, -0.49), Vector3(0.53, 0.0065, -0.60),
		Vector3(0.59, 0.03, -0.69), Vector3(0.62, 0.17, -0.708), Vector3(0.62, 0.285, -0.712)], 0.0045, 5, 5), _mat(BLACK, 0.6))
	_mesh(Shapes.loft([[0.030, 0.034, 0.012, 0.0], [0.036, 0.042, 0.014, -0.005], [0.036, 0.042, 0.014, -0.028]], true, false), black, Vector3(0.62, 0.305, -0.71))


## The cable of the monitor goes down behind the desk.
func _build_monitor() -> void:
	var monitor := Monitor.new(self)
	var n := _on_wall(SCREEN_AT - Vector3(0, Monitor.GLASS_AT, 0), 0.0)
	monitor.build(n)
	_glass = monitor.glass
	_mesh(Shapes.tube([Vector3(0.05, 0.261, -0.418), Vector3(0.09, 0.151, -0.45), Vector3(0.12, -0.049, -0.46), Vector3(0.14, -0.289, -0.49)], 0.006),
		_mat(BLACK, 0.6), Vector3.ZERO, n)


## The line of the phone goes down behind the desk.
func _build_phone() -> void:
	_telephone = Telephone.new(self)
	_telephone.build(_on_wall(PHONE_AT, PHONE_TURN))
	_mesh(Shapes.tube([Vector3(-0.505, TOP + 0.024, -0.13), Vector3(-0.44, TOP + 0.004, -0.19), Vector3(-0.42, TOP + 0.003, -0.35),
		Vector3(-0.47, TOP + 0.003, -0.52), Vector3(-0.48, TOP + 0.004, -0.67), Vector3(-0.48, TOP - 0.15, -0.69)], 0.002), _mat(Color("3a3d41"), 0.55))


## Where the cord to the handset leaves the phone.
static func phone_jack() -> Vector3:
	return Transform3D(Basis(Vector3.UP, PHONE_TURN), PHONE_AT) * Telephone.JACK


## The small things on the desk, and the cactus on the window sill behind it.
func _build_clutter() -> void:
	Mug.new(self, Mug.BADGE).build(_on_wall(Vector3(-0.36, TOP, 0.17), -0.14))
	CoffeeStain.new(self).build(_on_wall(Vector3(-0.29, TOP, 0.235), 0.0))
	Printout.new(self).build(_on_wall(Vector3(-0.92, TOP, 0.04), 0.2))
	Manuals.new(self).build(_on_wall(Vector3(0.64, TOP, -0.2), deg_to_rad(-14)))
	Notebook.new(self).build(_on_wall(Vector3(0.925, TOP, -0.27), deg_to_rad(-20)))
	Floppies.new(self).build(_on_wall(Vector3(0.650, TOP, 0.045), 0.0))
	Calculator.new(self).build(_on_wall(Vector3(0.93, TOP, 0.10), -0.3))
	PenCup.new(self).build(_on_wall(Vector3(-0.51, TOP, -0.3), 0.0))
	Pencil.new(self, Color("c79a33"), 0.166, true).build(_stand(Vector3(-0.625, TOP + 0.0034, 0.258), Vector3(0.988, 0, -0.10), Vector3.UP))
	_quad(Vector2(0.18, 0.018), Vector3(-0.54, TOP + 0.0014, 0.250), _blob).rotation = Vector3(-PI * 0.5, 0.10, 0)
	Eraser.new(self).build(_on_wall(Vector3(-0.695, TOP, 0.222), 0.5))
	for clip: Array in [[-0.352, -0.150, 0.5], [-0.372, -0.178, 1.9], [-0.336, -0.186, -0.5]]:
		PaperClip.new(self).build(_on_wall(Vector3(clip[0], TOP, clip[1]), clip[2]))
	DeskLamp.new(self).build(_on_wall(Vector3(-0.95, TOP, -0.35), 0.0))
	Cactus.new(self).build(_on_wall(Vector3(0.62, 1.38, -0.655), 0.0))


func _build_walls() -> void:
	# Each group is built facing +Z with the wall at z = 0, and then turned.
	var corkboard := Corkboard.new(self)
	var board := _on_wall(Vector3(-2.6, 1.6, 1.0), PI * 0.5)
	corkboard.build(board)
	for photo: String in corkboard.photos:
		Photos.note(self, photo, board.transform * corkboard.photos[photo][0], corkboard.photos[photo][1])
	var spot := _on_wall(Vector3(2.6, 1.6, 0.75), -PI * 0.5)
	ChartSpot.new(self).build(spot)
	charts.add_hook(Charts.HOOK, spot, 1)
	Whiteboard.new(self).build(_on_wall(Vector3(2.6, 1.6, 2.0), -PI * 0.5))
	FireExtinguisher.new(self).build(_on_wall(Vector3(2.6, 1.08, -0.18), -PI * 0.5))
	_clock = WallClock.new(self)
	_clock.build(_on_wall(Vector3(-1.62, 2.4, -0.75), 0.0))
	QuietSign.new(self).build(_on_wall(Vector3(-1.385, 1.615, -0.75), 0.0))
	_exit_sign(_on_wall(Vector3(FloorPlan.DOORS["control door"].x, 0, 4.65), PI))
	_build_switch("ceiling light")


## The switch for a ceiling light, by the handle of the door.
func _build_switch(light: String) -> void:
	var switch := LightSwitch.new(self)
	switch.build(_on_wall(SWITCHES[light][0], SWITCHES[light][1]))
	switch.press(_lights[light].on)
	_switches[light] = switch


## What is on one side of a door, whose surface is at z = 0.014: two panels, a kick plate, and
## the handle, on the right (1), the left (-1) or nowhere (0).
func _door_face(n: Node3D, side: float) -> void:
	var paint := _mat(Color("59686b"), 0.5)
	var groove := _mat(Color("3a4648"), 0.6)
	var steel := _mat(Color("b4b8ba"), 0.25)
	for y in [0.62, 1.50]:
		var h := 0.72 if y < 1.0 else 0.80
		_box(Vector3(0.64, h, 0.002), Vector3(0, y, 0.0142), groove, n, 0.0)
		_box(Vector3(0.625, h - 0.015, 0.004), Vector3(0, y, 0.0145), paint, n, 0.0015)
	_box(Vector3(0.80, 0.17, 0.002), Vector3(0, 0.105, 0.0150), steel, n, 0.0008)
	if side == 0.0:
		return
	# The handle: a plate with a lever and a keyhole.
	var hand := Vector3(side * 0.395, 1.03, 0.014)
	_box(Vector3(0.042, 0.20, 0.006), hand + Vector3(0, -0.02, 0.003), steel, n, 0.002)
	_rod(hand + Vector3(0, 0.02, 0.0), hand + Vector3(0, 0.02, 0.050), 0.009, steel, n)
	_rod(hand + Vector3(side * 0.006, 0.02, 0.046), hand + Vector3(-side * 0.115, 0.02, 0.046), 0.0085, steel, n)
	_box(Vector3(0.006, 0.016, 0.001), hand + Vector3(0, -0.07, 0.0064), _mat(BLACK), n, 0.0)


## The fire exit sign over a door, and what it casts on the wall and the floor.
func _exit_sign(n: Node3D) -> void:
	var sign_at := Vector3(0, FloorPlan.DOORWAY.y + 0.205, 0.0)
	_exits.build(_on(n, sign_at))
	_omni(n.transform * (sign_at + Vector3(0, -0.10, 0.30)), Color("5fe0a0"), 0.08, 2.2)


## A door that opens: its node turns around the hinges. What is built with it moves with it.
func add_door(door: String) -> Node3D:
	var leaf := Node3D.new()
	_here.add_child(leaf)
	var at := FloorPlan.hinge_at(door)
	leaf.position = Vector3(at.x, 0, at.y)
	leaf.rotation.y = FloorPlan.facing(door)
	_leaves[door] = leaf
	_moving.append(leaf)
	return leaf


## Whatever is built from now on belongs to this room, or to this door, and gets its light from
## the lamps on `layer`. An empty name means the control room.
func enter_room(which: String, layer: int) -> void:
	_layer = layer
	_here = self
	if _rooms.has(which):
		_here = _rooms[which]
	elif which:
		_here = Node3D.new()
		add_child(_here)
		_moving.append(_here)
		_rooms[which] = _here


func _build_lights() -> void:
	var env := Environment.new()
	_env = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("050b14")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7f93a0")
	env.ambient_light_energy = 0.2
	# Haze over the far landscape; far too thin to show indoors.
	env.fog_enabled = true
	env.fog_light_color = HAZE
	env.fog_density = 0.0045
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# Only one light in each room casts shadows: a second one makes the renderer draw most of
	# the room again. The tube's shape the whole room.
	var tube := _omni(Vector3(1.2, 2.5, 1.5), Color("d6e6d2"), 0.8, 6.0)
	tube.shadow_enabled = true
	var view := get_viewport()
	_switched("ceiling light", tube)
	# The fittings are set into the ceiling, so it only gets what the room throws back up.
	var upward := _omni(Vector3(0.7, 0.6, 1.8), Color("d6dfce"), 0.8, 5.0)
	upward.omni_attenuation = 0.5
	upward.light_specular = 0.0
	_switched("ceiling light", upward)
	view.positional_shadow_atlas_size = 4096
	view.set_positional_shadow_atlas_quadrant_subdiv(0, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	view.set_positional_shadow_atlas_quadrant_subdiv(1, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	view.set_positional_shadow_atlas_quadrant_subdiv(2, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	view.set_positional_shadow_atlas_quadrant_subdiv(3, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4)
	tube.shadow_blur = 2.0
	tube.shadow_opacity = 0.65
	_omni(SCREEN_AT + Vector3(0, 0.0, 0.35), Color("c4ded2"), 0.22, 1.5)
	var lamp := SpotLight3D.new()
	lamp.position = Vector3(-0.735, 1.18, -0.165)
	lamp.light_color = Color("ffc27a")
	lamp.light_energy = 1.35
	lamp.spot_range = 1.8
	lamp.spot_angle = 58.0
	lamp.spot_angle_attenuation = 0.6
	add_child(lamp)
	lamp.look_at(Vector3(-0.6, TOP, 0.0))
	_switched("desk lamp", lamp)
	_switched("desk lamp", _omni(Vector3(-0.7, 1.05, 0.0), Color("ffc27a"), 0.32, 1.6))
	lamp.light_cull_mask = 1 | OVERHEAD
	tube.light_cull_mask = 1 | Quarters.HALL  # it falls out through the door
	upward.light_cull_mask = OVERHEAD


## Makes a light go on and off with one of LIGHTS.
func _switched(light: String, source: Light3D) -> void:
	_lights[light].lights.append([source, source.light_energy])


# --- things drawn on paper, dials and the moon ---

## Everything pinned to the corkboard is on one sheet, in pixels.
# --- pieces ---

## A soft dark patch under something on the desk. `at.y` is above the desk top.
func _shadow(dims: Vector2, at: Vector3) -> void:
	_quad(dims, Vector3(at.x, TOP + 0.0012 + at.y, at.z), _blob).rotation.x = -PI * 0.5


func _crumple(at: Vector3, r: float, dice: int) -> void:
	var ball := _mesh(Shapes.crumple(r, PAPER.darkened([0.04, 0.14, 0.08][dice % 3]), dice), _mat(Color.WHITE), at)
	ball.rotation = Vector3(_rng.randf(), _rng.randf(), _rng.randf()) * TAU


## In the control room, they light the ceiling too.
func _omni(at: Vector3, c: Color, energy: float, reach: float, parent: Node3D = null) -> OmniLight3D:
	var l := super(at, c, energy, reach, parent)
	if _layer == 1:
		l.light_cull_mask |= OVERHEAD
	return l


func _led(at: Vector3, c: Color, rate: float, parent: Node3D) -> StandardMaterial3D:
	var m := super(at, c, rate, parent)
	_leds.append({"mat": m, "rate": rate, "phase": _rng.randf() * PI * 0.5})
	return m


## The needles never stop, and their shadows are too small to see. The chair turns as you sit down,
## and its shadow is hardly in view.
func _casts_shadow(root: Node3D) -> bool:
	return root in [self, _telephone.handset, _telephone.rest_cord, _dish_head] + dishes + _rooms.values() + _leaves.values() + charts.drawers()


## Shaders are compiled the first time something is drawn with them, and the
## Compatibility renderer can't do that ahead of time. Drawing one new kind of
## material per frame spreads the work out, so the game never freezes for long.
func _warm_up() -> void:
	var kinds := {}
	var all := find_children("*", "GeometryInstance3D", true, false)
	for g: GeometryInstance3D in all:
		g.visible = false
		g.extra_cull_margin = 1000.0  # so that it is drawn even if the camera looks elsewhere
		var m := g.material_override as StandardMaterial3D
		var kind := g.get_class()
		if m:
			kind = str([m.shading_mode, m.transparency, m.uv1_triplanar])
		elif g == _telephone.cord:
			kind = "cord"
		elif g.material_override is ShaderMaterial and g.layers == OVERHEAD:
			kind = "fitting"
		elif g.material_override is ShaderMaterial and g.layers == OUTSIDE:
			kind = str(g.material_override.shader)
		elif g is MeshInstance3D:
			kind = "glass"
		if not kinds.has(kind):
			kinds[kind] = []
		kinds[kind].append(g)
	for kind in kinds:
		for g in kinds[kind]:
			g.visible = true
		await get_tree().process_frame
	await get_tree().process_frame
	for g: GeometryInstance3D in all:
		g.extra_cull_margin = 0.0
	swing_doors(0.0, Vector2.INF)
	_telephone.show_handset()
	warm = true
