class_name SoundRenderer
extends RefCounted
## Turns a recipe into sound: those in tools/sounds/ ahead of time, and those in live_sounds.gd during the game. A recipe is a dictionary:
##
##   length   In seconds.
##   parts    What it is made of, all added together. Each is
##            [pitch in Hz, kind, volume, attack, length (0 = held), start (0 if left out)].
##   drive    Bends the tops of the waves, so that it sounds louder than it is. Left out if it shouldn't.
##   loop     Whether it goes on and on. Synth.LOOPS needs a line for it too.
##   blend    For a loop of noise: over this many seconds its start is mixed with what would come after its end, so that
##            the join isn't heard.
##   seed     Another number gives other noise. 0 if left out. Only for "noise" and "deep noise".
##
## The kinds of part:
##
##   sin, tri      A note.
##   noise         All pitches at once.
##   deep noise    With little left of the high ones.
##   snap          Noise from around one pitch, as when two hard things meet.
##   hum           The iron in a ballast.
##   drop, blast   What explosions are made of.
##
## tone(), notes() and bells() write the simple ones.

const RATE := 22050
const PIECE := 4096         ## The noise starts over with a new seed for every piece. Another size sounds a bit different.
const LN_FLOOR := -9.2103   ## log(0.0001): where exponential decays end


## One short note.
static func tone(f: float, dur: float, kind := "sin") -> Dictionary:
	return notes([[f, dur, kind]])


## Several of them: [pitch, length, kind, volume (1 if left out), start (0 if left out)].
static func notes(them: Array) -> Dictionary:
	var parts := []
	var length := 0.0
	for n: Array in them:
		var start: float = n[4] if n.size() > 4 else 0.0
		parts.append([n[0], n[2], n[3] if n.size() > 3 else 1.0, 0.012, n[1], start])
		length = maxf(length, start + n[1] + 0.05)
	return {"length": length, "parts": parts}


## Bells: [pitch, volume (1 if left out), start (0 if left out)].
static func bells(them: Array) -> Dictionary:
	var parts := []
	var length := 0.0
	for b: Array in them:
		var v: float = b[1] if b.size() > 1 else 1.0
		var start: float = b[2] if b.size() > 2 else 0.0
		parts += [[b[0], "sin", v, 0.012, 1.6, start], [b[0] * 2.01, "sin", 0.3 * v, 0.012, 0.7, start], [b[0] * 3.02, "tri", 0.07 * v, 0.012, 0.35, start]]
		length = maxf(length, start + 1.65)
	return {"length": length, "parts": parts}


static func render(recipe: Dictionary) -> PackedFloat32Array:
	var sound := PackedFloat32Array()
	var job := {"spec": recipe}
	var n := int(recipe.length * RATE)
	var blend := int(recipe.get("blend", 0.0) * RATE)
	for start in range(0, n + blend, PIECE):
		sound.append_array(_render_piece(job, start, mini(n + blend, start + PIECE)))
	for i in blend:
		var k := float(i) / blend
		sound[i] = sound[i] * sqrt(k) + sound[n + i] * sqrt(1.0 - k)
	sound.resize(n)
	return sound


## Adds the samples from `start` to `stop`. `job` remembers how the parts ended, so that the next piece goes on from there.
static func _render_piece(job: Dictionary, start: int, stop: int) -> PackedFloat32Array:
	var spec: Dictionary = job.spec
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
			noise.seed = start + 1 + int(spec.get("seed", 0))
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
	if drive:
		for i in mix.size():
			mix[i] = tanh(mix[i] * drive)
	return mix


## The two kinds of part that explosions are made of. "drop" is a thump, that falls from five times its pitch.
## "blast" is noise that starts out with all below its pitch in it, gets duller, and crackles all the while.
static func _render_blast(job: Dictionary, which: int, start: int, stop: int, mix: PackedFloat32Array) -> void:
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
static func _render_snap(job: Dictionary, which: int, start: int, stop: int, mix: PackedFloat32Array) -> void:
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
static func _render_hum(p: Array, start: int, stop: int, mix: PackedFloat32Array) -> void:
	const NOTES := [[2, 0.6], [3, 1.0], [4, 0.3], [5, 0.45], [8, 0.07]]  # as multiples of its pitch, and how loud
	var from := int(p[5] * RATE)
	for i in range(maxi(start, from), mini(stop, from + ceili(p[4] * RATE))):
		var t := float(i - from) / RATE
		var e: float = p[2] * minf(1.0, minf(t, p[4] - t) / p[3])
		for n: Array in NOTES:
			mix[i - start] += e * n[1] * sin(TAU * fposmod(t * p[0] * n[0], 1.0))
