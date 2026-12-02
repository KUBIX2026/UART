PANTALLA = 1            # en que pantalla de la cadena se muestra (1, 2, 3 o 4)
AMARILLO = 0xFFE0

COPA = [
    "01111110",
    "11111111",
    "10111101",
    "10111101",
    "01111110",
    "00111100",
    "00011000",
    "00111100",
]

def frame(idx, cmd, data):
    crc = (idx + cmd + sum(data)) & 0xFF
    length = len(data) + 3
    return [0xAA, 0x55, length & 0xFF, length >> 8, idx, cmd] + data + [crc, 0x55, 0xAA]

px = []
for y, row in enumerate(COPA):
    for x, c in enumerate(row):
        if c == "1":
            px += [(x << 3) | y, AMARILLO & 0xFF, AMARILLO >> 8]

inicio = [
    frame(0xFF, 0xFE, [0x00]),          # enumerar la cadena
    frame(PANTALLA, 0x10, [0]),         # modo pixeles
    frame(PANTALLA, 0xE4, []),          # limpiar
]
dibujo = [frame(PANTALLA, 0x30, [len(px) // 3] + px)]

words = []
def agregar(frames, ultimo=False):
    for n, f in enumerate(frames):
        for j, b in enumerate(f):
            w = b
            if j == len(f) - 1:
                w |= 0x100
                if ultimo and n == len(frames) - 1:
                    w |= 0x200
            words.append(w)

agregar(inicio)
INICIO_DIBUJO = len(words)
agregar(dibujo, ultimo=True)

assert INICIO_DIBUJO == 29, INICIO_DIBUJO
assert len(words) <= 512
with open("frames.hex", "w") as fh:
    for w in words:
        fh.write("%03X\n" % w)
print("bytes en total:", len(words))
