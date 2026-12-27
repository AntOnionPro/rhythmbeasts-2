"""Agrega a la fuente del menu los signos que faltan, con la misma inclinacion, degradado,
sombra y contorno que las letras. Las minusculas usan el dibujo de las mayusculas.
Uso: python3 -I font.py entrada.png salida.png entrada.fnt salida.fnt"""
import re, subprocess, sys

CW, CH, COLS, WIDTH = 26, 28, 12, 312
TOP, BOTTOM = 8, 21
TONES = ['ff', 'ec', 'd4', 'd4', 'd4', 'b8', 'b8', 'b8', '9a', '9a', '9a', '7e', '7e', '7e']


def rows(first, *lines):
    """Filas desde la altura first; cada caracter # es un pixel del cuerpo."""
    return {(x, first + y) for y, line in enumerate(lines) for x, c in enumerate(line) if c == '#'}


def slanted(cells):
    return {(4 + x + (BOTTOM - y) // 4, y) for x, y in cells}


def paint(body):
    shadow = {(x + dx, y + dy) for x, y in body for dx, dy in ((1, 1), (1, 2))} - body
    solid = body | shadow
    edge = {(x + i, y + j) for x, y in solid for i in range(-2, 3) for j in range(-2, 3)
            if abs(i * j) != 4} - solid
    out = {p: (0, 0, 0, 255) for p in edge}
    out.update({p: (0x3A,) * 3 + (255,) for p in shadow})
    for x, y in body:
        tone = 'ff' if (x, y - 1) not in body else '7e' if (x, y + 1) not in body else \
            TONES[min(max(y - TOP, 0), 13)]
        out[x, y] = (int(tone, 16),) * 3 + (255,)
    return out


DOT = ['####'] * 3
SLASH = ['....####'] * 2 + ['...####.'] * 3 + ['..####..'] * 4 + ['.####...'] * 3 + ['####....'] * 2
OPEN = ['..####', '..####', '.####.'] + ['####..'] * 8 + ['.####.', '..####', '..####']
NEW = {
    ',': (rows(19, *DOT, '..##', '.##.'), 6),
    ':': (rows(11, *DOT) | rows(19, *DOT), 6),
    '+': (rows(10, *['...####...'] * 3, *['##########'] * 3, *['...####...'] * 3), 13),
    '/': (rows(8, *SLASH), 10),
    '(': (rows(8, *OPEN), 8),
    ')': (rows(8, *[line[::-1] for line in OPEN]), 8),
    '%': (rows(8, *['####.......'] * 4) | rows(18, *['.......####'] * 4)
          | rows(8, *['........###', '........###', '.......###.', '......###..', '......###..',
                      '.....###...', '.....###...', '....###....', '....###....', '...###.....',
                      '..###......', '..###......', '.###.......', '.###.......']), 14),
}


# Signos de apertura: son los de cierre girados.
TURNED = {'¡': ('!', 4), '¿': ('?', 12)}


def read_body(raw, text, char):
    """Cuerpo, sin inclinar, de un signo que ya existe."""
    cx, cy = map(int, re.search(r'^char id=%d x=(\d+) y=(\d+)' % ord(char), text, re.M).groups())
    cells = set()
    for y in range(CH):
        for x in range(CW):
            i = ((cy + y) * WIDTH + cx + x) * 4
            if raw[i + 3] and raw[i] > 0x3A:
                cells.add((x - 4 - (BOTTOM - y) // 4, y))
    return cells


def main():
    png, out_png, fnt, out_fnt = sys.argv[1:]
    raw = subprocess.run(['magick', png, '-depth', '8', 'rgba:-'], capture_output=True, check=True).stdout
    raw = bytearray(raw)
    text = open(fnt).read()
    count = len(re.findall(r'^char id=(?!32 )', text, re.M))
    # La H se dibuja igual que la que ya existe: comprueba que las reglas son las mismas.
    letter = paint(slanted(rows(8, *['####....####'] * 5, *['############'] * 3, *['####....####'] * 6)))
    for y in range(CH):
        for x in range(CW):
            i = (y * WIDTH + 7 * CW + x) * 4
            assert tuple(raw[i:i + 4])[3] == letter.get((x, y), (0, 0, 0, 0))[3], (x, y)
            assert not raw[i + 3] or raw[i] == letter[x, y][0], (x, y)
    new = dict(NEW)
    for char, (source, width) in TURNED.items():
        advance = int(re.search(r'^char id=%d .*xadvance=(\d+)' % ord(source), text, re.M).group(1))
        cells = {(width - 1 - x, TOP + BOTTOM - y) for x, y in read_body(raw, text, source)}
        new[char] = (cells, advance)
    height = -(-(count + len(new)) // COLS) * CH
    raw.extend(bytes(WIDTH * height * 4 - len(raw)))
    line = 'char id=%d x=%d y=%d width=26 height=28 xoffset=-4 yoffset=-6 xadvance=%d page=0 chnl=15\n'
    for char, (cells, advance) in new.items():
        cx, cy = count % COLS * CW, count // COLS * CH
        for (x, y), color in paint(slanted(cells)).items():
            i = ((cy + y) * WIDTH + cx + x) * 4
            raw[i:i + 4] = bytes(color)
        text += line % (ord(char), cx, cy, advance)
        count += 1
    for code, rest in re.findall(r'^char id=(\d+) (.*)$', text, re.M):
        lower = chr(int(code)).lower()
        if ord(lower) != int(code):
            text += 'char id=%d %s\n' % (ord(lower), rest)
    text = re.sub(r'scaleH=\d+', 'scaleH=%d' % height, text)
    text = re.sub(r'chars count=\d+', 'chars count=%d' % len(re.findall(r'^char ', text, re.M)), text)
    open(out_fnt, 'w').write(text)
    subprocess.run(['magick', '-size', '%dx%d' % (WIDTH, height), '-depth', '8', 'rgba:-', '-strip',
                    'PNG32:' + out_png], input=bytes(raw), check=True)


main()
