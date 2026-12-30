"""Melodía provisional para caminar por Nohara: cuerdas pulsadas, lenta y en escala japonesa.

Uso: python music.py salida.wav   (se repite sin corte)
"""
import sys
import wave

import numpy as np

RATE = 44100
BEAT = 60 / 76
BARS = 16
random = np.random.default_rng(4)
LENGTH = int(RATE * BEAT * 4 * BARS)
out = np.zeros((LENGTH, 2))


def pluck(frequency, time, soft):
    size = int(RATE / frequency)
    line = random.uniform(-1, 1, size)
    for _ in range(soft):
        line = (line + np.roll(line, 1)) / 2
    count = int(RATE * time)
    sound = np.zeros(count)
    for i in range(0, count, size):
        part = line[: min(size, count - i)]
        sound[i : i + len(part)] = part
        line = 0.996 * (line * 0.62 + np.roll(line, 1) * 0.38)
    return sound * np.minimum(np.arange(count)[::-1] / 4000, 1)


def add(sound, beat, volume, pan):
    where = (int(beat * BEAT * RATE) + np.arange(len(sound))) % LENGTH
    for side, part in enumerate((1 - pan, pan)):
        np.add.at(out[:, side], where, sound * volume * part)


def tone(midi):
    return 440 * 2 ** ((midi - 69) / 12)


# Re, mi bemol, sol, la, si bemol
A = [(0, 74), (1.5, 75), (2, 74), (3, 70), (4, 69), (6, 67), (7, 69), (8, 70), (9.5, 69), (10, 67), (12, 62), (14, 67)]
B = [(0, 69), (1, 70), (2, 74), (3.5, 75), (4, 79), (6, 74), (8, 75), (9, 74), (10, 70), (11, 69), (12, 67), (14.5, 69)]
C = [(0, 79), (2, 81), (3, 79), (4, 75), (5.5, 74), (8, 70), (9, 74), (10, 69), (12, 67)]
for block, melody in enumerate((A, B, A, C)):
    for at, note in melody:
        beat = block * 16 + at + random.normal(0, 0.012)
        volume = random.uniform(0.38, 0.5)
        add(pluck(tone(note), 2.6, 2), beat, volume, 0.58)
        add(pluck(tone(note), 2.0, 5), beat + 0.75, volume * 0.22, 0.25)
for bar, root in enumerate([43, 43, 46, 38, 43, 46, 39, 43] * 2):
    for step, up in enumerate((0, 7, 12, 7)):
        add(pluck(tone(root + up), 3.0, 7), bar * 4 + step, 0.42 if step == 0 else 0.24, 0.42)
# Pájaros a lo lejos
for i in range(15):
    beat = random.uniform(0, BARS * 4)
    for k in range(random.integers(2, 5)):
        t = np.arange(int(RATE * 0.07)) / RATE
        chirp = np.sin(2 * np.pi * (3300 + 500 * (i % 3) + 9000 * t * (1 if k % 2 else -1)) * t)
        add(chirp * np.sin(np.pi * t / 0.07) ** 2, beat + k * 0.16, 0.035, 0.15 + 0.7 * (i % 2))
out *= 0.62 / np.abs(out).max()
with wave.open(sys.argv[1], "wb") as file:
    file.setnchannels(2)
    file.setsampwidth(2)
    file.setframerate(RATE)
    file.writeframes((out * 32767).astype("<i2").tobytes())
