#!/usr/bin/env python3
"""Instala o APK no emulador e joga uma semana inteira por toques, em modo avião.

O jogo registra no logcat o que acontece e onde estão os botões; aqui só se toca
na tela e se lê esse registro. Uso: testar-android.py jogo.apk pasta-das-fotos"""
import re
import subprocess
import sys
import time
from pathlib import Path

PACOTE = "br.com.addes.trocomiudo"
apk, fotos = sys.argv[1], Path(sys.argv[2])
fotos.mkdir(parents=True, exist_ok=True)


def adb(*a, check=True):
    r = subprocess.run(["adb", *a], capture_output=True, text=True, errors="replace", timeout=240)
    if check and r.returncode:
        raise SystemExit(f"adb {' '.join(a)}\n{r.stdout}{r.stderr}")
    return r.stdout


def foto(nome):
    with open(fotos / f"{nome}.png", "wb") as f:
        subprocess.run(["adb", "exec-out", "screencap", "-p"], stdout=f, timeout=60)


def desenhou(nome):
    """A tela precisa ter desenho: o registro sozinho não prova isso."""
    from PIL import Image
    im = Image.open(fotos / f"{nome}.png").convert("RGB").resize((108, 240))
    cores = len(set(im.getdata()))
    print(f"cores na foto {nome}: {cores}")
    if cores < 300:
        print("\n".join(l for l in adb("logcat", "-d", check=False).splitlines() if re.search(r"godot|GLES|EGL|shader", l, re.I))[:14000])
        falhar("A tela está sem desenho")


def registro():
    return re.findall(r"\[feira\] (.*)", adb("logcat", "-d", check=False).replace("\r", ""))


def falhar(msg):
    foto("erro")
    print("\n".join(registro()[-40:]))
    print(adb("logcat", "-d", "-t", "150", check=False))
    raise SystemExit(msg)


def esperar(padrao, prazo, enquanto=None, vezes=1):
    fim = time.time() + prazo * 4  # sem placa de vídeo, o jogo anda mais devagar
    while time.time() < fim:
        achados = [m for l in registro() if (m := re.search(padrao, l))]
        if len(achados) >= vezes:
            return achados[-1]
        if enquanto:
            enquanto()
        time.sleep(0.25)
    falhar(f"Não aconteceu: {padrao}")


def ponto(nome, prazo=60, vezes=1):
    m = esperar(rf"^ponto {nome} (\d+) (\d+)", prazo, vezes=vezes)
    return m[1], m[2]


def tocar(p):
    adb("shell", "input", "tap", *p)


def abrir():
    adb("logcat", "-c", check=False)
    adb("shell", "monkey", "-p", PACOTE, "-c", "android.intent.category.LAUNCHER", "1")
    return esperar(r"^pronto: dia (\d+), semana (\d+), saldo (\d+)", 150)


print("Android", adb("shell", "getprop", "ro.build.version.release").strip())
# Avisos de lentidão de outros apps cobririam o jogo; a tela menor alivia a placa por software.
adb("shell", "settings", "put", "global", "hide_error_dialogs", "1")
adb("shell", "wm", "size", "540x1200")
adb("shell", "wm", "density", "210")
time.sleep(25)
adb("shell", "am", "broadcast", "-a", "android.intent.action.CLOSE_SYSTEM_DIALOGS", check=False)
adb("install", "-r", apk)
print("instalado:", re.search(r"versionName=\S+", adb("shell", "dumpsys", "package", PACOTE)).group())
adb("shell", "cmd", "connectivity", "airplane-mode", "enable")
adb("shell", "settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
adb("logcat", "-G", "8M", check=False)
time.sleep(2)

m = abrir()
if m[3] != "1":
    falhar(f"Deveria começar com 1 moeda, veio {m[3]}")
print("começou com 1 moeda, em modo avião")
rua, partes = ponto("rua"), {p: ponto(p) for p in ("banca", "repositor", "atendente", "caixa")}
foto("1-inicio")
esperar(r"^venda 1 de", 60, lambda: tocar(rua))
print("primeira venda:", registro()[-1])
tocar(partes["banca"])
esperar(r"^nivel banca", 15)
foto("2-primeira-melhoria")
desenhou("2-primeira-melhoria")
print("primeira melhoria comprada")

for p, prazo in (("repositor", 200), ("atendente", 300), ("caixa", 300)):
    conta = [0]

    def trabalhar():
        # Passa pelos resumos de fim de dia que aparecerem no caminho.
        fechados = sum(l.startswith("fechou ") for l in registro())
        if fechados > trabalhar.vistos:
            botao = ponto("continuar", vezes=fechados)
            time.sleep(1)
            foto(f"resumo-{fechados}")
            tocar(botao)
            trabalhar.vistos = fechados
            time.sleep(1)
        tocar(rua)
        conta[0] += 1
        if conta[0] % 6 == 0:
            tocar(partes[p])

    trabalhar.vistos = sum(l.startswith("fechou ") for l in registro())
    if p != "repositor":
        trabalhar.vistos = vistos
    esperar(rf"^contratou {p}", prazo, trabalhar)
    vistos = trabalhar.vistos
    print("contratou", p)
foto("3-equipe")

# Fecha o aplicativo à força e reabre: o progresso tem de estar lá.
saldo = re.search(r"saldo (\d+)", [l for l in registro() if l.startswith("contratou caixa")][-1])[1]
adb("shell", "am", "force-stop", PACOTE)
m = abrir()
print(f"reaberto no dia {m[1]}, saldo {m[3]} (ao contratar: {saldo})")
if int(m[3]) < int(saldo) or (m[1] == "0" and m[2] == "1" and int(m[3]) < 2):
    falhar("O progresso não voltou")
dia_inicial = int(m[1])

# Daqui em diante, a banca trabalha sozinha até o domingo.
vistos, inicio = 0, time.time()
dias = ["Segunda", "Terça", "Quarta", "Quinta", "Sexta", "Sábado", "Domingo"]
esperar(r"^venda 3 de", 60)
print("vendas automáticas, sem nenhum toque")
for d in range(dia_inicial, 7):
    if d == 5:
        time.sleep(15)
        foto("4-sabado")
    if d == 6:
        x = ponto("xepa", 100)
        foto("5-botao-xepa")
        tocar(x)
        esperar(r"^xepa", 10)
        time.sleep(4)
        foto("6-xepa")
        print("xepa começou")
    fim = esperar(r"^fechou (\S+): (\d+)", 100, vezes=vistos + 1)
    vistos += 1
    print("fechou", fim[1], "com", fim[2])
    botao = ponto("continuar", vezes=vistos)
    time.sleep(1.2)
    if d == 6:
        foto("7-resumo-domingo")
    tocar(botao)
    time.sleep(1)
esperar(r"^venda", 5)
time.sleep(6)
foto("8-segunda-semana-2")
adb("shell", "input", "keyevent", "KEYCODE_HOME")
time.sleep(3)
adb("shell", "am", "force-stop", PACOTE)
m = abrir()
if (m[1], m[2]) != ("0", "2"):
    falhar(f"Deveria estar na segunda da semana 2, está em {m[0]}")
print("segunda-feira da semana 2, com o progresso guardado:", m[0])
if PACOTE in adb("logcat", "-d", "-b", "crash", check=False):
    falhar("Houve uma queda")
print("nenhuma falha registrada")

# O APK do celular é ARM. O emulador traduz ARM64, então dá para ver se ele abre.
if len(sys.argv) > 3:
    adb("uninstall", PACOTE)
    adb("install", "-r", sys.argv[3])
    m = abrir()
    esperar(r"^venda 1 de", 90, lambda: tocar(ponto("rua")))
    foto("9-apk-do-celular")
    print("o APK ARM do celular instala, abre e vende neste emulador:", m[0])
