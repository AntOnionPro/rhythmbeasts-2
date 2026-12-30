"""Dibuja con volumen real los cerezos y las montañas de Nohara: se calcula su forma en tres dimensiones, se ilumina desde
arriba a la izquierda y se pinta con pocos colores. El fondo se ve KX a la derecha y KY arriba, como en las casas.

Uso: relief.py carpeta
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

KX, KY = 0.36, 0.64
LIGHT = np.array([-0.52, -0.68, 0.52])
LIGHT = LIGHT / np.linalg.norm(LIGHT)
BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + 0.5) / 16 - 0.5


def pal(text):
    return np.array([[int(c[i : i + 2], 16) for i in (0, 2, 4)] for c in text.split()], np.uint8)


def noise(x, y, seed):
    table = np.random.default_rng(seed).random((256, 256))
    a, b = np.floor(x).astype(int), np.floor(y).astype(int)
    u, v = x - a, y - b
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    get = lambda i, j: table[(b + j) & 255, (a + i) & 255]
    return (get(0, 0) * (1 - u) + get(1, 0) * u) * (1 - v) + (get(0, 1) * (1 - u) + get(1, 1) * u) * v


def shade(colors, value, x, y, dither=0.3):
    k = np.clip(value, 0, 0.999) * len(colors) + BAYER[y % 4, x % 4] * dither
    return colors[np.clip(np.floor(k), 0, len(colors) - 1).astype(int)]


def outline(img, color):
    a = img[..., 3] > 0
    near = np.zeros_like(a)
    near[1:] |= a[:-1]
    near[:-1] |= a[1:]
    near[:, 1:] |= a[:, :-1]
    near[:, :-1] |= a[:, 1:]
    img[near & ~a] = (*color, 255)


# ---- Montañas: un terreno de alturas, visto un poco desde arriba ----
ROCK = pal("231a3e 33275a 4a3a78 675596 8a78b4 b3a4d2 d6cbe8")
EARTH = pal("2c2038 4a3448 6c4c58 8e6a6c b08e84")
SNOW = pal("5a74b4 86a8dc b4d0f0 dcecfb ffffff")


def mountain(w, h, base, peaks, seed):
    """peaks: x, profundidad, alto, radio. base: la fila donde pisa el frente."""
    depth = int(max(p[1] + p[3] for p in peaks)) + 4
    front = int(min(p[1] - p[3] for p in peaks)) - 4
    zs = np.arange(front, depth, 0.5)
    X, Z = np.meshgrid(np.arange(w).astype(float), zs)
    field = np.zeros_like(X)
    share = np.zeros_like(X)  # qué parte de la altura de su propio pico
    for i, (px, pz, ph, pr) in enumerate(peaks):
        wx = X + (noise(X / 26, Z / 26, seed + i) - 0.5) * 26 + (noise(X / 9, Z / 9, seed + 40 + i) - 0.5) * 7
        wz = Z + (noise(X / 26, Z / 26, seed + 20 + i) - 0.5) * 26 + (noise(X / 9, Z / 9, seed + 60 + i) - 0.5) * 7
        dx, dz = wx - px, wz - pz
        r = np.hypot(dx, dz) / pr
        angle = np.arctan2(dz, dx)
        # Crestas que bajan desde la cima y se abren en dos
        count = 7 + i % 3
        ridge = 1 - np.abs(((angle / (2 * np.pi) * count + r * 0.5 + i * 0.37) % 1) * 2 - 1)
        small = 1 - np.abs(((angle / (2 * np.pi) * count * 2.0 + r * 0.9 + i * 0.2) % 1) * 2 - 1)
        # La cima no es una aguja
        cone = np.clip(1.06 - np.sqrt(r * r + 0.006), 0, 1) ** 1.05
        crag = noise(X / 14 + Z / 30, Z / 11, seed + 100 + i) - 0.5
        cut = np.clip(r * 2.6, 0, 1) * np.clip((1 - r) * 3, 0, 1)
        shape = ph * (cone - cut * (0.17 * (1 - ridge) + 0.07 * (1 - small) + crag * 0.10))
        share = np.where(shape > field, shape / ph, share)
        field = np.maximum(field, shape)
    field += (noise(X / 5, Z / 5, seed + 80) - 0.5) * np.clip(field / 12, 0, 1) * 3
    gz, gx = np.gradient(field, 0.5, 1.0)
    normal = np.dstack([-gx, -gz, np.ones_like(gx)])
    normal /= np.linalg.norm(normal, axis=2, keepdims=True)
    sun = np.array([-0.74, -0.18, 0.62])
    sun /= np.linalg.norm(sun)
    lit = normal @ sun
    # Sombra de una cresta sobre lo que tiene a la derecha
    top = np.full(len(zs), -1e9)
    cast = np.zeros_like(field)
    for x in range(w):
        top -= 1.05
        cast[:, x] = np.clip((top - field[:, x]) / 9, 0, 1)
        top = np.maximum(top, field[:, x])
    value = 0.12 + np.clip(lit, 0, 1) * 0.86 - cast * 0.26
    img = np.zeros((h, w, 4), np.uint8)
    high = max(p[2] for p in peaks)
    gully = noise(X / 5, Z / 22, seed + 90) - 0.5
    # La nieve baja por los surcos y no se queda en lo más empinado
    is_snow = share > 0.50 + gully * 0.52 + np.clip(np.hypot(gx, gz) - 1.7, 0, 1) * 0.12
    is_earth = field < 9 + 26 * noise(X / 13, Z / 7, seed + 91) ** 2
    behind = np.full((h, w), 1e9)
    columns = np.arange(w)
    for k in range(len(zs) - 1, -1, -1):
        foot = int(round(base - KY * zs[k]))
        tops = np.round(base - KY * zs[k] - field[k]).astype(int)
        for j in range(7):
            ys = tops + j
            ok = (field[k] > 2) & (ys >= 0) & (ys < h) & ((ys < foot) | (j == 0))
            x, y = columns[ok], ys[ok]
            v = value[k, ok] + (noise(x / 3.0, y / 7.0, seed + 95) - 0.5) * 0.12
            c = shade(ROCK, v, x, y, 0.25)
            c = np.where(is_earth[k, ok, None], shade(EARTH, v, x, y, 0.3), c)
            c = np.where(is_snow[k, ok, None], shade(SNOW, v * 1.12 + 0.08, x, y, 0.2), c)
            if j == 0:
                # Filo entre una cresta y lo que tiene lejos, detrás
                jump = behind[y, x] - zs[k]
                far = (jump > 14) & (jump < 1e8)
                c = np.where(far[:, None], np.where(is_snow[k, ok, None], SNOW[-1], ROCK[0]), c)
            img[y, x, :3] = c
            img[y, x, 3] = 255
            behind[y, x] = zs[k]
    # El pie se deshace en el pasto
    y, x = np.mgrid[0:h, 0:w]
    last = h - 1 - np.argmax(img[::-1, :, 3] > 0, axis=0)
    fade = (last[None, :] - y) / (5 + 9 * noise(x / 7, y / 50, seed + 97))
    img[(fade < 1) & (fade + BAYER[y % 4, x % 4] < 0.62)] = 0
    return img


def boulders(img, items, seed):
    """Rocas al pie: x, y, radio."""
    h, w = img.shape[:2]
    yy, xx = np.mgrid[0:h, 0:w]
    for i, (x, y, r) in enumerate(sorted(items, key=lambda q: q[1])):
        u, v = (xx - x) / r, (yy - y) / (r * 0.8)
        d = u * u + v * v + (noise(xx / 4, yy / 4, seed + i) - 0.5) * 0.5
        inside = (d < 1) & (yy < y + r * 0.55)
        ang = np.floor(np.arctan2(v, u) * 1.4 + noise(xx / 6, yy / 6, seed + 30 + i))
        value = 0.50 - u * 0.24 - v * 0.46 + (ang % 2) * 0.1
        img[inside, :3] = shade(ROCK, value, xx, yy, 0.2)[inside]
        img[inside, 3] = 255
        moss = inside & (v < -0.35 + (noise(xx / 3, yy / 3, seed + 60) - 0.5) * 0.5)
        img[moss, :3] = shade(pal("2c7048 48a058 78c868"), 0.8 - u * 0.4, xx, yy, 0.2)[moss]


# ---- Cerezos: masas de flores a distinta profundidad ----
PINK = pal("4c1448 7c2464 ac3c80 d45c9c f084b8 fcb0d0 ffd8e6 fff4f6")
PALE = pal("5c2c5c 8c4c80 b870a0 dc98bc f4bcd4 fcd8e6 fff0f4 ffffff")
DEEP = pal("38103c 641850 902468 bc3880 dc5c9c f088b8 fcb4d0 ffdce8")
BARK = pal("20142a 382434 543844 785454 9c7464 c09c80")


def tree(w, h, base, limbs, masses, colors, seed):
    """limbs: listas de (x, alto, fondo, grosor). masses: x, alto, fondo, radio. Desde el pie del árbol."""
    cx = w // 2
    rng = np.random.default_rng(seed)
    zbuf = np.full((h, w), -1e9)
    img = np.zeros((h, w, 4), np.uint8)
    M = np.array([(m[0], -m[1], -m[2], m[3]) for m in masses], float)  # x, y hacia abajo, z hacia la cámara

    def shadow(p):
        """Cuánta flor hay entre un punto y el sol."""
        total = np.zeros(p.shape[:-1])
        for mx, my, mz, mr in M:
            v = np.array([mx, my, mz]) - p
            along = v @ LIGHT
            gap = np.linalg.norm(v - along[..., None] * LIGHT, axis=-1)
            total += np.clip((mr * 0.92 - gap) / (mr * 0.5), 0, 1) * (along > mr * 0.55)
        return np.clip(total, 0, 1)

    def ball(x, y, z, r, paint):
        x0, x1 = int(max(cx + x - r, 0)), int(min(cx + x + r + 2, w))
        y0, y1 = int(max(base + y - r, 0)), int(min(base + y + r + 2, h))
        if x0 >= x1 or y0 >= y1:
            return
        Y, X = np.mgrid[y0:y1, x0:x1]
        u, v = (X - cx - x) / r, (Y - base - y) / r
        q = u * u + v * v
        nz = np.sqrt(np.clip(1 - q, 0, 1))
        depth = z + nz * r
        win = (q < 1) & (depth > zbuf[y0:y1, x0:x1])
        if not win.any():
            return
        c = paint(X, Y, u, v, nz, depth)
        zbuf[y0:y1, x0:x1][win] = depth[win]
        img[y0:y1, x0:x1, :3][win] = c[win]
        img[y0:y1, x0:x1, 3][win] = 255

    def bark(X, Y, u, v, nz, depth):
        p = np.dstack([X - cx, Y - base, depth]).astype(float)
        grain = noise((X + Y * 0.25) / 1.7, Y / 8.0, seed + 5) - 0.5
        return shade(BARK, 0.40 - u * 0.42 + nz * 0.16 + grain * 0.34 - shadow(p) * 0.3, X, Y, 0.25)

    for limb in limbs:
        for a, b in zip(limb, limb[1:]):
            n = int(max(abs(a[0] - b[0]), abs(a[1] - b[1]), 1) * 1.5)
            for t in np.linspace(0, 1, n):
                x, up, back, r = (a[j] + (b[j] - a[j]) * t for j in range(4))
                ball(x + np.sin(up / 7 + seed) * 0.7, -up, -back, r, bark)
    low = min(m[1] - m[3] for m in masses)
    tall = max(m[1] + m[3] for m in masses)
    for mx, my, mz, mr in M:
        count = int(mr * mr * 0.44)
        for i in range(count):
            # Repartidas en la superficie de la masa
            up = 1 - 2 * (i + 0.5) / count
            turn = i * 2.39996
            flat = np.sqrt(1 - up * up)
            d = np.array([flat * np.cos(turn), up * 0.86, flat * np.sin(turn)])
            if d[2] < -0.35:
                continue
            lump = 1 + (noise(np.array([turn * 1.1]), np.array([up * 5 + 9]), seed + 7)[0] - 0.5) * 0.34
            x, y, z = np.array([mx, my, mz]) + d * (mr * lump + rng.uniform(-1.8, 1.8)) + rng.uniform(-1.2, 1.2, 3)
            r = rng.uniform(2.3, 4.4)
            tint = rng.uniform(-0.1, 0.1)
            p = np.array([[x, y, z]]) + d * 1.5
            dark = shadow(p)[0]
            facing = float(d @ LIGHT)
            height = (-y - low) / (tall - low)

            def flower(X, Y, u, v, nz, depth):
                own = u * LIGHT[0] + v * LIGHT[1] + nz * LIGHT[2]
                value = 0.22 + facing * 0.34 + own * 0.27 + height * 0.15 - dark * 0.30 + tint
                return shade(colors, value, X, Y, 0.18)

            ball(x, y, z, r, flower)
    # Los huecos de un píxel se llenan con la flor de al lado
    for _ in range(2):
        solid = img[..., 3] > 0
        deep = solid & (np.minimum(np.roll(zbuf, 1, 1), np.roll(zbuf, -1, 1)) - zbuf > 6)
        for dx in (1, -1):
            img[deep] = np.roll(img, dx, 1)[deep]
            break
        zbuf[deep] = np.roll(zbuf, 1, 1)[deep]
    # Los agujeritos de la copa se cierran con sombra
    for _ in range(3):
        solid = (img[..., 3] > 0).astype(int)
        around = sum(np.roll(solid, (i, j), (0, 1)) for i in (-1, 0, 1) for j in (-1, 0, 1)) - solid
        hole = (solid == 0) & (around >= 5)
        hole[base - int(low) + 4 :] = False
        for dx in (1, -1):
            use = hole & (np.roll(solid, dx, 1) > 0)
            img[use] = np.roll(img, dx, 1)[use]
            zbuf[use] = np.roll(zbuf, dx, 1)[use]
    # Borde oscuro entre una masa y la que tiene detrás
    jump = np.zeros((h, w), bool)
    for dy, dx in ((1, 0), (0, 1), (-1, 0), (0, -1)):
        other = np.roll(zbuf, (dy, dx), (0, 1))
        jump |= (other - zbuf > 7) & (zbuf > -1e8)
    img[jump, :3] = (img[jump, :3] * np.array([0.80, 0.66, 0.82])).astype(np.uint8)
    return img


ROOTS = [[(0, 4, 0, 5), (-9, 1, -4, 2.6), (-16, -1, -5, 1.2)], [(0, 4, 0, 5), (8, 1, -5, 2.8), (17, -2, -6, 1.2)], [(0, 4, 0, 4), (2, -2, -8, 2)]]
# Cinco cerezos distintos: ramas y masas
CHERRIES = [
    (PINK, 3, ROOTS + [[(0, 0, 0, 7.5), (-2, 14, 0, 6), (4, 32, 0, 5.4), (0, 46, 0, 4.4)], [(3, 30, 0, 4.4), (18, 46, -4, 3.4), (34, 60, -6, 2)], [(0, 42, 0, 4), (-18, 54, -6, 3), (-34, 62, -8, 1.8)], [(0, 46, 0, 3.6), (4, 66, 6, 2.6), (2, 84, 8, 1.6)]],
     [(2, 92, 14, 20), (-24, 84, 10, 16), (27, 82, 12, 17), (-40, 66, -2, 15), (-14, 74, -8, 17), (14, 72, -12, 15), (42, 64, -4, 15), (-27, 53, -15, 9), (33, 50, -16, 8)]),
    (PALE, 5, ROOTS + [[(0, 0, 0, 6), (3, 14, 0, 4.8), (9, 34, 0, 4), (5, 54, 0, 3)], [(8, 32, 0, 3.2), (24, 46, -4, 2)], [(8, 40, 0, 3), (-10, 54, -5, 2)]],
     [(3, 82, 10, 18), (-15, 68, 2, 14), (22, 70, 4, 15), (4, 62, -10, 13), (34, 52, -8, 11), (-20, 54, -10, 9)]),
    (DEEP, 7, ROOTS + [[(0, 0, 0, 6), (-3, 12, 0, 5), (-9, 30, 0, 4.2), (-3, 48, 0, 3)], [(-8, 30, 0, 3), (-24, 40, -5, 2)], [(-5, 42, 0, 3), (14, 54, -5, 2)]],
     [(-4, 72, 8, 17), (14, 64, 2, 14), (-20, 60, 0, 13), (0, 55, -11, 12), (-29, 46, -8, 9), (23, 50, -9, 9)]),
    (PINK, 9, ROOTS + [[(0, 0, 0, 8.5), (3, 10, 0, 7), (-4, 26, 0, 6), (-20, 42, -2, 4.4), (-36, 54, -4, 2.6)], [(-3, 24, 0, 5.4), (14, 40, -2, 4), (34, 52, -4, 2.4)], [(-12, 36, 0, 3.4), (-4, 56, 4, 2.4)]],
     [(-34, 70, 6, 17), (-6, 78, 10, 18), (24, 70, 8, 17), (44, 58, -2, 14), (-47, 54, -6, 12), (-20, 60, -10, 14), (10, 60, -12, 13), (31, 47, -14, 9)]),
    (PALE, 11, ROOTS + [[(0, 0, 0, 6), (1, 16, 0, 4.8), (-3, 46, 0, 4), (1, 76, 0, 2.6)], [(-2, 44, 0, 3), (-18, 58, -4, 1.8)], [(-2, 54, 0, 3), (16, 66, -4, 1.8)]],
     [(1, 104, 8, 16), (-13, 90, 2, 14), (15, 88, 2, 14), (0, 80, -10, 14), (-20, 72, -8, 11), (20, 70, -10, 11)]),
]
CHERRY_CELL = (136, 136, 130)

if __name__ == "__main__":
    out = Path(sys.argv[1])
    w, h, base = CHERRY_CELL
    sheet = np.hstack([tree(w, h, base, limbs, masses, colors, seed) for colors, seed, limbs, masses in CHERRIES])
    Image.fromarray(sheet).save(out / "cherries.png")
