extends RefCounted
## What you do and hear inside the house: the phone, the printer, the doors, the lights and so on.

const TUBES := [0.64, 1.06, 1.24, 1.54]  ## The lengths of the ceiling lights, in metres. Each has a file, with its length in cm.


static func recipes() -> Dictionary:
	var all := {
		# The phone.
		"phone_ring": _ring("tri"),
		"phone_ring_far": _ring("sin"),  # through a floor, which takes the edge off it
		"phone_lift": SoundRenderer.notes([[196.0, 0.04, "tri"], [1100.0, 0.03, "tri", 0.5, 0.09]]),  # off the cradle, and the hook clicks
		"phone_hang_up": SoundRenderer.notes([[146.8, 0.05, "tri"], [123.5, 0.06, "tri", 1.0, 0.07]]),  # one end lands before the other
		# The printer.
		"printer_line": _printer_line(),
		"printer_tear": SoundRenderer.notes([[1480.0, 0.03, "tri"], [1174.7, 0.05, "tri", 1.0, 0.05]]),  # along the perforation
		# Doors and drawers.
		"door_latch": SoundRenderer.notes([[880.0, 0.03, "tri"], [587.3, 0.04, "tri", 0.875, 0.06]]),
		"door_shut": SoundRenderer.notes([[92.5, 0.10, "tri"], [740.0, 0.03, "tri", 0.357, 0.02]]),
		"drawer_open": SoundRenderer.notes([[130.8, 0.10, "tri"], [146.8, 0.12, "tri", 0.75, 0.09]]),
		"drawer_shut": SoundRenderer.tone(110.0, 0.06, "tri"),
		# Things you take, use and look at.
		"chart": SoundRenderer.notes([[1661.2, 0.03, "tri", 0.625], [415.3, 0.04, "tri", 1.0, 0.08]]),  # paper, and the wooden rail
		"goggles_take": SoundRenderer.notes([[392.0, 0.04, "tri"], [1318.5, 0.05, "sin", 0.625, 0.12]]),  # off the table
		"goggles_on": SoundRenderer.notes([[1318.5, 0.05, "sin"], [1760.0, 0.08, "sin", 1.0, 0.08]]),
		"goggles_off": SoundRenderer.notes([[1760.0, 0.05, "sin"], [1318.5, 0.08, "sin", 1.0, 0.08]]),
		"photo_open": SoundRenderer.tone(987.8, 0.05),
		"photo_close": SoundRenderer.tone(659.3, 0.05),
		"quilt": SoundRenderer.notes([[73.4, 0.12, "tri"], [65.4, 0.14, "tri", 0.833, 0.17]]),  # two pats, to smooth it out
		# You.
		"sit": SoundRenderer.tone(82.4, 0.2, "tri"),  # the chair takes your weight
		"stand_up": SoundRenderer.tone(98.0, 0.12, "tri"),
		"fall": SoundRenderer.tone(41.0, 0.35, "tri")}
	for i in 3:
		all["pillow_%d" % i] = SoundRenderer.tone([73.4, 69.3, 82.4][i], 0.12, "tri")  # a soft pat as it lands
	for which: String in ["wall", "desk_lamp", "bed_lamp", "coffee_maker"]:
		all["switch_%s_on" % which] = _switch(which, 1.0)
		all["switch_%s_off" % which] = _switch(which, 0.85)  # a bit duller
	for long: float in TUBES:
		all["tube_%d" % roundi(long * 100.0)] = _tube(long)
	return all


## A desk phone from the 1990s: one warbling ring, which is two notes taking turns, fast.
static func _ring(kind: String) -> Dictionary:
	var parts := []
	for i in 16:
		parts.append([[1046.5, 1318.5][i % 2], kind, 1.0, 0.004, 0.13, i * 0.065])
	return {"length": 1.15, "parts": parts}


## The pins, and the head running back.
static func _printer_line() -> Dictionary:
	var parts := [[196.0, "tri", 0.3, 0.01, 0.10, 0.27]]
	for i in 9:
		parts.append([1174.0 + (i * 5 % 4) * 90.0, "tri", 0.6, 0.002, 0.04, i * 0.028])
		parts.append([0.0, "noise", 0.5, 0.002, 0.03, i * 0.028])
	return {"length": 0.38, "parts": parts}


## First your finger takes up the slack, and then the contacts snap over: one burst, nearly all of it within 3 ms and
## between 2 and 6 kHz, and then a little of the room. That is how a real one measures. If it lasts any longer, or has
## more bass, it sounds soft. It is all noise, since notes sound like an instrument. `k` moves its pitches.
static func _switch(which: String, k: float) -> Dictionary:
	var parts := []
	match which:
		"wall":  # a big rocker, with a box in the wall behind it
			parts = [[4500.0 * k, "snap", 0.10, 0.0, 0.02],
				[0.0, "noise", 0.8, 0.0, 0.008, 0.014], [3300.0 * k, "snap", 1.0, 0.0, 0.026, 0.014], [5800.0 * k, "snap", 0.8, 0.0, 0.024, 0.014],
				[1150.0 * k, "snap", 0.30, 0.0, 0.090, 0.014], [330.0, "snap", 0.10, 0.0, 0.070, 0.014],
				[4800.0, "snap", 0.07, 0.001, 0.26, 0.016], [1300.0, "snap", 0.07, 0.001, 0.26, 0.016]]
		"desk_lamp":  # a small knob to turn, on a shade of thin steel
			parts = [[5000.0 * k, "snap", 0.12, 0.0, 0.015],
				[0.0, "noise", 0.6, 0.0, 0.006, 0.022], [4600.0 * k, "snap", 0.7, 0.0, 0.020, 0.022], [7200.0 * k, "snap", 0.5, 0.0, 0.016, 0.022],
				[2100.0 * k, "snap", 0.25, 0.0, 0.035, 0.022], [3900.0, "snap", 0.06, 0.001, 0.16, 0.023]]
		"bed_lamp":  # a little one of plastic, on the flex
			parts = [[2600.0 * k, "snap", 0.08, 0.0, 0.015],
				[0.0, "noise", 0.5, 0.0, 0.006, 0.012], [2300.0 * k, "snap", 0.9, 0.0, 0.026, 0.012], [4200.0 * k, "snap", 0.4, 0.0, 0.018, 0.012],
				[900.0 * k, "snap", 0.30, 0.0, 0.050, 0.012], [1500.0, "snap", 0.03, 0.001, 0.16, 0.013]]
		"coffee_maker":  # a small stiff rocker, in a long box of thin aluminium
			parts = [[3600.0 * k, "snap", 0.08, 0.0, 0.015],
				[0.0, "noise", 0.6, 0.0, 0.007, 0.016], [2900.0 * k, "snap", 0.9, 0.0, 0.024, 0.016], [5200.0 * k, "snap", 0.6, 0.0, 0.020, 0.016],
				[760.0 * k, "snap", 0.28, 0.0, 0.070, 0.016], [2000.0, "snap", 0.05, 0.001, 0.18, 0.018]]
	return {"length": 0.3, "parts": parts}


## The tube of a ceiling light, from the click of its switch until it is steady (see Station.strike()).
## The ballast hums for as long as the tube tries, with a tick when it flashes. When it catches there is a sharper
## tick, the fitting rings with it, and the hum is over. That is how a real one measures. It rings at one pitch and only
## once: with more of them, it sounds like a melody. A longer tube sounds lower, and hums more.
static func _tube(long: float) -> Dictionary:
	var k := pow(1.24 / long, 0.6)
	var heavy := sqrt(long / 1.24)
	var on := Station.CATCH
	var parts := [[100.0, "hum", 0.028 * heavy, 0.012, on - 0.11, 0.11], [1475.0 * k, "sin", 0.038, 0.002, 0.75, on],
		[2099.0 * k, "sin", 0.010, 0.002, 0.25, on], [2950.0 * k, "sin", 0.008, 0.002, 0.20, on], [330.0 * k, "snap", 0.05 * heavy, 0.0, 0.10, on]]
	for tick: Array in [[Station.FLASH[0], 0.45], [Station.FLASH[1], 0.15], [on, 1.0]]:
		parts += [[0.0, "noise", 0.28 * tick[1], 0.0, 0.006, tick[0]], [6200.0, "snap", 0.50 * tick[1], 0.0, 0.022, tick[0]],
			[2800.0 * k, "snap", 0.22 * tick[1], 0.0, 0.045, tick[0]], [5000.0, "snap", 0.03 * tick[1], 0.001, 0.20, tick[0] + 0.002]]
	return {"length": on + 0.8, "parts": parts}
