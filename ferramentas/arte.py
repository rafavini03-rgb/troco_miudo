#!/usr/bin/env python3
"""Desenha toda a arte do jogo: python3 ferramentas/arte.py
Gera arte/atlas.png, arte/atlas.json, as molduras da interface e os ícones."""
import json
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import bancas  # noqa: E402
import gente  # noqa: E402
import objetos as o  # noqa: E402
from tela import Tela, claro, escuro  # noqa: E402

RAIZ = Path(__file__).parent.parent
ARTE = RAIZ / 'arte'
sprites = {}


def poe(nome, t):
    sprites[nome] = t.im if isinstance(t, Tela) else t


for nome, g in gente.FUNCIONARIOS.items():
    poe('p_' + nome, gente.folha(g))
for i, g in enumerate(gente.FREGUESES):
    poe(f'p_c{i}', gente.folha(g))
for nome, f in bancas.TODAS.items():
    for g in range(1, 6):
        a, b = f(g)
        poe(f'b_{nome}_{g}_fundo', a), poe(f'b_{nome}_{g}_frente', b)
    poe('dep_' + nome, o.deposito(nome)), poe('sac_' + nome, o.sacola(nome))
    for g in range(1, 6):
        poe(f'rep_{g}_{nome}', o.repositor(g, nome))
for g in range(1, 6):
    poe(f'rep_{g}_vazio', o.repositor(g, None))
    for q in (0, 1):
        poe(f'ate_{g}_{q}', o.atendente(g, q)), poe(f'cai_{g}_{q}', o.caixa(g, q))
for p in ('banana', 'laranja', 'queijo', 'carne', 'camiseta', 'bone'):
    poe('i_' + p, o.produto(p))
for q in range(3):
    poe(f'frita_{q}', o.fritadeira(q))
for i in range(6):
    poe(f'casa_{i}', o.casa(i))
for i in range(4):
    poe(f'fundo_feira_{i}', o.barracas_fundo(i))
    poe(f'caramelo_{i}', o.caramelo(i)), poe(f'moeda_{i}', o.moeda(i))
for n in ('calcada', 'rua', 'lote', 'placa_preco', 'placa_xepa', 'poste', 'bandeirinhas'):
    poe(n, getattr(o, n)())
poe('pombo_0', o.pombo(0)), poe('pombo_1', o.pombo(1)), poe('sombra', o.sombra(16)), poe('sombra_g', o.sombra(40))
for n in o.ICONES:
    poe('ic_' + n, o.icone(n))
b = Tela(4, 4).r(0, 0, 4, 4, '#ffffff')
poe('branco', b)

# Recorta as bordas vazias e encaixa em prateleiras. x/y guardam o recorte.
LARG = 1024
itens = []
for nome, im in sprites.items():
    cx = im.getbbox() or (0, 0, 1, 1)
    if nome.startswith('p_') or nome in ('rua', 'calcada', 'branco'):
        cx = (0, 0, *im.size)
    itens.append((nome, im.crop(cx), cx[0], cx[1], im.size))
itens.sort(key=lambda i: (-i[1].height, -i[1].width, i[0]))
x = y = alt = 0
mapa, postos = {}, []
for nome, im, ox, oy, tam in itens:
    if x + im.width + 2 > LARG:
        x, y, alt = 0, y + alt + 2, 0
    postos.append((im, x + 1, y + 1))
    mapa[nome] = [x + 1, y + 1, im.width, im.height, ox, oy, *tam]
    x += im.width + 2
    alt = max(alt, im.height)
H = y + alt + 2
atlas = Image.new('RGBA', (LARG, H))
for im, px, py in postos:
    atlas.paste(im, (px, py))
ARTE.mkdir(exist_ok=True)
atlas.save(ARTE / 'atlas.png')
(ARTE / 'atlas.json').write_text(json.dumps(dict(sorted(mapa.items())), separators=(',', ':')).replace('],', '],\n') + '\n')
print('atlas', atlas.size, len(mapa), 'sprites')

# Molduras, já em 2x como o resto do jogo.
ui = {
    'painel': o.painel('#fbe9c6'), 'painel_escuro': o.painel('#5a3550', baixo=0, luz=.12), 'cartao': o.painel('#fff6de', '#c9a27c', 0, .6),
    'madeira': o.painel('#a8683a'), 'verde': o.painel('#5cb85a'), 'verde_p': o.painel('#4a9c4a', baixo=0, luz=0),
    'amarelo': o.painel('#f7b93a'), 'amarelo_p': o.painel('#d99a26', baixo=0, luz=0), 'cinza': o.painel('#cdbfb0', '#8f7c78', 2, .2),
    'vermelho': o.painel('#e25a48'), 'vermelho_p': o.painel('#bf4438', baixo=0, luz=0), 'azul': o.painel('#4f93d0'), 'azul_p': o.painel('#3c76ad', baixo=0, luz=0),
    'trilho': o.painel('#7a5566', baixo=0, luz=0),
}
for nome, t in ui.items():
    t.im.resize((32, 32), Image.NEAREST).save(ARTE / f'ui_{nome}.png')

# Ícone: o feirante atrás da banca, sob o toldo.
def icone(fundo=True, tam=48):
    t = Tela(tam, tam)
    d = (tam - 48) // 2
    if fundo:
        for yy in range(tam):
            c = '#ffcf6a' if yy < tam * .45 else '#f7a94a'
            t.r(0, yy, tam, 1, c)
        t.e(d + 26, d + 12, 20, 20, '#ffe9a0')
        t.r(0, d + 34, tam, tam, '#b5653f')
    c = Tela(48, 48)
    c.r(5, 12, 3, 26, '#8a5230').r(40, 12, 3, 26, '#8a5230')
    c.cola(gente.quadro(0, gente.FUNCIONARIOS['feirante']), 12, 12)
    c.toldo(2, 3, 44, 9, '#d8433b', '#fff1d0', 8, 4)
    c.madeira(4, 32, 40, 13, '#c98d4c', 6)
    for i in range(4):
        c.cola(o.produto('laranja' if i % 2 else 'banana'), 4 + i * 9, 24)
    c.contorno()
    t.cola(c, d, d)
    c = Tela(tam, tam).cola(o.moeda(0), d + 33, d + 33)
    t.cola(c, 0, 0)
    return t.im


def grande(im, n):
    return im.resize((n, n), Image.NEAREST)


grande(icone(), 192).save(ARTE / 'icone.png')
# Adaptável do Android: 432 px, com o desenho dentro da área central segura.
grande(icone(False, 72), 432).save(ARTE / 'icone_frente.png')
f = Tela(72, 72)
for yy in range(72):
    f.r(0, yy, 72, 1, '#ffcf6a' if yy < 34 else '#f7a94a')
f.e(38, 22, 22, 22, '#ffe9a0').r(0, 46, 72, 26, '#b5653f')
grande(f.im, 432).save(ARTE / 'icone_fundo.png')
