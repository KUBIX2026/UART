PANTALLA = 1            # en que pantalla de la cadena se muestra (1, 2, 3 o 4)

COLOR = {
    "W": 0xFFFF,   # blanco
    "Y": 0xFFE0,   # amarillo
    "O": 0xFD20,   # naranja
    "R": 0xF800,   # rojo
}

# La explosion: 4 cuadros que crecen y se apagan
CUADROS = [
    [
        "........",
        "........",
        "........",
        "...YY...",
        "...YY...",
        "........",
        "........",
        "........",
    ],
    [
        "........",
        "...O....",
        "..OYYO..",
        ".OYWWYO.",
        ".OYWWYO.",
        "..OYYO..",
        "...O....",
        "........",
    ],
    [
        ".R.OO.R.",
        "..ROOR..",
        "ROYYYYOR",
        ".OYWWYO.",
        ".OYWWYO.",
        "ROYYYYOR",
        "..ROOR..",
        ".R.OO.R.",
    ],
    [
        "R..O...R",
        "..R..O..",
        ".O....R.",
        "...R...O",
        "O...R...",
        ".R...O..",
        "..O..R.O",
        "R...O...",
    ],
]

def frame(idx, cmd, data):
    crc = (idx + cmd + sum(data)) & 0xFF
    length = len(data) + 3
    return [0xAA, 0x55, length & 0xFF, length >> 8, idx, cmd] + data + [crc, 0x55, 0xAA]

def pixeles(cuadro):
    px = []
    for y, fila in enumerate(cuadro):
        for x, c in enumerate(fila):
            if c != ".":
                col = COLOR[c]
                px += [(x << 3) | y, col & 0xFF, col >> 8]
    return frame(PANTALLA, 0x30, [len(px) // 3] + px)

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
                    elif fin_paso: w |= 0x200    # pausa entre cuadros
            words.append(w)

agregar(inicio)
for c in CUADROS:
    agregar([frame(PANTALLA, 0xE4, []), pixeles(c)], fin_paso=True)
agregar([frame(PANTALLA, 0xE4, [])], fin_todo=True)   # apagar al final

assert len(words) <= 512
with open("frames.hex", "w") as fh:
    for w in words:
        fh.write("%03X\n" % w)
print("bytes en total:", len(words))
