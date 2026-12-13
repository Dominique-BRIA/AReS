"""Dessine l'icône de lancement d'AReS (trois nœuds reliés) dans les dossiers mipmap Android."""
import math, os, sys
from PIL import Image, ImageDraw
racine = os.path.join(os.path.dirname(__file__), '..', 'android', 'app', 'src', 'main', 'res')
N = 1024
FOND, BLANC, CLAIR = (11, 95, 92), (255, 255, 255), (158, 207, 202)
def dessiner(rond):
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    if rond: d.ellipse((0, 0, N - 1, N - 1), fill=FOND)
    else: d.rounded_rectangle((0, 0, N - 1, N - 1), radius=220, fill=FOND)
    c = N / 2; r = 250
    pts = [(c + r * math.cos(math.radians(a)), c + 30 + r * math.sin(math.radians(a))) for a in (-90, 30, 150)]
    for i in range(3):
        d.line([pts[i], pts[(i + 1) % 3]], fill=CLAIR, width=34)
    for x, y in pts:
        d.ellipse((x - 92, y - 92, x + 92, y + 92), fill=BLANC)
    d.ellipse((c - 46, c + 30 - 46, c + 46, c + 30 + 46), fill=CLAIR)
    return im
for dossier, t in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
    for nom, rond in (('ic_launcher', False), ('ic_launcher_round', True)):
        dessiner(rond).resize((t, t), Image.LANCZOS).save(os.path.join(racine, f'mipmap-{dossier}', nom + '.png'))
dessiner(False).resize((512, 512), Image.LANCZOS).save(os.path.join(os.path.dirname(__file__), 'icone-512.png'))
print('icônes écrites')
