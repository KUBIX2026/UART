PANTALLA = 1            # en que pantalla de la cadena se muestra (1, 2, 3 o 4)
BLANCO = 0xFFFF

BALON = [
    "..WWWW..",
    ".WWWWWW.",
    "WWW..WWW",
    "WW....WW",
    "WW....WW",
    "WWW..WWW",
    ".WWWWWW.",
    "..WWWW..",
]

def frame(idx, cmd, data):
    crc = (idx + cmd + sum(data)) & 0xFF
    length = len(data) + 3
    return [0xAA, 0x55, length & 0xFF, length >> 8, idx, cmd] + data + [crc, 0x55, 0xAA]

px = []
for y, fila in enumerate(BALON):
    for x, c in enumerate(fila):
        if c != ".":
            px += [(x << 3) | y, BLANCO & 0xFF, BLANCO >> 8]

dibujar = frame(PANTALLA, 0x30, [len(px) // 3] + px)
limpiar = frame(PANTALLA, 0xE4, [])

inicio = [
    frame(0xFF, 0xFE, [0x00]),          # enumerar la cadena
    frame(PANTALLA, 0x10, [0]),         # modo pixeles
]

words = []
def agregar(frames, fin_paso=False, fin_todo=False):
    for n, f in enumerate(frames):
        for j, b in enumerate(f):
            w = b
            if j == len(f) - 1:
                w |= 0x100                       # fin de trama
                if n == len(frames) - 1:
                    if fin_todo: w |= 0x400      # fin de la animacion
                    elif fin_paso: w |= 0x200    # pausa entre pasos
            words.append(w)

agregar(inicio)
agregar([limpiar, dibujar], fin_paso=True)   # balon
agregar([limpiar], fin_paso=True)            # apagado
agregar([dibujar], fin_paso=True)            # balon
agregar([limpiar], fin_paso=True)            # apagado
agregar([dibujar], fin_todo=True)            # balon (se queda)

assert len(words) <= 512
with open("frames.hex", "w") as fh:
    for w in words:
        fh.write("%03X\n" % w)
print("bytes en total:", len(words))
