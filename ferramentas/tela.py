"""Tela de pixel art: retângulos, linhas, elipses e contorno, sem suavização."""
from PIL import Image, ImageDraw


def cor(c):
    if c is None:
        return (0, 0, 0, 0)
    if isinstance(c, tuple):
        return c if len(c) == 4 else (*c, 255)
    c = c.lstrip('#')
    return tuple(int(c[i:i + 2], 16) for i in range(0, len(c), 2)) + ((255,) if len(c) == 6 else ())


def mistura(a, b, t):
    a, b = cor(a), cor(b)
    return tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(4))


def claro(c, t=.25):
    return mistura(c, '#fff4d0', t)


def escuro(c, t=.25):
    return mistura(c, '#3a1c3a', t)


LINHA = '#3b2138'


class Tela:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.im = Image.new('RGBA', (w, h))
        s.d = ImageDraw.Draw(s.im)

    def r(s, x, y, w, h, c):
        if w > 0 and h > 0:
            s.d.rectangle((x, y, x + w - 1, y + h - 1), fill=cor(c))
        return s

    def p(s, x, y, c):
        if 0 <= x < s.w and 0 <= y < s.h:
            s.im.putpixel((x, y), cor(c))
        return s

    def l(s, x1, y1, x2, y2, c, w=1):
        s.d.line((x1, y1, x2, y2), fill=cor(c), width=w)
        return s

    def e(s, x, y, w, h, c):
        s.d.ellipse((x, y, x + w - 1, y + h - 1), fill=cor(c))
        return s

    def pol(s, pts, c):
        s.d.polygon(pts, fill=cor(c))
        return s

    def cola(s, o, x, y, espelho=False):
        im = o.im if isinstance(o, Tela) else o
        if espelho:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        s.im.alpha_composite(im, (0, 0)) if (x, y) == (0, 0) and im.size == s.im.size else s._cola(im, x, y)
        return s

    def _cola(s, im, x, y):
        cam = Image.new('RGBA', s.im.size)
        cam.paste(im, (x, y))
        s.im.alpha_composite(cam)

    def contorno(s, c=LINHA):
        """Um pixel em volta de tudo que é opaco."""
        a = s.im.load()
        novo = []
        for y in range(s.h):
            for x in range(s.w):
                if a[x, y][3] == 0:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        u, v = x + dx, y + dy
                        if 0 <= u < s.w and 0 <= v < s.h and a[u, v][3] == 255:
                            novo.append((x, y))
                            break
        for x, y in novo:
            a[x, y] = cor(c)
        return s

    def madeira(s, x, y, w, h, c='#b9783f', tabua=5):
        s.r(x, y, w, h, c)
        for i in range(0, h, tabua):
            s.r(x, y + i, w, 1, claro(c, .3))
            s.r(x, y + min(h, i + tabua) - 1, w, 1, escuro(c, .3))
            for k in range(3 + (i * 7) % 11, w - 2, 17):
                s.r(x + k, y + i + 2, 3, 1, escuro(c, .18))
        return s

    def toldo(s, x, y, w, h, a, b, faixa=8, bico=4):
        """Lona listrada com babado; o topo é mais estreito."""
        for i in range(h):
            rec = max(0, (h - i) * 4 // h) if h > 8 else 0
            for k in range(rec, w - rec):
                c = a if (k // faixa) % 2 == 0 else b
                if i < 2:
                    c = claro(c, .35)
                elif i > h - 3:
                    c = escuro(c, .12)
                s.p(x + k, y + i, c)
        for k in range(w):
            c = a if (k // faixa) % 2 == 0 else b
            m = k % faixa
            f = bico - (1 if m in (0, faixa - 1) else 0) - (1 if bico > 3 and m in (0, 1, faixa - 2, faixa - 1) else 0)
            for i in range(f):
                s.p(x + k, y + h + i, escuro(c, .2 if i == 0 else .08))
        return s


# Letras 3x5 para placas escritas à mão dentro dos desenhos.
_L = {'A': '757 55', 'B': '656 56'}
LETRAS = {
    'A': '010101111101101', 'B': '110101110101110', 'C': '011100100100011', 'D': '110101101101110', 'E': '111100110100111',
    'F': '111100110100100', 'G': '011100101101011', 'H': '101101111101101', 'I': '111010010010111', 'L': '100100100100111',
    'M': '101111111101101', 'N': '110101101101101', 'O': '010101101101010', 'P': '110101110100100', 'R': '110101110101101',
    'S': '011100010001110', 'T': '111010010010010', 'U': '101101101101111', 'V': '101101101101010', 'X': '101101010101101',
    'Z': '111001010100111', '$': '011110010011110', '1': '010110010010111', '2': '110001010100111', '3': '110001010001110', '5': '111100110001110',
    ' ': '000000000000000', '!': '010010010000010', '-': '000000111000000',
}


def escreve(t, x, y, texto, c, esp=4):
    for ch in texto:
        g = LETRAS.get(ch, LETRAS[' '])
        for i, b in enumerate(g):
            if b == '1':
                t.p(x + i % 3, y + i // 3, c)
        x += esp
    return t
