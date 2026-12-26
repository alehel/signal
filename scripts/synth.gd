class_name Synth
extends Node
## Plays all of Signal's sound. Most of it is the files in sounds/, which are made in code too, but ahead of time. Each folder there
## has a script with the same name in tools/sounds/, which has the recipe for each of its files. To change a sound,
## change that and run tools/sounds/make_sounds.gd. How loud it is played is up to the game.
## Sounds that depend on what happens, like footsteps, are made as they are needed, from live_sounds.gd.
##
## What is in sounds/music/ is the music; the rest are effects. Each has a volume.
## While the game is paused the music goes on and the effects wait.

const LEVEL := 0.5          ## How loud the files are made, as a part of what their recipes say, so that there is room for all of it.
const GAIN := 1.28 / LEVEL  ## overall loudness
const LOOPS := {"music/menu": 68.0, "music/drone": 4.0, "music/drone_warm": 4.0, "computer/hiss": 3.0, "outdoors/wind": 18.0}  ## Seconds. Their files are a little longer, so that the join isn't heard: see _load_all().
const MENU_MUSIC := -5.3    ## In dB. Takes the drone in it to the level of the one here.
const WIND := 0.10          ## Outdoors, in a wind of 6 m/s.
const DRONE := 0.2
const DRONE_WARM := 0.067

var _sample: AudioStreamPlayer  ## Lets you hear the music's volume, from the settings.
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _strikes := {}          ## light -> the player with the sound of its tube
var _sounds := {}           ## "computer/key" -> AudioStreamOggVorbis
var _live := {}             ## Those of live_sounds.gd that can come again just the same: name -> AudioStreamWAV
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
var _making := -1           ## The task that makes a sound beside the game, or -1.
var _wind: AudioStreamPlayer
var _wind_lin := 0.0        ## How much of it you hear,
var _gust := 1.0            ## and how hard it blows.


func _ready() -> void:
	_load_all()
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
	_wind = AudioStreamPlayer.new()
	_wind.bus = "Effects"
	add_child(_wind)


## So that nothing has to be loaded in the middle of the game.
func _load_all() -> void:
	for folder in ResourceLoader.list_directory("res://sounds"):
		for file in ResourceLoader.list_directory("res://sounds/" + folder):
			if file.get_extension() == "ogg":
				_sounds[folder + file.get_basename()] = load("res://sounds/" + folder + file)
	for sound: String in LOOPS:
		var it: AudioStreamOggVorbis = _sounds[sound]
		it.loop = true
		# After the loop comes a bit of its start again, and the game goes back by the length of the loop from the end of that.
		it.loop_offset = it.get_length() - LOOPS[sound] + 0.5 / 22050.0  # it is rounded down to a sample


func play_menu_music() -> void:
	_menu_music = AudioStreamPlayer.new()
	_menu_music.stream = _sounds["music/menu"]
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
	_drone.stream = _sounds["music/drone"]
	_drone_warm.stream = _sounds["music/drone_warm"]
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
	_wind.stream_paused = on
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
		_sample = _start(_sounds["music/swell"], 0.5, 1.0, "Music")


func end_sample() -> void:
	if _sample and _sample.stream == _sounds["music/swell"]:
		_sample.stop()
	_sample = null


func drone_level(v: float, warmth := 0.0) -> void:
	_d_target = v
	_w_target = warmth


## Plays sounds/`sound`.ogg, at volume `v`, after `delay` seconds. With a `pitch` of 2 it sounds an octave higher.
func play(sound: String, v: float, delay := 0.0, pitch := 1.0) -> void:
	if delay > 0.0:
		get_tree().create_timer(delay, false).timeout.connect(play.bind(sound, v, 0.0, pitch))
	else:
		_start(_sounds[sound], v, pitch, "Music" if sound.begins_with("music/") else "Effects")


func glyph(k: String) -> void:
	if Glyphs.PITCH.has(k):
		play("glyphs/" + k, 0.11)


## One dot more. `i` is how many there were.
func blip(i: int) -> void:
	_start(_once("count %d" % i, LiveSounds.count.bind(i)), 0.06)


## One dot less. `i` is how many have gone.
func take_away(i: int) -> void:
	_start(_once("take away %d" % i, LiveSounds.take_away.bind(i)), 0.06)


func good() -> void:
	play("signal/good", 0.16)


func bad() -> void:
	play("signal/bad", 0.14)


## One chirp of a picture coming in, like slow-scan radio.
func chirp(i: int) -> void:
	_start(_once("chirp %d" % (i % 6), LiveSounds.chirp.bind(i % 6)), 0.025)


## Them: a low, beating growl.
func rumble(v := 0.2) -> void:
	play("signal/rumble", v)


## The ground bursts open. `which` is 0 to 3, and each sounds a bit different.
func boom(v: float, which: int) -> void:
	# There are many of them, so no two are quite the same.
	play("ruin/boom_%d" % which, v, 0.0, randf_range(0.88, 1.12))


## Fire everywhere. It swells and dies away, so call it again every 2 s or so to make it go on.
func roar(v: float) -> void:
	play("ruin/roar", v)


## Something enormous comes down.
## Everything else gives way to it for a moment, so that it hits harder.
func crash(v: float) -> void:
	for p in _players:
		if p.playing and p.bus == "Effects":
			p.volume_db -= 12.0
	_d_lin *= 0.15
	play("ruin/crash", v)


## "Them". It is felt more than heard, and no two of its notes go together.
func howl(v: float) -> void:
	play("ruin/howl", v)


## What is left in your ears after a blast.
func ringing(v: float) -> void:
	play("ruin/ears", v)


## Steel that gives way.
func groan(v: float) -> void:
	play("ruin/groan", v)


## The thin whine of a tube switching off.
func switch_off() -> void:
	play("signal/switch_off", 0.03)
	drone_level(0.0)


## The noise of the receiver, at volume `v`. Goes on until it is set to 0.
func hiss(v: float) -> void:
	_hiss_lin = v
	if v > 0.0 and not _hiss.playing:
		_hiss.stream = _sounds["computer/hiss"]
		_hiss.volume_db = -80.0
		_hiss.play()


## The wind outdoors. `v` is how much of it you hear, from 0 to 1, and `gust` how hard it blows: 1 is the mean. Goes
## on until `v` is set to 0.
func wind(v: float, gust: float) -> void:
	_wind_lin = v
	_gust = gust
	if v > 0.0 and not _wind.playing:
		_wind.stream = _sounds["outdoors/wind"]
		_wind.volume_db = -80.0
		_wind.play()


## A matrix printer at work: line after line, for `sec` seconds.
func printer(sec: float, v := 0.09) -> void:
	for i in int(sec / 0.4):
		play("station/printer_line", v, i * 0.4)


## A modem calling: the number, the answer, and then the two of them agreeing.
func modem() -> void:
	play("computer/modem", 0.05)


## A desk phone from the 1990s: one warbling ring. `is_far` is how it sounds through a
## floor, which takes the edge off it.
func ring(v := 0.12, is_far := false) -> void:
	play("station/phone_ring_far" if is_far else "station/phone_ring", v)


## Hot water that comes up in the coffee maker. `part` is how much of it has done so, from 0 to 1.
## Each burst takes so long to make that it would hold up the game, so that is done beside it.
func coffee(v: float, part: float) -> void:
	_end_making()
	_making = WorkerThreadPool.add_task(func() -> void: _start_made.call_deferred(_wav(LiveSounds.coffee(part)), v))


## The game may have started again while it was made, and then this is on its way out.
func _start_made(sound: AudioStream, v: float) -> void:
	if is_inside_tree():
		_start(sound, v)


func _end_making() -> void:
	if _making >= 0:
		WorkerThreadPool.wait_for_task_completion(_making)
		_making = -1


func _exit_tree() -> void:
	_end_making()


## A switch: "wall", "desk lamp", "bed lamp" or "coffee maker".
func click(which: String, on: bool) -> void:
	# No two presses are quite the same.
	play("station/switch_%s_%s" % [which.replace(" ", "_"), "on" if on else "off"], 0.9, 0.0, randf_range(0.97, 1.03))


## The tube of a ceiling light, `long` metres, from the click of its switch until it is steady (see Station.strike()).
func strike(light: String, long: float) -> void:
	end_strike(light)
	_strikes[light] = _start(_sounds["station/tube_%d" % roundi(long * 100.0)], 1.0)
	_strikes[light].set_meta("strikes", light)


## For when it is switched off again before that.
func end_strike(light: String) -> void:
	var p: AudioStreamPlayer = _strikes.get(light)
	_strikes.erase(light)
	# By now the player may have moved on to something else.
	if p and p.get_meta("strikes", "") == light:
		p.stop()


func swell() -> void:
	play("music/swell", 0.5)


## A step on the floor, or on the gravel outside. `i` counts them, as your feet don't sound the same.
func step(i: int, is_out: bool) -> void:
	_start(_once("step %d" % (i % 2), LiveSounds.step.bind(i % 2)), 0.16)
	if is_out:
		_start(_wav(LiveSounds.gravel()), 0.035)


## The dish turning, at `speed` degrees a second. Call it again every 0.12 s for as long as it does.
func dish_motor(speed: float) -> void:
	_start(_wav(LiveSounds.dish_motor(speed)), 0.05)


## One bit of a muffled voice on the phone.
func phone_voice(letter: int) -> void:
	_start(_once("phone voice %d" % (letter % 4), LiveSounds.phone_voice.bind(letter % 4)), 0.05)


## Houses going dark. `part` is how far the end has come, from 0 to 1.
func lights_out(part: float) -> void:
	var tenth := snappedf(part, 0.1)
	_start(_once("lights out %.1f" % tenth, LiveSounds.lights_out.bind(tenth)), 0.035)


## Makes the sound the first time, and keeps it for the next.
func _once(sound: String, recipe: Callable) -> AudioStreamWAV:
	if not _live.has(sound):
		_live[sound] = _wav(recipe.call())
	return _live[sound]


func _wav(recipe: Dictionary) -> AudioStreamWAV:
	var made := SoundRenderer.render(recipe)
	var data := PackedByteArray()
	data.resize(made.size() * 2)
	for i in made.size():
		data.encode_s16(i * 2, int(clampf(made[i] * LEVEL, -1.0, 1.0) * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = SoundRenderer.RATE
	s.data = data
	return s


func _start(sound: AudioStream, v: float, pitch := 1.0, bus := "Effects") -> AudioStreamPlayer:
	for i in _players.size():
		if not _players[_next].stream_paused:
			break
		_next = (_next + 1) % _players.size()  # that one has a sound to finish
	var p := _players[_next]
	p.stream_paused = false
	_next = (_next + 1) % _players.size()
	p.stream = sound
	p.pitch_scale = pitch
	p.remove_meta("strikes")
	p.bus = bus
	p.volume_db = linear_to_db(maxf(v * GAIN, 0.00001))
	p.play()
	return p


func _process(delta: float) -> void:
	if _hiss.playing:
		var now := lerpf(db_to_linear(_hiss.volume_db), _hiss_lin * GAIN, minf(1.0, delta * 5.0))
		_hiss.volume_db = linear_to_db(maxf(now, 0.00001))
		if _hiss_lin == 0.0 and now < 0.0005:
			_hiss.stop()
	if _wind.playing:
		# Twice the wind is more than twice as loud, and a little higher.
		var goal := _wind_lin * WIND * GAIN * lerpf(0.25, 1.0, pow(_gust, 1.5))
		var now := lerpf(db_to_linear(_wind.volume_db), goal, minf(1.0, delta * 3.0))
		_wind.volume_db = linear_to_db(maxf(now, 0.00001))
		_wind.pitch_scale = lerpf(0.88, 1.0, _gust)
		if _wind_lin == 0.0 and now < 0.0005:
			_wind.stop()
	if _started:
		var k := minf(1.0, delta / 0.9)
		_d_lin += (_d_target - _d_lin) * k
		_w_lin += (_w_target - _w_lin) * k
		_drone.volume_db = linear_to_db(maxf(_d_lin * DRONE * GAIN, 0.00001))
		_drone_warm.volume_db = linear_to_db(maxf(_w_lin * DRONE_WARM * GAIN, 0.00001))
