extends SceneTree
## Makes the sounds of the game: every file in sounds/, except for the music of the menu, which has a tool of its own.
##
##   godot --headless --path . --script tools/sounds/make_sounds.gd
##
## After `--`:
##
##   --only=NAME,NAME   Just these: "computer" for all in that folder, or "computer/key" for one.
##
## Each folder in sounds/ has a script here with the same name, and in it a recipe for each file. So
## sounds/computer/key.ogg is "key" in computer.gd. scripts/sound_renderer.gd says how a recipe is written.
##
## Sounds that depend on what happens in the game aren't here: the game makes them itself, from scripts/live_sounds.gd.
##
## It needs an ffmpeg with libvorbis. ffmpeg's own Vorbis encoder isn't good enough: it smears out the clicks. If the
## ffmpeg in your path doesn't have it, put another one in the environment variable FFMPEG.

const GROUPS := {
	"computer": preload("computer.gd"), "glyphs": preload("glyphs.gd"), "music": preload("music.gd"),
	"outdoors": preload("outdoors.gd"), "ruin": preload("ruin.gd"), "signal": preload("signal.gd"), "station": preload("station.gd")}
const FFMPEGS := ["ffmpeg", "/opt/homebrew/opt/ffmpeg@7/bin/ffmpeg", "/opt/homebrew/opt/ffmpeg@6/bin/ffmpeg"]
const QUALITY := "8"        ## Of the files, from 0 to 10.
const BLOCK := 1024         ## A loop has to end with a whole block, or there is a bit of silence in the join.
const LEAD := 1.0           ## Seconds of the start that come again after a loop, at least. Synth goes back by the length of the loop from the end.

var _ffmpeg := ""
var _names: Array[String] = []
var _recipes := {}  ## name -> recipe
var _report := {}   ## name -> what to say about it
var _lock := Mutex.new()


func _initialize() -> void:
	var began := Time.get_ticks_msec()
	var only := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	for group: String in GROUPS:
		var found: Dictionary = GROUPS[group].recipes()
		for sound: String in found:
			var path := group + "/" + sound
			if only.is_empty() or group in only or path in only:
				_recipes[path] = found[sound]
				_names.append(path)
	for name in only:
		if not _names.any(func(n: String) -> bool: return n == name or n.begins_with(name + "/")):
			_fail("there is no recipe for %s" % name)
			return
	_ffmpeg = _find_ffmpeg()
	if not _ffmpeg:
		_fail("no ffmpeg with libvorbis: see the top of tools/sounds/make_sounds.gd")
		return
	for name in _names:
		DirAccess.make_dir_recursive_absolute("res://sounds/" + name.get_base_dir())
	var all := WorkerThreadPool.add_group_task(_make, _names.size())
	WorkerThreadPool.wait_for_group_task_completion(all)
	var failed := 0
	for name in _names:
		print("%-28s %s" % [name, _report[name]])
		failed += int((_report[name] as String).begins_with("FAILED"))
	print("%d sounds in %.1f s, %d failed" % [_names.size(), (Time.get_ticks_msec() - began) / 1000.0, failed])
	quit(mini(failed, 1))


func _fail(why: String) -> void:
	printerr(why)
	quit(1)


func _find_ffmpeg() -> String:
	var ours := OS.get_environment("FFMPEG")
	for it: String in [ours] if ours else FFMPEGS:
		var said := []
		if OS.execute(it, ["-hide_banner", "-h", "encoder=libvorbis"], said, true) == 0 and "Encoder libvorbis" in said[0]:
			return it
	return ""


## Runs on several threads at once.
func _make(i: int) -> void:
	var said := _make_one(_names[i])
	_lock.lock()
	_report[_names[i]] = said
	_lock.unlock()


func _make_one(name: String) -> String:
	var recipe: Dictionary = _recipes[name]
	if recipe.get("loop", false) != Synth.LOOPS.has(name) or Synth.LOOPS.get(name, recipe.length) != recipe.length:
		return "FAILED: LOOPS in scripts/synth.gd says something else about whether it loops, or how long it is"
	var sound := SoundRenderer.render(recipe)
	var peak := 0.0
	for i in sound.size():
		sound[i] *= Synth.LEVEL
		peak = maxf(peak, absf(sound[i]))
	if peak > 1.0:
		return "FAILED: too loud for a file, by %.1f dB. Turn all of its parts down, and play it louder" % linear_to_db(peak)
	if recipe.get("loop", false):
		var once := sound.size()
		for i in ceili((once + LEAD * SoundRenderer.RATE) / BLOCK) * BLOCK - once:
			sound.append(sound[i])
	var raw := OS.get_temp_dir().path_join("signal-%d-%s.f32" % [OS.get_process_id(), name.replace("/", "-")])
	var file := FileAccess.open(raw, FileAccess.WRITE)
	if not file:
		return "FAILED: can't write " + raw
	file.store_buffer(sound.to_byte_array())
	file.close()
	# "bitexact" makes the same sound the same file every time, so that git only sees those that changed.
	var said := []
	var code := OS.execute(_ffmpeg, ["-v", "error", "-y", "-f", "f32le", "-ar", str(SoundRenderer.RATE), "-ac", "1", "-i", raw,
		"-c:a", "libvorbis", "-q:a", QUALITY, "-fflags", "+bitexact", "-flags:a", "+bitexact",
		ProjectSettings.globalize_path("res://sounds/%s.ogg" % name)], said, true)
	DirAccess.remove_absolute(raw)
	if code != 0:
		return "FAILED: ffmpeg says: %s" % said[0]
	return "%5.2f s, peak %5.1f dB" % [float(sound.size()) / SoundRenderer.RATE, linear_to_db(maxf(peak, 0.00001))]
