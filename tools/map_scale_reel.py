"""Measure a straight-line distance using three copies of one map scale section."""

from functools import lru_cache

from PIL import Image, ImageDraw


LAKE_X, LINE_Y, SECTION = 250, 590, 180
VILLAGE_X = LAKE_X + 3 * SECTION
INK = '#213D38'
MEASURE = '#953C29'
HEADINGS = {
    'tr': ('Ölçeği oku', 'Üç bölümü uç uca koy', 'Kuş uçuşu mesafe'),
    'en': ('Read the scale', 'Count three sections', 'Straight-line distance'),
}


@lru_cache(maxsize=1)
def map_background():
    image = Image.new('RGB', (1080, 1920), '#182F2C')
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((84, 411, 945, 829), radius=27, fill='#F0EBD8')
    # An inlet marks the lake. The village and its fields sit to the east.
    draw.polygon([(103, 492), (155, 458), (235, 467), (212, 504), (252, 530),
                  (278, 585), (254, 627), (197, 633), (162, 669), (108, 640)],
                 fill='#9ACDD3')
    draw.polygon([(433, 437), (570, 437), (546, 493), (466, 524), (409, 485)],
                 fill='#C6D6B0')
    draw.polygon([(628, 607), (678, 635), (652, 695), (587, 683)], fill='#D5D8AC')
    draw.polygon([(687, 641), (733, 666), (709, 706), (663, 697)], fill='#C6D6B0')
    for x, y in [(766, 549), (809, 571), (782, 611), (836, 606)]:
        draw.rectangle((x - 9, y, x + 9, y + 11), fill='#CD9671')
        draw.polygon([(x - 13, y), (x, y - 12), (x + 13, y)], fill='#A76B4E')
    return image


def render_scale(t, lang, font, starts):
    scene = max(i for i, start in enumerate(starts) if t >= start)
    elapsed = t - starts[scene]
    image = map_background().copy()
    draw = ImageDraw.Draw(image)
    draw.text((100, 328), HEADINGS[lang][scene], font=font(53, True),
              fill='#FCF3DA', anchor='lt')
    for x, label in [(LAKE_X, 'Göl' if lang == 'tr' else 'Lake'),
                     (VILLAGE_X, 'Köy' if lang == 'tr' else 'Village')]:
        draw.text((x, 473), label, font=font(39, True), fill=INK, anchor='mt')

    # The reference bar and each interval on the measuring line have identical widths.
    bar_y = 744
    draw.line((LAKE_X, bar_y, LAKE_X + SECTION, bar_y), fill=INK, width=10)
    for x, label in [(LAKE_X, '0'), (LAKE_X + SECTION, '2 km')]:
        draw.line((x, bar_y - 12, x, bar_y + 12), fill=INK, width=5)
        draw.text((x, bar_y + 20), label, font=font(32, True), fill=INK, anchor='mt')

    if scene >= 1:
        draw.line((LAKE_X, LINE_Y, VILLAGE_X, LINE_Y), fill='#A9AA92', width=4)
        progress = 3 if scene == 2 else min(3, elapsed / 2)
        for i in range(3):
            fraction = min(1, max(0, progress - i))
            if fraction == 0:
                break
            x = LAKE_X + i * SECTION
            draw.line((x, LINE_Y, x + SECTION * fraction, LINE_Y), fill=MEASURE, width=9)
            if fraction == 1:
                draw.line((x + SECTION, LINE_Y - 13, x + SECTION, LINE_Y + 13),
                          fill=MEASURE, width=5)
                draw.text((x + SECTION / 2, LINE_Y + 20), '2 km',
                          font=font(34, True), fill=MEASURE, anchor='mt')
    for x in (LAKE_X, VILLAGE_X):
        draw.ellipse((x - 11, LINE_Y - 11, x + 11, LINE_Y + 11), fill=INK, outline='#FFFFFF', width=3)
    if scene == 2:
        draw.text((885, bar_y), '3 × 2 = 6 km', font=font(48, True), fill=MEASURE, anchor='rm')
    return image
