class_name Synth
extends Node
## All of Signal's sound, made from sine and triangle waves.
##
## Each sound is rendered once into a small WAV and then replayed from a pool
## of players, so nothing heavy runs per audio frame. Sounds are pre-rendered
## a few milliseconds per frame while the opening screen waits for a tap.

const RATE := 22050
const BOOST := 1.6          ## overall loudness
const LN_FLOOR := -9.2103   ## log(0.0001): where exponential decays end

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


func _ready() -> void:
	for i in 24:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_drone = AudioStreamPlayer.new()
	_drone_warm = AudioStreamPlayer.new()
	add_child(_drone)
	add_child(_drone_warm)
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


func set_muted(m: bool) -> void:
	AudioServer.set_bus_mute(0, m)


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


func swell() -> void:
	_play("swell", _spec_swell(), 1.0, 0.0)


# --- sound recipes: partials are [freq, "sin"|"tri", amp, attack, length (0 = held)] ---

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
	var n := int(spec.length * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	_jobs.append({"key": key, "spec": spec, "data": data, "n": n, "i": 0})


func _render_some(job: Dictionary, count: int) -> bool:
	var spec: Dictionary = job.spec
	var parts: Array = spec.parts
	var sc: float = spec.scale
	var data: PackedByteArray = job.data
	var n: int = job.n
	var start: int = job.i
	var stop := mini(n, start + count)
	for i in range(start, stop):
		var t := float(i) / RATE
		var v := 0.0
		for p in parts:
			var att: float = p[3]
			var dur: float = p[4]
			var e := 1.0
			if dur > 0.0:
				if t >= dur:
					continue
				e = t / att if t < att else exp(LN_FLOOR * (t - att) / (dur - att))
			elif att > 0.0 and t < att:
				e = t / att
			var ph := fposmod(t * float(p[0]), 1.0)
			var wv := sin(ph * TAU) if p[1] == "sin" else 4.0 * absf(ph - floorf(ph + 0.5)) - 1.0
			v += wv * e * float(p[2])
		data.encode_s16(i * 2, int(clampf(v * sc, -1.0, 1.0) * 32767.0))
	job.data = data
	job.i = stop
	if stop < n:
		return false
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = data
	if spec.get("loop", false):
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = n
	_streams[job.key] = {"s": s, "scale": sc}
	return true


func _stream_for(key: String, spec: Dictionary) -> Dictionary:
	if _streams.has(key):
		return _streams[key]
	for i in _jobs.size():
		if _jobs[i].key == key:
			var job: Dictionary = _jobs[i]
			_jobs.remove_at(i)
			_render_some(job, job.n)
			return _streams[key]
	_queue(key, spec)
	var job: Dictionary = _jobs.pop_back()
	_render_some(job, job.n)
	return _streams[key]


func _play(key: String, spec: Dictionary, gain: float, delay: float) -> void:
	if delay > 0.0:
		get_tree().create_timer(delay).timeout.connect(_play.bind(key, spec, gain, 0.0))
		return
	var st := _stream_for(key, spec)
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = st.s
	p.volume_db = linear_to_db(maxf(gain * 0.8 * BOOST / st.scale, 0.00001))
	p.play()


func _process(delta: float) -> void:
	var t0 := Time.get_ticks_usec()
	while not _jobs.is_empty() and Time.get_ticks_usec() - t0 < 3000:
		if _render_some(_jobs[0], 1024):
			_jobs.pop_front()
	if _started:
		var k := minf(1.0, delta / 0.9)
		_d_lin += (_d_target - _d_lin) * k
		_w_lin += (_w_target - _w_lin) * k
		_drone.volume_db = linear_to_db(maxf(_d_lin * 0.8 * BOOST / 5.0, 0.00001))
		_drone_warm.volume_db = linear_to_db(maxf(_w_lin * 0.8 * BOOST / 15.0, 0.00001))
