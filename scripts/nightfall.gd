class_name Nightfall
extends RefCounted
## The end of the world, as you see it from the roof. The dark spreads over the sky from where the missing
## star was. It puts out the stars, the moon, and the lights in the valley, wherever it gets to. Two eruptions close
## by knock you off your feet. When you get up the second time, the telescopes fall; and then the house does,
## with you on it.
##
## It waits for you: until you come out on the roof, it only creeps. After that nothing stops it, wherever you go.
## The dark in the sky is drawn in night_sky.gd, and that on the land in skyline.gd. What happens to the land
## before the dark gets there is in ruin.gd, and what happens to the house in wreck.gd. How you fall is in intro.gd.

signal blasted(from: Vector3)  ## An eruption so close that it knocks you over.

const START := 9.0        ## How far it has come when you get up from the monitor, in degrees from that star,
const WAITING := 17.0     ## and how far it gets while you are still indoors,
const CREEP := 0.12       ## at this many degrees per second.
const ALL := 178.0        ## Far enough to reach everything, all the way round.
const SWEEP_SEC := 41.0   ## From when you come out until it would get there.
const HASTE := 1.25        ## 1 would be the same speed all the way. More is slow at first, and faster and faster.
const AHEAD := 15.0       ## How many degrees the fire is ahead of the dark,
const AHEAD_SEC := 3.0    ## and how long it takes to get there.
## What happens when, in seconds from when you come out.
const BLASTS_AT := [9.0, 25.0]  ## You are knocked over.
const DISHES_AT := 29.6   ## The telescopes begin to fall, just as you get up again (Intro.DOWN_SEC later).
const HOUSE_AT := 34.6    ## The house begins to break, as soon as the last of them is down,
const SINK_SEC := 4.4     ## and this much later it is over.
const INDOORS_SEC := 2.2  ## It is sooner if you are inside, under all of it.
const HOWLS_AT := [1.5, 15.0, 31.5]
const RUMBLE_EVERY := [9.0, 4.0]  ## Seconds between the rumbles, at first and at last,
const RUMBLE := [0.05, 0.26]      ## and how loud they are.
const TICK_SEC := 0.22    ## The least time between the sounds of the houses that go dark.

var front := START
var is_over := false
var ruin: Ruin

var _st: Station
var _synth: Synth
var _nest: Vector3
var _t := -1.0            ## Seconds since you came out on the roof, or less than 0.
var _from := START        ## How far it had come then.
var _next_rumble := 5.0
var _next_tick := 0.0
var _blasts := 0          ## How many of the things above have happened.
var _howls := 0
var _is_falling := false  ## Whether the telescopes are.
var _is_out := false      ## Whether you were outside when the house began to break.
var _gone := 0            ## Houses that have gone dark since the last sound.


func _init(station: Station, synth: Synth) -> void:
	_st = station
	_synth = synth
	var star: Array = Charts.STARS[Console.MISSING]
	_nest = station.sky.place(star[0], star[1])
	ruin = Ruin.new(station, synth, _nest)
	station.add_land(ruin)


## The middle of the dark, as a direction.
func nest() -> Vector3:
	return _nest


## How far the dark is from the moon at first, in degrees.
func moon_at() -> float:
	return rad_to_deg(_st.sky.moon.angle_to(_nest))


func has_begun() -> bool:
	return _t >= 0.0


## Seconds since you came out on the roof, or less than 0.
func clock() -> float:
	return _t


## Seconds since the house began to break, or less than 0.
func sinking() -> float:
	return _t - HOUSE_AT


## `room` is the one you are in, and `you` is where: x and z.
func run(delta: float, room: String, you: Vector2) -> void:
	if is_over:
		return
	if not has_begun() and room == "roof":
		_t = 0.0
		_from = front
	if has_begun():
		_t += delta
		front = lerpf(_from, ALL, pow(minf(1.0, _t / SWEEP_SEC), HASTE))
	else:
		front = minf(WAITING, front + CREEP * delta)
	var part := inverse_lerp(START, ALL, front)
	var moon := _st.sky.eat(_nest, front)
	# Most of the light is the moon's, and the rest goes with the sky.
	_st.daylight = lerpf(0.0, lerpf(0.35, 1.0, moon), 1.0 - smoothstep(0.1, 0.95, part))
	_gone += _st.skyline.eat(_nest, front, lerpf(0.3, 1.0, _st.daylight))
	_st.fade_clouds(front)
	_st.goggles.front = front
	if has_begun():
		_happen(room, you)
		var fire := front + AHEAD * smoothstep(0.0, AHEAD_SEC, _t)
		ruin.run(delta, _t, fire)
		_st.skyline.burn(fire, 1.0)
	_sound(delta, part)
	is_over = sinking() >= (SINK_SEC if _is_out else INDOORS_SEC)
	if is_over:
		_synth.drone_level(0.0)
		_synth.crash(1.0)


func _happen(room: String, you: Vector2) -> void:
	if _howls < HOWLS_AT.size() and _t >= HOWLS_AT[_howls]:
		_howls += 1
		_synth.howl(0.22 + 0.10 * _howls)
	if _blasts < BLASTS_AT.size() and _t >= BLASTS_AT[_blasts]:
		blasted.emit(ruin.blast(_blasts))
		_blasts += 1
	if not _is_falling and _t >= DISHES_AT:
		_is_falling = true
		ruin.topple()
	if not _st.is_dead and sinking() >= 0.0:
		_is_out = room in ["roof", "outside"]
		_st.black_out()
		ruin.collapse(you, _is_out)


## The rumble of "them", nearer and nearer, and a falling note as the houses go dark.
func _sound(delta: float, part: float) -> void:
	_synth.drone_level(lerpf(0.3, 1.7, part) if has_begun() else 0.3)
	_next_rumble -= delta
	if _next_rumble <= 0.0:
		_next_rumble = lerpf(RUMBLE_EVERY[0], RUMBLE_EVERY[1], part)
		_synth.rumble(lerpf(RUMBLE[0], RUMBLE[1], part))
	_next_tick -= delta
	if _gone > 0 and _next_tick <= 0.0:
		_gone = 0
		_next_tick = TICK_SEC
		_synth.tone(lerpf(660.0, 220.0, snappedf(part, 0.1)), 0.2, "sin", 0.035)
