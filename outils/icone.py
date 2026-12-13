"""Construit l'icône de lancement d'AReS à partir de l'emblème du logo (outils/embleme.png)."""
import os
from PIL import Image, ImageDraw
ici = os.path.dirname(os.path.abspath(__file__))
racine = os.path.join(ici, '..', 'android', 'app', 'src', 'main', 'res')
N = 1024
embleme = Image.open(os.path.join(ici, 'embleme.png')).convert('RGBA')
def dessiner(rond):
    im = Image.new('RGBA', (N, N), (0, 0, 0, 0))
    masque = Image.new('L', (N, N), 0); d = ImageDraw.Draw(masque)
    if rond: d.ellipse((0, 0, N - 1, N - 1), fill=255)
    else: d.rounded_rectangle((0, 0, N - 1, N - 1), radius=220, fill=255)
    im.paste((255, 255, 255, 255), (0, 0), masque)
    t = int(N * (0.68 if rond else 0.78))
    e = embleme.resize((t, t), Image.LANCZOS)
    im.alpha_composite(e, ((N - t) // 2, (N - t) // 2))
    im.putalpha(masque)
    return im
for dossier, t in (('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)):
    for nom, rond in (('ic_launcher', False), ('ic_launcher_round', True)):
        dessiner(rond).resize((t, t), Image.LANCZOS).save(os.path.join(racine, f'mipmap-{dossier}', nom + '.png'))
dessiner(False).resize((512, 512), Image.LANCZOS).save(os.path.join(ici, 'icone-512.png'))
print('icones ecrites')
