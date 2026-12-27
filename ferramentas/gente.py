"""Pessoas em 24x32, pés em y=30. Dezesseis quadros por pessoa:
0-1 de frente, 2-3 trabalhando, 4-7 andando de lado, 8-11 andando com carga,
12-13 de costas, 14-15 chamando a freguesia."""
from tela import Tela, claro, escuro

PELE = ['#f3c6a0', '#e0a477', '#b97a4e', '#8a5535', '#5f3a28']


def cabelo_frente(t, x, y, estilo, c):
    s = escuro(c, .3)
    if estilo == 'careca':
        t.r(x, y + 3, 1, 4, c).r(x + 9, y + 3, 1, 4, c)
        return
    t.r(x + 1, y - 1, 8, 3, c).r(x, y + 1, 10, 2, c)
    t.r(x + 2, y - 1, 3, 1, claro(c, .3))
    if estilo == 'curto':
        t.r(x, y + 3, 1, 2, c).r(x + 9, y + 3, 1, 2, c)
    elif estilo == 'longo':
        t.r(x - 1, y + 1, 2, 10, c).r(x + 9, y + 1, 2, 10, c).r(x, y + 10, 1, 2, s).r(x + 9, y + 10, 1, 2, s)
    elif estilo == 'coque':
        t.r(x + 3, y - 4, 4, 3, c).r(x, y + 3, 1, 3, c).r(x + 9, y + 3, 1, 3, c)
    elif estilo == 'cacheado':
        t.r(x - 1, y - 1, 12, 5, c).r(x + 1, y - 3, 8, 3, c).r(x - 1, y + 4, 2, 4, c).r(x + 9, y + 4, 2, 4, c)
        for i in range(0, 10, 3):
            t.p(x + i, y - 1 + i % 2, claro(c, .3))


def chapeu(t, x, y, tipo, c, lado=False):
    if tipo == 'palha':
        t.r(x - 2, y + 1, 14, 2, c).r(x + 1, y - 3, 8, 4, c).r(x + 1, y, 8, 1, '#b5422f')
        t.r(x + 2, y - 3, 4, 1, claro(c, .4)).r(x - 2, y + 2, 14, 1, escuro(c, .25))
    elif tipo == 'bone':
        t.r(x, y - 2, 10, 4, c).r(x + 2, y - 2, 4, 1, claro(c, .4))
        t.r(x + (8 if lado else 1), y + 1, 6 if lado else 8, 2, escuro(c, .3))
    elif tipo == 'touca':
        t.r(x, y - 1, 10, 3, c).r(x + 1, y - 4, 8, 4, c).r(x + 2, y - 4, 3, 1, '#ffffff').r(x, y + 1, 10, 1, escuro(c, .2))
    elif tipo == 'lenco':
        t.r(x, y - 1, 10, 4, c).r(x + 2, y, 1, 1, '#fff4d0').r(x + 6, y, 1, 1, '#fff4d0').r(x + 4, y + 2, 1, 1, '#fff4d0')
    elif tipo == 'viseira':
        t.r(x, y + 1, 10, 1, c).r(x + (7 if lado else 1), y + 2, 6 if lado else 8, 1, escuro(c, .2))


def quadro(q, g):
    t = Tela(24, 32)
    pele, cab, cam, cal = g['pele'], g['cabelo'], g['camisa'], g['calca']
    av, est, chap = g.get('avental'), g.get('estilo', 'curto'), g.get('chapeu')
    sap = g.get('sapato', '#5a3a30')
    sombra = escuro(pele, .22)
    saia = g.get('saia')
    if q in (4, 5, 6, 7, 8, 9, 10, 11):
        carga = q >= 8
        f = q % 4
        bob = 1 if f in (1, 3) else 0
        y = 6 + bob
        # pernas
        passos = {0: ((8, 0), (13, 1)), 1: ((10, 0), (11, 0)), 2: ((13, 0), (8, 1)), 3: ((11, 0), (10, 0))}[f]
        for i, (px, alto) in enumerate(passos):
            c = escuro(cal, .25) if i == 0 else cal
            t.r(px, 23, 3, 6 - alto, c).r(px, 28 - alto, 4, 2, sap)
        if saia:
            t.r(7, 21, 10, 5, cal).r(7, 25, 10, 1, escuro(cal, .3))
        # corpo
        t.r(8, y + 9, 8, 8 + (1 - bob), cam).r(8, y + 9, 2, 8, escuro(cam, .2))
        if av:
            t.r(12, y + 11, 4, 8, av).r(12, y + 9, 1, 3, av).r(8, y + 14, 5, 1, escuro(av, .2))
        # cabeça
        t.r(8, y, 9, 9, pele).r(17, y + 5, 1, 2, pele).r(15, y + 4, 1, 2, '#2b1a2b').r(14, y + 7, 2, 1, sombra).p(12, y + 5, sombra)
        if est == 'careca':
            t.r(8, y + 3, 2, 4, cab)
        else:
            t.r(8, y - 1, 8, 3, cab).r(7, y, 3, 6, cab).r(9, y - 1, 3, 1, claro(cab, .3))
            if est == 'longo':
                t.r(6, y + 2, 3, 10, cab)
            elif est == 'coque':
                t.r(4, y, 4, 4, cab)
            elif est == 'cacheado':
                t.r(6, y - 2, 10, 4, cab).r(5, y, 4, 8, cab)
        if chap:
            chapeu(t, 8, y, chap[0], chap[1], True)
        if g.get('oculos'):
            t.r(13, y + 4, 4, 1, '#2b1a2b')
        # braço
        if carga:
            t.r(10, y + 11, 7, 3, cam).r(16, y + 11, 3, 3, pele).r(10, y + 13, 7, 1, escuro(cam, .25))
        else:
            dx = {0: 3, 1: 1, 2: -2, 3: 0}[f]
            t.r(10, y + 10, 3, 4, escuro(cam, .12)).r(10 + dx, y + 13, 3, 3, escuro(cam, .12)).r(10 + dx, y + 15, 3, 2, pele)
        return t.contorno()
    costas = q in (12, 13)
    grito = q in (14, 15)
    trab = q in (2, 3)
    bob = 1 if q in (1, 3, 13, 15) else 0
    y = 6 + bob
    t.r(8, 23, 3, 6, cal).r(13, 23, 3, 6, cal).r(11, 23, 2, 3, escuro(cal, .3)).r(7, 28, 4, 2, sap).r(13, 28, 4, 2, sap)
    if saia:
        t.r(7, 21, 10, 6, cal).r(7, 26, 10, 1, escuro(cal, .3))
    t.r(8, y + 9, 8, 9 - bob, cam).r(8, y + 16 - bob, 8, 1, escuro(cam, .2))
    if av and not costas:
        t.r(9, y + 11, 6, 9 - bob, av).p(9, y + 9, av).p(9, y + 10, av).p(14, y + 9, av).p(14, y + 10, av).r(10, y + 14, 4, 2, escuro(av, .15))
    elif av:
        t.r(8, y + 13, 8, 1, av).r(11, y + 13, 2, 3, av)
    manga = escuro(cam, .15)
    if grito:
        for x, m in ((5, -1), (17, 1)):
            t.r(x, y + 6, 2, 5, manga).r(x, y + 3, 2, 3, pele)
    elif trab:
        a, b = (0, 2) if q == 2 else (2, 0)
        t.r(6, y + 9, 2, 4, manga).r(16, y + 9, 2, 4, manga)
        t.r(7, y + 12 + a, 4, 2, manga).r(10, y + 12 + a, 2, 2, pele).r(13, y + 12 + b, 4, 2, manga).r(12, y + 12 + b, 2, 2, pele)
    else:
        t.r(6, y + 9, 2, 6, manga).r(16, y + 9, 2, 6, manga).r(6, y + 15, 2, 2, pele).r(16, y + 15, 2, 2, pele)
    # cabeça
    t.r(7, y, 10, 9, pele).r(10, y + 9, 4, 1, sombra)
    if costas:
        if est == 'careca':
            t.r(7, y + 4, 10, 4, cab).r(9, y + 1, 5, 1, claro(pele, .3))
        else:
            t.r(7, y - 1, 10, 8, cab).r(9, y - 1, 4, 1, claro(cab, .3)).r(8, y + 6, 8, 1, escuro(cab, .25))
            if est == 'longo':
                t.r(6, y + 1, 12, 11, cab).r(8, y + 11, 8, 1, escuro(cab, .25)).r(10, y + 3, 1, 7, claro(cab, .15))
            elif est == 'coque':
                t.r(10, y - 4, 4, 4, cab).r(10, y + 2, 4, 1, escuro(cab, .3))
            elif est == 'cacheado':
                t.r(6, y - 2, 12, 11, cab)
                for i in range(7, 17, 3):
                    t.p(i, y + i % 4, claro(cab, .3))
    else:
        t.r(9, y + 4, 1, 2, '#2b1a2b').r(14, y + 4, 1, 2, '#2b1a2b').p(8, y + 6, '#e58a72').p(15, y + 6, '#e58a72')
        if grito:
            t.r(10, y + 6, 4, 2, '#7a1f2c')
        else:
            t.r(11, y + 7, 2, 1, sombra)
        if g.get('bigode'):
            t.r(10, y + 6, 4, 1, cab)
        cabelo_frente(t, 7, y, est, cab)
        if g.get('oculos'):
            t.r(8, y + 4, 3, 1, '#2b1a2b').r(13, y + 4, 3, 1, '#2b1a2b').p(12, y + 4, '#2b1a2b').p(11, y + 4, '#2b1a2b')
    if chap:
        chapeu(t, 7, y, chap[0], chap[1])
    return t.contorno()


FUNCIONARIOS = {
    'feirante': dict(pele=PELE[1], cabelo='#3a2620', camisa='#f2efe0', calca='#3f5f8f', avental='#2f8f5b', chapeu=('palha', '#ecc668'), bigode=True),
    'repositor': dict(pele=PELE[3], cabelo='#221820', camisa='#3f7fd0', calca='#4a4a5e', chapeu=('bone', '#e0502f')),
    'atendente': dict(pele=PELE[0], cabelo='#8a3f24', estilo='longo', camisa='#ffd95a', calca='#5b4a7a', avental='#d8433b', chapeu=('lenco', '#d8433b')),
    'caixa': dict(pele=PELE[2], cabelo='#2b1f28', estilo='coque', camisa='#8f5bc0', calca='#33384f', avental='#f0ead8', oculos=True),
}
FREGUESES = [
    dict(pele=PELE[0], cabelo='#e9e2dc', estilo='coque', camisa='#d77fa6', calca='#7a4f86', saia=True, oculos=True),
    dict(pele=PELE[2], cabelo='#2b1f28', camisa='#e8663c', calca='#4b5a7a'),
    dict(pele=PELE[4], cabelo='#1d1520', estilo='cacheado', camisa='#f4c23a', calca='#8a3b4f', saia=True),
    dict(pele=PELE[1], cabelo='#5a3524', estilo='longo', camisa='#58b7a5', calca='#36456b'),
    dict(pele=PELE[1], cabelo='#cfc8c4', estilo='careca', camisa='#8fb85a', calca='#6a5344', bigode=True),
    dict(pele=PELE[3], cabelo='#1d1520', camisa='#efe9dc', calca='#2f3d5c', chapeu=('bone', '#3b7fc4')),
    dict(pele=PELE[0], cabelo='#d99a3c', estilo='longo', camisa='#c94f6d', calca='#5d7fae', chapeu=('viseira', '#ffffff')),
    dict(pele=PELE[2], cabelo='#4a2c1f', estilo='cacheado', camisa='#4f7fd6', calca='#3a3f57', oculos=True),
    dict(pele=PELE[4], cabelo='#1d1520', camisa='#a45bc4', calca='#4e3f38'),
    dict(pele=PELE[0], cabelo='#b0522d', camisa='#5e9b4c', calca='#8a7350', chapeu=('palha', '#d9b25a')),
]


def folha(g):
    f = Tela(24 * 16, 32)
    for q in range(16):
        f.cola(quadro(q, g), q * 24, 0)
    return f
