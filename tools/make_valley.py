#!/usr/bin/env python3
"""Makes scripts/valley.gd: the land around the station. The place is invented, and so is every
number here: no maps or measurements went into it.

    python3 tools/make_valley.py [MAP.png]

The land is a set of rules: valleys as wide as the ice left them, mountains between them, a fjord,
and a terrace for the station. From there this looks in every direction and at every height, a
tenth of a degree apart, and notes what is in sight. It allows for the curve of the earth, and for
the air, which bends light a little around it. With a name for it, it draws a map as well.

Distances are in metres to the east and north of the station, and heights in metres above the sea.
"""
import base64
import math
import multiprocessing
import os
import random
import struct
import sys
import zlib

SEED = 1994
EYES = 11.0          # Metres above the ground. The room stands high, on the scale of what is near it.
RADIUS = 6371000.0
BEND = 0.87 / (2 * RADIUS)
NEAR, FAR = 240.0, 45000.0
STEP = 0.1           # Degrees.
FINE = 4             # What covers the ground is noted this many times in a step, or shores would look like stairs.
LOW, HIGH = -10.0, 24.0
WIDE, TALL = round(360 / STEP), round((HIGH - LOW) / STEP)
GRID, SPACE = 23, 20.0  # The ground nearby: this many points to each side of the middle, this far apart.

ROUND = 170.0        # How far below the top of a ridge its sides bend, in metres.
TERRACE = 70.0       # How high the station's own ground lies.
AHEAD = math.radians(200)  # Where the window looks: FACING in night_sky.gd.

# Points along each valley: east, north, height of its floor, half its width. The first is the
# fjord, which leads out to the sea.
VALLEYS = [
    [(1350, -2350, -3, 130), (300, -2000, -12, 560), (-1300, -2300, -20, 820), (-3000, -3600, -20, 900), (-5000, -5900, -20, 1000), (-6200, -9300, -20, 1250), (-8600, -14500, -20, 1500), (-15500, -24000, -20, 2600), (-26000, -40000, -20, 5000)],
    [(1250, -2350, 2, 260), (2600, -3100, 14, 420), (5200, -2900, 60, 380), (8800, -4700, 150, 300), (14000, -5600, 420, 250), (21000, -9000, 600, 250)],
    [(-200, 500, 72, 420), (1300, 2100, 85, 480), (2700, 4800, 120, 420), (3300, 9200, 260, 350), (6500, 15000, 480, 300), (8000, 26000, 300, 500)],
    [(-5000, -5900, 0, 300), (-8800, -4600, 40, 330), (-13500, -4900, 230, 280), (-20000, -1500, 500, 300)],
    [(-2500, -2900, 0, 150), (-4100, 100, 210, 170), (-4300, 3600, 430, 200), (-7600, 9000, 380, 400), (-9000, 24000, 200, 800)],
    [(-1600, -8200, 5, 200), (900, -10800, 160, 260), (1800, -16500, 420, 300), (7000, -27000, 300, 400)],
]
# Summits of their own: east, north, height, how far they reach.
PEAKS = [(-2300, -11800, 420, 1900), (4300, -9600, 520, 1700), (6900, -900, 260, 1800), (-9300, -11600, 330, 2200), (-1900, 6800, 450, 1700), (5900, 6900, 520, 1900), (-7300, -600, 360, 1700), (1500, -5600, 160, 1300)]
# Where people live: east, north, how far it spreads, how many houses with a light on.
VILLAGES = [(1500, -2050, 420, 26), (2900, -2700, 520, 13), (-2700, -4650, 550, 15), (-300, -3000, 450, 12), (-4300, -7300, 700, 12), (5000, -2700, 700, 9), (-3900, -2700, 500, 9), (-7900, -9200, 900, 10), (-7600, -5000, 700, 7), (1500, 1900, 450, 6)]
# Roads: the one from the station, from where the plain ends (EDGE in _road_out() in station.gd), down
# to the coast and on to the villages at the head of the fjord; and the one along the coast, to the sea.
ROADS = [
    [(115, -356), (190, -560), (330, -760), (560, -900), (800, -1080), (1010, -1330), (1200, -1600), (1400, -1900), (1700, -2230), (2150, -2560), (2800, -2700), (3700, -2880), (5000, -2750)],
    [(330, -760), (120, -960), (-250, -1130), (-650, -1180), (-1100, -1150), (-1500, -1150), (-1900, -1300), (-2200, -1500), (-2500, -1850), (-2750, -2150), (-3100, -2430), (-3500, -2620), (-3850, -2900), (-4100, -3250)],
]

# --- noise ---

_dice = random.Random(SEED)
_order = list(range(256))
_dice.shuffle(_order)
_order += _order
_ways = [(math.cos(k * math.tau / 32), math.sin(k * math.tau / 32)) for k in range(32)] * 16


def noise(x, y):
    """Smooth hills between about -1 and 1, one to a unit."""
    i, j = math.floor(x), math.floor(y)
    u, v = x - i, y - j
    i &= 255
    j &= 255
    a, b = _order[i] + j, _order[i + 1] + j
    p, q, r, s = _ways[_order[a]], _ways[_order[b]], _ways[_order[a + 1]], _ways[_order[b + 1]]
    f, g = u * u * u * (u * (u * 6 - 15) + 10), v * v * v * (v * (v * 6 - 15) + 10)
    low = (p[0] * u + p[1] * v) * (1 - f) + (q[0] * (u - 1) + q[1] * v) * f
    top = (r[0] * u + r[1] * (v - 1)) * (1 - f) + (s[0] * (u - 1) + s[1] * (v - 1)) * f
    return (low * (1 - g) + top * g) * 1.5


def ease(low, high, x):
    t = min(1.0, max(0.0, (x - low) / (high - low)))
    return t * t * (3 - 2 * t)


# --- the land ---

def beside(valley, x, y):
    """How far a place is outside the floor of a valley, and how high that floor is there."""
    best, floor = 1e9, 0.0
    for a, b in zip(valley, valley[1:]):
        dx, dy = b[0] - a[0], b[1] - a[1]
        t = min(1.0, max(0.0, ((x - a[0]) * dx + (y - a[1]) * dy) / (dx * dx + dy * dy)))
        away = math.hypot(x - a[0] - t * dx, y - a[1] - t * dy) - a[3] - t * (b[3] - a[3])
        if away < best:
            best, floor = away, a[2] + t * (b[2] - a[2])
    return best, floor


def land(x, y, detail=1.0):
    """The height of a place; below 0 is under water. `detail` is the size of what matters, in metres."""
    # Nothing in nature is straight.
    wx = x + 420 * noise(x / 2600 + 7.1, y / 2600) + 90 * noise(x / 600, y / 600 + 3.7)
    wy = y + 420 * noise(x / 2600 - 4.3, y / 2600 + 9.2) + 90 * noise(x / 600 + 8.8, y / 600)
    home = math.hypot(x, y)
    keep = ease(500, 2500, home)
    wx, wy = x + (wx - x) * (0.25 + 0.75 * keep), y + (wy - y) * (0.25 + 0.75 * keep)

    summit = 930 + 330 * noise(x / 7000 + 2.2, y / 7000 - 5.1)
    for east, north, more, reach in PEAKS:
        d = ((x - east) ** 2 + (y - north) ** 2) / (reach * reach)
        if d < 9:
            summit += more * math.exp(-1.4 * math.sqrt(d + 0.02))
    # The coast before the terrace is broad and low.
    shelf = 260 + 1500 * math.exp(-((x + 350) ** 2 + (y + 700) ** 2) / 1300 ** 2)
    best, steep = 1e9, 0.0
    for k, valley in enumerate(VALLEYS):
        away, floor = beside(valley, wx, wy)
        if away <= 0:
            up, part = floor * (ease(0, 260, -away) if k == 0 else 1.0), 0.0
        else:
            foot = shelf if k == 0 else 120
            part = 1 - math.exp(-(max(0.0, away - foot) / 1650) ** 1.35)
            up = max(floor, 0) + min(away, foot) * (0.026 if k == 0 else 0.05) + part * (summit - max(floor, 0))
        # Where two slopes meet they make a ridge, and the ice has rounded it.
        near = max(0.0, 1 - abs(up - best) / ROUND) if best < 1e9 else 0.0
        if up < best:
            best, steep = up, part + (steep - part) * near * 0.5
        else:
            steep += (part - steep) * near * 0.5
        best -= near * near * ROUND / 4 * ease(500, 2500, home)
    # Ridges and gullies, the more the higher.
    if steep > 0.001:
        size, much, total, last = 2300.0, 330.0, 0.0, 1.0
        turn = 0.0
        while much > 7 and size > detail * 1.5:
            fold = 1 - abs(noise(wx / size + turn, wy / size - turn)) * 1.7
            total += (fold * abs(fold) - 0.42) * much * last
            last = min(1.0, max(0.25, fold * 1.15))
            size, much, turn = size * 0.49, much * 0.52, turn + 13.7
        best += total * steep ** 0.8
    if best > 0:
        best += min(best, 14) * (0.22 * noise(x / 210, y / 210) + 0.10 * noise(x / 70, y / 70))

    # The terrace: a plain of sand and gravel that a river left when the sea stood higher.
    if home < 3200:
        ahead = x * math.sin(AHEAD) + y * math.cos(AHEAD)
        right = x * math.sin(AHEAD + math.pi / 2) + y * math.cos(AHEAD + math.pi / 2)
        edge = min(262 + 22 * math.sin(right / 90 + 0.6) - (0.35 if right > 0 else 0.12) * right - ahead, 105 + 18 * math.sin(ahead / 95 + 2.0) - 0.10 * ahead - right)
        flat = TERRACE + 1.6 * noise(x / 170 + 5, y / 170) + 0.7 * noise(x / 60, y / 60 + 5) + 0.006 * max(0.0, -ahead) - 0.017 * max(0.0, ahead)
        on = ease(-210, 25, edge) * (1 - ease(700, 2300, math.hypot(x - 250, y - 250)))
        best += (flat - best) * on
    # An islet in the fjord.
    d = math.hypot((x + 330) / 190, (y + 2130) / 80)
    if d < 1.6:
        best = max(best, 17 * (1 - d * d) + 4 * noise(x / 60, y / 60))
    return best


def height(x, y, detail=1.0):
    return max(0.0, land(x, y, detail))


def cover(x, y, up, lean=0.0):
    """How much is wood, bare ground and water, 0 to 1."""
    if up < 0.7:
        return 0, 0, 1
    patch = noise(x / 420 + 3.1, y / 420 + 8.4) + 0.5 * noise(x / 130, y / 130)
    line = 310 + 90 * noise(x / 1500, y / 1500 + 6.0) + 55 * patch
    if up > line:
        return 0, ease(line + 60, line + 420, up) * 0.8 + 0.2 * ease(0.5, 0.9, lean), 0
    if lean > 0.95:
        return 0, 1, 0
    # Fields by the villages, and bogs.
    for east, north, wide, _ in VILLAGES:
        if math.hypot(x - east, y - north) < wide * (0.75 + 0.6 * patch) and up < 95:
            return 0, 0, 0
    return (0, 0, 0) if patch > 0.62 and lean < 0.22 else (1, 0, 0)


# --- looking around ---

def look(column):
    """What is in sight in one direction, from the bottom up, and how high the skyline is."""
    way = math.radians(column * STEP)
    east, north = math.sin(way), math.cos(way)
    fars, top, last, r = [], LOW, None, NEAR
    seen = 0
    while r < FAR:
        up = height(east * r, north * r, r * 0.0016)
        angle = math.degrees(math.atan2(up - eye - r * r * BEND, r))
        if angle > top or not fars:
            before = top
            while seen < TALL * FINE and LOW + (seen + 0.5) * STEP / FINE <= max(angle, LOW + STEP):
                part = (LOW + (seen + 0.5) * STEP / FINE - before) / max(angle - before, 1e-6)
                fars.append(last + (r - last) * min(max(part, 0), 1) if last else r)
                seen += 1
            top = max(top, angle)
            last = r
        else:
            last = None
        r *= 1.008
    while len(fars) < TALL * FINE:
        fars.append(fars[-1])  # so that nothing of the sky mixes into the ridge
    rows = []
    for row in range(0, TALL * FINE, FINE):
        spots = [spot(east * far, north * far, far) for far in fars[row:row + FINE]]
        rows.append((spots[FINE // 2][0], tuple(round(sum(kinds[k] for _, kinds in spots) / FINE) for k in range(3))))
    return rows, top


def slopes(x, y, d):
    return (height(x + d, y, d) - height(x - d, y, d)) / (2 * d), (height(x, y + d, d) - height(x, y - d, d)) / (2 * d)


def spot(x, y, far):
    slope_x, slope_y = slopes(x, y, max(12.0, far * 0.0016))
    long = math.sqrt(slope_x ** 2 + slope_y ** 2 + 1)
    kinds = cover(x, y, height(x, y), math.hypot(slope_x, slope_y))
    byte = lambda v: max(0, min(255, round(v)))
    return (byte(math.log(far / 100) / math.log(600) * 255), byte((-slope_x / long + 1) * 31.5) * 4, byte((-slope_y / long + 1) * 31.5) * 4), tuple(byte(k * 255) for k in kinds)


def png(wide, tall, rows):
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    out, above = bytearray(), bytes(wide * 3)
    for row in rows:
        out.append(2)  # stored as the difference from the row above
        out += bytes((a - b) & 255 for a, b in zip(row, above))
        above = row
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", wide, tall, 8, 2, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(bytes(out), 9)) + chunk(b"IEND", b"")


def houses():
    """Where the lights are: direction, height and distance of houses that are in sight."""
    dice = random.Random(SEED + 1)
    out = []
    for east, north, wide, count in VILLAGES:
        placed = tries = 0
        while placed < count and tries < 1500:
            tries += 1
            x, y = east + dice.gauss(0, wide * 0.6), north + dice.gauss(0, wide * 0.6)
            far, up = math.hypot(x, y), height(x, y)
            if far < 700 or not 2.5 < up < 140 or math.hypot(*slopes(x, y, 15)) > 0.22:
                continue
            angle = lambda r, more: math.degrees(math.atan2(height(x * r / far, y * r / far) + more - eye - r * r * BEND, r))
            mine = angle(far, 4.0)
            if all(angle(NEAR + (far - 40 - NEAR) * k / 150, 0) < mine for k in range(150)):
                out.append(struct.pack("<HhH", round(math.degrees(math.atan2(x, y)) % 360 * 100), round(mine * 1000), round(far)))
                placed += 1
    return out


def along(points, step):
    """Places along a smooth line through these points, about `step` metres apart."""
    for i in range(len(points) - 1):
        a, b, c, d = points[max(i - 1, 0)], points[i], points[i + 1], points[min(i + 2, len(points) - 1)]
        count = max(1, round(math.dist(b, c) / step))
        for k in range(count):
            t = k / count
            yield tuple(0.5 * (2 * q + (r - p) * t + (2 * p - 5 * q + 4 * r - s) * t * t + (3 * q - p - 3 * r + s) * t ** 3) for p, q, r, s in zip(a, b, c, d))
    yield points[-1]


def road(points):
    """What is in sight of a road: direction, height and distance along it. A distance of 0 is where it is hidden."""
    out, hidden = [], True
    for x, y in along(points, 20):
        far = math.hypot(x, y)
        angle = lambda r, more: math.degrees(math.atan2(height(x * r / far, y * r / far, r * 0.0016) + more - eye - r * r * BEND, r))
        mine = angle(far, 1.0)
        if all(angle(NEAR + (far - 30 - NEAR) * k / 200, 0) < mine for k in range(200)):
            out.append(struct.pack("<HhH", round(math.degrees(math.atan2(x, y)) % 360 * 100), round(mine * 1000), round(far)))
            hidden = False
        elif not hidden:
            out.append(bytes(6))
            hidden = True
    return b"".join(out + ([] if hidden else [bytes(6)]))


def draw_map(row):
    """One row of the map: 24 km across, north up, lit from the north-west."""
    out, size, step = bytearray(), 800, 30.0
    for i in range(size):
        x, y = (i - size / 2) * step, (size / 2 - row) * step
        up = height(x, y, step)
        a, b = slopes(x, y, step)
        wood, bare, water = cover(x, y, up, math.hypot(a, b))
        c = (70, 110, 150) if water else (90, 120, 80) if wood else (175, 170, 160) if bare > 0.35 else (160, 165, 110)
        light = 1.0 if water else max(0.25, min(1.6, 1 + 0.9 * (a - b)))
        if math.hypot(x, y) < 90:
            c, light = (255, 40, 40), 1.0
        out += bytes(min(255, round(v * light)) for v in c)
    return bytes(out)


ground = height(0, 0)
eye = ground + EYES

if __name__ == "__main__":
    around = range(-GRID, GRID + 1)
    with multiprocessing.get_context("fork").Pool(max(2, os.cpu_count() - 2)) as pool:
        if len(sys.argv) > 1:
            open(sys.argv[1], "wb").write(png(800, 800, pool.map(draw_map, range(800), 10)))
        columns = pool.map(look, range(WIDE), 50)
        roads = b"".join(pool.map(road, ROADS))
    picture = []
    for half in (0, 1):
        for y in range(TALL - 1, -1, -1):
            picture.append(b"".join(bytes(rows[y][half]) for rows, _ in columns))
    tops = [round((top - LOW) / (HIGH - LOW) * 65535) for _, top in columns]
    picture.append(b"".join(bytes((t >> 8, t & 255, 0)) for t in tops))
    lights = houses()
    near = b"".join(struct.pack("<h", round((height(i * SPACE, -j * SPACE) - ground) * 100)) for j in around for i in around)
    woods = bytes(cover(i * SPACE, -j * SPACE, 50)[0] for j in around for i in around)
    text = lambda data: base64.b64encode(data).decode()
    with open("scripts/valley.gd", "w") as out:
        out.write('''class_name Valley
## The land around the station, as you would see it from there. The place is invented. Made by
## tools/make_valley.py; don't edit it by hand. Drawn by skyline.gd.

const EYE := %.1f       ## Your eyes above the sea, in metres.
const EYES := %.1f       ## And above the ground here.
const LOW := %.1f       ## The picture goes from this many degrees above the horizon
const HIGH := %.1f       ## to this many, and all the way round, from north through east.
const TALL := %d         ## How many rows of it each half has.
## A PNG. Upper half: distance (100 m x 600 ^ red), and which way the ground leans to the east and
## north. Lower half: how much is wood, bare ground and water. Last row: how high the skyline is.
const PICTURE := "%s"

## The ground nearby: points to each side of the middle, and metres between them. Heights are in
## cm from the ground at the station, from the north-west corner, row by row. Then where woods grow.
const GRID := %d
const SPACE := %.1f
const GROUND := "%s"
const WOODS := "%s"

## Houses with a light on: direction (degrees x 100), height (degrees x 1000), distance in m.
const LIGHTS := "%s"

## The roads, where they are in sight: the same for points along them. A distance of 0 ends a stretch.
const ROADS := "%s"
''' % (eye, EYES, LOW, HIGH, TALL, text(png(WIDE, 2 * TALL + 1, picture)), GRID, SPACE, text(near), text(woods), text(b"".join(lights)), text(roads)))
    print("ground %.1f m, %d lights, %d kB, skyline %.1f to %.1f degrees" % (ground, len(lights), os.path.getsize("scripts/valley.gd") // 1000, min(t for _, t in columns), max(t for _, t in columns)))
