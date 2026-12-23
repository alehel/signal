class_name Synth
extends Node
## All of Signal's sound, made from sine and triangle waves.
##
## Each sound is rendered once into a small WAV and then replayed from a pool
## of players, so nothing heavy runs per audio frame. Sounds are pre-rendered on
## a thread of their own. In a browser without threads they are rendered a few
## milliseconds per frame instead, while the opening screen waits for a tap.
##
## The drone and the swell are the music; the rest are effects. Each has a volume.
## While the game is paused the music goes on and the effects wait.

const RATE := 22050
const BOOST := 1.6          ## overall loudness
const LN_FLOOR := -9.2103   ## log(0.0001): where exponential decays end

var _sample: AudioStreamPlayer  ## Lets you hear the music's volume, from the settings.
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _streams := {}          ## key -> {"s": AudioStreamWAV, "scale": float}
var _jobs: Array[Dictionary] = []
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
	if OS.has_feature("threads"):
		_thread = Thread.new()
		_thread.start(_render_all, Thread.PRIORITY_LOW)


func _exit_tree() -> void:
	if _thread:
		_quit = true
		_thread.wait_to_finish()


# --- public ---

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


## A bit of music to judge the volume by. The drone alone is too quiet for that, and
## it doesn't play in the menu.
func sample_music() -> void:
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
func rumble() -> void:
	tone(49.0, 2.5, "tri", 0.2)
	tone(51.9, 2.5, "tri", 0.2)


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


func _spec_hiss() -> Dictionary:
	return {"length": 3.0, "loop": true, "scale": 0.8, "parts": [[0.0, "noise", 0.6, 0.0, 0.0]]}


## One line of the printer: the pins, and the head running back.
func _spec_print() -> Dictionary:
	var parts := [[196.0, "tri", 0.3, 0.01, 0.10, 0.27]]
	for i in 9:
		parts.append([1174.0 + (i * 5 % 4) * 90.0, "tri", 0.6, 0.002, 0.04, i * 0.028])
		parts.append([0.0, "noise", 0.5, 0.002, 0.03, i * 0.028])
	return {"length": 0.38, "scale": 0.7, "parts": parts}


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
	for p: Array in spec.parts:
		var f: float = p[0]
		var is_sin: bool = p[1] == "sin"
		var noise: RandomNumberGenerator = RandomNumberGenerator.new() if p[1] == "noise" else null
		if noise:
			noise.seed = start + 1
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
			if noise:
				mix[i - start] += e * noise.randf_range(-1.0, 1.0)
				continue
			var ph := fposmod(t * f, 1.0)
			mix[i - start] += e * (sin(ph * TAU) if is_sin else 4.0 * absf(ph - floorf(ph + 0.5)) - 1.0)
	var chunk := PackedByteArray()
	chunk.resize(mix.size() * 2)
	for i in mix.size():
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
