extends RefCounted
## The voices of the glyphs. Each file has the name of its glyph, and the pitches are in PITCH in scripts/glyphs.gd.


static func recipes() -> Dictionary:
	var all := {}
	for glyph: String in Glyphs.PITCH:
		all[glyph] = SoundRenderer.bells([[Glyphs.PITCH[glyph]]])
	return all
