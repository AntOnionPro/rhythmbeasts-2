"""Hace el suelo de Nohara y decide dónde va cada cosa, con la forma que tiene en el mapa de la introducción.

Uso: land.py rejilla.txt. Escribe ground.png, water.png (dónde hay agua y cómo se mueve), walk.png (por dónde
se camina y qué se pisa, a un cuarto) y nohara_map.tres.
"""
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import numpy as np
from PIL import Image

import relief

ROOT = Path(__file__).resolve().parents[4]
OUT = ROOT / "assets/story/nohara"
CELL, SCALE = 4, 10
ORIGIN = (400, 0)
W, H = 2360, 1720
yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], np.float32)
bayer = (np.tile(BAYER, (H // 4 + 1, W // 4 + 1))[:H, :W] + 0.5) / 16 - 0.5
random = np.random.default_rng(7)


def pal(text):
    return np.array([[int(c[i : i + 2], 16) for i in (0, 2, 4)] for c in text.split()], np.uint8)


def noise(w, h, seed, x=None, y=None):
    table = np.random.default_rng(seed).random((256, 256), np.float32)
    if x is None and y is None:
        # Sobre la rejilla derecha se puede hacer primero una dirección y luego la otra.
        rows = table
        for size, step in ((W, w), (H, h)):
            at = np.arange(size, dtype=np.float32) / step
            a = np.floor(at).astype(int)
            u = at - a
            u = u * u * (3 - 2 * u)
            rows = (rows[:, a & 255] * (1 - u) + rows[:, (a + 1) & 255] * u).T
        return rows
    x, y = (xx if x is None else x) / w, (yy if y is None else y) / h
    a, b = np.floor(x).astype(int), np.floor(y).astype(int)
    u, v = x - a, y - b
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    get = lambda i, j: table[(b + j) & 255, (a + i) & 255]
    top = get(0, 0) * (1 - u) + get(1, 0) * u
    return top * (1 - v) + (get(0, 1) * (1 - u) + get(1, 1) * u) * v


def blur(m, r):
    m = m.astype(np.float32)
    for axis in (0, 1):
        pad = [(0, 0), (0, 0)]
        pad[axis] = (r + 1, r)
        c = np.cumsum(np.pad(m, pad, mode="edge"), axis=axis, dtype=np.float64)
        n = 2 * r + 1
        m = (np.take(c, range(n, c.shape[axis]), axis) - np.take(c, range(0, c.shape[axis] - n), axis)) / n
    return m.astype(np.float32)


def steps(field, block=16):
    """Bordes por escalones, con las esquinas redondeadas."""
    mid = np.minimum((yy // block * block + block // 2).astype(int), H - 1), np.minimum((xx // block * block + block // 2).astype(int), W - 1)
    return blur(field[mid], 4) > 0.5


def shift(m, dy, dx=0):
    out = np.zeros_like(m)
    out[max(dy, 0) : H + min(dy, 0), max(dx, 0) : W + min(dx, 0)] = m[max(-dy, 0) : H + min(-dy, 0), max(-dx, 0) : W + min(-dx, 0)]
    return out


def below(m, n):
    """Lo que queda hasta n píxeles debajo de m, y a qué distancia."""
    depth = np.zeros((H, W), np.float32)
    for i in range(n, 0, -1):
        depth[shift(m, i)] = i
    depth[m] = 0
    return depth


def rim(m, n):
    return m & (blur(m, n) < 0.999)


def paint(img, where, colors, value, dither=0.35):
    k = np.clip(value, 0, 0.999) * len(colors) + bayer * dither
    img[where] = colors[np.clip(np.floor(k), 0, len(colors) - 1).astype(int)][where]


def way_distance(lines):
    d = np.full((H, W), 1e9, np.float32)
    for line in lines:
        for a, b in zip(line, line[1:]):
            dx, dy = b[0] - a[0], b[1] - a[1]
            t = np.clip(((xx - a[0]) * dx + (yy - a[1]) * dy) / max(dx * dx + dy * dy, 1), 0, 1)
            d = np.minimum(d, np.hypot(xx - a[0] - dx * t, (yy - a[1] - dy * t) * 1.1))
    return d


# ---- Tierras del mapa de la introducción ----
grid = np.array([list(row) for row in Path(sys.argv[1]).read_text().split("\n") if len(row) == 160])


def land(letter, away=(0, 0)):
    """Una tierra ampliada. Las vecinas se alejan un poco, para que el río se pueda navegar."""
    cells = (grid == letter).astype(np.float32)
    wx = (noise(70, 60, 3) - 0.5) * 26
    wy = (noise(70, 60, 4) - 0.5) * 26
    u = (xx + wx - away[0]) / SCALE / CELL + ORIGIN[0] / CELL - 0.5
    v = (yy + wy - away[1]) / SCALE / CELL + ORIGIN[1] / CELL - 0.5
    a, b = np.floor(u).astype(int), np.floor(v).astype(int)
    s, t = u - a, v - b
    get = lambda i, j: cells[np.clip(b + j, 0, 89), np.clip(a + i, 0, 159)]
    return steps((get(0, 0) * (1 - s) + get(1, 0) * s) * (1 - t) + (get(0, 1) * (1 - s) + get(1, 1) * s) * t)


nohara = land("b")
swamp, beach, jungle = land("i", (-20, 70)), land("k", (50, 130)), land("f", (-50, 0))
others = swamp | beach | jungle

# ---- Dónde va cada cosa ----
HOME = (740, 960)
HOUSES = [
    (0, *HOME), (3, 236, 1040), (1, 1330, 900), (5, 1770, 935), (4, 1995, 1025), (2, 960, 1330), (6, 1268, 1438), (2, 1965, 1300),
    (4, 985, 795), (4, 640, 1235), (2, 1580, 885), (5, 800, 1250), (5, 1540, 1462), (3, 2110, 1185),
]
HOUSE_SIZE = {0: 196, 1: 204, 2: 156, 3: 148, 4: 172, 5: 140, 6: 152}
PAGODAS = [(0, 1060, 1098), (1, 1620, 1290)]
TORII = (430, 1096)
PIER = (1684, 1396, 32, 150)
BRIDGE = (410, 1100, 40, 190)
POND = (1345, 1190)
ORCHARD = (1112, 1250, 128, 84)
CROPS = (1688, 975, 104, 58)
PLAZA = (1060, 1200)
STREAM = [(1492, 470), (1470, 560), (1486, 690), (1492, 800), (1500, 880), (1480, 970), (1462, 1060), (1420, 1120), (1370, 1165)]
OUTFLOW = [(1372, 1230), (1408, 1310), (1404, 1390), (1416, 1450), (1402, 1520), (1410, 1620)]
FORDS = [(1416, 1045, 78, 42), (1374, 1439, 74, 35)]
CHESTS = [(596, 800, 20), (1335, 1530, 25), (700, 592, 30)]
CHERRIES = [
    (0, 915, 985), (3, 1215, 905), (1, 1570, 985), (2, 770, 1165), (1, 545, 1010), (3, 1510, 1190), (0, 1490, 1340), (4, 1250, 1300), (2, 1795, 1230),
    (1, 1870, 1310), (0, 2090, 1275), (2, 2120, 1000), (3, 1440, 1385), (2, 1165, 1425), (4, 640, 920), (1, 505, 960), (2, 690, 830),
    (0, 1760, 1300), (3, 330, 1125), (3, 820, 800), (0, 1400, 790), (2, 1120, 830), (4, 1660, 850), (1, 1885, 880), (0, 560, 1170), (1, 1600, 1420), (2, 1890, 1090 - 60),
]
THINGS = [
    ("lantern", 366, 1112), ("lantern", 494, 1112), ("lantern", 968, 1152), ("lantern", 1186, 1218), ("lantern", 1530, 1325), ("lantern", 1655, 1392), ("lantern", 1748, 1392),
    ("fence", 626, 960), ("fence", 850, 948), ("fence", 1470, 905), ("cart", 380, 850), ("fence", 1862, 930), ("sign", 476, 1128), ("lantern", 262, 830), ("lantern", 362, 830),
    ("fruit", 1310, 1038), ("tea", 1408, 1038), ("noodles", 905, 1178), ("cloth", 1552, 1040), ("flowers", 548, 1064),
    ("fountain", 685, 1000), ("bonsai", 975, 1190), ("bonsai", 1146, 1150), ("barrels", 1345, 906), ("crate", 1610, 1046), ("barrels", 1118, 1420), ("crate", 1800, 942),
    ("lamp", 1262, 1100), ("lamp", 1500, 1100), ("lamp", 1700, 1190), ("lamp", 700, 1100), ("lamp", 1150, 1475), ("fountain", 2050, 1040), ("barrels", 1905, 1032), ("crate", 712, 1240),
]
for row, crop in enumerate(["carrot", "cabbage", "corn", "tomato"]):
    THINGS += [(crop, CROPS[0] + 12 + i * 16, CROPS[1] + 13 + row * 14) for i in range(6)]
WAYS = [
    [(310, 745), (314, 840), (400, 868), (437, 880)], [(437, 940), (446, 1010), (430, 1110)], [(430, 1100), (560, 1088), (690, 1070), (786, 1066), (868, 1088), (896, 1150), (985, 1190), PLAZA],
    [(786, 970), (786, 1066)], [PLAZA, (1168, 1168), (1244, 1116), (1310, 1074), (1440, 1066), (1560, 1072), (1680, 1136), (1852, 1168)], [(1860, 1168), (1860, 1060), (1846, 1000), (1770, 948)],
    [(1846, 1000), (1920, 1052), (2000, 1040)], [(1852, 1168), (1836, 1260), (1790, 1345), (1700, 1370), (1700, 1430)], [(1620, 1300), (1640, 1362), (1700, 1370)],
    [(1965, 1310), (1880, 1350), (1790, 1345)], [PLAZA, (1040, 1290), (950, 1345)], [(1040, 1290), (1062, 1340), (1062, 1420), (1150, 1490), (1275, 1478), (1405, 1456), (1540, 1474)],
    [(236, 1050), (320, 1068), (430, 1090)], [(1580, 895), (1590, 980), (1560, 1070)], [(690, 1070), (664, 1160), (650, 1245)], [(664, 1160), (740, 1210), (800, 1262)], [(1330, 905), (1330, 1050)],
    [(1836, 1200), (1960, 1220), (2100, 1195)],
]
# Por aquí no hay árboles, pero tampoco camino: hay que descubrirlo.
TRAILS = [
    [(560, 1080), (556, 930), (580, 840), CHESTS[0][:2]], [(1230, 1060), (1236, 850), (1180, 790), (1180, 580), (980, 575), (800, 600), CHESTS[2][:2]], [(985, 800), (1080, 850), (1236, 850)],
    [(1590, 960), (1530, 830), (1440, 772)], [(1890, 1000), (1890, 640), (2040, 712)], [(1300, 1490), (1335, 1545)], [(430, 1040), (170, 1080), (150, 960)], [(1890, 660), (1760, 640), (1640, 640)],
]
SECRETS = [(150, 962), (1640, 640)]  # Las dos llaves
LOOKOUT = (2040, 706)

# ---- Alturas ----
rough = (noise(120, 100, 301) - 0.5) * 78 + (noise(46, 40, 302) - 0.5) * 38 + (noise(17, 15, 303) - 0.5) * 14
terrace_y = 664 + 30 * np.sin(xx / 210) + np.clip(xx - 1500, 0, None) * 0.13 - np.clip(500 - xx, 0, 400) * 0.28


def blob(x, y, rx, ry, wild=1.0):
    u, v = (xx + rough * wild * 0.5 - x) / rx, (yy + np.roll(rough, 90, 1) * wild * 0.42 - y) / ry
    return u**4 + v**4 < 1


def cut(mask):
    return steps(mask.astype(np.float32), 10)


low = cut(~blob(1300, 1492, 325, 118)) | ~nohara
shelf = cut(yy + rough * 0.8 < terrace_y)
hills = cut(blob(300, 765, 270, 128) | blob(746, 934, 166, 92, 0.5) | blob(1938, 925, 292, 152)) | shelf
plinth = steps((((xx - 1060) / 156) ** 4 + ((yy - 1045) / 76) ** 4 < 1).astype(np.float32), 8)
hills |= plinth
# Escaleras: dónde buscarlas (x, desde, hasta), su ancho y qué altura suben
STAIRS = [(1180, 560, 800, 58, "shelf"), (1890, 600, 820, 50, "shelf"), (437, 820, 980, 46, "hills"), (786, 970, 1070, 46, "hills"), (1060, 1080, 1160, 92, "hills"), (1860, 1010, 1150, 54, "hills"), (1062, 1300, 1430, 48, "low")]
LEVELS = {"low": low, "hills": hills, "shelf": shelf}
CLIFF = 46
heights = np.clip(33 + (noise(70, 400, 311) - 0.5) * 24 + (noise(20, 300, 312) - 0.5) * 9, 22, CLIFF)
heights = np.where(plinth | (blob(1060, 1120, 190, 70, 0)), 20, heights)
heights[600:780, 1420:1550] = CLIFF
stair_boxes = []
for x, y0, y1, w, name in STAIRS:
    mask = LEVELS[name]
    edge = y0 + int(np.max(np.nonzero(mask[y0:y1, x])))
    part = slice(x - w // 2 - 5, x + w // 2 + 5)
    mask[edge - 34 : edge + 1, part] = True
    mask[edge + 1 : edge + 62, part] = False
    if name == "shelf":
        hills[edge - 34 : edge + 1, part] = True
        hills[edge + 1 : edge + 62, part] = False
        if x == 1890:
            hills[edge + 1 : edge + 80, part] = True  # esta baja directo a la meseta del este
    tall = int(heights[edge, x])
    heights[edge - 40 : edge + 70, part] = tall
    stair_boxes.append((x, edge, w, tall))
stairs = np.zeros((H, W), bool)
for x, edge, w, tall in stair_boxes:
    stairs[edge - 5 : edge + tall + 7, x - w // 2 : x + w // 2] = True


def wall_of(mask, under):
    d = below(mask & nohara, CLIFF)
    return np.where((d > 0) & (d <= heights) & under & nohara, d, 0)


low &= nohara
hills &= nohara
shelf &= nohara
faces = [wall_of(low, ~low), wall_of(hills, ~hills), wall_of(shelf, ~shelf)]
face = np.maximum(np.maximum(faces[0], faces[1]), faces[2])
rims = np.zeros((H, W), bool)
for mask in (low, hills, shelf):
    soft = blur(mask | ~nohara, 3)
    rims |= (soft > 0.02) & (soft < 0.98)
rims[752:850, 1866:1914] = False  # al pie de la escalera del noreste se pasa a la meseta
coast = below(nohara, 30) * ~nohara
flat_ground = nohara & (face == 0)

# ---- El arroyo ----
bend = (noise(38, 34, 321) - 0.5) * 15
flow = np.minimum(way_distance([STREAM]) + bend, way_distance([OUTFLOW]) + bend)
q = ((xx - POND[0]) / 112) ** 2 + ((yy - POND[1]) / 62) ** 2 + (noise(20, 16, 81) - 0.5) * 0.3
stream = steps((flow < 15).astype(np.float32), 6) & nohara & ~(q < 0.9)
fall = stream & (face > 0)
brook = stream & (face == 0)
fall_edge = 600 + int(np.max(np.nonzero(shelf[600:820, 1486])))
fall_tall = int(heights[fall_edge, 1486])
# Detrás de la cascada hay una repisa seca: ahí está uno de los cofres con llave.
ledge = (np.abs(xx - 1478 + (noise(9, 7, 331) - 0.5) * 16) < 46) & (yy > fall_edge + fall_tall - 2) & (yy < fall_edge + fall_tall + 24)
brook &= ~ledge
LOCKED = [(1486, fall_edge + fall_tall + 9, 100), (*LOOKOUT, 100)]

img = np.zeros((H, W, 3), np.uint8)
# ---- Agua ----
near = blur(nohara | others, 40)
sea = pal("143460 1c4c84 2868a8 3c88c4 5cacd8 a0dcec")
paint(img, np.ones((H, W), bool), sea, 0.26 + near * 0.55 + (noise(34, 9, 21) - 0.5) * 0.24, 0.3)
foam = blur(nohara | others | (coast > 0), 3) > 0.02
img[foam] = sea[5]
# ---- Tierras vecinas: se ven, pero todavía no se llega ----
for m, colors, wall in [
    (swamp, "1c2c34 24383c 2c4644 385450", "10181c 1c2828"), (jungle, "16302c 1c3c34 24483c 305848", "0c1818 182824"), (beach, "8c8478 a89c88 c4b69c d8ccb0", "4c4848 6c645c"),
]:
    d = below(m, 22)
    paint(img, d > 0, pal(wall), 0.8 - d / 30 + (noise(5, 9, 31) - 0.5) * 0.6)
    paint(img, m, pal(colors), 0.5 + (noise(34, 26, 32) - 0.5) * 0.9 + (noise(6, 5, 33) - 0.5) * 0.3)
    img[rim(m, 1)] = pal(colors)[3]


# ---- Pasto: más claro cuanto más alto, con matas ----
def grass(where, colors, seed):
    paint(img, where, colors, 0.52 + (noise(80, 60, seed) - 0.5) * 0.56 + (noise(24, 18, seed + 1) - 0.5) * 0.24 + (noise(5, 4, seed + 2) - 0.5) * 0.12, 0.16)


GREEN = pal("2c7c50 479c58 5cb464 6cc46c 8cd87c b8f09c")
grass(nohara, pal("43985a 54ac62 64bc68 80d078"), 41)
grass(low, pal("479c58 5cb464 6cc46c 8cd87c"), 44)
grass(hills, pal("4aa05a 62ba64 76ca6c 98de80"), 47)
grass(shelf, pal("3a8c58 4ca464 5cb46c 7ccc7c"), 50)
stone = pal("3c2430 5c3638 7e4e44 a06c50 c08c64 dcb084")


def cliff(depth, size, where):
    """Pared de roca irregular: bloques de distinto tamaño, salientes con luz y grietas."""
    bent = depth + (noise(13, 40, 52) - 0.5) * 10
    row = np.floor(bent / 12).astype(int)
    u = (xx + row * 9 + noise(17, 11, 53) * 14) % 19
    seam = (u < 1.5) | (bent % 12 < 1.5)
    bulge = noise(26, 200, 54) - np.roll(noise(26, 200, 54), -7, 1)
    paint(img, where, stone, 0.80 - depth / size * 0.44 - seam * 0.22 + bulge * 0.5 + (np.abs(u - 6) < 3) * 0.1 + (noise(4, 4, 51) - 0.5) * 0.25)


cliff(face, np.maximum(heights, 1), face > 0)
cliff(coast, 30, coast > 0)
img[coast == 30] = stone[0]
for m in (low, hills, shelf):
    lip = (m & (below(~m & nohara, 1) > 0)) | (m & ~shift(m, -2) & nohara)
    side = m & (blur(m | ~nohara, 1) < 0.999)
    side &= noise(7, 6, 351) > 0.36  # arriba el borde es más tenue
    img[(lip | side) & nohara] = pal("c8ec98")[0]
img[rim(nohara, 1)] = pal("c8ec98")[0]
# Hierba que cuelga del borde y plantas entre las rocas
hang = (face > 0) & (face < 3 + 9 * noise(4, 300, 55) ** 2)
img[hang] = GREEN[2]
img[hang & (noise(2, 5, 56) > 0.6)] = GREEN[4]
foot = np.zeros((H, W), bool)
for d in range(1, 10):
    foot |= shift(face > 0, d)
foot &= flat_ground & ~(face > 0)
img[foot] = (img[foot] * 0.74).astype(np.uint8)
# Matas que se dispersan al pie
# ---- Caminos: ancho cambiante, orillas comidas por el pasto ----
wander = (noise(64, 56, 60) - 0.5) * 20 + (noise(20, 18, 61) - 0.5) * 15 + (noise(6, 5, 65) - 0.5) * 8
ways = way_distance(WAYS)
plaza = np.hypot(xx - PLAZA[0], (yy - PLAZA[1]) * 1.35) + wander
road_field = np.minimum(np.minimum(ways + wander - 22, plaza - 118), np.hypot(xx - 1700, (yy - 1365) * 1.5) + wander - 74)
road = (blur(road_field < 0, 2) > 0.5) & flat_ground & ~stream & (q > 1.25)
# Un camino no pasa por encima de la orilla de un desnivel, salvo donde hay escalera
on_stairs = np.zeros((H, W), bool)
for x, edge, w, tall in stair_boxes:
    on_stairs[edge - 40 : edge + tall + 20, x - w // 2 - 4 : x + w // 2 + 4] = True
for m in (low, hills, shelf):
    road &= ~(m & (blur(~m & nohara, 12) > 0.01)) | on_stairs
road &= ~plinth | on_stairs
cobble = pal("9c8c70 bcaa84 d0c098 e0d2ac f0e6c4")
u, v = xx + noise(9, 9, 62) * 7, yy + noise(9, 9, 63) * 7
row = (v // 9).astype(int)
mortar = (v % 9 < 1.2) | ((u + row * 6) % 13 < 1.2)
stone_id = np.random.default_rng(66).random((256, 256))[row & 255, ((u + row * 6) // 13).astype(int) & 255]
# Hacia la orilla faltan piedras y asoma el pasto
gone = stone_id < np.clip((road_field + 13) / 17, 0, 1) * 0.8
paved = road & ~gone
paint(img, paved, cobble, 0.62 - mortar * 0.26 + (stone_id - 0.5) * 0.28 + (noise(13, 9, 64) - 0.5) * 0.3, 0.2)
img[paved & (blur(paved, 1) < 0.99)] = cobble[0]
earth = road & gone
paint(img, earth & (noise(5, 4, 67) > 0.42), pal("8c9c5c a8ac70 bcb884"), noise(9, 7, 68))
# ---- Pétalos: muchos bajo la copa y cada vez menos hacia el pasto ----
spread = np.zeros((H, W), np.float32)
for kind, x, y in CHERRIES:
    size = (1.15, 0.9, 0.85, 1.15, 0.8)[kind]
    r = np.hypot((xx - x - 5) / (74 * size), (yy - y - 3) / (40 * size)) + (noise(15, 13, 71) - 0.5) * 0.35
    spread = np.maximum(spread, np.clip(1.12 - r, 0, 1))
chance = np.random.default_rng(72).random((H, W), np.float32)
chance = np.where(xx.astype(int) % 2 == 1, np.roll(chance, 1, 1), chance)  # cada pétalo mide dos píxeles
petals = (chance < spread**1.7 * 1.05) & (flat_ground | stairs) & ~stream
pink = pal("d870a4 ec94bc f8b4d0 fcd0e0 fff0f4")
paint(img, petals, pink, 0.34 + spread * 0.18 + (np.roll(chance, 7, 0)) * 0.42, 0.1)
# ---- Sombra detrás de los desniveles: arriba y a los lados, para que se note dónde acaban ----
behind = np.zeros((H, W), np.float32)
for m in (low, hills, shelf):
    under = ~m & flat_ground
    for reach, dy, dx in ((11, -1, 0), (12, 0, 1), (6, 0, -1), (9, -1, 1), (6, -1, -1)):
        for d in range(reach, 0, -1):
            near_edge = np.roll(m, (dy * d, dx * d), (0, 1)) & under
            behind = np.where(near_edge, np.maximum(behind, 1 - (d - 1) / reach), behind)
behind = np.where(on_stairs, 0, np.floor(behind * 4 + bayer * 0.9) / 4)
img[:] = (img * (1 - np.clip(behind, 0, 1)[..., None] * np.array([0.46, 0.36, 0.30]))).astype(np.uint8)
# ---- Arroyo, cascadas, estanque y huertos ----
bank = (blur(stream | ledge, 4) > 0.02) & ~stream & flat_ground & ~ledge
pebble = noise(5, 4, 82) + (noise(2, 2, 83) - 0.5) * 0.3
paint(img, bank & (pebble > 0.45), pal("5c5c74 84849c acacbc d4d4d4"), pebble)
brook_colors = sea[1:]
paint(img, brook, brook_colors, 0.42 + blur(~brook, 5) * 0.5 + (noise(9, 16, 84) - 0.5) * 0.2)
paint(img, fall, pal("3c88c4 5cacd8 a0dcec e4f8fc"), 0.55 + (noise(3, 60, 85) - 0.5) * 0.9)
img[brook & shift(~brook, 2)] = sea[2]
paint(img, ledge, pal("4c4860 6c6880 908ca0 b0b0bc"), 0.5 + (noise(9, 7, 86) - 0.5) * 0.8)
pond = q < 1
paint(img, (q < 1.15) & ~brook & ~pond, pal("5c5c74 8c8c9c b4b4bc dcdcd8"), 0.7 - (q - 1) * 3 + (noise(9, 7, 82) - 0.5) * 0.7)
paint(img, pond, brook_colors, 0.4 + np.clip(q, 0, 1) * 0.35 + (noise(16, 8, 87) - 0.5) * 0.2)
for x, y in [(-60, -14), (30, 28), (52, -20), (-22, 34), (-6, -30)]:
    pad = ((xx - POND[0] - x) / 9) ** 2 + ((yy - POND[1] - y) / 5) ** 2 < 1
    paint(img, pad, pal("2c7850 48a060 78c870"), 0.6 - (yy - POND[1] - y) / 14)
    img[POND[1] + y - 3 : POND[1] + y, POND[0] + x - 2 : POND[0] + x + 2] = pink[2]
plot = np.zeros((H, W), bool)
for ox, oy, ow, oh in (ORCHARD, CROPS):
    ragged = (noise(7, 7, 88) - 0.5) * 7
    part = (xx + ragged >= ox) & (xx + ragged < ox + ow) & (yy + ragged >= oy) & (yy + ragged < oy + oh)
    plot |= part
    paint(img, part, pal("4c3228 6c4634 8c6044 ac8058"), np.where((yy - oy) % 14 < 4, 0.2, np.where((yy - oy) % 14 < 7, 0.75, 0.55)) + (noise(3, 2, 83) - 0.5) * 0.3)
ox, oy = ORCHARD[:2]
for r in range(6):
    for i in range(10):
        if r > 2 and i > 5 - r % 2 * 2:
            continue
        x, y = ox + 9 + i * 12, oy + 8 + r * 14
        for dx, dy, c in [(0, 0, 0), (0, -1, 2), (-1, -2, 3), (1, -3, 3), (-2, -3, 2), (2, -4, 2)]:
            img[y + dy, x + dx] = pal("3a8c48 4ca454 6cc060 a8e078")[c]
# ---- Escaleras, muelle y puentes ----
wood = pal("3c2028 643830 8c5840 b47c50 d8a468 f0cc90")
for i, (x, edge, w, tall) in enumerate(stair_boxes):
    # Escalones de piedra gastada, cada uno de distinto ancho
    for k, y in enumerate(range(edge - 4, edge + tall + 6, 6)):
        chip = np.random.default_rng(i * 40 + k).integers(0, 4, 2)
        x0, x1 = x - w // 2 + chip[0], x + w // 2 - chip[1]
        img[y : y + 6, x0:x1] = pal("b4b0b0")[0]
        img[y : y + 2, x0:x1] = pal("dcd8cc")[0]
        img[y + 5, x0:x1] = pal("6c6878")[0]
        for c in np.random.default_rng(i * 40 + k + 9).integers(x0 + 3, x1 - 3, 3):
            img[y + 2 : y + 5, c] = pal("908c94")[0]


def planks(rect, gap, across=False):
    x, y, w, h = rect
    part = (xx >= x - 6) & (xx < x + w + 6) & (yy >= y) & (yy < y + h)
    under = shift(part, 8) & ~part
    img[under] = (img[under] * 0.5).astype(np.uint8)
    if across:
        paint(img, part, wood, 0.66 + (noise(1, 14, 91, xx // 8 * 7) - 0.5) * 0.4 - (xx % 8 < 1) * 0.5, 0.2)
        for side in (y - 3, y + h - 3):
            img[side : side + 4, x - 6 : x + w + 6] = wood[1]
            img[side + 1, x - 6 : x + w + 6] = wood[4]
            for post in range(x - 4, x + w + 4, 18):
                img[side - 7 : side + 4, post : post + 5] = wood[0]
                img[side - 6 : side + 3, post + 1 : post + 4] = wood[3]
                img[side - 6, post + 1 : post + 4] = wood[5]
        return
    paint(img, part, wood, 0.66 + (noise(14, 1, 91, None, yy // gap * 7) - 0.5) * 0.4 - (yy % gap < 1) * 0.5, 0.2)
    for side in (x - 6, x + w + 2):
        img[y : y + h, side : side + 4] = wood[1]
        img[y : y + h, side + 1] = wood[4]
        for post in range(y + 4, y + h, 30):
            img[post - 8 : post + 4, side - 1 : side + 5] = wood[0]
            img[post - 7 : post + 3, side : side + 4] = wood[3]
            img[post - 7, side : side + 4] = wood[5]


planks(PIER, 8)
planks(BRIDGE, 9)
bridges = np.zeros((H, W), bool)
for ford in FORDS:
    planks(ford, 8, True)
    x, y, w, h = ford
    bridges[y : y + h, x - 6 : x + w + 6] = True

# ---- Montañas nevadas: macizos con volumen, completos dentro de su tierra ----
mountains = np.zeros((H, W), bool)
MASSIFS = [
    # x, base, picos (x, fondo, alto, radio): altos como para que casi no quepan en la pantalla
    (622, 485, [(0, 90, 330, 185), (150, 60, 225, 135), (-112, 50, 180, 100), (60, 6, 110, 80)]),
    (1120, 480, [(0, 110, 390, 210), (-175, 70, 275, 148), (185, 60, 295, 150), (-60, 6, 140, 92), (105, 0, 96, 76)]),
    (1722, 545, [(0, 80, 300, 165), (122, 50, 200, 96), (-130, 44, 160, 104), (40, 2, 92, 72)]),
    (850, 505, [(0, 40, 200, 118), (-85, 16, 108, 76)]),
    (1400, 505, [(0, 40, 220, 108), (-70, 14, 116, 70)]),
]
RANGE = (760, 640, 540)  # ancho, alto y fila de la base de cada dibujo


def massif(job):
    i, (mx, my, peaks) = job
    w, h, base = RANGE
    peaks = [(w / 2 + p[0], p[1], min(p[2], my - 0.64 * p[1] - 14), p[3]) for p in peaks]
    rocks = relief.mountain(w, h, base, peaks, 11 + i * 7)
    spots = np.random.default_rng(i + 5)
    relief.boulders(rocks, [(p[0] + spots.uniform(-1, 1) * p[3], base - 0.64 * p[1] + 0.5 * p[3] + spots.uniform(4, 16), spots.uniform(6, 15)) for p in peaks for _ in range(3)], 21 + i)
    return mx - w // 2, my - base, rocks


order = sorted(MASSIFS, key=lambda m: m[1])
with ThreadPoolExecutor(5) as pool:
    drawn = list(pool.map(massif, enumerate(order)))
# Las cimas tapan la costa y el mar que tienen detrás, pero el pie siempre pisa tierra
coast_top = np.where(nohara.any(0), nohara.argmax(0), 0)
for left, top, rocks in drawn:
    y0, x0 = max(top, 0), max(left, 0)
    part = rocks[y0 - top :, x0 - left :][: H - y0, : W - x0]
    box = (slice(y0, y0 + part.shape[0]), slice(x0, x0 + part.shape[1]))
    solid = (part[..., 3] > 0) & (nohara | (yy < coast_top[None, :]))[box] & ~(brook & (yy > 520))[box]
    img[box][solid] = part[..., :3][solid]
    mountains[box] |= solid
brook &= ~mountains
# Rocas sueltas
ROCKS = [
    (560, 880, 9), (574, 888, 6), (905, 860, 8), (1120, 700, 11), (1136, 708, 7), (1440, 800, 10), (1452, 850, 7), (1536, 800, 9), (1530, 940, 6), (1436, 1010, 7), (1420, 1260, 8), (1436, 1330, 9), (1380, 1420, 7), (1446, 1500, 8),
    (1640, 1100, 10), (1655, 1108, 6), (2180, 1090, 11), (1010, 1390, 9), (1024, 1398, 6), (1590, 1390, 8), (480, 910, 9), (240, 910, 8), (2140, 860, 10), (1960, 740, 9), (1290, 640, 8), (900, 640, 9), (560, 640, 10), (380, 1000, 7),
    (1610, 1330, 6), (1910, 1210, 8), (720, 1290, 8), (1080, 1280, 6), (860, 1060, 6), (2200, 1240, 9), (1240, 1200, 6), (1490, 1150, 7),
]
canvas = np.dstack([np.zeros_like(img), np.zeros((H, W), np.uint8)])
boulder = np.zeros((H, W), bool)
for i, (x, y, r) in enumerate(ROCKS):
    s = np.zeros((60, 60, 4), np.uint8)
    relief.boulders(s, [(30, 34, r)], 200 + i)
    box = (slice(y - 34, y + 26), slice(x - 30, x + 30))
    solid = (s[..., 3] > 0) & flat_ground[box] & ~stream[box] & (road_field[box] > -8) & ~stairs[box]
    cast = np.roll(solid, (2, 5), (0, 1)) & ~solid & flat_ground[box]
    img[box][cast] = (img[box][cast] * 0.68).astype(np.uint8)
    img[box][solid] = s[..., :3][solid]
    boulder[box] |= solid

# ---- Árboles ----
clear = way_distance(TRAILS) < 40
clear |= ways < 42
clear |= plaza < 150
for x, y, _ in CHESTS + LOCKED + [(*k, 0) for k in SECRETS]:
    clear |= np.hypot(xx - x, (yy - y) * 1.2) < 42
clear |= (q < 1.5) | (flow < 40)
for ox, oy, ow, oh in (ORCHARD, CROPS):
    clear |= (xx > ox - 24) & (xx < ox + ow + 24) & (yy > oy - 12) & (yy < oy + oh + 100)
for kind, x, y in HOUSES:
    clear |= (np.abs(xx - x - 8) < HOUSE_SIZE[kind] / 2 + 4) & (yy > y - 76) & (yy < y + 104)
for _, x, y in PAGODAS:
    clear |= (np.abs(xx - x) < 116) & (yy > y - 80) & (yy < y + 104)
clear |= (np.abs(xx - 1700) < 110) & (yy > 1330)
clear |= (np.abs(xx - TORII[0]) < 90) & (yy > 1040)
for x, edge, w, tall in stair_boxes:
    clear |= (np.abs(xx - x) < w / 2 + 22) & (yy > edge - 20) & (yy < edge + tall + 116)
for _, x, y in CHERRIES:
    clear |= np.hypot((xx - x) / 1.6, yy - y) < 34
for _, x, y in THINGS:
    clear |= (np.abs(xx - x) < 66) & (yy > y - 34) & (yy < y + 70)
clear |= blur(mountains, 26) > 0.02
clear |= shift(blur(mountains, 12) > 0.05, 34)
flat = flat_ground & ~stairs & ~stream & ~boulder & ~plot & ~mountains & (blur((face > 0) | ~nohara, 9) < 0.02)
inner = blur(nohara, 60)
wild = (yy < terrace_y + 118) | (inner < 0.90 + (noise(120, 90, 201) - 0.5) * 0.16)
grove = (xx > 80) & (xx < 480) & (yy > 634) & (yy < 812)
can_grow = flat & ~clear & (wild | grove)
trees = [(x, y, k) for k, x, y in CHERRIES]
placed = []
for y in range(60, H, 5):
    for x in random.permutation(np.arange(20, W - 20, 6))[:260]:
        if not can_grow[y, x]:
            continue
        is_bamboo = grove[y, x] or any(np.hypot(x - bx, y - by) < 74 for bx, by in [(1420, 740), (1760, 830), (2150, 930), (880, 740), (2070, 1370), (1030, 1510)])
        dx, dy = (34, 20) if is_bamboo else (47, 26)
        if any(((x - px) / dx) ** 2 + ((y - py) / dy) ** 2 < 1 for px, py in placed[-160:]):
            continue
        placed.append((x, y))
        trees.append((int(x), y, 5 if is_bamboo else 10 + int(random.choice([0, 0, 1, 1, 2, 3]))))
for x, y in [(700, 1130), (890, 760), (1060, 790), (1300, 760), (1530, 1120), (1930, 960), (560, 1140), (840, 1120), (2050, 1240), (1290, 1260), (1700, 1090), (470, 1060), (1060, 1330), (1660, 1340), (900, 1290)]:
    if flat[y, x] and ways[y, x] > 32:
        trees.append((x, y, 13))
woods = np.zeros((H, W), np.float32)
for x, y, k in trees:
    if k > 5:
        woods[max(y - 14, 0) : y + 8, max(x - 26, 0) : x + 26] = 1
dark = (blur(woods, 9) + bayer * 0.35 > 0.62) & flat & ~road
img[dark] = (img[dark] * np.array([0.72, 0.84, 0.84])).astype(np.uint8)

# ---- Hierba, helechos y flores: un poco más donde el pasto está solo ----
plants = np.random.default_rng(77)
free = flat & ~paved & (q > 1.25) & (blur(flat, 4) > 0.98)
lush = noise(70, 56, 341) * 0.7 + noise(22, 18, 342) * 0.3
for x, y in zip(plants.integers(12, W - 12, 26000), plants.integers(14, H - 6, 26000)):
    if not free[y, x] or plants.random() > np.clip(lush[y, x] * 1.9 - 0.52, 0.10, 0.9):
        continue
    blades = plants.integers(2, 6)
    shade_of = 0 if dark[y, x] else 1
    for b in range(blades):
        side = b - (blades - 1) / 2
        size = plants.integers(3, 7)
        for t in range(size):
            px = int(round(x + side * 1.5 + side * t * t / 26))
            img[y - t, px] = GREEN[min(shade_of + 1 + t * 3 // size, 5)] if b % 2 else GREEN[min(shade_of + t * 3 // size, 5)]
FLOWERS = [pal(c) for c in ("fff8f0 ffd040", "f880a8 ffe080", "b088e8 fff0a0", "ff9058 ffe8a0", "f8f0ff f4b8d8")]
for i in range(620):
    # En grupitos, no sueltas por todos lados
    x, y = plants.integers(30, W - 30), plants.integers(30, H - 30)
    if not free[y, x]:
        continue
    colors = FLOWERS[plants.integers(0, 5)]
    for _ in range(plants.integers(2, 7)):
        fx, fy = x + plants.integers(-13, 14), y + plants.integers(-8, 9)
        if free[fy, fx]:
            img[fy + 1 : fy + 4, fx] = GREEN[0]
            for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
                img[fy + dy, fx + dx] = colors[0]
            img[fy, fx] = colors[1]
for i in range(230):
    x, y = plants.integers(30, W - 30), plants.integers(30, H - 30)
    if not free[y, x] or lush[y, x] < 0.42:
        continue
    for a in np.linspace(0.25, 2.9, 7):
        for t in np.arange(0, 11, 0.7):
            px, py = int(round(x + np.cos(a) * t)), int(round(y - np.sin(a) * t * 0.85 + t * t * 0.028))
            img[py, px] = GREEN[1 if t < 3 else 3 if t < 8 else 4]
            img[py + 1, px] = GREEN[0 if t < 7 else 2]

# ---- Por dónde se camina y qué se pisa ----
walk = (nohara & (face == 0) & ~rims & ~mountains & (blur(nohara, 5) > 0.9) & ~(q < 1.12) & ~plot & ~boulder & ~(blur(brook, 2) > 0.05)) | stairs | bridges | (ledge & (yy > fall_edge + fall_tall + 3))
walk[(yy < terrace_y - 190)] = False
x, y, w, h = PIER
walk[y : y + h - 8, x : x + w] = True
small = walk.reshape(H // 4, 4, W // 4, 4).mean((1, 3)) > 0.7
# 0 pasto, 1 piedra, 2 pétalos, 3 madera
kind_of = np.zeros((H, W), np.uint8)
kind_of[paved | stairs | ledge] = 1
kind_of[(spread > 0.42) & flat_ground] = 2
kind_of[bridges] = 3
kind_of[y : y + h, x - 6 : x + w + 6] = 3
tread = kind_of[2::4, 2::4] * 60
Image.fromarray(np.dstack([tread, tread, tread, small.astype(np.uint8) * 255])).save(OUT / "walk.png")
Image.fromarray(np.dstack([img, np.full((H, W), 255, np.uint8)])).save(OUT / "ground.png")
# Agua: rojo, qué tan cerca de la orilla; verde, si corre hacia abajo; azul, si cae
open_sea = ~nohara & ~others & (coast == 0)
planked = np.zeros((H, W), bool)
for px, py, pw, ph in (PIER, BRIDGE):
    planked[py : py + ph + 8, px - 7 : px + pw + 7] = True
wet = (open_sea & (below(others, 22) == 0) & ~planked) | ((brook | fall | pond) & ~bridges)
shore = np.clip(blur(~wet, 7) * 2, 0, 1)
wet &= ~mountains  # sin espuma alrededor de las cimas
data = np.dstack([(shore * 255).astype(np.uint8), (brook | fall).astype(np.uint8) * 255, fall.astype(np.uint8) * 255, wet.astype(np.uint8) * 255])
data[~wet] = 0
Image.fromarray(data).save(OUT / "water.png")


def vectors(name, items):
    return f'{name} = PackedVector3Array({", ".join(f"{a}, {b}, {c}" for a, b, c in items)})'


NAMES = ["fruit", "lantern", "fence", "cart", "sign", "tea", "noodles", "cloth", "flowers", "fountain", "bonsai", "barrels", "crate", "carrot", "cabbage", "corn", "tomato", "lamp"]
lines = [
    '[gd_resource type="Resource" script_class="NoharaMap" format=3]', "", '[ext_resource type="Script" path="res://src/story/nohara/nohara_map.gd" id="1_map"]', "", "[resource]",
    'script = ExtResource("1_map")', vectors("trees", trees), vectors("houses", [(x, y, k) for k, x, y in HOUSES]), vectors("pagodas", [(x, y, k) for k, x, y in PAGODAS]),
    vectors("things", [(x, y, NAMES.index(n)) for n, x, y in THINGS]), vectors("chests", CHESTS), vectors("locked_chests", LOCKED), vectors("keys", [(*k, 0) for k in SECRETS]),
    f"waterfall = Rect2(1452, {fall_edge - 4}, 68, {fall_tall + 34})",
]
(ROOT / "data/story/nohara_map.tres").write_text("\n".join(lines) + "\n")
print(len(trees), "árboles; escaleras", stair_boxes, "cascada", fall_edge, fall_tall)
