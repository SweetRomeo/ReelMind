"""Show equivalent fractions with the same shaded length on aligned strips."""

from functools import lru_cache

from PIL import Image, ImageDraw


PAPER = '#261E1B'
INK = '#FFF4E3'
SHADE = '#FFB769'
EMPTY = '#574137'
HEADINGS = {
    'tr': ('Şeridin yarısını boya', 'Her yarıyı ikiye böl', '1/2 = 2/4 = 3/6'),
    'en': ('Shade half the strip', 'Split each half in two', '1/2 = 2/4 = 3/6'),
}


@lru_cache(maxsize=1)
def backdrop():
    image = Image.new('RGB', (1080, 1920), PAPER)
    draw = ImageDraw.Draw(image)
    for x in range(0, image.width, 54):
        draw.line((x, 0, x, image.height), fill='#302623')
    for y in range(0, image.height, 54):
        draw.line((0, y, image.width, y), fill='#302623')
    return image


def render_fractions(t, lang, font, starts):
    scene = max(i for i, start in enumerate(starts) if t >= start)
    elapsed = t - starts[scene]
    image = backdrop().copy()
    draw = ImageDraw.Draw(image)
    draw.text((100, 331), HEADINGS[lang][scene], font=font(54, True),
              fill=INK, anchor='lt')

    left, right, height = 251, 865, 52
    for row in range(scene + 1):
        top = 445 + row * 96
        parts = 2 * (row + 1)
        draw.text((103, top + height / 2), f'{parts // 2}/{parts}',
                  font=font(46, True), fill=INK, anchor='lm')
        draw.rectangle((left, top, right, top + height), fill=EMPTY)
        filled = min(1, elapsed / 1.2) if scene == 0 else 1
        draw.rectangle((left, top, left + (right - left) / 2 * filled, top + height),
                       fill=SHADE)
        # New divisions grow into the strip while its shaded length stays fixed.
        for part in range(1, parts):
            x = left + (right - left) * part / parts
            cut = min(1, elapsed / 1.2) if row == scene and part != parts // 2 else 1
            draw.line((x, top, x, top + height * cut), fill=PAPER, width=5)
    return image
