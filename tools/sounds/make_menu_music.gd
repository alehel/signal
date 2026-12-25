extends SceneTree
## Makes the music of the menu, as a WAV: the story in a minute, made only from the pitches of the glyphs
## (and octaves of them), over the drone. It loops: the drone and the last echoes go on through the join. BELLS and PADS are the score, and the functions the instruments.
##
##   godot --headless --path . --script tools/sounds/make_menu_music.gd -- --out=build/menu.wav
##
## The game plays sounds/music/menu.ogg, which is made from that. The README says how.

const RATE := 22050
const LENGTH := 68.0  ## Keep it a multiple of 4, as the drone repeats every 4 seconds. LOOPS in scripts/synth.gd is the same.
const IN_SEC := 3.0    ## It fades in until the first bell, but only the first time.
const BLOCK := 1024   ## Vorbis fills up its last block with silence, which would click in the join, so the file ends with a block.
const ECHO_SEC := 6.0  ## How long the last echoes can take to die away. They go on into the start.
const PEAK := 0.7  ## The loudest it gets. MENU_MUSIC in scripts/synth.gd takes it down to fit the game.
const LN_FLOOR := -9.2103  ## log(0.0001): where exponential decays end

## [start, glyph, volume, pan from -1 to 1]
const BELLS := [
	# Counting.
	[3.0, "n1", 0.10, -0.2], [6.5, "n1", 0.09, -0.2], [7.4, "n2", 0.10, 0.1],
	[11.0, "n1", 0.08, -0.3], [11.9, "n2", 0.09, 0.0], [12.8, "n3", 0.10, 0.3],
	[16.0, "n1", 0.07, -0.4], [16.8, "n2", 0.08, -0.2], [17.6, "n3", 0.09, 0.0], [18.4, "n4", 0.10, 0.2], [19.3, "n5", 0.10, 0.4],
	# 1 + 1 = 2. Yes.
	[23.0, "n1", 0.10, -0.3], [24.0, "plus", 0.09, -0.1], [25.0, "n1", 0.10, 0.1], [26.0, "eq", 0.09, 0.2], [27.2, "n2", 0.11, 0.0], [29.4, "yes", 0.07, 0.3],
	# Me. You. They are the same note, and come closer until they are together.
	[33.0, "me", 0.11, -0.5], [35.2, "you", 0.09, 0.5], [37.6, "me", 0.10, -0.3], [38.7, "you", 0.09, 0.3], [40.6, "me", 0.09, -0.1], [40.6, "you", 0.08, 0.1],
	# Home.
	[43.4, "home", 0.11, 0.0], [44.6, "n3", 0.09, 0.2], [45.8, "you", 0.09, 0.4], [48.4, "home", 0.10, 0.0], [51.4, "home", 0.09, 0.0],
	# Home + them = 0.
	[56.0, "home", 0.09, -0.2], [57.2, "plus", 0.07, 0.0], [58.4, "them", 0.11, 0.2], [59.8, "eq", 0.06, 0.0], [62.0, "n0", 0.09, 0.0]]

## [start, length, glyphs, volume]
const PADS := [
	[7.0, 13.0, ["n1", "n4"], 0.030], [16.5, 12.0, ["n0", "n2", "n3"], 0.028], [25.0, 10.0, ["plus", "n2", "n5"], 0.026],
	[32.0, 12.5, ["me", "n1", "eq"], 0.030], [41.5, 13.5, ["home", "n3", "you"], 0.032]]

var left := PackedFloat32Array()
var right := PackedFloat32Array()


func _initialize() -> void:
	var began := Time.get_ticks_msec()
	var path := "build/menu.wav"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			path = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	left.resize(int(LENGTH * RATE))
	right.resize(left.size())
	for b: Array in BELLS:
		_bell(b[0], Glyphs.PITCH[b[1]], b[2], b[3])
	for p: Array in PADS:
		for i in p[2].size():
			_pad(p[0] + i * 0.5, p[1], Glyphs.PITCH[p[2][i]], p[3], [-0.5, 0.0, 0.5][i])
	_growl(46.5, 12.5)
	var room := [_reverb(left, 0), _reverb(right, 23)]
	for i in left.size():
		left[i] = left[i] * 0.75 + room[0][i]
		right[i] = right[i] * 0.75 + room[1][i]
	_drone()  # last, as the reverb would only blur it
	_save(path)
	print("made in %.1f s" % ((Time.get_ticks_msec() - began) / 1000.0))
	quit()


## The game's own bell.
func _bell(at: float, f: float, v: float, pan: float) -> void:
	for p: Array in [[1.0, 1.0, 1.6], [2.01, 0.3, 0.7], [3.02, 0.05, 0.35]]:
		var step: float = TAU * f * p[0] / RATE
		var from := int(at * RATE)
		for i in int(p[2] * 1.5 * RATE):
			var t := float(i) / RATE
			var e: float = v * p[1] * (t / 0.012 if t < 0.012 else exp(LN_FLOOR * (t - 0.012) / (p[2] * 1.5)))
			var s := e * sin(step * i)
			left[from + i] += s * sqrt(0.5 - pan * 0.5)
			right[from + i] += s * sqrt(0.5 + pan * 0.5)


## Two voices a little out of tune with each other, that swell and die away. The higher partials come in later.
func _pad(at: float, length: float, f: float, v: float, pan: float) -> void:
	var from := int(at * RATE)
	var n := int(length * RATE)
	for voice in 2:
		var gl := sqrt(0.5 - clampf(pan + [-0.4, 0.4][voice], -1, 1) * 0.5)
		var gr := sqrt(0.5 + clampf(pan + [-0.4, 0.4][voice], -1, 1) * 0.5)
		var step: float = TAU * f * [0.9988, 1.0012][voice] / RATE
		for i in n:
			var e := sin(PI * i / n)
			e *= e
			var ph := step * i + 0.25 * sin(TAU * (0.31 + voice * 0.07) * i / RATE)  # like a tired tape
			var s := v * e * (sin(ph) + e * (0.30 * sin(ph * 2.0) + 0.10 * sin(ph * 3.0)))
			left[from + i] += s * gl
			right[from + i] += s * gr


## Them: their note and the one below, beating against a neighbour that doesn't fit.
func _growl(at: float, length: float) -> void:
	var from := int(at * RATE)
	var n := int(length * RATE)
	for p: Array in [[61.75, 0.060], [63.1, 0.045], [123.5, 0.050], [125.2, 0.035], [247.0, 0.010]]:
		for i in n:
			var k := float(i) / n
			var e := pow(k / 0.8, 2.0) if k < 0.8 else pow((1.0 - k) / 0.2, 2.0)
			var ph := fposmod(p[0] * i / RATE, 1.0)
			var s: float = p[1] * e * (4.0 * absf(ph - 0.5) - 1.0)
			left[from + i] += s
			right[from + i] += s


## The game's drone. It gives way to them, and comes back after.
func _drone() -> void:
	for p: Array in [[55.0, 0.05, true], [55.25, 0.02, true], [82.5, 0.03, false], [110.0, 0.018, false], [110.25, 0.008, false]]:
		for i in left.size():
			var t := float(i) / RATE
			var e := 1.0 - 0.75 * smoothstep(46.0, 54.0, t) * (1.0 - smoothstep(58.0, 61.0, t))
			var ph := fposmod(p[0] * t, 1.0)
			var s: float = 1.28 * p[1] * e * (4.0 * absf(ph - 0.5) - 1.0 if p[2] else sin(ph * TAU))
			left[i] += s
			right[i] += s


## Eight echoes that feed themselves, and four that smear them out (Freeverb).
func _reverb(sound: PackedFloat32Array, spread: int) -> PackedFloat32Array:
	var dry := sound.duplicate()
	dry.resize(sound.size() + int(ECHO_SEC * RATE))
	var wet := PackedFloat32Array()
	wet.resize(dry.size())
	for size: int in [558, 594, 638, 678, 711, 745, 778, 808]:
		var line := PackedFloat32Array()
		line.resize(size + spread)
		var low := 0.0
		var k := 0
		for i in dry.size():
			var out := line[k]
			low = out * 0.65 + low * 0.35
			line[k] = dry[i] + low * 0.93
			wet[i] += out * 0.045
			k = k + 1 if k + 1 < line.size() else 0
	for size: int in [278, 220, 170, 112]:
		var line := PackedFloat32Array()
		line.resize(size + spread)
		var k := 0
		for i in wet.size():
			var out := line[k]
			line[k] = wet[i] + out * 0.5
			wet[i] = out - wet[i]
			k = k + 1 if k + 1 < line.size() else 0
	for i in range(sound.size(), wet.size()):
		wet[i - sound.size()] += wet[i]
	wet.resize(sound.size())
	return wet


func _save(path: String) -> void:
	var peak := 0.0
	for i in left.size():
		peak = maxf(peak, maxf(absf(left[i]), absf(right[i])))
	var gain := PEAK / peak
	print("peak before levelling: %.4f" % peak)
	# After LENGTH comes a bit of the start again, without the fade. The game goes back by LENGTH from the end of
	# that, so it never comes to the fade again.
	var n := ceili((LENGTH + IN_SEC + 1.0) * RATE / BLOCK) * BLOCK
	var data := PackedByteArray()
	data.resize(n * 4)
	for i in n:
		var from := i % left.size()
		var fade := minf(1.0, i / (IN_SEC * RATE))
		data.encode_s16(i * 4, int(left[from] * gain * fade * 32767.0))
		data.encode_s16(i * 4 + 2, int(right[from] * gain * fade * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = true
	s.data = data
	print("saved: ", error_string(s.save_to_wav(path)))
