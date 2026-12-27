#!/usr/bin/env python3
"""Compõe a música e os efeitos do jogo, sem amostras de terceiros.
Uso: python3 ferramentas/som.py (precisa de numpy, scipy e ffmpeg)."""
import subprocess
import tempfile
from pathlib import Path

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, lfilter, sosfilt

SR = 44100
SOM = Path(__file__).parent.parent / 'som'
rng = np.random.default_rng(12)


def t(d):
    return np.arange(int(d * SR)) / SR


def hz(m):
    return 440 * 2 ** ((m - 69) / 12)


def filtro(x, f, tipo='low', ordem=2):
    return sosfilt(butter(ordem, np.array(f) / (SR / 2), tipo, output='sos'), x)


def envelope(n, a, r):
    e = np.ones(n)
    na, nr = min(n, int(a * SR)), min(n, int(r * SR))
    e[:na] = np.linspace(0, 1, na)
    e[-nr:] *= np.linspace(1, 0, nr) ** 1.5
    return e


# ------------------------------------------------------------ instrumentos
def corda(m, d, brilho=.5, forca=1.0):
    """Violão: corda pinçada de Karplus-Strong."""
    f = hz(m)
    n, p = int((d + .25) * SR), int(SR / f - .5)
    exc = np.zeros(n)
    r = rng.uniform(-1, 1, p)
    exc[:p] = filtro(r, 2500 + 4500 * brilho)
    a = np.zeros(p + 2)
    perda = .996 if m < 60 else .993
    a[0], a[p], a[p + 1] = 1, -perda * .5, -perda * .5
    y = lfilter([1], a, exc)
    # o período inteiro desafina um pouco; a releitura corrige a altura exata
    y = np.interp(np.arange(n) * f * (p + .5) / SR, np.arange(n), y, right=0)
    y = y / (np.abs(y).max() + 1e-9)
    y = y + .25 * filtro(y, [90, 240], 'band')
    return y * envelope(n, .001, .22) * forca


def flauta(m, d, forca=1.0):
    x = t(d + .06)
    f = hz(m)
    vib = 1 + .006 * np.sin(2 * np.pi * 5.2 * x) * np.clip((x - .16) * 5, 0, 1)
    fase = 2 * np.pi * np.cumsum(f * vib) / SR
    y = np.sin(fase) + .28 * np.sin(2 * fase) + .1 * np.sin(3 * fase) + .03 * np.sin(4 * fase)
    sopro = filtro(rng.normal(0, 1, len(x)), [f * .9, min(f * 3, 12000)], 'band') * (.05 + .25 * np.exp(-x * 40))
    return (y + sopro) * envelope(len(x), .025, .07) * forca * .5


def sanfona(m, d, forca=1.0):
    x = t(d + .05)
    y = 0
    for desafino in (-.0022, .0024):
        f = hz(m) * (1 + desafino)
        for k in range(1, 12):
            if f * k < 9000:
                y = y + np.sin(2 * np.pi * f * k * x + k) * (1 / k) * (1 if k % 2 else .55)
    fole = 1 + .06 * np.sin(2 * np.pi * 4.6 * x)
    return filtro(y * fole, 3200) * envelope(len(x), .03, .06) * forca * .28


def baixo(m, d):
    x = t(d)
    f = hz(m)
    return (np.sin(2 * np.pi * f * x) + .35 * np.sin(4 * np.pi * f * x) * np.exp(-x * 9)) * np.exp(-x * 2.4) * envelope(len(x), .004, .05)


def triangulo(aberto):
    x = t(.42 if aberto else .07)
    y = sum(a * np.sin(2 * np.pi * f * x) for f, a in ((4180, 1), (6730, .7), (9120, .5), (11800, .25)))
    return y * np.exp(-x * (9 if aberto else 70)) * .2


def zabumba():
    x = t(.4)
    f = 52 + 60 * np.exp(-x * 35)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * 9) + filtro(rng.normal(0, 1, len(x)), 1200) * np.exp(-x * 120) * .6


def bacalhau():
    x = t(.09)
    return filtro(rng.normal(0, 1, len(x)), [900, 5200], 'band') * np.exp(-x * 60)


def ganza(f=1.0):
    x = t(.07)
    return filtro(rng.normal(0, 1, len(x)), 6500, 'high') * np.minimum(x * 80, 1) * np.exp(-x * 55) * f


def passarinho(k):
    y = []
    for i in range(3 + k % 3):
        x = t(.07 + .02 * (i % 2))
        f = 3300 + 500 * (k % 3) + 900 * np.sin(np.pi * x / x[-1]) * (1 if i % 2 else -1)
        y += [np.sin(2 * np.pi * np.cumsum(f) / SR) * np.hanning(len(x)), np.zeros(int(.035 * SR))]
    return np.concatenate(y)


# ------------------------------------------------------------------ música
# "Manhã de feira": baião leve em sol, compasso 2/4, 48 compassos.
BPM = 98
S = 60 / BPM / 4  # semicolcheia
ACORDE = {'G': (43, [55, 59, 62, 67]), 'D': (38, [54, 57, 62, 66]), 'Em': (40, [55, 59, 64, 67]), 'C': (48, [55, 60, 64, 67]),
          'F': (41, [53, 57, 60, 65]), 'Am': (45, [57, 60, 64, 69]), 'D7': (38, [54, 60, 62, 69]), 'B7': (47, [54, 57, 63, 66])}
# Melodias: cada compasso é uma lista de (nota, semicolcheias); None é pausa.
A1 = [[(74, 3), (71, 1), (74, 2), (76, 2)], [(74, 2), (69, 4), (None, 2)], [(71, 3), (67, 1), (71, 2), (74, 2)], [(72, 2), (76, 4), (None, 2)],
      [(79, 2), (78, 1), (76, 1), (74, 2), (71, 2)], [(69, 3), (71, 1), (72, 2), (74, 2)], [(76, 2), (72, 2), (69, 2), (66, 2)], [(67, 5), (None, 3)]]
A2 = A1[:4] + [[(79, 2), (81, 1), (79, 1), (76, 2), (74, 2)], [(72, 3), (71, 1), (69, 2), (74, 2)], [(72, 1), (71, 1), (69, 2), (66, 2), (69, 2)], [(67, 6), (None, 2)]]
B1 = [[(77, 3), (76, 1), (74, 2), (72, 2)], [(76, 4), (72, 2), (None, 2)], [(74, 3), (72, 1), (71, 2), (67, 2)], [(71, 5), (None, 3)],
      [(77, 2), (79, 1), (77, 1), (76, 2), (74, 2)], [(76, 2), (74, 2), (72, 4)], [(74, 1), (76, 1), (78, 2), (81, 2), (78, 2)], [(74, 6), (None, 2)]]
C1 = [[(67, 1), (71, 1), (74, 1), (71, 1), (76, 2), (74, 2)], [(75, 2), (71, 2), (69, 2), (None, 2)], [(67, 1), (71, 1), (76, 1), (71, 1), (79, 2), (76, 2)], [(76, 1), (74, 1), (72, 4), (None, 2)],
      [(69, 1), (72, 1), (76, 1), (72, 1), (81, 2), (79, 2)], [(79, 2), (76, 2), (74, 4)], [(72, 2), (69, 2), (66, 2), (69, 2)], [(74, 4), (None, 4)]]
HA, HB, HC = ['G', 'D', 'Em', 'C', 'G', 'D', 'D7', 'G'], ['F', 'C', 'G', 'G', 'F', 'C', 'D', 'D7'], ['G', 'B7', 'Em', 'C', 'Am', 'C', 'D7', 'D7']
FORMA = [(A1, HA, 'flauta'), (A2, HA, 'flauta'), (B1, HB, 'sanfona'), (A2, HA, 'dueto'), (C1, HC, 'sanfona'), (A2, HA, 'flauta')]


def musica():
    comp = 8 * S
    total = int(48 * comp * SR)
    faixa = {k: np.zeros((total + SR * 2, 2)) for k in ('violao', 'solo', 'sanf', 'baixo', 'perc', 'ave')}

    def poe(nome, y, seg, pan=0.0, g=1.0):
        i = int(seg * SR)
        faixa[nome][i:i + len(y), 0] += y * g * np.cos((pan + 1) * np.pi / 4)
        faixa[nome][i:i + len(y), 1] += y * g * np.sin((pan + 1) * np.pi / 4)

    n = 0
    for bloco, (mel, harm, voz) in enumerate(FORMA):
        for c in range(8):
            ini = n * comp
            raiz, notas = ACORDE[harm[c]]
            # violão: baixo e acordes na síncope do baião
            for s, k, f in ((0, [0], .9), (2, [1, 2, 3], .5), (3, [1, 2, 3], .75), (5, [0], .5), (6, [1, 2, 3], .7)):
                for j, q in enumerate(k):
                    poe('violao', corda(notas[q], S * (2.6 if s != 0 else 3.5), .45, f), ini + s * S + j * .008 + rng.uniform(0, .004), -.35)
            for s, m in ((0, raiz), (3, raiz + 7 if raiz + 7 < 52 else raiz), (6, raiz)):
                poe('baixo', baixo(m, S * 2.8), ini + s * S, 0, 1 if s == 0 else .75)
            # percussão
            for s, f in ((0, 1), (3, .8)):
                poe('perc', zabumba(), ini + s * S, 0, .55 * f)
            poe('perc', bacalhau(), ini + 6 * S, .1, .22)
            if bloco > 0:
                for s in range(8):
                    poe('perc', triangulo(s % 4 == 2), ini + s * S, .45, .30 if s % 4 == 2 else .16)
            for s in range(8):
                poe('perc', ganza(1 if s % 4 == 2 else .55), ini + s * S + rng.uniform(0, .004), -.5, .16)
            # solo
            p = 0
            for m, d in mel[c]:
                if m:
                    dur = d * S * (.92 if d > 1 else .85)
                    if voz in ('flauta', 'dueto'):
                        poe('solo', flauta(m, dur), ini + p * S, .15, .8)
                    if voz in ('sanfona', 'dueto'):
                        poe('sanf', sanfona(m - (12 if voz == 'sanfona' else 9 if m % 12 in (4, 9, 11) else 8), dur), ini + p * S, .3, .62 if voz == 'sanfona' else .3)
                p += d
            if voz == 'flauta' and bloco:  # cama de sanfona
                for q in (1, 2):
                    poe('sanf', sanfona(notas[q], S * 7), ini, .3, .13)
            n += 1
    for k, c in enumerate((0, 5, 13, 22, 31, 38, 44)):
        poe('ave', passarinho(k), c * comp + 3 * S, (-1) ** k * .8, .05)
    mix = faixa['violao'] * .34 + faixa['solo'] * .34 + faixa['sanf'] * .55 + faixa['baixo'] * .34 + faixa['perc'] * .62 + faixa['ave']
    # sala curta
    eco = np.zeros_like(mix)
    for atraso, g in ((.031, .16), (.047, .13), (.071, .1), (.113, .07), (.163, .045)):
        d = int(atraso * SR)
        eco[d:] += mix[:-d, ::-1] * g
    mix = mix + filtro(eco.T, 4500).T
    # o que passa do fim volta para o começo: o loop não tem emenda
    sobra = mix[total:]
    mix = mix[:total]
    mix[:len(sobra)] += sobra
    mix = np.tanh(mix / np.abs(mix).max() * 1.5)
    return mix / np.abs(mix).max() * .82


# ----------------------------------------------------------------- efeitos
def soma(*partes):
    fim = max(int(s * SR) + len(y) for s, y in partes)
    o = np.zeros(fim)
    for s, y in partes:
        i = int(s * SR)
        o[i:i + len(y)] += y
    return o


def sino(m, d=.5, k=8):
    x = t(d)
    f = hz(m)
    return sum(a * np.sin(2 * np.pi * f * r * x) * np.exp(-x * k * q) for r, a, q in ((1, 1, 1), (2.01, .5, 1.6), (3.9, .3, 2.6), (6.8, .15, 4)))


def ruido(d, faixa, k=20):
    x = t(d)
    return filtro(rng.normal(0, 1, len(x)), faixa, 'band') * np.exp(-x * k)


def metal(m, d, forca=1.0):
    x = t(d)
    f = hz(m) * (1 + .015 * np.exp(-x * 30))
    fase = 2 * np.pi * np.cumsum(f) / SR
    y = sum(np.sin(fase * k) / k ** (1.1) for k in range(1, 9))
    return filtro(y, 3600) * envelope(len(x), .02, .06) * forca * .4


def batida(f, d=.12):
    x = t(d)
    return np.sin(2 * np.pi * f * x * (1 + .5 * np.exp(-x * 60))) * np.exp(-x * 38) + ruido(d, [500, 4000], 90) * .8


def fritura():
    x = t(1.3)
    y = filtro(rng.normal(0, 1, len(x)), [2800, 9500], 'band') * .16
    for _ in range(85):
        i = rng.integers(0, len(x) - 800)
        e = np.exp(-np.arange(500) / rng.uniform(20, 110))
        y[i:i + 500] += rng.normal(0, 1, 500) * e * rng.uniform(.2, .9)
    return filtro(y, 1500, 'high') * envelope(len(x), .1, .5)


EFEITOS = {
    'moeda': lambda: soma((0, sino(88, .3, 14) * .7), (.055, sino(95, .45, 10))),
    'atende': lambda: soma((0, ruido(.09, [1800, 8000], 35)), (.07, ruido(.12, [2500, 9000], 30) * .8), (.15, batida(420, .08) * .4)),
    'repor': lambda: soma((0, batida(150)), (.09, batida(190) * .7), (.1, ruido(.08, [700, 3000], 45) * .5)),
    'fritadeira': fritura,
    'compra': lambda: soma((0, corda(72, .12, .9)), (.06, corda(76, .12, .9)), (.12, corda(79, .25, .9)), (.12, sino(91, .3, 14) * .25)),
    'evolui': lambda: soma(*[(i * .11, metal(m, .16) * .8) for i, m in enumerate((67, 71, 74))], (.33, metal(79, .7)), (.33, metal(74, .7) * .6), (.33, metal(71, .7) * .5),
                           (.33, zabumba() * .9), *[(.4 + i * .055, sino(m, .6, 7) * .22) for i, m in enumerate((79, 83, 86, 91, 95, 98, 103))]),
    # sineta de mão e chamado de duas notas repetido
    'xepa': lambda: soma(*[(i * .09, sino(90, .35, 9) * .45) for i in range(5)], *[(s, metal(m, d)) for s, m, d in ((.5, 67, .13), (.65, 67, .13), (.8, 74, .3), (1.15, 67, .13), (1.3, 74, .13), (1.45, 79, .5))],
                         (.5, zabumba() * .7), (.8, zabumba() * .7), (1.45, zabumba())),
    'abre': lambda: soma(*[(s, batida(f)) for s, f in ((0, 260), (.16, 300), (.32, 260), (.52, 340), (.66, 340))], *[(.95 + i * .07, corda(m, .4, .9) * .7) for i, m in enumerate((67, 71, 74, 79))]),
    'contrata': lambda: soma((0, corda(67, .15, .8)), (.09, corda(74, .15, .8)), (.18, corda(71, .15, .8)), (.27, corda(79, .4, .8)), (.27, sino(91, .4, 9) * .2)),
    'fecha': lambda: soma(*[(i * .22, sino(m, 1.1, 4) * .6) for i, m in enumerate((79, 74, 71, 67))]),
    'recorde': lambda: soma(*[(s, metal(m, d)) for s, m, d in ((0, 74, .12), (.14, 74, .12), (.28, 79, .2), (.5, 78, .12), (.64, 79, .8))], (.64, metal(83, .8) * .6), (.64, zabumba()), *[(.7 + i * .06, sino(m, .6, 7) * .25) for i, m in enumerate((91, 95, 98, 103))]),
    'toque': lambda: soma((0, corda(79, .05, .7) * .6), (0, ruido(.02, [2000, 7000], 120) * .3)),
    'nega': lambda: soma((0, corda(52, .1, .4)), (.1, corda(48, .16, .4))),
    'reclama': lambda: soma((0, flauta(70, .1) * .8), (.13, flauta(65, .2) * .8)),
}


def gravar(nome, y, q):
    y = np.asarray(y)
    y = y / np.abs(y).max() * .85
    with tempfile.NamedTemporaryFile(suffix='.wav') as f:
        wavfile.write(f.name, SR, (y * 32767).astype(np.int16))
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', f.name, '-c:a', 'libvorbis', '-q:a', str(q), '-map_metadata', '-1', str(SOM / f'{nome}.ogg')], check=True)


if __name__ == '__main__':
    SOM.mkdir(exist_ok=True)
    gravar('musica', musica(), 4)
    for nome, f in EFEITOS.items():
        gravar(nome, f(), 3)
    print('sons prontos')
