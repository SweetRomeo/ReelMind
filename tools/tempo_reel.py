"""Draw and sound a metronome from the same beat intervals."""

import math
import struct

from PIL import Image, ImageDraw


TEMPOS = (60, 60, 120)
HEADINGS = {
    'tr': ('Vuruşu takip et', 'Saniyede bir vuruş', 'Saniyede iki vuruş'),
    'en': ('Tap with the beat', 'One beat per second', 'Two beats per second'),
}


def add_metronome(pcm, rate, starts, duration):
    # A brief wooden click leaves the narration audible even on each beat.
    click = []
    for frame in range(round(rate * 0.055)):
        t = frame / rate
        envelope = min(1, t / 0.002) * math.exp(-95 * t)
        click.append(round(5400 * envelope * math.sin(math.tau * 1050 * t)))
    for start, end, bpm in zip(starts, [*starts[1:], duration], TEMPOS, strict=True):
        step = round(rate * 60 / bpm)
        end_frame = round(end * rate)
        for beat in range(round(start * rate), end_frame, step):
            for i, sample in enumerate(click[:end_frame - beat]):
                offset = 2 * (beat + i)
                voice, = struct.unpack_from('<h', pcm, offset)
                struct.pack_into('<h', pcm, offset, max(-32768, min(32767, voice + sample)))


def render_tempo(t, lang, font, starts):
    scene = max(i for i, start in enumerate(starts) if t >= start)
    bpm = TEMPOS[scene]
    beat = (t - starts[scene]) * bpm / 60
    image = Image.new('RGB', (1080, 1920), '#221C30')
    draw = ImageDraw.Draw(image)
    draw.text((100, 331), HEADINGS[lang][scene], font=font(54, True),
              fill='#FFF2EA', anchor='lt')

    unit = 'vuruş/dk' if lang == 'tr' else 'BPM'
    draw.text((104, 469), str(bpm), font=font(104, True), fill='#FFC078', anchor='lt')
    draw.text((108, 588), unit, font=font(38), fill='#E8D7EC', anchor='lt')

    # The arm reaches alternate ends of its swing on consecutive clicks.
    x, y = 683, 693
    draw.polygon([(x - 44, 455), (x + 44, 455), (x + 104, y + 14), (x - 104, y + 14)],
                 fill='#4C3C58', outline='#BBA2C4', width=4)
    angle = 0.62 * math.cos(math.pi * beat)
    dx, dy = math.sin(angle), -math.cos(angle)
    draw.line((x, y, x + 222 * dx, y + 222 * dy), fill='#FFE7C4', width=9)
    weight_x, weight_y = x + 165 * dx, y + 165 * dy
    draw.ellipse((weight_x - 15, weight_y - 15, weight_x + 15, weight_y + 15),
                 fill='#FFC078')
    draw.ellipse((x - 11, y - 11, x + 11, y + 11), fill='#E8D7EC')

    for i in range(4):
        dot_x = 125 + 59 * i
        active = i == int(beat) % 4
        radius = 12 + 4 * (1 - beat % 1) if active else 9
        draw.ellipse((dot_x - radius, 692 - radius, dot_x + radius, 692 + radius),
                     fill='#FFC078' if active else '#755F83')
    return image
