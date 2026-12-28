"""Dibuja un tamano de la fuente de comic y escribe sus medidas para Godot.
Uso: python3 -I font.py nombre alto grosor contorno sombra borde"""
import math, os, re, subprocess, sys, tempfile
name, size, weight, outline, shadow, rim = sys.argv[1], *map(float, sys.argv[2:])
here = os.getcwd(); COLS, COUNT = 12, 52
pad = math.ceil(outline + rim + 1); thick = weight * size
left = math.ceil(pad + thick + .06 * size + .04 * size)
top = math.ceil(pad + thick + .4 * size)
cw = math.ceil(left + (.9 + .16 * 1.45) * size + thick + shadow + pad)
ch = math.ceil(top + 1.22 * size + thick + shadow + pad)
rows = math.ceil(COUNT / COLS)
with tempfile.TemporaryDirectory() as t:
    subprocess.run([sys.executable, '-I', 'template_frames.py', t + '/a.ase', str(cw * COLS), str(ch * rows), '5',
                    'borde:0:1 contorno:1:1 lado:2:1 claro:3:1 fuego:4:1', 'letras'], check=True)
    js = open('lib.js').read() + open('glyphs.js').read()
    js += 'var TYPE=%s,COLS=%d,CW=%d,CH=%d,LEFT=%d,TOP=%d,OUT="%s/../font_%s.ase";' % (
        [size, weight, outline, shadow, rim], COLS, cw, ch, left, top, here, name)
    open(t + '/a.js', 'w').write(js + open('font.js').read())
    log = subprocess.run(['libresprite', '-b', t + '/a.ase', '--script', t + '/a.js'], capture_output=True, text=True)
    advances = re.search(r'ADV ([\d,]+)', log.stdout + log.stderr).group(1)
    assert len(advances.split(',')) == COUNT, len(advances.split(','))
    chars = re.search(r"CHARS='(.*)';", js + open('font.js').read()).group(1).replace("\\'", "'")
    subprocess.run(['libresprite', '-b', '../font_%s.ase' % name, '--sheet', '../../../assets/comic/font_%s.png' % name,
                    '--sheet-width', str(cw * COLS), '--data', t + '/d.json'], check=True, capture_output=True)
open('../../../data/comic/font_%s.tres' % name, 'w').write('''[gd_resource type="Resource" script_class="ComicFont" format=3]

[ext_resource type="Script" path="res://src/comic/comic_font.gd" id="1_font"]
[ext_resource type="Texture2D" path="res://assets/comic/font_%s.png" id="2_texture"]

[resource]
script = ExtResource("1_font")
texture = ExtResource("2_texture")
characters = "%s"
advances = PackedInt32Array(%s)
cell = Vector2i(%d, %d)
columns = %d
origin = Vector2i(%d, %d)
height = %d
space = %d
''' % (name, chars, advances.replace(',', ', '), cw, ch, COLS, left - round(thick), top, size, round(.42 * size)))
print(name, cw, ch, rows)
