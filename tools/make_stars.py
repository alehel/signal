#!/usr/bin/env python3
"""Makes scripts/stars.gd out of what Wikidata knows about the stars you can see.

    python3 tools/make_stars.py

Everything in Wikidata is in the public domain (CC0). This asks QLever, a fast copy of it run by
the University of Freiburg, and needs curl.

Each star becomes six bytes: right ascension and declination for 2000.0 (both 16 bits), brightness
and colour (8 bits each). They have been moved to where they were in 1994.8, as some drift visibly.
"""
import base64
import collections
import csv
import io
import math
import statistics
import struct
import subprocess

YEARS = 1994.8 - 2000.0
FAINTEST = 6.6
BANDS = {"Q4892529": "V", "Q6746395": "B", "Q15977411": "R", "Q66659648": "G", "Q15991308": "J", "Q2520419": "K"}
# Clusters, nebulae, galaxies, planets, and stars that flared up once.
NOT_STARS = set("Q11387 Q11276 Q168845 Q11282 Q190397 Q190438 Q2488 Q207436 Q3937 Q3901935 Q3504248 Q30014 Q121750 Q6458 Q1059564 Q9262 Q736194 Q6999".split())
DECLINATIONS = {"Q14555183": 24.5675}  # 132 Tauri, where Wikidata has the right ascension twice
NEAR = 40 / 3600     # Stars closer together than this, in degrees, look like one.
PREFIXES = """
PREFIX p: <http://www.wikidata.org/prop/>
PREFIX ps: <http://www.wikidata.org/prop/statement/>
PREFIX pq: <http://www.wikidata.org/prop/qualifier/>
PREFIX wd: <http://www.wikidata.org/entity/>
PREFIX wdt: <http://www.wikidata.org/prop/direct/>
"""
# Most have a visual magnitude (V). For the few that don't, one in another colour has to do.
BRIGHT = """{ SELECT DISTINCT ?s WHERE { ?s p:P1215 ?m . ?m pq:P1227 ?band . ?m ps:P1215 ?bright .
  VALUES (?band ?limit) { (wd:Q4892529 6.6) (wd:Q66659648 6.4) (wd:Q15977411 5.0) } FILTER(?bright < ?limit) } }"""


def ask(query):
    out = subprocess.run(["curl", "-sfL", "-m", "55", "-A", "make_stars/1.0", "-H", "Accept: text/csv", "--data-urlencode",
        "query=" + PREFIXES + query, "https://qlever.dev/api/wikidata"], check=True, capture_output=True, text=True).stdout
    return [{k: v.split("/")[-1] for k, v in row.items()} for row in csv.DictReader(io.StringIO(out))]


light = collections.defaultdict(lambda: collections.defaultdict(list))
for row in ask("SELECT ?s ?f ?v WHERE { %s ?s p:P1215 ?x . ?x pq:P1227 ?f . ?x ps:P1215 ?v . VALUES ?f { %s } }" % (BRIGHT, " ".join("wd:" + b for b in BANDS))):
    light[row["s"]][BANDS[row["f"]]].append(float(row["v"]))
where, kinds = {}, collections.defaultdict(set)
for row in ask("SELECT ?s ?ra ?dec ?pr ?pd ?t WHERE { %s ?s wdt:P6257 ?ra . ?s wdt:P6258 ?dec . OPTIONAL { ?s wdt:P10751 ?pr } OPTIONAL { ?s wdt:P10752 ?pd } OPTIONAL { ?s wdt:P31 ?t } }" % BRIGHT):
    where.setdefault(row["s"], (float(row["ra"]), float(row["dec"]), float(row["pr"] or 0), float(row["pd"] or 0)))
    kinds[row["s"]].add(row["t"])

found = []
for star, (ra, dec, drift_ra, drift_dec) in where.items():
    m = {band: statistics.median_low(values) for band, values in light[star].items()}
    dec = DECLINATIONS.get(star, dec)
    if kinds[star] & NOT_STARS or kinds[star] == {""} or abs(dec) > 90 or ra == dec:  # a few have the same number typed in twice
        continue
    if "V" in m:
        v = m["V"]
        if v < m.get("J", v) - 1:  # far brighter than its infrared light allows: an outburst long over
            continue
    elif "G" in m:
        v = m["G"] + 0.2 * max(0, m["B"] - m["G"]) if "B" in m else m["G"] + 0.1
    elif "B" in m and "R" in m:
        v = 0.4 * m["B"] + 0.6 * m["R"]
    else:
        continue
    if "B" in m:
        color = m["B"] - v
    else:
        color = 1.3 * (m["J"] - m["K"]) if "J" in m and "K" in m else 0.5
    if not -1.5 < v < FAINTEST:  # brighter than Sirius is a supernova
        continue
    # Thousandths of an arc second per year; the one in right ascension is already scaled by cos(dec).
    ra += drift_ra * YEARS / 3.6e6 / math.cos(math.radians(dec))
    dec += drift_dec * YEARS / 3.6e6
    found.append((v, ra % 360, dec, color, len(m) > 1))

# The parts of a double star are listed as well as the whole. The brightest entry is the whole.
# One with nothing but a visual magnitude, and no other entry in the same spot, is likely a mistake.
found.sort()
spots = collections.defaultdict(list)
for star in found:
    spots[int(star[2])].append(star)


def close(star, others):
    _, ra, dec, *_ = star
    squeeze = math.cos(math.radians(dec))
    return any(o is not star and math.hypot(((o[1] - ra + 180) % 360 - 180) * squeeze, o[2] - dec) < NEAR
        for d in (-1, 0, 1) for o in others[int(dec) + d])


rows, taken = [], collections.defaultdict(list)
for star in found:
    if close(star, taken) or not (star[4] or close(star, spots)):
        continue
    taken[int(star[2])].append(star)
    rows.append(star[:4])

data = b"".join(struct.pack("<HHBB", round(ra / 360 * 65536) % 65536, round((dec + 90) / 180 * 65535),
    round((mag + 2) * 25), max(0, min(255, round((color + 0.5) * 80)))) for mag, ra, dec, color in rows)
text = base64.b64encode(data).decode()
with open("scripts/stars.gd", "w") as out:
    out.write('''class_name Stars
## Every star you can see without a telescope, brightest first. Made by tools/make_stars.py from
## Wikidata, which is in the public domain (CC0).
##
## Six bytes each: right ascension (0 to 65536 is 0 to 24 h), declination (0 to 65535 is -90 to
## 90 degrees), (magnitude + 2) x 25 and (B-V colour + 0.5) x 80.

const COUNT := %d
const DATA := "%s"
''' % (len(rows), text))
print(len(rows), "stars; brightest", rows[0], "faintest", rows[-1][0])
