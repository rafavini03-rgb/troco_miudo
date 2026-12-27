"""As três bancas nos cinco graus. Coordenadas do lote (168x140): balcão em
x 40-112, y 104-130; caixa em x 114-146. Devolve (fundo, frente)."""
import math
from tela import Tela, claro, escuro, escreve

W, H = 168, 140
VERM, CREME, VERDE, AMAR, AZUL, ROXO, ROSA, TEAL = '#d8433b', '#fff1d0', '#3f9d5a', '#f6c04a', '#3f7fc4', '#7d4fa8', '#e58ab0', '#3fa39a'
MAD, MADE, METAL = '#b9783f', '#8a5230', '#a9b4bf'


def balcao(t, x=40, w=72, c=MAD, y=104, h=26, vao='#4a2a30'):
    """Frente com dois nichos inclinados: vazios, mostram o fundo escuro."""
    t.r(x, y, w, h, c).r(x, y, w, 2, claro(c, .4)).r(x, y + h - 3, w, 3, escuro(c, .35))
    m = w // 2
    for k in (0, 1):
        t.r(x + 2 + k * m, y + 3, m - 4 + 1, h - 9, vao).r(x + 2 + k * m, y + 3, m - 3, 2, escuro(vao, .5))
        t.r(x + 2 + k * m, y + h - 8, m - 3, 1, claro(vao, .2))
    return t


def arara(t, x=40, w=72, c=METAL, y=101, niveis=2):
    m = w // 2
    for k in range(3):
        t.r(x + k * (m - 1), y, 2, 30, c).r(x + k * (m - 1), y, 1, 30, claro(c, .5))
    t.r(x, y, w, 2, claro(c, .3))
    if niveis > 1:
        t.r(x, y + 14, w, 1, c)
    return t


def lampadas(t, x, y, w, c='#ffe98a'):
    for i in range(0, w, 7):
        yy = y + round(2 * math.sin(i / w * math.pi * 2) ** 2)
        t.p(x + i, yy, '#5a4a50').r(x + i, yy + 1, 2, 2, c)


def placa(t, x, y, w, texto, fundo, tinta, h=11):
    t.r(x, y, w, h, fundo).r(x, y, w, 1, claro(fundo, .5)).r(x, y + h - 1, w, 1, escuro(fundo, .3))
    escreve(t, x + (w - len(texto) * 4 + 1) // 2, y + (h - 5) // 2, texto, tinta)


# ------------------------------------------------------------------ frutas
def frutas(g):
    a, b = Tela(W, H), Tela(W, H)
    if g == 1:  # guarda-sol e caixotes
        a.r(75, 60, 2, 56, '#d8d0c0')
        for i in range(9):  # gomos do guarda-sol
            c = VERM if i % 2 == 0 else CREME
            x0, x1 = 46 + i * 60 // 9, 46 + (i + 1) * 60 // 9
            tx0, tx1 = 73 + i * 6 // 9, 73 + (i + 1) * 6 // 9
            b.pol([(x0, 74), (x1, 74), (tx1, 54), (tx0, 54)], c)
            b.r(x0 + 1, 75, x1 - x0 - 1, 2, escuro(c, .2))
        b.r(74, 51, 4, 3, '#d8d0c0')
        balcao(b, 44, 64, '#c98d4c')
        for x in (46, 78):
            b.r(x, 127, 28, 1, MADE)
        for x in (46, 70, 80, 104):
            b.r(x, 130, 3, 5, MADE)
        placa(b, 63, 125, 26, 'FEIRA', '#f4e4b8', '#a33a2c', 9)
    elif g == 2:  # toldo sobre madeira
        for x in (42, 108):
            a.madeira(x, 70, 3, 48, MADE)
        b.toldo(36, 58, 82, 16, VERDE, CREME)
        balcao(b)
        b.r(40, 130, 4, 5, MADE).r(108, 130, 4, 5, MADE)
        placa(b, 58, 125, 36, 'FRUTAS', '#f4e4b8', '#2f6b3f', 9)
    elif g == 3:  # barraca larga com telhado, letreiro e penca
        for x in (38, 112, 143):
            a.madeira(x, 66, 4, 52, MADE)
        a.r(42, 84, 70, 2, MADE)
        b.toldo(30, 56, 120, 18, AMAR, VERM, 10, 5)
        b.r(34, 53, 112, 4, MADE)
        placa(b, 62, 40, 50, 'FRUTAS', '#2f7d4c', '#fff4d0', 14)
        b.e(66, 43, 7, 7, '#f08a2c').r(103, 43, 6, 6, '#e14b3b')
        for x in (46, 105):  # pencas penduradas
            for i in range(4):
                b.r(x + i * 2 - 1, 80, 1, 5 - abs(i - 1), '#f4c93a')
        balcao(b, 38, 76, '#c07a3c')
        for x in range(40, 112, 8):
            b.r(x, 127, 6, 2, VERDE)
        b.r(38, 130, 5, 5, MADE).r(109, 130, 5, 5, MADE)
    elif g == 4:  # quiosque de alvenaria com prateleira e luzes
        a.r(34, 48, 116, 70, '#e9d3a0').r(34, 48, 116, 3, '#fff1d0').r(38, 74, 108, 42, '#7a4a3a')
        for y in (82, 92):
            a.r(40, y, 104, 2, '#c98d4c')
            for i in range(12):
                a.e(42 + i * 9, y - 5, 6, 6, ['#e14b3b', '#8fbf4a', '#f08a2c', '#f4c93a'][(i + y) % 4])
        b.pol([(28, 60), (156, 60), (146, 40), (38, 40)], '#b5533c')
        for i in range(8):
            b.l(40 + i * 15, 41, 32 + i * 17, 59, '#8f3b30')
        b.r(28, 60, 128, 3, '#7d3230')
        b.r(32, 63, 4, 60, '#e9d3a0').r(148, 63, 4, 60, '#e9d3a0')
        lampadas(b, 38, 65, 110)
        b.e(78, 18, 28, 26, '#f08a2c').e(82, 21, 10, 8, '#ffb85c').r(90, 13, 3, 6, '#6a4a2a').pol([(93, 16), (102, 11), (100, 19)], '#4fa04a')
        placa(b, 70, 40, 44, 'FRUTAS', '#fff4d0', '#b5422f', 13)
        balcao(b, 36, 78, '#d99a52')
        for x in range(36, 114, 13):
            b.r(x, 127, 12, 7, '#cf6b4c').r(x, 127, 12, 1, '#e58a68')
    else:  # mercado com arco de vidro, colunas e bandeiras
        a.r(26, 44, 128, 74, '#f0dcae').r(32, 70, 116, 46, '#4f7f78')
        for x in range(34, 146, 14):
            a.r(x, 72, 12, 14, '#8fd0c4').r(x, 72, 12, 2, '#c9f0e4')
        for i in range(12):
            a.e(36 + i * 9, 89, 7, 7, ['#e14b3b', '#8fbf4a', '#f08a2c', '#f4c93a', '#9a4fa8'][i % 5])
        a.r(34, 96, 112, 2, '#c98d4c')
        for k in range(26):  # arco
            m = round(math.sqrt(max(0, 1 - ((26 - k) / 27) ** 2)) * 62)
            b.r(90 - m, 22 + k, m * 2, 1, '#79c0c8' if k % 9 else '#f7f0dc')
        for x in (48, 62, 76, 90, 104, 118, 132):
            b.r(x, 24 + abs(90 - x) // 3, 1, 24 - abs(90 - x) // 3, '#f7f0dc')
        b.r(22, 48, 136, 5, '#f7f0dc').r(22, 52, 136, 1, '#b99a68')
        b.toldo(24, 57, 132, 9, VERDE, CREME, 11, 4)
        for x in (24, 148):
            b.r(x, 54, 8, 76, '#f7f0dc').r(x, 54, 2, 76, '#ffffff').r(x + 6, 54, 2, 76, '#cdb98c').r(x - 1, 126, 10, 5, '#cdb98c')
        for x, c in ((26, VERM), (152, AMAR)):
            b.r(x, 32, 1, 16, '#6a4a3a').pol([(x + 1, 32), (x + 9, 35), (x + 1, 38)], c)
        # abacaxi dourado
        b.e(81, 8, 18, 20, '#f4b93a')
        for i in range(5):
            b.l(82 + i * 4, 10, 80 + i * 4, 26, '#c97f28')
        for dx, dy in ((-7, -5), (-3, -8), (1, -9), (5, -8), (8, -5)):
            b.pol([(88, 10), (92, 10), (90 + dx, 9 + dy)], '#3f9d5a')
        placa(b, 56, 38, 68, 'FRUTAS', '#b5302f', '#ffe98a', 13)
        lampadas(b, 34, 69, 114)
        balcao(b, 34, 80, '#e8c07a', vao='#3f2630')
        b.r(34, 127, 80, 7, '#2f7d5c').r(34, 127, 80, 1, '#6fc08c')
        for x in range(38, 112, 10):
            b.r(x, 130, 6, 2, '#f4c93a')
    return a.contorno(), b.contorno()


# ------------------------------------------------------------------ pastel
def roda(t, x, y, d=11):
    m = 3 if d > 8 else 2
    t.e(x, y, d, d, '#3a3040').e(x + m, y + m, d - 2 * m, d - 2 * m, '#c9c4c0')


def pastelzao(t, x, y, k=1.0, c='#eeb04c'):
    w, h = round(40 * k), round(22 * k)
    t.pol([(x, y + h), (x + w, y + h), (x + w * .86, y + h * .35), (x + w * .6, y), (x + w * .36, y), (x + w * .12, y + h * .35)], c)
    t.pol([(x + 3, y + h - 4), (x + w * .3, y + h * .3), (x + w * .5, y + 3), (x + w * .4, y + 3), (x + w * .15, y + h * .45)], claro(c, .45))
    for i in range(0, w, 4):
        t.r(x + i, y + h - 1, 2, 2, escuro(c, .3))
    for i in (.35, .55, .72):
        t.r(x + round(w * i), y + round(h * .6), 2, 1, escuro(c, .25))


def pastel(g):
    a, b = Tela(W, H), Tela(W, H)
    if g == 1:  # carrinho de rua com guarda-sol
        a.r(75, 58, 2, 56, '#d8d0c0')
        for i in range(8):
            c = AMAR if i % 2 == 0 else CREME
            b.pol([(46 + i * 60 // 8, 74), (46 + (i + 1) * 60 // 8, 74), (77, 56), (74, 56)], c)
        b.r(47, 75, 58, 2, escuro(AMAR, .2)).r(74, 52, 4, 4, VERM)
        balcao(b, 42, 68, '#d9dde0')
        roda(b, 48, 125), roda(b, 92, 125)
        b.r(110, 108, 7, 2, '#8a8f98')
        placa(b, 60, 126, 32, 'PASTEL', AMAR, '#8f2f28', 9)
    elif g == 2:  # reboque com tampa aberta
        a.r(38, 70, 76, 46, '#f2ead8').r(41, 80, 70, 34, '#6a4048')
        b.pol([(36, 78), (116, 78), (112, 62), (40, 62)], VERM).r(36, 78, 80, 2, escuro(VERM, .3))
        for x in range(46, 112, 12):
            b.pol([(x, 77), (x + 6, 77), (x + 5, 63), (x, 63)], CREME)
        b.r(38, 80, 3, 26, '#f2ead8').r(111, 80, 3, 26, '#f2ead8')
        balcao(b, 38, 76, '#f2ead8').r(38, 124, 76, 3, VERM)
        roda(b, 68, 125, 12)
        b.r(114, 122, 9, 3, '#8a8f98').r(121, 122, 3, 11, '#8a8f98')
        placa(b, 58, 50, 36, 'PASTEL', AMAR, '#8f2f28', 12)
    elif g == 3:  # perua de lanches
        a.r(32, 62, 92, 54, '#f2ead8').r(41, 80, 70, 34, '#5c3a48')
        a.r(43, 84, 66, 1, '#a9b4bf')
        for y, m in ((52, 6), (53, 3), (54, 1), (55, 0)):
            b.r(30 + m, y, 96 - 2 * m, 1, claro(AZUL, .2))
        b.r(30, 56, 96, 8, AZUL).r(30, 63, 96, 2, '#f7f0dc')
        b.r(30, 65, 11, 60, AZUL).r(111, 65, 15, 60, AZUL)
        b.r(114, 70, 10, 14, '#bfe6ee').r(114, 70, 10, 3, '#eafcff')
        b.toldo(38, 70, 76, 7, VERM, CREME, 8, 3)
        balcao(b, 38, 76, AZUL)
        b.r(30, 104, 8, 22, AZUL).r(114, 104, 12, 22, AZUL).r(30, 100, 10, 3, '#f7f0dc').r(112, 100, 14, 3, '#f7f0dc')
        b.r(122, 108, 5, 5, '#ffe98a').r(28, 124, 100, 3, '#c9ced4')
        roda(b, 40, 122, 13), roda(b, 104, 122, 13)
        pastelzao(b, 60, 32, .9)
        placa(b, 61, 125, 32, 'PASTEL', AMAR, '#8f2f28', 9)
    elif g == 4:  # caminhão de lanches
        a.r(26, 48, 124, 68, '#e0513f').r(41, 74, 100, 42, '#50323f')
        a.r(43, 80, 96, 1, '#a9b4bf').r(46, 81, 8, 7, '#a9b4bf').r(60, 81, 5, 6, '#c9ced4').r(100, 81, 9, 8, '#a9b4bf')
        b.r(24, 40, 126, 10, '#e0513f').r(24, 40, 126, 2, '#ff8a6a').r(24, 49, 126, 3, AMAR)
        b.r(24, 52, 16, 74, '#e0513f').r(143, 52, 8, 74, '#e0513f')
        b.toldo(38, 58, 106, 10, AMAR, CREME, 9, 5)
        b.r(26, 58, 11, 18, '#bfe6ee').r(26, 58, 11, 4, '#eafcff')
        b.r(120, 22, 8, 18, METAL).r(118, 20, 12, 4, '#7f8a96').r(122, 24, 2, 14, '#d9e0e6')
        pastelzao(b, 44, 16, 1.0)
        b.r(38, 38, 60, 2, '#7f8a96')
        lampadas(b, 40, 74, 102)
        balcao(b, 38, 76, '#e0513f').r(24, 104, 14, 22, '#e0513f').r(24, 116, 127, 0, AMAR)
        b.r(20, 124, 134, 4, '#c9ced4').r(20, 112, 5, 6, '#ffe98a')
        roda(b, 28, 121, 15), roda(b, 92, 121, 15)
        placa(b, 54, 126, 34, 'PASTEL', '#fff4d0', '#b5302f', 9)
    else:  # pastelaria de dois andares
        a.r(24, 40, 130, 78, '#ffcf6a').r(32, 72, 114, 44, '#6a3040')
        for x in range(36, 144, 18):
            a.r(x, 76, 14, 10, '#ffe98a').r(x + 2, 78, 10, 1, '#c98d4c').r(x + 2, 81, 8, 1, '#c98d4c')
        b.r(22, 34, 134, 28, '#e0513f').r(22, 34, 134, 3, '#ff8a6a').r(22, 60, 134, 3, '#8f2f28')
        for x in (28, 134):
            b.r(x, 41, 14, 14, '#8fd0dc').r(x, 41, 14, 3, '#dffaff').r(x + 6, 41, 1, 14, '#fff4d0').r(x - 1, 55, 16, 2, '#fff4d0')
        b.r(22, 30, 134, 4, '#ffcf6a')
        pastelzao(b, 60, 0, 1.45)
        placa(b, 50, 42, 78, 'PASTEL', '#5a1f3a', '#ffe98a', 15)
        for i in range(0, 78, 6):
            b.r(51 + i, 40, 2, 2, '#ffe98a' if i % 12 else '#ff8ab0').r(51 + i, 58, 2, 2, '#ff8ab0' if i % 12 else '#ffe98a')
        b.toldo(26, 63, 126, 8, VERM, CREME, 9, 4)
        b.r(22, 63, 7, 67, '#ffcf6a').r(150, 63, 7, 67, '#ffcf6a').r(22, 63, 2, 67, '#ffe9a8')
        balcao(b, 34, 80, '#f7f0dc')
        for x in range(34, 114, 8):
            b.r(x, 127, 4, 4, '#b5302f').r(x + 4, 127, 4, 4, '#fff4d0').r(x + 4, 131, 4, 3, '#b5302f').r(x, 131, 4, 3, '#fff4d0')
    return a.contorno(), b.contorno()


# ------------------------------------------------------------------ roupas
def manequim(t, x, y, c1, c2):
    t.e(x + 2, y, 6, 7, '#e9dcc8').r(x + 4, y + 7, 2, 2, '#cdbb9c').r(x, y + 9, 10, 9, c1).r(x + 1, y + 18, 8, 7, c2).r(x + 4, y + 25, 2, 8, '#8a6a4a').r(x + 1, y + 33, 8, 2, '#8a6a4a')
    t.r(x, y + 9, 2, 6, escuro(c1, .2))


def roupas(g):
    a, b = Tela(W, H), Tela(W, H)
    if g == 1:  # arara sob uma lona amarrada
        a.r(41, 66, 2, 66, MADE).r(109, 62, 2, 70, MADE)
        b.pol([(38, 68), (112, 60), (116, 72), (76, 78), (36, 80)], '#5fa8c4')
        b.pol([(38, 68), (112, 60), (112, 62), (39, 71)], '#9ad6e4')
        b.l(60, 66, 58, 78, '#3f7f9c').l(88, 63, 92, 75, '#3f7f9c')
        arara(b, 40, 72, '#b8a890')
        placa(b, 63, 127, 26, 'MODA', '#f4e4b8', '#7d3f78', 9)
    elif g == 2:  # tenda e manequim
        for x in (42, 108):
            a.r(x, 66, 3, 66, '#c9c4c0')
        b.pol([(34, 74), (118, 74), (104, 58), (76, 46), (48, 58)], ROXO)
        b.pol([(62, 74), (90, 74), (80, 50), (76, 46), (72, 50)], ROSA)
        for x in range(34, 118, 12):
            b.pol([(x, 74), (x + 11, 74), (x + 6, 79)], ROSA if (x // 12) % 2 else ROXO)
        b.r(75, 40, 2, 7, '#c9c4c0').pol([(77, 40), (85, 43), (77, 45)], AMAR)
        arara(b)
        manequim(b, 26, 97, '#e14b6b', '#3f5f9f')
        placa(b, 59, 127, 34, 'MODA', '#fff1d0', '#7d3f78', 9)
    elif g == 3:  # boxe com painel de roupas e espelho
        a.r(34, 56, 114, 62, '#c9a0d4').r(34, 56, 114, 3, '#ecd0f0')
        for i in range(8):
            c = [VERM, AMAR, TEAL, AZUL][i % 4]
            a.r(42 + i * 9, 80, 6, 8, c).r(40 + i * 9, 80, 10, 3, c)
        a.r(120, 74, 18, 26, '#8a5230').r(122, 76, 14, 22, '#bfe6ee').l(124, 92, 132, 80, '#ffffff')
        b.toldo(28, 52, 124, 16, TEAL, CREME, 12, 5)
        b.r(32, 68, 4, 64, '#8a5fa0').r(146, 68, 4, 64, '#8a5fa0')
        placa(b, 62, 38, 54, 'MODA', '#7d3f8f', '#ffe9f4', 14)
        b.l(68, 47, 72, 43, '#ffe9f4').l(72, 43, 76, 47, '#ffe9f4').r(68, 47, 9, 1, '#ffe9f4')
        arara(b, 38, 76, '#d9c27a')
        b.r(38, 128, 76, 5, '#8a5fa0')
        manequim(b, 22, 97, '#3fa39a', '#7d4fa8')
    elif g == 4:  # loja em contêiner
        a.r(26, 48, 126, 70, '#2f6f80').r(38, 72, 108, 44, '#40304f')
        for i in range(9):
            c = [ROSA, AMAR, '#8fd0a0', '#7fb0e8'][i % 4]
            a.r(44 + i * 11, 78, 7, 9, c).r(42 + i * 11, 78, 11, 3, c)
        a.r(40, 76, 104, 1, '#d9e0e6')
        for x in range(22, 156, 4):
            b.r(x, 42, 4, 22, '#3fa3b0' if (x // 4) % 2 else '#2f8794')
        b.r(22, 40, 134, 3, '#7fd8e0').r(22, 63, 134, 3, '#1f5f6c')
        for x in range(22, 36, 4):
            b.r(x, 66, 3, 66, '#3fa3b0' if (x // 4) % 2 else '#2f8794')
        b.r(148, 66, 8, 66, '#2f8794')
        b.r(22, 40, 4, 92, '#1f5f6c').r(152, 40, 4, 92, '#1f5f6c')
        placa(b, 56, 44, 66, 'MODA', '#fff1d0', '#d8437f', 16)
        b.pol([(62, 55), (69, 49), (76, 55)], '#d8437f').r(68, 47, 2, 3, '#d8437f')
        for x in (44, 90, 136):
            b.r(x, 66, 6, 3, '#f7f0dc').r(x + 1, 69, 4, 1, '#ffe98a')
        arara(b, 38, 76, '#f0d27a')
        b.r(38, 128, 76, 5, '#c98d4c')
        for i, c in enumerate(('#4fa04a', '#6fc05c', '#4fa04a')):
            b.e(24 + i * 3, 104 - (i % 2) * 5, 8, 12, c)
        b.r(25, 114, 11, 14, '#c9654c')
    else:  # butique com vitrines
        a.r(22, 40, 134, 78, '#fbe4ec').r(34, 70, 112, 46, '#8f4f78')
        for i in range(9):
            c = ['#ffd95a', '#8fd0dc', '#ff8ab0', '#ffffff'][i % 4]
            a.r(42 + i * 11, 78, 7, 11, c).r(40 + i * 11, 78, 11, 3, c)
        a.r(38, 76, 104, 1, '#ffe98a')
        for k in range(14):  # frontão curvo
            m = round(math.sqrt(max(0, 1 - ((14 - k) / 14.5) ** 2)) * 40)
            b.r(89 - m, 18 + k, m * 2, 1, '#d8437f')
        b.r(18, 32, 142, 26, '#d8437f').r(18, 32, 142, 3, '#ff8ab8').r(18, 56, 142, 3, '#8f2458')
        placa(b, 58, 37, 62, 'MODA', '#fff4f8', '#8f2458', 15)
        b.l(82, 29, 89, 23, '#ffe98a').l(89, 23, 96, 29, '#ffe98a').r(82, 29, 15, 1, '#ffe98a').r(89, 20, 1, 3, '#ffe98a')
        for i in range(0, 134, 8):
            b.r(22 + i, 59, 8, 6, '#ffffff' if (i // 8) % 2 else '#ff8ab8').r(23 + i, 65, 6, 2, '#e8d0dc' if (i // 8) % 2 else '#d8437f')
        for x in (16, 148):
            b.r(x, 66, 14, 62, '#f7f0dc').r(x + 2, 70, 10, 46, '#bfe6ee').l(x + 3, 84, x + 10, 74, '#ffffff')
            b.r(x - 1, 126, 16, 6, '#cdb98c')
        manequim(b, 18, 84, '#8f4fc0', '#3a3057'), manequim(b, 150, 84, '#e8663c', '#33506b')
        arara(b, 36, 78, '#ffd95a')
        b.r(34, 128, 82, 5, '#8f2458').r(34, 128, 82, 1, '#ff8ab8')
    return a.contorno(), b.contorno()


TODAS = {'frutas': frutas, 'pastel': pastel, 'roupas': roupas}
