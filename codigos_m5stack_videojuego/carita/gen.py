PANTALLA = 1            # en que pantalla de la cadena se muestra (1, 2, 3 o 4)

COLOR = {
    "Y": 0xFFE0,   # amarillo (la cara)
    "R": 0xF800,   # rojo (la lengua)
}

# Cara con la lengua a la derecha
CARA = [
    "..YYYY..",
    ".YYYYYY.",
    "YY.YY.YY",
    "YYYYYYYY",
    "Y.YYYY.Y",
    "YY..RRYY",
    ".YYYYYY.",
    "..YYYY..",
]

def frame(idx, cmd, data):
    crc = (idx + cmd + sum(data)) & 0xFF
    length = len(data) + 3
    return [0xAA, 0x55, length & 0xFF, length >> 8, idx, cmd] + data + [crc, 0x55, 0xAA]

def coord(x, y):
    return (x << 3) | y

def punto(x, y, col):
    return [coord(x, y), col & 0xFF, col >> 8]

# Dibujo completo de la cara
px = []
for y, fila in enumerate(CARA):
    for x, c in enumerate(fila):
        if c != ".":
            px += punto(x, y, COLOR[c])
cara = frame(PANTALLA, 0x30, [len(px) // 3] + px)

# Mover la lengua: solo se cambian 4 pixeles (no hace falta redibujar todo)
ROJO, NEGRO = COLOR["R"], 0x0000
def lengua(a_la_izquierda):
    if a_la_izquierda:
        p = punto(4, 5, NEGRO) + punto(5, 5, NEGRO) + punto(2, 5, ROJO) + punto(3, 5, ROJO)
    else:
        p = punto(2, 5, NEGRO) + punto(3, 5, NEGRO) + punto(4, 5, ROJO) + punto(5, 5, ROJO)
    return frame(PANTALLA, 0x30, [4] + p)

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
agregar([limpiar, cara], fin_paso=True)          # cara, lengua a la derecha
agregar([lengua(True)], fin_paso=True)           # lengua a la izquierda
agregar([lengua(False)], fin_paso=True)          # lengua a la derecha
agregar([lengua(True)], fin_paso=True)           # lengua a la izquierda
agregar([limpiar], fin_todo=True)                # apagar al final

assert len(words) <= 512
with open("frames.hex", "w") as fh:
    for w in words:
        fh.write("%03X\n" % w)
print("bytes en total:", len(words))
