PANTALLA = 1            # en que pantalla de la cadena se muestra (1, 2, 3 o 4)
REPETICIONES = 4        # cuantas veces se repite el ciclo de 3 cuadros

COLOR = {
    "Y": 0xFFE0,   # amarillo
    "O": 0xFD20,   # naranja
    "R": 0xF800,   # rojo
}

# Tres cuadros de llamas, cada uno un poco distinto para que parpadeen
CUADROS = [
    [
        "...Y....",
        "..YO..Y.",
        "..OO.YO.",
        ".OOOOOOR",
        "ROOYYOOR",
        "RROYYORR",
        "RRROORRR",
        ".RRRRRR.",
    ],
    [
        "....Y...",
        ".Y..OY..",
        ".OY.OO..",
        ".OOOOOO.",
        "ROOYYOOR",
        "RROYYORR",
        "RRROORRR",
        ".RRRRRR.",
    ],
    [
        "..Y.....",
        "..O.Y.Y.",
        ".OO.OYO.",
        "ROOOOOOO",
        "ROOYYOOR",
        "RROYYORR",
        "RRRYYRRR",
        ".RRRRRR.",
    ],
]

def frame(idx, cmd, data):
    crc = (idx + cmd + sum(data)) & 0xFF
    length = len(data) + 3
    return [0xAA, 0x55, length & 0xFF, length >> 8, idx, cmd] + data + [crc, 0x55, 0xAA]

def pantalla_completa(cuadro):
    # Los 64 pixeles, fila por fila, cada uno con 2 bytes (bajo, alto)
    datos = []
    for fila in cuadro:
        for c in fila:
            col = COLOR.get(c, 0x0000)
            datos += [col & 0xFF, col >> 8]
    return frame(PANTALLA, 0x31, datos)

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
for _ in range(REPETICIONES):
    for c in CUADROS:
        agregar([pantalla_completa(c)], fin_paso=True)
agregar([frame(PANTALLA, 0xE4, [])], fin_todo=True)    # apagar al final

assert len(words) <= 2048
with open("frames.hex", "w") as fh:
    for w in words:
        fh.write("%03X\n" % w)
print("bytes en total:", len(words))
