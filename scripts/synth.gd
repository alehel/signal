class_name Synth
extends Node
## All of Signal's sound, made from sine and triangle waves, and noise. The music of the menu is too, but
## not here: tools/make_menu_music.gd makes it, and the game has it as a file.
##
## Each sound is rendered once into a small WAV and then replayed from a pool
## of players, so nothing heavy runs per audio frame. Sounds are pre-rendered on
## a thread of their own. In a browser without threads they are rendered a few
## milliseconds per frame instead, while the opening screen waits for a tap.
##
## The drone, the swell and what plays in the menu are the music; the rest are effects.
## Each has a volume.
## While the game is paused the music goes on and the effects wait.

const RATE := 22050
const BOOST := 1.6          ## overall loudness
const TUBES := [0.64, 1.06, 1.24, 1.54]  ## The lengths of the ceiling lights, so that their sounds are ready in time.
const MENU_MUSIC := -5.3    ## In dB. Takes the drone in it to the level of the one here.
const MENU_LOOP := 68.0     ## Seconds. The file is a little longer, so that the join isn't heard, nor the fade at its start again: LENGTH in the tool is this.
const LN_FLOOR := -9.2103   ## log(0.0001): where exponential decays end

var _sample: AudioStreamPlayer  ## Lets you hear the music's volume, from the settings.
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _strikes := {}          ## light -> the player with the sound of its tube
var _streams := {}          ## key -> {"s": AudioStreamWAV, "scale": float}
var _jobs: Array[Dictionary] = []
var _menu_music: AudioStreamPlayer  ## Only in the menu, and until the phone rings.
var _drone: AudioStreamPlayer
var _drone_warm: AudioStreamPlayer
var _d_lin := 0.0
var _d_target := 0.0
var _w_lin := 0.0
var _w_target := 0.0
var _started := false
var _hiss: AudioStreamPlayer  ## The receiver, when there is nothing to hear.
var _hiss_lin := 0.0
var _thread: Thread
var _lock := Mutex.new()    ## Guards _jobs, _streams and _rendering.
var _rendering := ""        ## The key the thread is working on.
var _quit := false


func _ready() -> void:
	for bus in ["Music", "Effects"]:
		# They outlive this scene, which is loaded again when you start over.
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	if AudioServer.get_bus_effect_count(0) == 0:
		# At the end of the world, more goes off at once than there is room for.
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.0
		AudioServer.add_bus_effect(0, limiter)
	for i in 24:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_drone = AudioStreamPlayer.new()
	_drone_warm = AudioStreamPlayer.new()
	_drone.bus = "Music"
	_drone_warm.bus = "Music"
	add_child(_drone)
	add_child(_drone_warm)
	_hiss = AudioStreamPlayer.new()
	_hiss.bus = "Effects"
	add_child(_hiss)
	_queue("hiss", _spec_hiss())
	_queue("print", _spec_print())
	_queue("carrier", _spec_carrier())
	_queue("drone", _spec_drone())
	_queue("warm", _spec_warm())
	for k in Glyphs.PITCH:
		_queue(_bell_key(Glyphs.PITCH[k]), _spec_bell(Glyphs.PITCH[k]))
	for f in [523.3, 659.3, 784.0, 1046.5, 1318.5]:
		_queue(_bell_key(f), _spec_bell(f))
	for i in 6:
		var f := 880.0 + i * 110.0
		_queue(_tone_key(f, 0.14, "sin"), _spec_tone(f, 0.14, "sin"))
	_queue(_tone_key(98.0, 0.6, "tri"), _spec_tone(98.0, 0.6, "tri"))
	_queue(_tone_key(103.8, 0.6, "tri"), _spec_tone(103.8, 0.6, "tri"))
	_queue("swell", _spec_swell())
	for i in 6:
		var f := 1200.0 + i * 180.0
		_queue(_tone_key(f, 0.05, "sin"), _spec_tone(f, 0.05, "sin"))
	_queue(_tone_key(49.0, 2.5, "tri"), _spec_tone(49.0, 2.5, "tri"))
	_queue(_tone_key(51.9, 2.5, "tri"), _spec_tone(51.9, 2.5, "tri"))
	_queue(_tone_key(2093.0, 0.6, "sin"), _spec_tone(2093.0, 0.6, "sin"))
	_queue("ring", _spec_ring())
	_queue("ring far", _spec_ring("sin"))
	for on: bool in [true, false]:
		for which in ["wall", "desk lamp", "bed lamp"]:
			_queue(_click_key(which, on), _spec_click(which, on))
	for long: float in TUBES:
		_queue(_strike_key(long), _spec_strike(long))
	for i in 4:
		_queue("boom%d" % i, _spec_boom(i))
	_queue("roar", _spec_roar())
	_queue("crash", _spec_crash())
	_queue("howl", _spec_howl())
	_queue("ears", _spec_ears())
	_queue("groan", _spec_groan())
	if OS.has_feature("threads"):
		_thread = Thread.new()
		_thread.start(_render_all, Thread.PRIORITY_LOW)


func _exit_tree() -> void:
	if _thread:
		_quit = true
		_thread.wait_to_finish()


# --- public ---

func play_menu_music() -> void:
	var track: AudioStreamOggVorbis = load("res://music/menu.ogg")
	track.loop = true
	track.loop_offset = track.get_length() - MENU_LOOP + 0.5 / RATE  # it is rounded down to a sample
	_menu_music = AudioStreamPlayer.new()
	_menu_music.stream = track
	_menu_music.volume_db = MENU_MUSIC
	_menu_music.bus = "Music"
	add_child(_menu_music)
	_menu_music.play()


## Fades it out over `sec` seconds, if it is there and isn't fading already.
func end_menu_music(sec: float) -> void:
	if not _menu_music:
		return
	var player := _menu_music
	_menu_music = null
	var fade := create_tween()
	fade.tween_method(func(k: float): player.volume_db = MENU_MUSIC + linear_to_db(maxf(k * k, 0.00001)), 1.0, 0.0, sec)
	fade.tween_callback(player.queue_free)


func start() -> void:
	if _started:
		return
	_started = true
	_drone.stream = _stream_for("drone", _spec_drone()).s
	_drone_warm.stream = _stream_for("warm", _spec_warm()).s
	_drone.volume_db = -80.0
	_drone_warm.volume_db = -80.0
	_drone.play()
	_drone_warm.play()
	_d_target = 1.0


## `bus` is "Music", "Effects", or "Master" for both together. Squared, because hearing isn't linear: half way
## along should sound about half as loud.
func set_volume(bus: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(i, linear_to_db(v * v) if v > 0.0 else -120.0)


## Holds the effects that are sounding, and lets them go on from there.
func hold_effects(on: bool) -> void:
	_hiss.stream_paused = on
	for p in _players:
		if on and p.playing and p.bus == "Effects":
			p.stream_paused = true
		elif not on:
			p.stream_paused = false


## A bit of music to judge the volume by, as the drone alone is too quiet for that. In the menu there
## is music already.
func sample_music() -> void:
	if _menu_music:
		return
	if not _sample or not _sample.playing:
		_sample = _play("swell", _spec_swell(), 1.0, 0.0)


func end_sample() -> void:
	if _sample and _sample.stream == _streams["swell"].s:
		_sample.stop()
	_sample = null


func drone_level(v: float, warmth := 0.0) -> void:
	_d_target = v
	_w_target = warmth


func bell(f: float, v := 0.12, delay := 0.0) -> void:
	_play(_bell_key(f), _spec_bell(f), v, delay)


func tone(f: float, dur: float, kind := "sin", v := 0.15, delay := 0.0) -> void:
	_play(_tone_key(f, dur, kind), _spec_tone(f, dur, kind), v, delay)


func glyph(k: String) -> void:
	if Glyphs.PITCH.has(k):
		bell(Glyphs.PITCH[k], 0.11)


func blip(i: int) -> void:
	tone(880.0 + i * 110.0, 0.14, "sin", 0.06)


func good() -> void:
	var notes := [523.3, 659.3, 784.0, 1046.5]
	for i in notes.size():
		bell(notes[i], 0.08, i * 0.09)


func bad() -> void:
	tone(98.0, 0.6, "tri", 0.14)
	tone(103.8, 0.6, "tri", 0.14)


## One chirp of a picture coming in, like slow-scan radio.
func chirp(i: int) -> void:
	tone(1200.0 + (i % 6) * 180.0, 0.05, "sin", 0.025)


## Them: a low, beating growl.
func rumble(v := 0.2) -> void:
	tone(49.0, 2.5, "tri", v)
	tone(51.9, 2.5, "tri", v)


## The ground bursts open. `which` is 0 to 3, and each sounds a bit different.
func boom(v: float, which: int) -> void:
	_play("boom%d" % which, _spec_boom(which), v, 0.0)


## Fire everywhere. It swells and dies away, so call it again every 2 s or so to make it go on.
func roar(v: float) -> void:
	_play("roar", _spec_roar(), v, 0.0)


## Something enormous comes down.
## Everything else gives way to it for a moment, so that it hits harder.
func crash(v: float) -> void:
	for p in _players:
		if p.playing and p.bus == "Effects":
			p.volume_db -= 12.0
	_d_lin *= 0.15
	_play("crash", _spec_crash(), v, 0.0)


## "Them". It is felt more than heard, and no two of its notes go together.
func howl(v: float) -> void:
	_play("howl", _spec_howl(), v, 0.0)


## What is left in your ears after a blast.
func ringing(v: float) -> void:
	_play("ears", _spec_ears(), v, 0.0)


## Steel that gives way.
func groan(v: float) -> void:
	_play("groan", _spec_groan(), v, 0.0)


## The thin whine of a tube switching off.
func switch_off() -> void:
	tone(2093.0, 0.6, "sin", 0.03)
	drone_level(0.0)


## The noise of the receiver, at volume `v`. Goes on until it is set to 0.
func hiss(v: float) -> void:
	_hiss_lin = v
	if v > 0.0 and not _hiss.playing:
		_hiss.stream = _stream_for("hiss", _spec_hiss()).s
		_hiss.volume_db = -80.0
		_hiss.play()


## A matrix printer at work: line after line, for `sec` seconds.
func printer(sec: float, v := 0.09) -> void:
	for i in int(sec / 0.4):
		_play("print", _spec_print(), v, i * 0.4)


## A modem calling: the number, the answer, and then the two of them agreeing.
func modem() -> void:
	for i in 7:
		var n: int = [5, 5, 5, 0, 1, 4, 2][i]
		tone([941.0, 697.0, 697.0, 697.0, 770.0, 770.0][n], 0.09, "sin", 0.04, 0.3 + i * 0.13)
		tone([1336.0, 1209.0, 1336.0, 1477.0, 1209.0, 1336.0][n], 0.09, "sin", 0.04, 0.3 + i * 0.13)
	tone(2100.0, 0.8, "sin", 0.04, 1.8)
	_play("carrier", _spec_carrier(), 0.05, 2.7)


## A desk phone from the 1990s: one warbling ring. `is_far` is how it sounds through a
## floor, which takes the edge off it.
func ring(v := 0.12, is_far := false) -> void:
	if is_far:
		_play("ring far", _spec_ring("sin"), v, 0.0)
	else:
		_play("ring", _spec_ring(), v, 0.0)


## A light switch: "wall", "desk lamp" or "bed lamp".
func click(which: String, on: bool) -> void:
	# No two presses are quite the same.
	_play(_click_key(which, on), _spec_click(which, on), 0.9, 0.0).pitch_scale = randf_range(0.97, 1.03)


## The tube of a ceiling light, `long` metres, from the click of its switch until it is steady (see Station.strike()).
func strike(light: String, long: float) -> void:
	end_strike(light)
	_strikes[light] = _play(_strike_key(long), _spec_strike(long), 1.0, 0.0)
	_strikes[light].set_meta("strikes", light)


## For when it is switched off again before that.
func end_strike(light: String) -> void:
	var p: AudioStreamPlayer = _strikes.get(light)
	_strikes.erase(light)
	# By now the player may have moved on to something else.
	if p and p.get_meta("strikes", "") == light:
		p.stop()


func swell() -> void:
	_play("swell", _spec_swell(), 1.0, 0.0)


# --- sound recipes: partials are [freq, "sin"|"tri"|"noise", amp, attack, length (0 = held), start (0 if left out)] ---

func _spec_bell(f: float) -> Dictionary:
	return {"length": 1.65, "scale": 0.7, "parts": [
		[f, "sin", 1.0, 0.012, 1.6], [f * 2.01, "sin", 0.3, 0.012, 0.7], [f * 3.02, "tri", 0.07, 0.012, 0.35]]}


func _spec_tone(f: float, dur: float, kind: String) -> Dictionary:
	return {"length": dur + 0.05, "scale": 0.9, "parts": [[f, kind, 1.0, 0.012, dur]]}


func _spec_swell() -> Dictionary:
	var parts := []
	var chord := [220.0, 277.2, 329.6, 440.0, 554.4, 659.3]
	for i in chord.size():
		parts.append([chord[i], "sin", 0.055, 1.0 + i * 0.18, 7.0])
	return {"length": 7.05, "scale": 2.0, "parts": parts}


## Two notes taking turns, fast.
func _spec_ring(kind := "tri") -> Dictionary:
	var parts := []
	for i in 16:
		parts.append([[1046.5, 1318.5][i % 2], kind, 1.0, 0.004, 0.13, i * 0.065])
	return {"length": 1.15, "scale": 0.6, "parts": parts}


## First your finger takes up the slack, and then the contacts snap over: one burst, nearly all of it within 3 ms and
## between 2 and 6 kHz, and then a little of the room. That is how a real one measures. If it lasts any longer, or has
## more bass, it sounds soft. It is all noise, since notes sound like an instrument. Off is a bit duller than on.
func _spec_click(which: String, on: bool) -> Dictionary:
	var k := 1.0 if on else 0.85
	var parts := []
	match which:
		"wall":  # a big rocker, with a box in the wall behind it
			parts = [[4500.0 * k, "snap", 0.10, 0.0, 0.02],
				[0.0, "noise", 0.8, 0.0, 0.008, 0.014], [3300.0 * k, "snap", 1.0, 0.0, 0.026, 0.014], [5800.0 * k, "snap", 0.8, 0.0, 0.024, 0.014],
				[1150.0 * k, "snap", 0.30, 0.0, 0.090, 0.014], [330.0, "snap", 0.10, 0.0, 0.070, 0.014],
				[4800.0, "snap", 0.07, 0.001, 0.26, 0.016], [1300.0, "snap", 0.07, 0.001, 0.26, 0.016]]
		"desk lamp":  # a small knob to turn, on a shade of thin steel
			parts = [[5000.0 * k, "snap", 0.12, 0.0, 0.015],
				[0.0, "noise", 0.6, 0.0, 0.006, 0.022], [4600.0 * k, "snap", 0.7, 0.0, 0.020, 0.022], [7200.0 * k, "snap", 0.5, 0.0, 0.016, 0.022],
				[2100.0 * k, "snap", 0.25, 0.0, 0.035, 0.022], [3900.0, "snap", 0.06, 0.001, 0.16, 0.023]]
		"bed lamp":  # a little one of plastic, on the flex
			parts = [[2600.0 * k, "snap", 0.08, 0.0, 0.015],
				[0.0, "noise", 0.5, 0.0, 0.006, 0.012], [2300.0 * k, "snap", 0.9, 0.0, 0.026, 0.012], [4200.0 * k, "snap", 0.4, 0.0, 0.018, 0.012],
				[900.0 * k, "snap", 0.30, 0.0, 0.050, 0.012], [1500.0, "snap", 0.03, 0.001, 0.16, 0.013]]
	return {"length": 0.3, "scale": 0.9, "parts": parts}


## The ballast hums for as long as the tube tries, with a tick when it flashes. When it catches there is a sharper
## tick, the fitting rings with it, and the hum is over. That is how a real one measures. It rings at one pitch and only
## once: with more of them, it sounds like a melody. A longer tube sounds lower, and hums more.
func _spec_strike(long: float) -> Dictionary:
	var k := pow(1.24 / long, 0.6)
	var heavy := sqrt(long / 1.24)
	var on := Station.CATCH
	var parts := [[100.0, "hum", 0.028 * heavy, 0.012, on - 0.11, 0.11], [1475.0 * k, "sin", 0.038, 0.002, 0.75, on],
		[2099.0 * k, "sin", 0.010, 0.002, 0.25, on], [2950.0 * k, "sin", 0.008, 0.002, 0.20, on], [330.0 * k, "snap", 0.05 * heavy, 0.0, 0.10, on]]
	for tick: Array in [[Station.FLASH[0], 0.45], [Station.FLASH[1], 0.15], [on, 1.0]]:
		parts += [[0.0, "noise", 0.28 * tick[1], 0.0, 0.006, tick[0]], [6200.0, "snap", 0.50 * tick[1], 0.0, 0.022, tick[0]],
			[2800.0 * k, "snap", 0.22 * tick[1], 0.0, 0.045, tick[0]], [5000.0, "snap", 0.03 * tick[1], 0.001, 0.20, tick[0] + 0.002]]
	return {"length": on + 0.8, "scale": 0.9, "parts": parts}


func _spec_hiss() -> Dictionary:
	return {"length": 3.0, "loop": true, "scale": 0.8, "parts": [[0.0, "noise", 0.6, 0.0, 0.0]]}


## One line of the printer: the pins, and the head running back.
func _spec_print() -> Dictionary:
	var parts := [[196.0, "tri", 0.3, 0.01, 0.10, 0.27]]
	for i in 9:
		parts.append([1174.0 + (i * 5 % 4) * 90.0, "tri", 0.6, 0.002, 0.04, i * 0.028])
		parts.append([0.0, "noise", 0.5, 0.002, 0.03, i * 0.028])
	return {"length": 0.38, "scale": 0.7, "parts": parts}


## The first two are close by, and the others far away: no crack, and it rolls in over the mountains.
func _spec_boom(which: int) -> Dictionary:
	if which > 1:
		return {"length": 5.0, "scale": 0.8, "drive": 2.0, "parts": [[[41.0, 36.0][which - 2], "drop", 0.6, 0.05, 1.8],
			[900.0, "blast", 0.8, 0.10, 3.4], [500.0, "blast", 0.6, 0.5, 3.8, 0.7 + which * 0.1]]}
	return {"length": 4.6, "scale": 0.85, "drive": 3.0, "parts": [[[52.0, 45.0][which], "drop", 1.0, 0.002, 1.3], [0.0, "noise", 0.7, 0.0005, 0.06],
		[5000.0, "blast", 1.0, 0.002, 2.8], [1200.0, "blast", 0.5, 0.25, 3.6, 0.6 + which * 0.2]]}


func _spec_roar() -> Dictionary:
	return {"length": 5.6, "scale": 0.9, "parts": [[0.0, "deep noise", 0.8, 1.8, 5.6]]}


func _spec_crash() -> Dictionary:
	var parts := [[0.0, "noise", 1.0, 0.0005, 0.09], [44.0, "drop", 1.3, 0.001, 2.0], [7000.0, "blast", 1.4, 0.001, 4.0],
		[38.0, "drop", 0.9, 0.002, 1.8, 0.17], [3000.0, "blast", 0.7, 0.004, 2.5, 0.17],  # it goes off twice
		[1100.0, "blast", 0.45, 0.5, 5.0, 0.8]]  # and comes back from the mountains
	for i in 7:  # and what falls after it
		parts.append([2600.0 - i * 250.0, "blast", 0.55 - i * 0.05, 0.003, 0.5, [0.55, 0.83, 1.02, 1.4, 1.75, 2.3, 2.9][i]])
	return {"length": 6.0, "scale": 0.9, "drive": 2.4, "parts": parts}


func _spec_howl() -> Dictionary:
	var parts := []
	for i in 7:
		parts.append([[41.2, 43.9, 61.7, 65.9, 87.3, 92.6, 130.0][i], "tri", [0.30, 0.30, 0.22, 0.22, 0.14, 0.14, 0.07][i], 1.1 + i * 0.12, 5.4 - i * 0.2])
	return {"length": 5.5, "scale": 0.7, "parts": parts}


func _spec_ears() -> Dictionary:
	return {"length": 5.0, "scale": 0.7, "parts": [[3140.0, "sin", 0.6, 0.02, 5.0], [3155.0, "sin", 0.4, 0.02, 4.0]]}


func _spec_groan() -> Dictionary:
	var parts := [[0.0, "deep noise", 0.4, 0.8, 5.0]]
	for i in 7:
		parts.append([[61.0, 97.5, 88.0, 73.4, 116.0, 66.5, 55.0][i], "tri", 0.30, 0.25, 1.1, i * 0.62 + (i % 3) * 0.11])
	return {"length": 5.6, "scale": 0.9, "parts": parts}


func _spec_carrier() -> Dictionary:
	return {"length": 1.7, "scale": 0.7, "parts": [[1200.0, "sin", 0.5, 0.02, 1.0], [2400.0, "sin", 0.4, 0.02, 1.2, 0.3],
		[1800.0, "tri", 0.3, 0.02, 1.1, 0.5], [0.0, "noise", 0.6, 0.05, 1.2, 0.5]]}


## Loops are 4 s long and every partial fits a whole number of cycles in them,
## so they repeat seamlessly. The 0.25 Hz offsets give the drone its slow beat.
func _spec_drone() -> Dictionary:
	return {"length": 4.0, "loop": true, "scale": 5.0, "parts": [
		[55.0, "tri", 0.05, 0.0, 0.0], [55.25, "tri", 0.02, 0.0, 0.0], [82.5, "sin", 0.03, 0.0, 0.0],
		[110.0, "sin", 0.018, 0.0, 0.0], [110.25, "sin", 0.008, 0.0, 0.0]]}


func _spec_warm() -> Dictionary:
	return {"length": 4.0, "loop": true, "scale": 15.0, "parts": [
		[69.25, "sin", 0.03, 0.0, 0.0], [138.5, "sin", 0.01, 0.0, 0.0]]}


func _bell_key(f: float) -> String:
	return "bell%.2f" % f


func _click_key(which: String, on: bool) -> String:
	return "click %s %s" % [which, "on" if on else "off"]


func _strike_key(long: float) -> String:
	return "strike%.2f" % long


func _tone_key(f: float, d: float, kind: String) -> String:
	return "tone%s%.2f/%.2f" % [kind, f, d]


# --- rendering ---

func _queue(key: String, spec: Dictionary) -> void:
	_jobs.append(_job(key, spec))


func _job(key: String, spec: Dictionary) -> Dictionary:
	return {"key": key, "spec": spec, "data": PackedByteArray(), "n": int(spec.length * RATE), "i": 0}


## The thread: renders everything that is queued, then ends.
func _render_all() -> void:
	while not _quit:
		_lock.lock()
		if _jobs.is_empty():
			_lock.unlock()
			return
		var job: Dictionary = _jobs.pop_front()
		_rendering = job.key
		_lock.unlock()
		while not _quit and not _render_some(job, 4096):
			pass
		_lock.lock()
		_rendering = ""
		_lock.unlock()


## Renders the next `count` samples of a sound. True once it is finished.
func _render_some(job: Dictionary, count: int) -> bool:
	var spec: Dictionary = job.spec
	var sc: float = spec.scale
	var n: int = job.n
	var start: int = job.i
	var stop := mini(n, start + count)
	var mix := PackedFloat32Array()
	mix.resize(stop - start)
	var drive: float = spec.get("drive", 0.0)  # bends the tops of the waves, so that it sounds louder than it is
	for which: int in spec.parts.size():
		var p: Array = spec.parts[which]
		if p[1] in ["drop", "blast"]:
			_render_blast(job, which, start, stop, mix)
			continue
		if p[1] == "snap":
			_render_snap(job, which, start, stop, mix)
			continue
		if p[1] == "hum":
			_render_hum(p, start, stop, mix)
			continue
		var f: float = p[0]
		var is_sin: bool = p[1] == "sin"
		var noise: RandomNumberGenerator = RandomNumberGenerator.new() if p[1] in ["noise", "deep noise"] else null
		if noise:
			noise.seed = start + 1
		var is_deep: bool = p[1] == "deep noise"  # with little left of the high notes
		var deep: float = job.get("deep", 0.0)    # goes on from where the last piece ended
		var amp: float = p[2]
		var att: float = p[3]
		var dur: float = p[4]
		var from := int(p[5] * RATE) if p.size() > 5 else 0
		var end := mini(stop, from + ceili(dur * RATE)) if dur > 0.0 else stop
		for i in range(maxi(start, from), end):
			var t := float(i - from) / RATE
			var e := amp
			if t < att:
				e *= t / att
			elif dur > 0.0:
				e *= exp(LN_FLOOR * (t - att) / (dur - att))
			if is_deep:
				deep = deep * 0.965 + noise.randf_range(-1.0, 1.0) * 0.16
				mix[i - start] += e * deep
				continue
			if noise:
				mix[i - start] += e * noise.randf_range(-1.0, 1.0)
				continue
			var ph := fposmod(t * f, 1.0)
			mix[i - start] += e * (sin(ph * TAU) if is_sin else 4.0 * absf(ph - floorf(ph + 0.5)) - 1.0)
		if is_deep:
			job.deep = deep
	var chunk := PackedByteArray()
	chunk.resize(mix.size() * 2)
	for i in mix.size():
		if drive:
			mix[i] = tanh(mix[i] * drive)
		chunk.encode_s16(i * 2, int(clampf(mix[i] * sc, -1.0, 1.0) * 32767.0))
	job.data.append_array(chunk)
	job.i = stop
	if stop < n:
		return false
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = job.data
	if spec.get("loop", false):
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = n
	_lock.lock()
	_streams[job.key] = {"s": s, "scale": sc}
	_lock.unlock()
	return true


## The two kinds of part that explosions are made of. "drop" is a thump, that falls from five times its pitch.
## "blast" is noise that starts out with all below its pitch in it, gets duller, and crackles all the while.
func _render_blast(job: Dictionary, which: int, start: int, stop: int, mix: PackedFloat32Array) -> void:
	var p: Array = job.spec.parts[which]
	var from := int(p[5] * RATE) if p.size() > 5 else 0
	var end := mini(stop, from + ceili(p[4] * RATE))
	var state: Array = job.get_or_add("blast%d" % which, [0.0, 1.0, 1.0])  # goes on from where the last piece ended
	var level: float = state[0]
	var crackle: float = state[1]
	var towards: float = state[2]
	var noise := RandomNumberGenerator.new()
	noise.seed = start * 31 + which
	var k := 0.0
	for i in range(maxi(start, from), end):
		var t := float(i - from) / RATE
		var e: float = p[2] * (t / p[3] if t < p[3] else exp(LN_FLOOR * 0.6 * (t - p[3]) / (p[4] - p[3])))
		e *= minf(1.0, float(from + int(p[4] * RATE) - i) / 1500.0)
		if p[1] == "drop":
			mix[i - start] += e * sin(TAU * p[0] * (t + 4.0 / 16.0 * (1.0 - exp(-16.0 * t))))
			continue
		if k == 0.0 or i % 64 == 0:
			k = 1.0 - exp(-TAU * (160.0 + p[0] * exp(-3.5 * t)) / RATE)
			if noise.randf() < 0.09:
				towards = noise.randf_range(0.25, 1.7)
		crackle += (towards - crackle) * 0.004
		level += (noise.randf_range(-1.0, 1.0) - level) * k
		mix[i - start] += e * crackle * level * 0.8 / sqrt(k)
	state[0] = level
	state[1] = crackle
	state[2] = towards


## Noise from around one pitch, too wide to be heard as a note. "snap" is
## what two hard things make when they meet.
func _render_snap(job: Dictionary, which: int, start: int, stop: int, mix: PackedFloat32Array) -> void:
	const WIDTH := 1.0  # of the band, as a part of its pitch
	var p: Array = job.spec.parts[which]
	var from := int(p[5] * RATE) if p.size() > 5 else 0
	var end := mini(stop, from + ceili(p[4] * RATE))
	var state: Array = job.get_or_add("snap%d" % which, [0.0, 0.0, 0.0, 0.0])  # goes on from where the last piece ended
	var noise := RandomNumberGenerator.new()
	noise.seed = start * 31 + which
	var turn: float = TAU * p[0] / RATE
	var alpha := sin(turn) * 0.5 * WIDTH
	var gain := 0.5 / sqrt(PI * p[0] * WIDTH / RATE) * alpha / (1.0 + alpha)  # as loud whatever its pitch
	var b1 := 2.0 * cos(turn) / (1.0 + alpha)
	var b2 := (1.0 - alpha) / (1.0 + alpha)
	var x1: float = state[0]
	var x2: float = state[1]
	var y1: float = state[2]
	var y2: float = state[3]
	for i in range(maxi(start, from), end):
		var t := float(i - from) / RATE
		var e: float = p[2] * (t / p[3] if t < p[3] else exp(LN_FLOOR * (t - p[3]) / (p[4] - p[3])))
		var x := noise.randf_range(-1.0, 1.0)
		var y := gain * (x - x2) + b1 * y1 - b2 * y2
		x2 = x1
		x1 = x
		y2 = y1
		y1 = y
		mix[i - start] += e * y
	job["snap%d" % which] = [x1, x2, y1, y2]


## "hum" is the iron in a ballast, at twice the pitch of the mains and what goes with that. It stays as loud from beginning to end.
func _render_hum(p: Array, start: int, stop: int, mix: PackedFloat32Array) -> void:
	const NOTES := [[2, 0.6], [3, 1.0], [4, 0.3], [5, 0.45], [8, 0.07]]  # as multiples of its pitch, and how loud
	var from := int(p[5] * RATE)
	for i in range(maxi(start, from), mini(stop, from + ceili(p[4] * RATE))):
		var t := float(i - from) / RATE
		var e: float = p[2] * minf(1.0, minf(t, p[4] - t) / p[3])
		for n: Array in NOTES:
			mix[i - start] += e * n[1] * sin(TAU * fposmod(t * p[0] * n[0], 1.0))


## The finished sound. If it isn't ready yet, renders it here and now.
func _stream_for(key: String, spec: Dictionary) -> Dictionary:
	var job := {}
	_lock.lock()
	while _rendering == key and not _streams.has(key):
		_lock.unlock()
		OS.delay_msec(1)
		_lock.lock()
	var found: Dictionary = _streams.get(key, {})
	if found.is_empty():
		for i in _jobs.size():
			if _jobs[i].key == key:
				job = _jobs.pop_at(i)
				break
	_lock.unlock()
	if not found.is_empty():
		return found
	if job.is_empty():
		job = _job(key, spec)
	_render_some(job, job.n)
	return _streams[key]


func _play(key: String, spec: Dictionary, gain: float, delay: float) -> AudioStreamPlayer:
	if delay > 0.0:
		get_tree().create_timer(delay, false).timeout.connect(_play.bind(key, spec, gain, 0.0))
		return null
	var st := _stream_for(key, spec)
	for i in _players.size():
		if not _players[_next].stream_paused:
			break
		_next = (_next + 1) % _players.size()  # that one has a sound to finish
	var p := _players[_next]
	p.stream_paused = false
	_next = (_next + 1) % _players.size()
	p.stream = st.s
	p.pitch_scale = 1.0
	p.remove_meta("strikes")
	p.bus = "Music" if key == "swell" else "Effects"
	p.volume_db = linear_to_db(maxf(gain * 0.8 * BOOST / st.scale, 0.00001))
	p.play()
	return p


func _process(delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	while not _thread and not _jobs.is_empty() and Time.get_ticks_usec() - t0 < 3000:
		if _render_some(_jobs[0], 1024):
			_jobs.pop_front()
	if _hiss.playing:
		var now := lerpf(db_to_linear(_hiss.volume_db), _hiss_lin * BOOST, minf(1.0, delta * 5.0))
		_hiss.volume_db = linear_to_db(maxf(now, 0.00001))
		if _hiss_lin == 0.0 and now < 0.0005:
			_hiss.stop()
	if _started:
		var k := minf(1.0, delta / 0.9)
		_d_lin += (_d_target - _d_lin) * k
		_w_lin += (_w_target - _w_lin) * k
		_drone.volume_db = linear_to_db(maxf(_d_lin * 0.8 * BOOST / 5.0, 0.00001))
		_drone_warm.volume_db = linear_to_db(maxf(_w_lin * 0.8 * BOOST / 15.0, 0.00001))
