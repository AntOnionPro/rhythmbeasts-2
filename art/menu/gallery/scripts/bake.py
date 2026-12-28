"""Une las capas que no se mueven y prepara los cuadros de las que sí. Uso: bake.py fondo capas destino"""
import os, sys
import numpy as np
from PIL import Image

NAME, SOURCE, TARGET = sys.argv[1:]
# Textura del juego: capas que la forman, de atrás hacia adelante.
MERGED = {
    'lava': dict(sky='cielo sol', high_clouds='nubes-altas', clouds='cumulos', land='horizonte acueducto volcan',
        sea='mar', front='rocas ladera santuario suelo musgo techo', embers='brasas', glow_volcano='brillo-volcan',
        glow_sea='brillo-mar', glow_cracks='brillo-grietas', glow_moss='brillo-musgo'),
    'cherry': dict(sky='cielo luna', clouds='nubes', mountains='bestia montes', far_mist='niebla-lejos',
        temple='templo risco', tree='puente flores arbol', near_mist='niebla-cerca', water='agua',
        front='suelo torii farol bambu', petals='petalos', glow_moon='brillo-luna', glow_water='brillo-agua',
        glow_claws='brillo-zarpazos', glow_lantern='brillo-farol', glow_eyes='brillo-ojos'),
    'farm_duel': dict(sky='cielo', clouds='nubes', storm='tormenta', field='campo granero cerca', wolf_0='lobo',
        pig='charcos cerdo puno', grass='hierba', glow_fire='brillo-luz', far_rain='lluvia-lejos', near_rain='lluvia-cerca',
        glow_lamp='brillo-farol', glow_eyes='brillo-ojos', **{f'fire_{i}': f'fuego{i}' for i in range(6)}),
    'sky': dict(sky='cielo', clouds='nubes', peaks='picos', cloud_sea='mar', eagle_0='aguila0', eagle_1='aguila1',
        garden='pradera columnas arco faroles pino columnas-cerca', mist='bruma', cauldron='caldero',
        pillars='columnas-frente', flowers='flores', petals='petalos', glow_fire='brillo-luz', stars='brillo-cielo',
        constellation_lines='constelacion-lineas', constellation='constelacion', glow_lamps='brillo-faroles',
        fireflies='luciernagas'),
    'farm': dict(sky='cielo nubes-lejos', birds='pajaros', clouds='nubes', field='campo',
        barn='camino granero cerca molino', yard='focos paja charco', pig_0='cerdo0', pig_1='cerdo1', wheat='espigas',
        seeds='semillas', stars='brillo-estrellas', bulbs='brillo-focos0 brillo-focos1', bulbs_0='brillo-focos0',
        bulbs_1='brillo-focos1', dance_0='baile0', dance_1='baile1', glow_eyes='brillo-ojos', fireflies='luciernagas',
        **{f'blades_{i}': f'aspas{i}' for i in range(4)}, **{f'party_{i}': f'fiesta{i}' for i in range(3)}),
}


def load(name):
    return np.array(Image.open(f'{SOURCE}/{name}.png').convert('RGBA'))


def save(name, image):
    Image.fromarray(image).save(f'{TARGET}/{name}.png', optimize=True)


def merge(names):
    image = Image.fromarray(load(names[0]))
    for name in names[1:]:
        image.alpha_composite(Image.fromarray(load(name)))
    return np.array(image)


def hide_behind(image, *names):
    """Quita lo que queda detrás de esas capas."""
    for name in names:
        image[load(name)[..., 3] > 0] = 0
    return image


os.makedirs(TARGET, exist_ok=True)
for name, layers in MERGED[NAME].items():
    save(name, merge(layers.split()))
if NAME == 'cherry':  # El agua baja dentro de la misma forma; va y vuelve para que no se note la unión.
    water = load('cascadas')
    for frame in range(12):
        image = water.copy()
        for y in range(240, 328):
            row = (y - 242 - frame * 8) % 96
            source = water[242 + min(row, 95 - row)]
            inside = (source[:, 3] > 0) & (water[y, :, 3] > 0)
            image[y, inside] = source[inside]
        save(f'falls_{frame}', image)
if NAME == 'farm_duel':
    wolf = load('lobo')  # Respira: el torso y la cabeza suben un pixel.
    wolf[125:228] = np.roll(wolf, -1, 0)[125:228]
    save('wolf_1', wolf)
    save('lightning', hide_behind(load('brillo-rayo'), 'campo', 'granero', 'lobo', 'cerdo'))
    turn = np.add.outer(np.arange(360) // 9 * 7, np.arange(640) // 13 * 5) % 4
    for frame in range(4):  # Las gotas caen por turnos.
        drops = load('salpicaduras')
        drops[turn != frame] = 0
        save(f'splashes_{frame}', drops)
if NAME == 'sky':
    for frame in range(6):
        save(f'fire_{frame}', hide_behind(load(f'fuego{frame}'), 'caldero'))
if NAME == 'farm':  # Las notas suben y se apagan arriba.
    notes = load('notas')
    for frame in range(8):
        image = np.roll(notes, -frame * 6, 0)
        fade = np.clip((np.arange(360)[:, None] - 62) / 26, 0, 1) * min(1, (8 - frame) / 3)
        image[..., 3] = (image[..., 3] * fade).astype(np.uint8)
        save(f'notes_{frame}', image)
