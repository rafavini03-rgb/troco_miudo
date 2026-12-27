"""Produtos, equipamentos de cada grau, cenário e ícones."""
import random
from tela import Tela, claro, escuro, escreve, LINHA
from bancas import roda, placa, METAL, MAD, MADE, VERM, CREME, AMAR, VERDE, AZUL


# ---------------------------------------------------------------- produtos 11x11
def produto(nome):
    t = Tela(12, 12)
    if nome == 'banana':
        for y, l in enumerate(('........bb..', '........yy..', '........yyl.', '.......yyyl.', '.......yyyl.', '......yyyyl.', '.b..yyyyyl..', '.yyyyyyyyd..', '..ylyyyyd...', '....dddd....')):
            for x, c in enumerate(l):
                if c != '.':
                    t.p(x, y + 1, {'b': '#7a5a2a', 'y': '#f7d23e', 'l': '#fff08a', 'd': '#d9a42a'}[c])
    elif nome == 'laranja':
        t.e(1, 2, 9, 9, '#f28a24').e(3, 3, 3, 3, '#ffc070').r(5, 1, 2, 2, '#6a4a2a').r(7, 1, 3, 2, '#4fa04a').r(3, 9, 5, 1, '#c9641a')
    elif nome in ('queijo', 'carne'):
        c = '#f0b450' if nome == 'queijo' else '#cf7f38'
        t.pol([(1, 9), (10, 9), (9, 4), (6, 2), (4, 2), (2, 4)], c).l(3, 4, 6, 3, claro(c, .6))
        for x in range(1, 11, 2):
            t.p(x, 9, escuro(c, .35))
        if nome == 'queijo':
            t.r(4, 5, 3, 3, '#fff0a0').p(5, 6, '#e0a030')
        else:
            t.r(4, 5, 3, 3, '#8f3328').p(5, 5, '#d8604c')
    elif nome == 'camiseta':
        t.r(3, 2, 6, 8, '#e14b6b').r(1, 2, 10, 3, '#e14b6b').r(5, 2, 2, 1, '#7a2440').r(4, 5, 4, 2, '#ffd95a').r(3, 9, 6, 1, '#a82f50')
    elif nome == 'bone':
        t.e(1, 2, 8, 9, '#3f7fd6').r(1, 7, 10, 4, None).r(1, 6, 8, 2, '#3f7fd6').r(7, 7, 4, 2, '#24539c').r(3, 3, 2, 1, '#9ac4ff').r(4, 1, 2, 1, '#24539c')
    return t.contorno()


def sacola(b):
    t = Tela(12, 13)
    c = {'frutas': '#e8d2a0', 'pastel': '#fff1d0', 'roupas': '#ff8ab8'}[b]
    t.r(2, 4, 8, 8, c).r(2, 11, 8, 1, escuro(c, .25)).r(2, 4, 2, 8, claro(c, .5))
    if b == 'frutas':
        t.r(3, 2, 3, 3, '#f28a24').r(6, 2, 3, 3, '#4fa04a')
    elif b == 'pastel':
        t.r(3, 2, 6, 3, '#eeb04c').r(4, 7, 4, 2, VERM)
    else:
        t.r(4, 1, 1, 3, '#8f2458').r(7, 1, 1, 3, '#8f2458').r(4, 1, 4, 1, '#8f2458').r(5, 6, 2, 3, '#ffffff')
    return t.contorno()


# ----------------------------------------------------- repositor: do caixote à empilhadeira
def carga(t, x, y, b, w=11, h=8):
    c = {'frutas': '#c98d4c', 'pastel': '#d9dde0', 'roupas': '#c9a06a'}[b]
    t.r(x, y, w, h, c).r(x, y + h // 2, w, 1, escuro(c, .3)).r(x, y + h - 1, w, 1, escuro(c, .3)).r(x, y, 1, h, claro(c, .4))
    if b == 'frutas':
        for i in range(0, w - 2, 3):
            t.r(x + 1 + i, y - 2, 3, 2, ['#f28a24', '#f7d23e', '#f28a24', '#8fbf4a'][i // 3 % 4])
    elif b == 'pastel':
        t.r(x + 2, y + 1, w - 4, 2, VERM)
    else:
        t.r(x + w // 2 - 1, y, 2, h, '#e8d2a0')


def repositor(g, b):
    """52x40; o pé do repositor fica em (14, 36). Só o equipamento e a carga."""
    t = Tela(52, 40)
    if g == 1:
        if b:
            carga(t, 20, 18, b)
    elif g == 2:  # carrinho de mão
        if b:
            carga(t, 25, 17, b, 14, 8)
        t.l(19, 23, 26, 26, MADE, 2).pol([(22, 23), (43, 23), (38, 31), (27, 31)], '#4f9a62').r(23, 23, 20, 1, '#8fd0a0')
        roda(t, 35, 28, 9)
        t.r(26, 31, 2, 5, '#5a5560')
    elif g == 3:  # plataforma
        t.r(20, 14, 2, 18, METAL).r(18, 14, 4, 2, METAL)
        t.r(20, 30, 29, 3, AZUL).r(20, 30, 29, 1, claro(AZUL, .4))
        roda(t, 22, 31, 6), roda(t, 41, 31, 6)
        if b:
            carga(t, 24, 22, b, 12, 8), carga(t, 36, 22, b, 12, 8), carga(t, 30, 12, b, 12, 8)
    elif g == 4:  # paleteira
        t.l(19, 19, 23, 28, '#3a3040', 2).r(18, 17, 4, 3, VERM).r(21, 27, 7, 7, VERM).r(22, 28, 3, 2, claro(VERM, .5))
        t.r(27, 32, 23, 2, VERM).e(22, 33, 4, 4, '#3a3040').e(46, 33, 4, 4, '#3a3040')
        t.r(28, 29, 23, 3, MAD).r(30, 30, 4, 1, MADE).r(42, 30, 4, 1, MADE)
        if b:
            for x, y in ((28, 21), (40, 21), (28, 11), (40, 11)):
                carga(t, x, y, b, 11, 8)
    else:  # miniempilhadeira: o repositor vai sentado
        t.r(4, 21, 20, 12, AMAR).r(4, 21, 20, 2, claro(AMAR, .5)).r(2, 24, 4, 8, '#5a5560').r(6, 29, 16, 2, escuro(AMAR, .3))
        for i in range(3):
            t.r(9 + i * 5, 26, 2, 2, '#3a3040')
        t.r(5, 3, 20, 2, '#5a5560').r(6, 4, 2, 18, '#5a5560').r(22, 4, 2, 18, '#5a5560').r(12, 1, 4, 2, '#ff7a3a')
        t.r(26, 5, 2, 28, '#5a5560').r(29, 5, 2, 28, '#8a8f98')
        t.r(31, 27, 20, 2, '#5a5560')
        t.r(31, 24, 20, 3, MAD)
        roda(t, 4, 28, 9), roda(t, 18, 28, 9)
        if b:
            for x, y in ((31, 16), (41, 16), (31, 7), (41, 7)):
                carga(t, x, y, b, 10, 8)
    return t.contorno()


# ------------------------------------------------- atendente: do saquinho à embaladora
def atendente(g, q=0):
    """30x30, apoiado no balcão em y=28."""
    t = Tela(30, 30)
    if g == 1:  # pilha de sacos de papel
        for i in range(3):
            t.r(9 + i, 24 - i * 3, 11, 4, ['#e8d2a0', '#d9bd84', '#f0e0b8'][i]).r(9 + i, 27 - i * 3, 11, 1, '#b99a68')
    elif g == 2:  # balança de ponteiro
        t.r(8, 25, 14, 3, '#5a5560').e(8, 12, 14, 14, VERM).e(10, 14, 10, 10, '#fff4d0').l(15, 19, 17 if q else 13, 16, '#3a2030').r(6, 9, 18, 2, METAL).r(14, 11, 2, 2, METAL)
    elif g == 3:  # balança digital com bobina
        t.r(4, 21, 18, 7, '#e9ecef').r(4, 18, 18, 2, METAL).r(7, 23, 9, 4, '#1f4a3a').r(8, 24, 3 if q else 5, 2, '#7fe08a').r(18, 23, 2, 2, VERM)
        t.r(23, 8, 2, 20, '#5a5560').e(20, 6, 8, 8, '#bfe6ee').e(23, 9, 2, 2, '#5a5560').r(21, 13, 4, 5, '#dff4f8')
    elif g == 4:  # esteira
        t.r(1, 19, 28, 4, '#4a4550').r(1, 19, 28, 1, '#7a7580')
        for i in range(5):
            t.r(2 + i * 6 + (3 if q else 0), 20, 2, 2, '#8a8590')
        t.r(3, 23, 3, 5, METAL).r(24, 23, 3, 5, METAL).r(8, 24, 14, 3, AZUL)
        x = 15 if q else 6
        t.r(x, 11, 8, 8, '#e8d2a0').r(x + 1, 9, 3, 3, '#f28a24').r(x + 4, 9, 3, 3, VERDE)
        t.r(24, 5, 2, 14, METAL).r(22, 4, 6, 4, VERM)
    else:  # embaladora automática com braço
        t.r(1, 10, 18, 18, '#e9ecef').r(1, 10, 18, 2, '#ffffff').r(4, 15, 12, 8, '#2f4f6a').r(5, 16, 5, 2, '#7fd8e0').r(3, 25, 3, 2, '#7fe08a' if q else VERM).r(8, 25, 3, 2, AMAR)
        t.r(1, 6, 18, 4, AZUL).r(7, 2, 5, 4, '#8a8f98')
        y = 9 if q else 5
        t.r(21, 25, 7, 3, '#5a5560').r(23, y, 3, 25 - y, AMAR).r(16, y, 9, 3, AMAR).r(15, y + 3, 2, 4, '#5a5560').r(23, y, 3, 3, '#ff7a3a')
        t.r(6, 17, 7, 6, '#e8d2a0')
    return t.contorno()


# -------------------------------------------------------- caixa: do caderninho ao totem
def caixa(g, q=0):
    """36x44, de pé em y=42; a pessoa fica atrás, no meio."""
    t = Tela(36, 44)
    if g == 1:  # caixote, caderno e pote de moedas
        t.madeira(5, 24, 25, 16, '#c98d4c', 6)
        t.r(8, 21, 9, 3, '#fff4d0').r(12, 21, 1, 3, '#c94f4f').r(9, 22, 2, 1, '#8a8590')
        t.r(21, 16, 7, 8, '#bfe6ee').r(22, 19, 5, 4, '#f4c23a').r(21, 15, 7, 2, '#8a8f98')
    elif g == 2:  # mesa com gaveta
        t.r(2, 22, 31, 4, MAD).r(2, 22, 31, 1, claro(MAD, .4)).r(4, 26, 27, 8, '#9a6035').r(9, 28, 17, 5, '#7a4428').r(16, 30, 3, 1, AMAR)
        t.r(4, 34, 3, 7, MADE).r(28, 34, 3, 7, MADE)
        t.r(7, 16, 15, 6, '#5f8f5a').r(7, 16, 15, 1, '#9ac48a').r(9, 18, 4, 3, '#f4c23a').r(15, 18, 5, 3, '#c9e0b0')
    elif g == 3:  # registradora de manivela
        t.r(1, 24, 33, 17, '#8f4a3a').r(1, 24, 33, 2, '#c97a5a').r(4, 28, 27, 10, '#7a3a30').r(1, 39, 33, 2, '#5f2a28')
        t.r(6, 14, 21, 10, '#d9a43a').r(6, 14, 21, 2, '#ffe08a').r(10, 9, 13, 5, '#c08a2c').r(11, 10, 11, 3, '#fff4d0')
        t.r(12, 11, 7 if q else 4, 1, '#2f7a3f')
        for i in range(5):
            t.r(9 + i * 3, 17, 2, 2, '#fff4d0').r(9 + i * 3, 20, 2, 2, '#fff4d0')
        t.r(28, 14 if q else 11, 2, 6, METAL).r(28, 13 if q else 10, 3, 3, VERM)
    elif g == 4:  # computador, leitor e maquininha
        t.r(0, 24, 35, 17, '#e9ecef').r(0, 24, 35, 2, '#ffffff').r(0, 32, 35, 3, AZUL).r(0, 39, 35, 2, '#8a8f98')
        t.r(3, 8, 15, 12, '#3a3040').r(5, 10, 11, 8, '#2f7f8f').r(6, 11, 6 if q else 8, 1, '#bff4e4').r(6, 13, 8 if q else 5, 1, '#bff4e4').r(6, 15, 4, 1, AMAR).r(9, 20, 3, 4, '#5a5560')
        t.r(23, 15, 8, 9, '#4f9a62').r(24, 16, 6, 3, '#dff4c8')
        for i in range(3):
            t.r(24 + i * 2, 20, 1, 1, '#fff4d0').r(24 + i * 2, 22, 1, 1, '#fff4d0')
    else:  # dois totens de autoatendimento com portal
        for x in (0, 23):
            t.r(x, 10, 12, 31, '#5a3f8f').r(x, 10, 12, 2, '#a88ae0').r(x + 2, 13, 8, 12, '#1f2f4f').r(x + 3, 14, 6, 4, '#7fe0e8').r(x + 3, 19, 6 if q else 4, 1, '#ff8ab8').r(x + 3, 21, 4 if q else 6, 1, AMAR)
            t.r(x + 2, 28, 8, 5, '#3a2a5f').r(x + 3, 29, 6, 1, '#ffe98a').r(x + 1, 38, 10, 3, '#3a2a5f')
        t.r(12, 26, 11, 15, '#7a5fb8').r(12, 26, 11, 2, '#c9b0ff').r(15, 31, 5, 6, '#ffd95a').r(16, 32, 3, 4, '#c98d2c')
        for x in (0, 23):
            t.r(x + 1, 5, 10, 5, '#ff5f9f' if q else '#ff8ab8').r(x + 1, 5, 10, 1, '#ffd0e4').r(x + 4, 7, 4, 1, '#ffffff')
    return t.contorno()


def fritadeira(q):
    t = Tela(22, 18)
    t.r(1, 8, 19, 9, '#8a93a0').r(1, 8, 19, 1, '#d9e0e6').r(3, 9, 15, 3, '#e8a42c').r(15, 14, 2, 2, VERM)
    for x, y in ([(5, 9), (10, 10), (14, 9)], [(4, 10), (8, 9), (13, 10)], [(6, 10), (11, 9), (16, 10)])[q]:
        t.p(x, y, '#fff4a0').p(x + 1, y - 1, '#ffd95a')
    t.pol([(6, 10), (12, 10), (11, 6), (8, 6)], '#eeb04c')
    t.contorno()
    for x, y in ([(6, 3), (12, 1)], [(7, 1), (13, 3)], [(5, 2), (11, 3)])[q]:
        t.r(x, y, 2, 2, (255, 255, 255, 150))
    return t


def deposito(b):
    t = Tela(28, 40)
    if b == 'frutas':
        for x, y in ((1, 27), (14, 27), (1, 16), (13, 15), (6, 4)):
            carga(t, x, y, b, 12, 10)
    elif b == 'pastel':
        t.r(2, 6, 17, 31, '#e9ecef').r(2, 6, 17, 2, '#ffffff').r(2, 18, 17, 1, '#8a93a0').r(15, 10, 2, 6, '#8a93a0').r(15, 21, 2, 8, '#8a93a0').r(5, 9, 6, 3, VERM)
        t.r(17, 27, 10, 10, '#f0e0b8').r(18, 25, 8, 3, '#d9bd84').r(20, 30, 4, 3, '#c98d4c')
    else:
        for x, y, w, h in ((1, 25, 14, 12), (15, 27, 11, 10), (3, 13, 13, 12)):
            t.r(x, y, w, h, '#c9a06a').r(x, y, w, 2, '#e8c89a').r(x + w // 2 - 1, y, 2, h, '#e8dcb8')
        t.r(16, 22, 9, 5, '#e14b6b').r(17, 19, 7, 3, '#3f7fd6').r(5, 10, 9, 3, AMAR)
    return t.contorno()


# ----------------------------------------------------------------- cenário
def casa(i):
    """84x72, com a calçada encostada embaixo."""
    t = Tela(84, 72)
    paredes = ['#f0c987', '#9fcbb8', '#e8a08a', '#b8c4e4', '#f4dfa0', '#d8b4d0']
    c = paredes[i % 6]
    if i % 6 == 5:  # muro com árvore
        t.r(0, 44, 84, 28, '#e4d0b0').r(0, 44, 84, 3, '#b5653f').r(0, 68, 84, 4, '#b99a78')
        for k in range(0, 84, 9):
            t.r(k, 52 + (k % 2) * 8, 4, 1, '#c9b08c')
        t.r(38, 22, 7, 24, '#7a4f38')
        for x, y, w, h, k in ((14, 8, 34, 26, '#4f8f4a'), (36, 4, 36, 28, '#5fa352'), (24, 0, 34, 24, '#74b85c')):
            t.e(x, y, w, h, k)
        for x, y in ((24, 10), (40, 6), (52, 14), (34, 18), (60, 10), (46, 22)):
            t.r(x, y, 3, 2, '#f4c23a').r(x + 5, y + 4, 2, 2, '#9ad07a')
        return t
    t.r(2, 24, 80, 48, c).r(2, 66, 80, 6, escuro(c, .22)).r(2, 24, 80, 3, escuro(c, .25))
    # telhado colonial
    tc = '#b5533c' if i % 2 == 0 else '#a34a38'
    for k in range(18):
        m = max(0, 9 - k // 2)
        t.r(m, 8 + k, 84 - 2 * m, 1, tc)
        if k % 4 == 3:
            t.r(m, 8 + k, 84 - 2 * m, 1, escuro(tc, .3))
    for x in range(4, 82, 6):
        t.r(x, 10 + (x % 4), 1, 15 - (x % 4), escuro(tc, .18))
    t.r(9, 7, 66, 2, claro(tc, .25)).r(0, 25, 84, 1, '#7d3230')
    porta = ['#3f7f6a', '#8f4a3a', '#3f6f9f', '#7d4f8f', '#5a8f4f'][i % 5]
    px = 12 if i % 2 else 56
    t.r(px - 1, 38, 18, 34, '#fff4e0').r(px, 40, 16, 32, porta).r(px + 7, 40, 2, 32, escuro(porta, .3)).r(px + 2, 43, 4, 9, claro(porta, .3)).r(px + 10, 43, 4, 9, claro(porta, .3)).r(px + 5, 56, 1, 2, AMAR)
    for jx in ((40, 60) if i % 2 else (10, 32)):
        t.r(jx - 1, 37, 17, 19, '#fff4e0').r(jx, 38, 15, 17, '#6fa8b8').r(jx, 38, 15, 4, '#a8dce4').r(jx + 7, 38, 1, 17, '#fff4e0').r(jx - 2, 56, 19, 2, '#fff4e0')
        t.r(jx - 4, 38, 3, 17, porta).r(jx + 16, 38, 3, 17, porta)
        if i % 3 == 0:
            t.r(jx, 53, 15, 3, '#8a5230')
            for k in range(0, 14, 4):
                t.r(jx + k, 50, 3, 3, ['#e14b6b', '#f4c23a', '#ff8ab8', '#ffffff'][k // 4]).p(jx + k + 1, 53, '#4fa04a')
    return t


def barracas_fundo(i):
    """Fileira de barracas distantes, que aparece no fim de semana."""
    t = Tela(84, 40)
    cs = [(VERM, CREME), (AZUL, CREME), (VERDE, AMAR), ('#7d4fa8', CREME)]
    for k in range(2):
        a, b = cs[(i * 2 + k) % 4]
        x = 2 + k * 41
        t.r(x + 2, 14, 2, 24, MADE).r(x + 34, 14, 2, 24, MADE).r(x + 4, 16, 30, 12, '#6a4a50')
        t.r(x + 1, 26, 37, 11, MAD).r(x + 1, 26, 37, 1, claro(MAD, .4))
        for j in range(8):
            t.r(x + 3 + j * 4, 23, 4, 4, ['#f28a24', '#8fbf4a', '#e14b3b', '#f7d23e', '#9a4fa8'][(j // 2 + i + k) % 5])
        t.e(x + 15, 13, 7, 7, ['#b97a4e', '#f3c6a0', '#5f3a28', '#e0a477'][(i + k) % 4]).r(x + 14, 11, 9, 4, ['#2b1f28', '#ecc668', '#d8433b', '#fff4d0'][(i * 3 + k) % 4]).r(x + 14, 20, 9, 3, a)
        t.toldo(x, 2, 39, 9, a, b, 6, 3)
    return t.contorno()


def calcada():
    t = Tela(42, 16)
    t.r(0, 0, 42, 16, '#d9cbb4')
    for x in range(0, 42, 14):  # ladrilho de geometria simples
        t.pol([(x, 8), (x + 7, 2), (x + 13, 8), (x + 7, 13)], '#b8a894').pol([(x + 4, 8), (x + 7, 5), (x + 10, 8), (x + 7, 11)], '#e8dcc6')
    t.r(0, 14, 42, 2, '#a08c7c').r(0, 13, 42, 1, '#efe4d0')
    for x in (0, 21):
        t.r(x, 14, 1, 2, '#7f6c62')
    return t


def rua():
    """Paralelepípedos, 64x64, sem emenda."""
    rnd = random.Random(4)
    t = Tela(64, 64)
    t.r(0, 0, 64, 64, '#8d7f7c')
    for l in range(8):
        y = l * 8
        x = -(l % 2) * 6
        while x < 64:
            w = 12 if (x + l) % 3 else 10
            w = 11
            c = ['#a59792', '#aea09a', '#9c8e8a', '#b3a69e'][rnd.randrange(4)]
            if x + 11 > 64 and l % 2 == 0:
                w = 64 - x
            t.r(x, y, w - 1, 7, c).r(x, y, w - 1, 1, claro(c, .22)).r(x, y + 6, w - 1, 1, escuro(c, .1))
            x += w
    return t


def lote():
    """Terreno vazio com fitas, mato e placa em branco (o preço é escrito pelo jogo)."""
    t = Tela(150, 60)
    t.r(20, 14, 110, 34, '#b98d68').r(20, 14, 110, 2, '#d9b088').r(20, 46, 110, 2, '#8f6a50')
    for x, y in ((30, 24), (52, 36), (96, 22), (112, 38), (74, 28), (40, 40)):
        t.r(x, y, 5, 2, '#a07858').r(x + 8, y + 4, 2, 1, '#d9b088')
    for x, y in ((24, 44), (60, 45), (118, 44), (92, 42)):
        t.l(x, y, x - 2, y - 5, '#5fa352').l(x + 1, y, x + 1, y - 6, '#74b85c').l(x + 2, y, x + 5, y - 4, '#5fa352')
    for x in (18, 128):
        t.r(x, 6, 4, 44, '#f08a2c').r(x, 14, 4, 5, '#fff4d0').r(x, 28, 4, 5, '#fff4d0').r(x - 2, 48, 8, 3, '#c96a1c')
    return t.contorno()


def placa_preco():
    t = Tela(76, 48)
    t.r(12, 26, 4, 21, MADE).r(60, 26, 4, 21, MADE)
    t.madeira(2, 2, 72, 30, '#d9a05c', 10).r(2, 2, 72, 1, '#ffe0a0')
    for x, y in ((5, 5), (69, 5), (5, 28), (69, 28)):
        t.r(x, y, 2, 2, '#6a4030')
    return t.contorno()


def placa_xepa():
    t = Tela(38, 34)
    t.r(17, 16, 3, 17, MADE).r(1, 1, 35, 17, '#ffe08a').r(1, 1, 35, 2, '#fff4d0').r(1, 16, 35, 2, '#d9a43a')
    letras = ['11011 11111 11110 01110'.split(), '01110 11000 11011 11011'.split(), '01110 11110 11110 11111'.split(), '11011 11000 11000 11011'.split(), '11011 11111 11000 11011'.split()]
    for l, linha in enumerate(letras):
        for k, g in enumerate(linha):
            for i, bit in enumerate(g):
                if bit == '1':
                    t.r(5 + k * 7 + i, 4 + l * 2, 1, 2, '#c9302c')
    return t.contorno()


def poste():
    t = Tela(16, 80)
    t.r(7, 12, 2, 66, '#4a4550').r(5, 74, 6, 5, '#4a4550').r(3, 4, 10, 8, '#ffe9a0').r(2, 2, 12, 2, '#4a4550').r(3, 11, 10, 1, '#4a4550').r(5, 5, 3, 4, '#ffffff')
    return t.contorno()


def bandeirinhas():
    t = Tela(84, 18)
    cs = [VERM, AMAR, VERDE, AZUL, '#ff8ab8', CREME]
    for x in range(84):
        y = round(7 * (1 - ((x - 42) / 42) ** 2))
        t.p(x, y, '#5a4a50')
        if x % 7 == 3:
            c = cs[(x // 7) % 6]
            t.r(x - 2, y + 1, 5, 6, c).p(x, y + 6, None).r(x - 2, y + 1, 5, 1, escuro(c, .2))
            t.im.putpixel((x, y + 6), (0, 0, 0, 0))
    return t


def caramelo(q):
    """O vira-lata caramelo: 0-1 dormindo, 2-3 sentado abanando o rabo."""
    t = Tela(26, 20)
    c, s, k = '#d99a4c', '#b5763a', '#f0c488'
    if q < 2:
        t.e(3, 9 - q, 18, 10 + q, c).e(15, 9, 9, 8, c).r(21, 13, 4, 3, k).p(24, 13, '#3a2030').r(16, 8, 3, 5, s).r(19, 12, 2, 1, '#3a2030').r(2, 14, 5, 3, s).r(8, 16, 9, 2, k)
    else:
        t.e(6, 7, 11, 12, c).e(10, 1, 11, 10, c).r(18, 6, 5, 4, k).p(22, 6, '#3a2030').r(10, 2, 3, 6, s).r(17, 4, 1, 2, '#3a2030').r(14, 13, 3, 6, k).r(6, 17, 12, 2, s)
        t.l(6, 15, 1, 12 if q == 2 else 8, c, 2)
    return t.contorno()


def pombo(q):
    t = Tela(12, 10)
    t.e(2, 3, 7, 5, '#8a93a8').r(1, 5, 2, 2, '#6a7388')
    y = 1 if q == 0 else 4
    t.r(7, y, 3, 4, '#5f7f8f').p(10, y + 1, '#f4c23a').r(4, 8, 1, 1, VERM).r(6, 8, 1, 1, VERM)
    return t.contorno()


def sombra(w):
    t = Tela(w, 6)
    t.e(0, 0, w, 6, (50, 25, 50, 80))
    return t


# ------------------------------------------------------------------- ícones
def moeda(q=0):
    t = Tela(12, 12)
    w = [10, 6, 2, 6][q]
    x = 1 + (10 - w) // 2
    t.e(x, 1, w, 10, '#f4b92c') if w > 2 else t.r(x, 1, 2, 10, '#c98a1c')
    if w > 4:
        t.e(x + 1, 2, max(2, w - 4), 6, '#ffe07a')
        t.r(5, 4, 2, 5, '#b5761a')
        t.r(4, 5, 1, 1, '#b5761a') if q == 0 else None
    return t.contorno()


def icone(n):
    t = Tela(16, 16)
    B = '#fff4d0'
    if n == 'pausa':
        t.r(3, 2, 4, 12, B).r(9, 2, 4, 12, B)
    elif n == 'segue':
        t.pol([(4, 2), (4, 13), (13, 7)], B)
    elif n == 'ajustes':
        t.e(3, 3, 10, 10, B).r(7, 1, 2, 14, B).r(1, 7, 14, 2, B).r(3, 3, 2, 2, B).r(11, 3, 2, 2, B).r(3, 11, 2, 2, B).r(11, 11, 2, 2, B).e(6, 6, 4, 4, None)
    elif n in ('estrela', 'estrela_vazia'):
        c = '#f7c23a' if n == 'estrela' else '#b59a86'
        t.pol([(8, 1), (10, 6), (15, 6), (11, 9), (13, 14), (8, 11), (3, 14), (5, 9), (1, 6), (6, 6)], c)
        if n == 'estrela':
            t.r(7, 4, 2, 3, '#fff0a0')
    elif n in ('feliz', 'neutro', 'triste'):
        c = {'feliz': '#8fcf5a', 'neutro': '#f7c84a', 'triste': '#ee7a5a'}[n]
        t.e(1, 1, 14, 14, c).e(3, 2, 7, 5, claro(c, .4)).r(5, 5, 2, 3, LINHA).r(10, 5, 2, 3, LINHA)
        if n == 'feliz':
            t.r(5, 10, 7, 1, LINHA).r(6, 11, 5, 1, LINHA)
        elif n == 'neutro':
            t.r(5, 11, 7, 1, LINHA)
        else:
            t.r(6, 10, 5, 1, LINHA).p(5, 11, LINHA).p(11, 11, LINHA)
    elif n == 'megafone':
        t.pol([(3, 6), (12, 1), (12, 13), (3, 9)], VERM).r(1, 6, 3, 4, B).r(12, 2, 2, 11, B).r(4, 10, 3, 4, '#8f2f28')
    elif n == 'cadeado':
        t.r(3, 7, 10, 7, '#f4b92c').r(5, 2, 6, 1, METAL).r(4, 3, 2, 5, METAL).r(10, 3, 2, 5, METAL).r(7, 9, 2, 3, LINHA)
    elif n == 'mao':
        t.r(6, 1, 3, 9, B).r(3, 7, 11, 6, B).r(9, 5, 2, 3, B).r(11, 6, 2, 3, B).r(4, 12, 9, 3, B).r(2, 7, 2, 3, B)
    elif n == 'pare':
        t.e(1, 1, 14, 14, VERM).r(4, 7, 8, 3, B)
    elif n == 'sacolinha':
        t.r(3, 6, 10, 8, '#e8d2a0').r(5, 2, 1, 4, '#b99a68').r(10, 2, 1, 4, '#b99a68').r(5, 2, 6, 1, '#b99a68').r(3, 6, 3, 8, '#fff0cc')
    elif n == 'relogio':
        t.e(1, 1, 14, 14, B).r(7, 4, 2, 5, LINHA).r(8, 8, 4, 2, LINHA)
    return t.contorno()


ICONES = ['pausa', 'segue', 'ajustes', 'estrela', 'estrela_vazia', 'feliz', 'neutro', 'triste', 'megafone', 'cadeado', 'mao', 'pare', 'sacolinha', 'relogio']


def painel(c, borda=LINHA, baixo=3, luz=.35):
    """Moldura 16x16 de cantos cortados, para esticar."""
    t = Tela(16, 16)
    t.r(1, 0, 14, 16, borda).r(0, 1, 16, 14, borda)
    t.r(2, 1, 12, 14, c).r(1, 2, 14, 12, c)
    t.r(2, 1, 12, 1, claro(c, luz)).r(1, 2, 1, 2, claro(c, luz))
    if baixo:
        t.r(1, 14 - baixo + 1, 14, baixo - 1, escuro(c, .3)).r(2, 14, 12, 1, escuro(c, .3))
    return t
