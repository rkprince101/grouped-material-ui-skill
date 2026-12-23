#!/usr/bin/env python3
"""The palette for one hue, checked and ready to paste.

  python palette.py 215                 a report: every role, every contrast pair
  python palette.py 215 --as css        custom properties, light and dark
  python palette.py 215 --as kotlin     two Compose ColorSchemes
  python palette.py 215 --as json
  python palette.py --all               checks every hue on the wheel
  python palette.py "#1F6FEB"           a brand colour: its hue is used

The same formula as assets/flutter/ui/palette.dart and assets/web/ui.css. If you
change one, change all three.
"""
import argparse, colorsys, json, sys


def rgb(h, s, l):
    r, g, b = colorsys.hls_to_rgb((h % 360) / 360, l / 100, s / 100)
    return tuple(round(v * 255) for v in (r, g, b))


def lum(c):
    f = [(v / 255 / 12.92 if v / 255 <= .03928 else ((v / 255 + .055) / 1.055) ** 2.4) for v in c]
    return .2126 * f[0] + .7152 * f[1] + .0722 * f[2]


def contrast(a, b):
    x, y = sorted((lum(a), lum(b)), reverse=True)
    return (x + .05) / (y + .05)


def green(h):
    return 130 <= h <= 175


def readable(h, s):
    """Lightness, 40 or darker, where white reads on it and it reads on the page."""
    page = rgb(h, 30, 96)
    for l in range(40, 18, -1):
        c = rgb(h, s, l)
        if contrast((255, 255, 255), c) >= 4.5 and contrast(c, page) >= 4.5:
            return l
    return 18


def container(h):
    """The chosen fill, light. A green's is deeper, or it vanishes into the page."""
    return (38, 86) if green(h) else (88, 91)


def distance(a, b):
    """How different two colours look, roughly (redmean)."""
    m = (a[0] + b[0]) / 2
    r, g, u = (a[i] - b[i] for i in range(3))
    return ((2 + m / 256) * r * r + 4 * g * g + (2 + (255 - m) / 256) * u * u) ** .5


def scheme(h, dark):
    if dark:
        ps, pl, cs, cl = (45, 70, 28, 50) if green(h) else (86, 82, 40, 90)
        return {
            'primary': (ps, pl), 'onPrimary': (60, 13),
            'primaryContainer': (cs, 27), 'onPrimaryContainer': (cl, 92),
            'secondaryContainer': (14, 25), 'onSecondaryContainer': (40, 90),
            'surface': (14, 7), 'onSurface': (10, 93), 'onSurfaceVariant': (8, 68),
            'card': (14, 5), 'containerLow': (12, 12), 'container': (14, 15),
            'containerHigh': (12, 18), 'containerHighest': (12, 22),
            'outline': (8, 45), 'outlineVariant': (8, 28),
            'inverseSurface': (10, 90), 'onInverseSurface': (14, 14),
        }
    ps = 40 if green(h) else 55
    pl = 30 if green(h) else readable(h, ps)
    return {
        'primary': (ps, pl), 'onPrimary': (0, 100),
        'primaryContainer': container(h), 'onPrimaryContainer': (62, 17),
        'secondaryContainer': (34, 87), 'onSecondaryContainer': (30, 17),
        'surface': (30, 96), 'onSurface': (15, 11), 'onSurfaceVariant': (8, 36),
        'card': (40, 99), 'containerLow': (40, 99), 'container': (32, 93),
        'containerHigh': (28, 91), 'containerHighest': (24, 88),
        'outline': (8, 60), 'outlineVariant': (14, 84),
        'inverseSurface': (12, 20), 'onInverseSurface': (20, 95),
    }


ITEM = {
    False: {'solid': (48, 40), 'on': (0, 100), 'mid': (48, 82), 'soft': (55, 92), 'ink': (50, 24)},
    True: {'solid': (50, 66), 'on': (40, 12), 'mid': (30, 30), 'soft': (22, 19), 'ink': (60, 84)},
}

# text on ground, least contrast
PAIRS = [
    ('onPrimary', 'primary', 4.5), ('onPrimaryContainer', 'primaryContainer', 4.5),
    ('onSecondaryContainer', 'secondaryContainer', 4.5), ('onInverseSurface', 'inverseSurface', 4.5),
    *[('onSurface', g, 7) for g in ('surface', 'card', 'container', 'containerHigh')],
    *[('onSurfaceVariant', g, 4.5) for g in ('surface', 'card', 'container', 'containerHigh')],
    ('primary', 'surface', 4.5), ('primary', 'card', 4.5),
]


def check(h, dark):
    s = {k: rgb(h, *v) for k, v in scheme(h, dark).items()}
    out = [(a, b, contrast(s[a], s[b]), least) for a, b, least in PAIRS]
    chosen = distance(s['primaryContainer'], s['containerHigh'])
    out.append(('chosen piece', 'its neighbour', chosen, 30))
    return s, out


def check_item(h, dark):
    s = {k: rgb(h, *v) for k, v in ITEM[dark].items()}
    return [(a, b, contrast(s[a], s[b]), least) for a, b, least in
            (('ink', 'mid', 4.5), ('ink', 'soft', 4.5), ('on', 'solid', 3))]


def hexs(c):
    return '#%02X%02X%02X' % c


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('hue', nargs='?')
    p.add_argument('--as', dest='form', choices=['report', 'css', 'kotlin', 'json'], default='report')
    p.add_argument('--all', action='store_true')
    a = p.parse_args()

    if a.all:
        bad = 0
        for h in range(0, 360, 5):
            for dark in (False, True):
                for x, y, got, least in check(h, dark)[1] + [(f'item {i[0]}', *i[1:]) for i in check_item(h, dark)]:
                    if got < least:
                        bad += 1
                        print(f'hue {h:3} {"dark " if dark else "light"} {x} on {y}: {got:.2f}, needs {least}')
        print('every hue passes' if not bad else f'{bad} short')
        return 1 if bad else 0

    if not a.hue:
        p.error('give a hue (0 to 359), a #colour, or --all')
    if a.hue.startswith('#'):
        r, g, b = (int(a.hue[i:i + 2], 16) / 255 for i in (1, 3, 5))
        h = round(colorsys.rgb_to_hls(r, g, b)[0] * 360)
    else:
        h = float(a.hue) % 360

    if a.form == 'json':
        print(json.dumps({'hue': h, **{n: {k: hexs(rgb(h, *v)) for k, v in scheme(h, d).items()}
                                       for n, d in (('light', False), ('dark', True))}}, indent=2))
    elif a.form == 'css':
        def kebab(k): return ''.join('-' + c.lower() if c.isupper() else c for c in k)
        for sel, d in ((':root', False), (':root[data-theme="dark"]', True)):
            print(sel + ' {')
            roles = scheme(h, d)
            if d:  # as in ui.css: on a page as large as a site, dark cards lift off it
                roles.update(card=(12, 11), containerHighest=(12, 24))
            for k, v in roles.items():
                print(f'  --{kebab(k)}: hsl({h:g} {v[0]}% {v[1]}%);')
            print('}')
    elif a.form == 'kotlin':
        names = {'card': 'surfaceContainerLowest', 'containerLow': 'surfaceContainerLow', 'container': 'surfaceContainer',
                 'containerHigh': 'surfaceContainerHigh', 'containerHighest': 'surfaceContainerHighest',
                 'onInverseSurface': 'inverseOnSurface'}
        for n, d in (('Light', False), ('Dark', True)):
            print(f'val {n}Colors = {n.lower()}ColorScheme(')
            for k, v in scheme(h, d).items():
                print(f'    {names.get(k, k)} = Color(0xFF{hexs(rgb(h, *v))[1:]}),')
            print('    surfaceTint = Color.Transparent,\n)')
    else:
        for n, d in (('Light', False), ('Dark', True)):
            s, rows = check(h, d)
            print(f'\n{n}, hue {h:g}')
            print('  ' + '  '.join(f'{k} {hexs(v)}' for k, v in s.items()))
            for x, y, got, least in rows + [(f'item {i[0]}', *i[1:]) for i in check_item(h, d)]:
                print(f'  {"ok  " if got >= least else "LOW "} {x} on {y}: {got:.1f} (needs {least})')
    return 0


if __name__ == '__main__':
    sys.exit(main())
