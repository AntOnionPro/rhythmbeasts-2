"""Crea los efectos de sonido del juego, sin muestras de terceros.

Uso: python art/sounds/generate.py [nombre ...]

Sin nombres los crea todos. Reemplaza los archivos de assets/sounds, así que si alguno se
cambió por otro hecho a mano, hay que indicar solo los que se quieren volver a crear.
"""

import sys
import wave
from pathlib import Path

import numpy as np

RATE = 44100
OUTPUT = Path(__file__).resolve().parents[2] / "assets" / "sounds"
PEAK = 0.8
# Los sonidos retro tienen pocos niveles y poca frecuencia.
LEVELS = 48
HOLD = 2

random = np.random.default_rng(26)


def sweep(start, end, time, curve=1.0):
    """Frecuencia que va de un valor a otro. Con más curva, cambia más al principio."""
    part = np.linspace(0.0, 1.0, int(RATE * time), endpoint=False)
    return end + (start - end) * (1.0 - part) ** curve


def square(frequency, duty=0.5):
    return np.where(np.cumsum(frequency) / RATE % 1.0 < duty, 1.0, -1.0)


def triangle(frequency):
    return 4.0 * np.abs(np.cumsum(frequency) / RATE % 1.0 - 0.5) - 1.0


def sine(frequency):
    return np.sin(2.0 * np.pi * np.cumsum(frequency) / RATE)


def noise(frequency):
    """Ruido que cambia de valor tantas veces por segundo como indica la frecuencia."""
    steps = (np.cumsum(frequency) / RATE).astype(np.int64)
    return random.uniform(-1.0, 1.0, steps[-1] + 1)[steps]


def fade(sound, speed):
    """Se apaga con el tiempo. Con más velocidad, antes."""
    return sound * np.exp(-speed * np.arange(len(sound)) / RATE)


def swell(sound, peak=0.4):
    """Crece y se apaga, sin golpe al inicio."""
    part = np.linspace(0.0, 1.0, len(sound))
    return sound * np.minimum(part / peak, (1.0 - part) / (1.0 - peak))


def mix(*layers):
    """Suma capas (sonido, volumen, segundo en que empieza)."""
    end = max(int(RATE * at) + len(sound) for sound, _, at in layers)
    out = np.zeros(end)
    for sound, volume, at in layers:
        start = int(RATE * at)
        out[start : start + len(sound)] += sound * volume
    return out


def rustle(count, time, frequency):
    return mix(
        *[
            (swell(noise(sweep(frequency, frequency * 0.6, 0.07)), 0.2), random.uniform(0.5, 1), at)
            for at in np.linspace(0.0, time, count)
        ]
    )


def bell():
    partials = [(0.5, 0.5, 2.0), (1.0, 1.0, 3.0), (1.19, 0.5, 4.0), (1.5, 0.35, 5.0)]
    partials += [(2.0, 0.5, 6.0), (2.74, 0.35, 9.0), (4.1, 0.2, 16.0)]
    return mix(
        *[(fade(sine(sweep(392 * p, 392 * p, 1.7)), speed), v, 0) for p, v, speed in partials],
        (fade(noise(sweep(9000, 4000, 0.04)), 90), 0.5, 0),
    )


def notes(melody, speed, duty=0.25):
    """Notas seguidas (frecuencia, segundos)."""
    at = 0.0
    layers = []
    for frequency, time in melody:
        layers.append((fade(square(sweep(frequency, frequency, time), duty), speed), 1.0, at))
        at += time
    return mix(*layers)


# Aleteos del abanico al girar: volumen y segundo.
FLUTTER = [(1.0, 0.0), (0.8, 0.06), (0.6, 0.12), (0.45, 0.18), (0.3, 0.24)]

SOUNDS = {
    "swing_1": lambda: swell(noise(sweep(3500, 9000, 0.11)), 0.35),
    "swing_2": lambda: swell(noise(sweep(1800, 6000, 0.17)), 0.45),
    "on_time": lambda: mix(
        (fade(square(sweep(1318.5, 1318.5, 0.045), 0.25), 12), 0.7, 0),
        (fade(square(sweep(1975.5, 1975.5, 0.13), 0.25), 28), 0.8, 0.04),
    ),
    "hit_1": lambda: mix(
        (fade(triangle(sweep(320, 80, 0.12, 3)), 22), 1.0, 0),
        (fade(noise(sweep(9000, 3000, 0.08)), 50), 0.7, 0),
    ),
    "hit_2": lambda: mix(
        (fade(triangle(sweep(260, 48, 0.22, 3)), 13), 1.0, 0),
        (fade(square(sweep(180, 50, 0.1, 2)), 28), 0.35, 0),
        (fade(noise(sweep(7000, 1500, 0.15)), 26), 0.75, 0),
    ),
    # Fuera de ritmo: un golpe seco y apagado, sin brillo.
    "weak_hit": lambda: mix(
        (fade(sine(sweep(170, 70, 0.09, 2)), 38), 1.0, 0),
        (fade(noise(sweep(1400, 500, 0.06)), 60), 0.45, 0),
    ),
    # El golpe especial: muy cortos, porque se oyen unos diez por segundo.
    "special_swing": lambda: swell(noise(sweep(6000, 12000, 0.07)), 0.25),
    "special_hit": lambda: mix(
        (fade(triangle(sweep(420, 130, 0.07, 3)), 40), 0.8, 0),
        (fade(noise(sweep(11000, 4500, 0.07)), 55), 1.0, 0),
    ),
    "block": lambda: mix(
        (fade(square(sweep(640, 600, 0.12), 0.25), 32), 0.6, 0),
        (fade(square(sweep(985, 940, 0.1), 0.25), 40), 0.5, 0),
        (fade(noise(sweep(12000, 8000, 0.03)), 110), 0.8, 0),
    ),
    # El combo de la canción en la lava: un retumbo grave y la lava que sale.
    "eruption": lambda: mix(
        (fade(triangle(sweep(150, 34, 0.9, 2)), 4), 1.0, 0),
        (fade(square(sweep(95, 30, 0.5, 2)), 7), 0.4, 0),
        (swell(noise(sweep(1200, 6500, 0.8)), 0.15), 0.8, 0.02),
        (fade(noise(sweep(9000, 2000, 0.25)), 14), 0.7, 0),
    ),
    # El Cerdo: junta el fuego, lo lanza, revienta, arde un piso y chapotea.
    "fire_charge": lambda: mix(
        (swell(square(sweep(110, 520, 0.7, 0.6), 0.25), 0.8), 0.35, 0),
        (swell(noise(sweep(700, 5200, 0.75)), 0.8), 0.9, 0),
    ),
    "fire_throw": lambda: mix(
        (fade(square(sweep(880, 140, 0.28, 2), 0.25), 11), 0.55, 0),
        (swell(noise(sweep(8000, 1600, 0.4)), 0.12), 1.0, 0),
    ),
    "fire_hit": lambda: mix(
        (fade(triangle(sweep(230, 42, 0.4, 3)), 9), 1.0, 0),
        (fade(noise(sweep(8500, 1100, 0.45)), 11), 0.95, 0),
        (fade(square(sweep(330, 80, 0.12, 2), 0.25), 24), 0.35, 0),
    ),
    "flames": lambda: mix(
        (swell(noise(sweep(1500, 5200, 0.5)), 0.2), 0.9, 0),
        (swell(noise(sweep(5200, 1300, 1.5)), 0.15), 0.55, 0.3),
        (fade(triangle(sweep(170, 46, 0.6, 2)), 6), 0.8, 0),
    ),
    "mud": lambda: mix(
        *[
            (fade(sine(sweep(f, f * 2.1, 0.09)), 26), 0.8, at)
            for f, at in [(150, 0.0), (210, 0.07), (120, 0.13), (260, 0.2)]
        ],
        (swell(noise(sweep(900, 2600, 0.3)), 0.2), 0.7, 0),
    ),
    # El Panda: lanza un abanico, pega con él, lo recoge y sopla la ráfaga de pétalos.
    "fan_throw": lambda: mix(
        *[(swell(noise(sweep(5200, 9500, 0.06)), 0.3), v, at) for v, at in FLUTTER],
        (fade(triangle(sweep(620, 1240, 0.16)), 14), 0.45, 0),
    ),
    "fan_hit": lambda: mix(
        (fade(noise(sweep(12000, 5000, 0.09)), 42), 0.9, 0),
        (fade(triangle(sweep(520, 110, 0.18, 3)), 17), 1.0, 0),
        (notes([(1174.7, 0.05), (1568, 0.05), (2349.3, 0.14)], 20), 0.3, 0.02),
    ),
    "fan_pick": lambda: mix(
        (fade(noise(sweep(9000, 12000, 0.05)), 60), 0.6, 0),
        (notes([(1318.5, 0.055), (1760, 0.12)], 22), 0.6, 0.01),
    ),
    "petals": lambda: mix(
        (swell(noise(sweep(1400, 7800, 0.75)), 0.3), 1.0, 0),
        (swell(sine(sweep(660, 990, 0.6)), 0.3), 0.18, 0),
        (notes([(1568, 0.07), (1760, 0.07), (2093, 0.07), (2637, 0.2)], 12), 0.16, 0.08),
    ),
    # El Águila: aletea, sopla, pega con el viento y cae en picada con un grito.
    "flap": lambda: mix(
        (swell(noise(sweep(2600, 900, 0.13)), 0.3), 1.0, 0),
        (swell(noise(sweep(1800, 700, 0.12)), 0.3), 0.5, 0.09),
    ),
    "wind": lambda: mix(
        (swell(noise(sweep(900, 5200, 0.6)), 0.35), 1.0, 0),
        (swell(sine(sweep(330, 740, 0.55)), 0.4), 0.3, 0),
        (swell(sine(sweep(495, 1110, 0.5)), 0.5), 0.15, 0.05),
    ),
    "wind_hit": lambda: mix(
        (fade(noise(sweep(7000, 1500, 0.22)), 15), 0.9, 0),
        (fade(triangle(sweep(420, 90, 0.2, 3)), 14), 1.0, 0),
        (notes([(1396.9, 0.06), (1174.7, 0.06), (880, 0.16)], 14), 0.22, 0.03),
    ),
    "dive": lambda: mix(
        (swell(square(sweep(2300, 1350, 0.26, 2), 0.3), 0.15), 0.35, 0),
        (swell(noise(sweep(9000, 1800, 0.3)), 0.5), 1.0, 0),
    ),
    # La Tortuga: suelta el agua, pega con ella, cae al mar y llama a la tormenta.
    "water_throw": lambda: mix(
        (swell(noise(sweep(700, 3800, 0.34)), 0.35), 0.8, 0),
        *[
            (fade(sine(sweep(f, f * 2.3, 0.08)), 24), 0.6, at)
            for f, at in [(320, 0.02), (430, 0.09), (560, 0.15), (720, 0.2)]
        ],
    ),
    "water_hit": lambda: mix(
        (fade(noise(sweep(5200, 900, 0.26)), 14), 1.0, 0),
        (fade(triangle(sweep(300, 70, 0.2, 3)), 14), 1.0, 0),
        *[(fade(sine(sweep(f, f * 1.8, 0.07)), 26), 0.35, at) for f, at in [(620, 0.08), (840, 0.14)]],
    ),
    "splash": lambda: mix(
        (fade(noise(sweep(3600, 700, 0.42)), 9), 1.0, 0),
        (swell(noise(sweep(1200, 4200, 0.3)), 0.2), 0.4, 0.08),
        *[
            (fade(sine(sweep(f, f * 2.0, 0.09)), 22), 0.4, at)
            for f, at in [(240, 0.06), (380, 0.16), (300, 0.25)]
        ],
    ),
    "acid_rain": lambda: mix(
        (swell(noise(sweep(7500, 5200, 0.5)), 0.25), 0.7, 0),
        *[
            (fade(square(sweep(f, f * 0.5, 0.05), 0.3), 40), 0.3, at)
            for f, at in [(1500, 0.05), (1150, 0.12), (1750, 0.18), (1300, 0.26), (1600, 0.33)]
        ],
    ),
    "storm": lambda: mix(
        (fade(noise(sweep(9000, 260, 1.1, 3)), 3.4), 1.0, 0),
        (fade(triangle(sweep(120, 34, 1.1, 2)), 2.8), 1.0, 0.03),
        (fade(noise(sweep(2600, 300, 0.7, 2)), 5), 0.6, 0.22),
    ),
    "guard_break": lambda: mix(
        (fade(square(sweep(1100, 90, 0.45, 2), 0.25), 6), 0.6, 0),
        (fade(noise(sweep(11000, 1200, 0.5, 2)), 8), 0.9, 0),
        (fade(triangle(sweep(240, 50, 0.3, 3)), 9), 0.9, 0),
    ),
    "knockout": lambda: mix(
        (fade(noise(sweep(9000, 500, 1.0, 2)), 5), 0.9, 0),
        (fade(triangle(sweep(220, 34, 1.0, 4)), 3.2), 1.0, 0),
        (fade(square(sweep(700, 45, 0.6, 2), 0.5), 7), 0.35, 0),
    ),
    "final_knockout": lambda: mix(
        (fade(noise(sweep(12000, 300, 1.8, 3)), 3), 1.0, 0),
        (fade(triangle(sweep(260, 28, 1.8, 5)), 1.8), 1.0, 0),
        (fade(square(sweep(900, 40, 1.0, 2), 0.5), 5), 0.4, 0),
        (fade(triangle(sweep(130, 30, 0.9, 3)), 4), 0.8, 0.22),
        (fade(noise(sweep(5000, 400, 0.8, 2)), 6), 0.6, 0.22),
    ),
    "lava_warning": lambda: swell(
        mix((noise(sweep(260, 700, 0.5)), 0.7, 0), (triangle(sweep(55, 80, 0.5)), 0.6, 0)), 0.7
    ),
    "lava_fall": lambda: mix(
        (swell(noise(sweep(2600, 900, 1.1)), 0.12), 0.8, 0),
        (swell(noise(sweep(420, 220, 1.1)), 0.2), 0.8, 0),
        *[
            (swell(triangle(sweep(f, f * 2.2, 0.06)), 0.5), 0.35, at)
            for f, at in [(150, 0.2), (210, 0.38), (130, 0.52), (240, 0.7), (170, 0.84)]
        ],
    ),
    "burn": lambda: mix(
        (fade(noise(sweep(14000, 7000, 0.4)), 9), 0.8, 0),
        (fade(square(sweep(420, 110, 0.2, 2), 0.25), 16), 0.6, 0),
    ),
    "hay_take": lambda: rustle(3, 0.12, 6500),
    "hay_break": lambda: mix(
        (rustle(6, 0.24, 5200), 0.9, 0),
        (fade(triangle(sweep(200, 70, 0.14, 2)), 18), 0.8, 0),
    ),
    "bamboo": lambda: fade(
        triangle(
            sweep(170, 620, 0.34, 0.7) * (1 + 0.09 * np.sin(np.arange(int(RATE * 0.34)) / 260))
        ),
        6,
    ),
    "fire": lambda: mix(
        (swell(noise(sweep(900, 6500, 0.45)), 0.35), 0.9, 0),
        (swell(triangle(sweep(110, 480, 0.4)), 0.3), 0.6, 0),
    ),
    "drum": lambda: mix(
        (fade(triangle(sweep(170, 58, 0.8, 6)), 5), 1.0, 0),
        (fade(sine(sweep(240, 116, 0.3, 4)), 14), 0.5, 0),
        (fade(noise(sweep(4000, 1200, 0.05)), 70), 0.6, 0),
    ),
    "bell": bell,
    # 16 pulsos a 100 BPM, el primero a los 0.6 s. Si se cambia, también CalibrationTest.
    "calibration": lambda: mix(
        *[
            (fade(square(sweep(f, f, 0.08), 0.25), 40), 1.0, 0.6 * (i + 1))
            for i, f in enumerate([1318.5, 988, 988, 988] * 4)
        ],
        (np.zeros(int(RATE * 0.6)), 0, 9.9),
    ),
    # El logo: la flama crece, el nombre cae a los 0.857 s (Intro.NAME_BEAT) y queda ardiendo.
    "intro": lambda: mix(
        (swell(noise(sweep(500, 6800, 0.85, 0.7)), 0.65), 1.0, 0),
        (swell(triangle(sweep(60, 240, 0.8, 0.7)), 0.7), 0.5, 0),
        (fade(triangle(sweep(190, 38, 0.9, 4)), 4.5), 1.1, 0.857),
        (fade(noise(sweep(7000, 900, 0.5, 2)), 9), 0.8, 0.857),
        (swell(noise(sweep(2600, 1100, 2.3)), 0.12), 0.2, 0.9),
        *[
            (fade(noise(sweep(5200, 1800, 0.05)), 70), random.uniform(0.15, 0.4), at)
            for at in np.sort(random.uniform(1.1, 2.7, 14))
        ],
    ),
    "ui_move": lambda: fade(square(sweep(988, 988, 0.04), 0.25), 45),
    "ui_choose": lambda: notes([(659.3, 0.05), (988, 0.12)], 16),
    "ui_back": lambda: notes([(659.3, 0.05), (440, 0.11)], 18),
    "ui_locked": lambda: notes([(130, 0.07), (110, 0.12)], 10, 0.5),
    "ui_fighter": lambda: mix(
        (notes([(329.6, 0.05), (493.9, 0.05), (659.3, 0.05), (988, 0.22)], 9), 0.6, 0),
        (swell(noise(sweep(2500, 11000, 0.14)), 0.3), 0.7, 0),
        (fade(triangle(sweep(260, 60, 0.2, 3)), 13), 1.0, 0.1),
    ),
    "ui_stage": lambda: mix(
        (notes([(329.6, 0.07), (493.9, 0.07), (659.3, 0.07), (988, 0.07), (1318.5, 0.4)], 6), 0.7, 0),
        (swell(noise(sweep(700, 7000, 0.6)), 0.5), 0.5, 0),
    ),
    "ui_versus": lambda: mix(
        (fade(noise(sweep(12000, 900, 0.8, 2)), 6), 0.9, 0),
        (fade(triangle(sweep(240, 40, 0.8, 4)), 4), 1.0, 0),
        (fade(square(sweep(1244, 1230, 0.5), 0.25), 9), 0.25, 0),
        (fade(square(sweep(1661, 1640, 0.5), 0.25), 11), 0.2, 0),
    ),
    "ui_wipe": lambda: mix(
        *[(swell(noise(sweep(3000, 13000, 0.13)), 0.25), 1.0, at) for at in (0.0, 0.07, 0.14)]
    ),
    "ui_pause": lambda: notes([(988, 0.06), (659.3, 0.06), (329.6, 0.2)], 11),
    "cane_cut": lambda: mix(
        (fade(noise(sweep(11000, 2500, 0.09)), 55), 0.9, 0),
        (fade(triangle(sweep(980, 610, 0.12, 2)), 26), 1.0, 0),
        (fade(square(sweep(1960, 1220, 0.05), 0.25), 60), 0.4, 0),
        (fade(triangle(sweep(210, 80, 0.1, 3)), 26), 0.8, 0),
        (fade(noise(sweep(7000, 3000, 0.05)), 70), 0.45, 0.06),
    ),
    "cane_bonk": lambda: mix(
        (fade(triangle(sweep(520, 330, 0.16, 2)), 16), 1.0, 0),
        (fade(triangle(sweep(780, 495, 0.1, 2)), 26), 0.5, 0),
        *[(fade(triangle(sweep(260, 200, 0.05)), 30), 0.35 / i, 0.07 * i) for i in (1, 2, 3)],
    ),
    "cane_fall": lambda: mix(
        *[
            (fade(triangle(sweep(f, f * 0.55, 0.16, 2)), 18), 0.8, at)
            for f, at in zip(random.uniform(420, 980, 16), np.linspace(0, 0.9, 16) ** 1.3)
        ],
        (rustle(12, 1.0, 7000), 0.5, 0),
        (fade(triangle(sweep(140, 42, 0.8, 3)), 5), 1.0, 0.1),
    ),
    "knock": lambda: mix(
        (fade(triangle(sweep(300, 170, 0.12, 2)), 30), 1.0, 0),
        (fade(noise(sweep(3000, 1200, 0.03)), 90), 0.4, 0),
    ),
    "door_slide": lambda: mix(
        (swell(noise(sweep(1500, 2600, 0.5)), 0.6), 0.6, 0),
        (fade(triangle(sweep(190, 90, 0.12, 2)), 26), 1.0, 0.47),
    ),
    "talk": lambda: fade(triangle(sweep(560, 500, 0.045)), 40),
    "chew": lambda: mix(
        (fade(noise(sweep(5200, 2100, 0.06)), 45), 1.0, 0),
        (fade(noise(sweep(4300, 1700, 0.05)), 50), 0.7, 0.07),
    ),
    "bite": lambda: mix(
        (fade(noise(sweep(6200, 1500, 0.09)), 32), 1.0, 0),
        (fade(triangle(sweep(520, 150, 0.07, 2)), 38), 0.8, 0),
        (fade(noise(sweep(4600, 1800, 0.05)), 50), 0.6, 0.05),
    ),
    "gulp": lambda: mix(
        (swell(sine(sweep(330, 120, 0.13)), 0.4), 1.0, 0),
        (swell(sine(sweep(150, 420, 0.09)), 0.4), 0.7, 0.13),
    ),
    "far_light": lambda: swell(sine(sweep(1174.7, 1174.7, 0.9)) * 0.7 + sine(sweep(1760, 1760, 0.9)) * 0.3, 0.15),
    "chest_open": lambda: mix(
        (swell(noise(sweep(900, 2400, 0.28)), 0.7), 0.35, 0),
        (swell(triangle(sweep(150, 260, 0.3)), 0.6), 0.5, 0),
        (fade(triangle(sweep(240, 90, 0.14, 2)), 24), 1.0, 0.28),
        (fade(noise(sweep(5000, 1800, 0.05)), 60), 0.5, 0.28),
    ),
    "treasure": lambda: mix(
        (notes([(523.3, 0.08), (659.3, 0.08), (784, 0.08), (1046.5, 0.16), (880, 0.08), (1318.5, 0.5)], 5), 0.8, 0),
        (notes([(261.6, 0.24), (349.2, 0.24), (392, 0.5)], 4, 0.5), 0.35, 0),
        (swell(noise(sweep(6000, 13000, 0.7)), 0.5), 0.16, 0.2),
    ),
    "coin": lambda: notes([(1318.5, 0.045), (1760, 0.16)], 18),
    "map_open": lambda: mix(
        (swell(noise(sweep(2400, 7000, 0.16)), 0.4), 0.8, 0),
        (fade(triangle(sweep(420, 640, 0.1)), 24), 0.6, 0.08),
    ),
    "river": lambda: mix(
        *[(swell(noise(sweep(700 + 260 * (i % 3), 420, 2.4)), 0.45), 0.7 + 0.2 * (i % 2), 1.1 * i) for i in range(6)],
        *[(swell(sine(sweep(260 + 50 * i, 420 + 60 * i, 0.09)), 0.4), 0.1, 0.9 + 1.7 * i) for i in range(4)],
    ),
    "paddle": lambda: mix(
        (swell(noise(sweep(1500, 600, 0.45)), 0.3), 1.0, 0),
        (swell(sine(sweep(240, 420, 0.1)), 0.4), 0.35, 0.22),
        (swell(sine(sweep(330, 540, 0.08)), 0.4), 0.25, 0.34),
    ),
    "ui_count": lambda: fade(square(sweep(659.3, 659.3, 0.14), 0.25), 16),
}


def finish(sound):
    """Le da el carácter retro y lo deja sin chasquidos al empezar ni al terminar."""
    sound = np.repeat(sound[::HOLD], HOLD)
    sound = sound / np.abs(sound).max()
    sound = np.round(sound * LEVELS) / LEVELS
    edge = min(64, len(sound))
    sound[:edge] *= np.linspace(0.0, 1.0, edge)
    tail = min(1200, len(sound))
    sound[-tail:] *= np.linspace(1.0, 0.0, tail)
    return sound * PEAK


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[1:] or SOUNDS:
        samples = (finish(SOUNDS[name]()) * 32767).astype("<i2")
        with wave.open(str(OUTPUT / f"{name}.wav"), "wb") as file:
            file.setnchannels(1)
            file.setsampwidth(2)
            file.setframerate(RATE)
            file.writeframes(samples.tobytes())
        print(name, f"{len(samples) / RATE:.2f} s")


if __name__ == "__main__":
    main()
