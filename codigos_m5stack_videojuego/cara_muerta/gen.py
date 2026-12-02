PANTALLA = 1            # en que pantalla de la cadena se muestra (1, 2, 3 o 4)

COLOR = {
    "G": 0x07E0,   # verde (como la serpiente)
}

# Cara muerta: ojos en X y boca triste
CARA = [
    "..GGGG..",
    ".GGGGGG.",
    "G.G..G.G",
    "GG.GG.GG",
    "G.G..G.G",
    "GGG..GGG",
    "GG.GG.GG",
    "..GGGG..",
]

def frame(idx, cmd, data):
    crc = (idx + cmd + sum(data)) & 0xFF
    length = len(data) + 3
    return [0xAA, 0x55, length & 0xFF, length >> 8, idx, cmd] + data + [crc, 0x55, 0xAA]

px = []
for y, fila in enumerate(CARA):
    for x, c in enumerate(fila):
        if c != ".":
            col = COLOR[c]
            px += [(x << 3) | y, col & 0xFF, col >> 8]

frames = [
    frame(0xFF, 0xFE, [0x00]),                    # enumerar la cadena
    frame(PANTALLA, 0x10, [0]),                   # modo pixeles
    frame(PANTALLA, 0xE4, []),                    # limpiar
    frame(PANTALLA, 0x30, [len(px) // 3] + px),   # dibujar la cara
]

words = []
for n, f in enumerate(frames):
    for j, b in enumerate(f):
        w = b
        if j == len(f) - 1:
            w |= 0x100                            # fin de trama
            if n == len(frames) - 1:
                w |= 0x200                        # fin de todo
        words.append(w)

assert len(words) <= 512
with open("frames.hex", "w") as fh:
    for w in words:
        fh.write("%03X\n" % w)
print("bytes en total:", len(words))
