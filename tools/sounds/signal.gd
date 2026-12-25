extends RefCounted
## What happens on the monitor once the signal is there, apart from the glyphs themselves.


static func recipes() -> Dictionary:
	return {
		"good": SoundRenderer.bells([[523.3, 0.5], [659.3, 0.5, 0.09], [784.0, 0.5, 0.18], [1046.5, 0.5, 0.27]]),
		"bad": SoundRenderer.notes([[98.0, 0.6, "tri"], [103.8, 0.6, "tri"]]),
		"touch": SoundRenderer.bells([[Glyphs.PITCH["you"]], [Glyphs.PITCH["you"] * 1.5, 0.375, 0.15]]),  # you touch the glass, and it answers
		"glitch": SoundRenderer.tone(98.0, 0.6, "tri"),
		"switch_off": SoundRenderer.tone(2093.0, 0.6),  # the thin whine of a tube
		"rumble": SoundRenderer.notes([[49.0, 2.5, "tri"], [51.9, 2.5, "tri"]])}  # them: a low, beating growl
