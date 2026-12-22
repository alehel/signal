class_name DotFont
## The 5×7 dots of old terminals and matrix printers. Used on the station's computer
## and on what its printer prints.

const WIDE := 6.0    ## Dots from one letter to the next.
const TALL := 9.0    ## Dots from the top of a letter to the bottom of the cell, with room for a tail.
const PX := 8        ## Pixels per dot in the picture of the alphabet.
const FIRST := 32

## From space to z, five columns each; the lowest bit is the top dot.
const DOTS := "0000000000 00005F0000 0007000700 147F147F14 242A7F2A12 2313086462 3649562050 0008070300 001C224100 0041221C00 2A1C7F1C2A 08083E0808 0080703000 0808080808 0000606000 2010080402 " \
	+ "3E5149453E 00427F4000 7249494946 2141494D33 1814127F10 2745454539 3C4A494931 4121110907 3649494936 464949291E 0000140000 0040340000 0008142241 1414141414 0041221408 0201590906 " \
	+ "3E415D594E 7C1211127C 7F49494936 3E41414122 7F4141413E 7F49494941 7F09090901 3E41415173 7F0808087F 00417F4100 2040413F01 7F08142241 7F40404040 7F021C027F 7F0408107F 3E4141413E " \
	+ "7F09090906 3E4151215E 7F09192946 2649494932 03017F0103 3F4040403F 1F2040201F 3F4038403F 6314081463 0304780403 6159494D43 007F414141 0204081020 004141417F 0402010204 4040404040 " \
	+ "0003070800 2054547840 7F28444438 3844444428 384444287F 3854545418 00087E0902 18A4A49C78 7F08040478 00447D4000 2040403D00 7F10284400 00417F4000 7C04780478 7C08040478 3844444438 " \
	+ "FC18242418 18242418FC 7C08040408 4854545424 04043F4424 3C4040207C 1C2040201C 3C4030403C 4428102844 4C9090907C 4464544C44"

static var _sheet: ImageTexture


static func width(s: String, dot: float) -> float:
	return s.length() * WIDE * dot


## Writes `s` with its top left corner at `at`. `dot` is the distance between dots.
static func write(c: CanvasItem, s: String, at: Vector2, dot: float, color: Color) -> void:
	if not _sheet:
		_sheet = _draw_sheet()
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var cell := Vector2(WIDE, TALL)
	for i in s.length():
		var n := s.unicode_at(i) - FIRST
		if n > 0 and n < 91:
			c.draw_texture_rect_region(_sheet, Rect2(at + Vector2(i * WIDE * dot, 0), cell * dot),
				Rect2(Vector2(n % 16, n / 16) * cell * PX, cell * PX), color)


static func _draw_sheet() -> ImageTexture:
	var img := Image.create(16 * int(WIDE) * PX, 6 * int(TALL) * PX, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var letters := DOTS.split(" ")
	for n in letters.size():
		for x in 5:
			var column := letters[n].substr(x * 2, 2).hex_to_int()
			for y in 8:
				if column >> y & 1:
					var o := Vector2i((n % 16) * int(WIDE) + x, (n / 16) * int(TALL) + y) * PX
					# Round dots that just touch.
					for i in PX:
						for k in PX:
							var d := Vector2(i + 0.5, k + 0.5).distance_to(Vector2.ONE * PX * 0.5)
							img.set_pixel(o.x + i, o.y + k, Color(1, 1, 1, clampf(PX * 0.56 - d + 0.5, 0.0, 1.0)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
