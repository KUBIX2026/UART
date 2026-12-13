# UART: caracteres e interacciones en la pantalla M5Stack

Proyecto *Videojuego Kubix* — Electrónica Digital 1. **Equipo UART_M5STACK.**

Este repositorio contiene el diseño de la comunicación **UART** para las interacciones del videojuego, en este caso entre la placa de desarrollo con FPGA y la pantalla auxiliar **M5Stack Chain RGB** (matriz LED de 8×8). La FPGA arma las tramas de comandos de la pantalla y las envía por un pin de transmisión (`tx`) para mostrar caracteres que reflejan las interacciones del usuario con el videojuego. Varios de estos caracteres son animaciones que pueden variar según el juego (gol, explosión, copa, etc.).

| Parámetro | Valor |
|---|---|
| FPGA | Gowin GW2A-LV18PG256 (GW2A-18) |
| Reloj | 27 MHz |
| Velocidad UART | 115200 baudios, 8 bits, sin paridad, 1 bit de parada (8N1) |
| Ciclos por bit (`CPB`) | 27 000 000 / 115 200 ≈ 234 |
| Pantalla | M5Stack Chain RGB, 8 × 8 LEDs WS2812E, colores RGB565 |
| Lenguajes | Verilog (hardware), Python (generación de tramas), C (compilado) |

---

## Tabla de contenido

1. [Fundamentos del protocolo UART](#1-fundamentos-del-protocolo-uart)
2. [Pantalla M5Stack Chain RGB](#2-pantalla-m5stack-chain-rgb)
3. [Diseño del sistema](#3-diseño-del-sistema)
4. [Implementación](#4-implementación)
5. [Animaciones del videojuego](#5-animaciones-del-videojuego)
6. [Cómo compilar y cargar](#6-cómo-compilar-y-cargar)
7. [Estructura del repositorio](#7-estructura-del-repositorio)
8. [Bibliografía](#8-bibliografía)

---

## 1. Fundamentos del protocolo UART

UART (*Universal Asynchronous Receiver/Transmitter*) es un protocolo serial **asíncrono**: no comparte reloj entre emisor y receptor, así que ambos deben acordar la misma velocidad (baudios). Cada byte viaja en una trama:

```text
 reposo  inicio  b0 b1 b2 b3 b4 b5 b6 b7  parada  reposo
 ‾‾‾‾‾‾‾\______/‾‾\__/‾‾\__/‾‾\__/‾‾\__/‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾
   1       0         datos (LSB primero)     1       1
```

La explicación completa (señales, sincronización, trama, paridad y pasos de la transmisión) está en:
➡️ [`comunicacion uart/readme.md`](comunicacion%20uart/readme.md)

---

## 2. Pantalla M5Stack Chain RGB

Matriz de **8×8 LEDs RGB** con un microcontrolador interno (STM32G031) que recibe comandos por UART. Varias pantallas se pueden conectar **en cadena**, y cada una se identifica por un número (*Index*).

Cada comando se envía con esta trama:

| Campo | Bytes | Valor |
|---|---|---|
| Cabecera | 2 | `0xAA 0x55` |
| Longitud | 2 | datos + 3 (little endian) |
| Index | 1 | pantalla destino (`0xFF` = todas) |
| Comando | 1 | ver tabla |
| Datos | N | según el comando |
| CRC | 1 | (Index + Comando + Σ datos) & `0xFF` |
| Cola | 2 | `0x55 0xAA` |

Comandos más usados en el proyecto:

| Comando | Función |
|---|---|
| `0x10` | Cambiar el modo de la pantalla |
| `0x30` | Encender píxeles individuales |
| `0x34` | Mostrar un carácter |
| `0xE2` | Cambiar el brillo |
| `0xE4` | Borrar la pantalla |
| `0xFE` | Enumerar las pantallas de la cadena |

Formato de trama, CRC, colores RGB565, coordenadas, modos y la lista completa de comandos:
➡️ [`uart m5stack/readme.md`](uart%20m5stack/readme.md) — versión de caracteres
➡️ [`version_puntajes/readme.md`](version_puntajes/readme.md) — versión de puntajes, con ejemplo para pintar un número

> ⚠️ El fabricante recomienda usar el brillo alrededor del **50 %**: el brillo alto por mucho tiempo puede dañar los LEDs.

---

## 3. Diseño del sistema

### 3.1 Diagrama de flujo de alto nivel

<img width="360" alt="Diagrama de flujo alto nivel" src="https://github.com/user-attachments/assets/7e9a2ecc-3285-4da5-a4d2-b4787eff7676" />

### 3.2 Diagramas de caja negra

**Transmisor (UART TX):** recibe el byte en `Data_in` y, cuando llega `Start`, lo envía bit a bit por `Tx`.

```mermaid
flowchart LR
    subgraph EN["ENTRADAS"]
        direction TB
        A["CLK"]
        B["RST"]
        C["Start"]
        D["Data_in"]
    end

    UART["UART TX"]

    subgraph SA["SALIDAS"]
        direction TB
        E["Tx"]
        F["busy"]
        G["done"]
    end

    A --> UART
    B --> UART
    C --> UART
    D --> UART

    UART --> E
    UART --> F
    UART --> G

    style UART fill:#ffffff,stroke:#ff4444,stroke-width:2px
    style EN fill:#f0fff4,stroke:#86efac
    style SA fill:#eff6ff,stroke:#6366ff
```

**Receptor (UART RX):** lee la línea `Rx`, reconstruye el byte y lo entrega en `Data_out`.

```mermaid
flowchart LR
    subgraph EN["ENTRADAS"]
        direction TB
        A["CLK"]
        B["RST"]
        C["Rx"]
    end

    UART["UART RX"]

    subgraph SA["SALIDAS"]
        direction TB
        D["Data_out"]
        E["busy"]
        F["done"]
    end

    A --> UART
    B --> UART
    C --> UART

    UART --> D
    UART --> E
    UART --> F

    style UART fill:#ffffff,stroke:#ff4444,stroke-width:2px
    style EN fill:#f0fff4,stroke:#86efac,stroke-width:2px
    style SA fill:#eff6ff,stroke:#6366ff,stroke-width:2px
```

| Señal | Descripción |
|---|---|
| `CLK` | Reloj de 27 MHz |
| `RST` | Reinicio |
| `Start` | Orden de enviar el byte (TX) |
| `Data_in` / `Data_out` | Byte enviado / recibido |
| `Tx` / `Rx` | Línea serial |
| `busy` | En 1 mientras se envía o recibe un byte |
| `done` | Pulso que indica que el byte terminó |

### 3.3 Diagramas de flujo y de bloques (TX y RX)

En [`borradores/Diagramas de flujo/readme.md`](borradores/Diagramas%20de%20flujo/readme.md) están:

| Diagrama | Transmisor (TX) | Receptor (RX) |
|---|---|---|
| Flujo | Sección 2: envía inicio, 8 bits de datos y parada, contando `CPB` ciclos por bit | Sección 4.1: detecta el inicio, se ubica en la mitad del bit (`CPB/2`) y muestrea cada bit |
| Bloques | Sección 3: `CTRL`, contador de baudios, contador de bits, `data_reg` y multiplexor de salida | Sección 4.2: sincronizador, `CTRL`, contadores, registro de desplazamiento y `DATA_OUT` |

### 3.4 Arquitectura de bajo nivel

El camino de los datos en la versión de caracteres es:

```text
rx → UART_RX → CHAR_BUF → FONT_ROM → DISPLAY_DRV → rows[7:0] / cols[7:0]
```

| Módulo | Función |
|---|---|
| `baud_gen` | Genera los pulsos de muestreo a la velocidad UART |
| `UART_RX` | Reconstruye el byte recibido por `rx` |
| `CHAR_BUF` | Guarda el carácter recibido |
| `ROW_IDX` / `row_comp` | Recorre las filas de la matriz y detecta la última |
| `FONT_ROM` | Devuelve el patrón (glifo) de cada fila del carácter |
| `DISPLAY_DRV` | Genera las señales de filas y columnas de la matriz |
| `CTRL` | Unidad de control (máquina de estados) |

Descripción de cada módulo y de la comunicación entre ellos, con el ejemplo del carácter `A`:
➡️ [`uart m5stack/readme.md`](uart%20m5stack/readme.md#arquitectura-bajo-nivel---versión-1)

---

## 4. Implementación

Cada animación es un proyecto independiente con la misma estructura:

```text
top
 ├── ROM de tramas (frames.hex, hasta 512 palabras)
 ├── máquina de estados: lee la ROM y entrega un byte a la vez
 └── uart_tx: envía el byte por uart_tx_pin a 115200 baudios
```

- **`gen.py`** dibuja la figura en una matriz de texto de 8×8, arma las tramas de la pantalla (con su CRC) y las guarda en `frames.hex`.
- Cada palabra de `frames.hex` tiene 11 bits: los 8 bits del byte y 3 marcas:
  - bit 8 → fin de trama
  - bit 9 → pausa entre pasos de la animación
  - bit 10 → fin de la animación
- **`<nombre>.v`** contiene `uart_tx` y el módulo `top`, que lee la ROM y envía las tramas.
- **`<nombre>.cst`** asigna los pines:

| Señal | Pin | Descripción |
|---|---|---|
| `clk` | H11 | Reloj de 27 MHz |
| `uart_tx_pin` | T7 | Salida UART hacia la pantalla |
| `key_n` | T10 | Botón que dispara la animación (activo en 0) |

---

## 5. Animaciones del videojuego

Todas están en [`codigos_m5stack_videojuego/`](codigos_m5stack_videojuego/). Cada animación se muestra una vez al cargar la FPGA y se repite al presionar el botón.

| Carpeta | Evento del juego |
|---|---|
| [`gol`](codigos_m5stack_videojuego/gol) | Gol (balón parpadeando) |
| [`carita`](codigos_m5stack_videojuego/carita) | La serpiente comió |
| [`cara_muerta`](codigos_m5stack_videojuego/cara_muerta) | La serpiente muere |
| [`calavera`](codigos_m5stack_videojuego/calavera) | Jugadores muertos |
| [`llamas`](codigos_m5stack_videojuego/llamas) | Choque |
| [`explosion`](codigos_m5stack_videojuego/explosion) | Explosión |
| [`copa`](codigos_m5stack_videojuego/copa) | Copa (animación en ciclo, sin botón) |

---

## 6. Cómo compilar y cargar

Ejemplo con la animación `gol`:

```bash
cd codigos_m5stack_videojuego/gol

# 1. Generar la ROM de tramas
python3 gen.py

# 2. Síntesis
yosys -p "read_verilog gol.v; synth_gowin -top top -json gol.json"

# 3. Place and route
nextpnr-himbaechel --json gol.json --write gol_pnr.json \
  --device GW2A-LV18PG256C8/I7 --vopt family=GW2A-18 --vopt cst=gol.cst

# 4. Generar el bitstream
gowin_pack -d GW2A-18 -o gol.fs gol_pnr.json

# 5. Cargar en la FPGA
openFPGALoader -b tangprimer20k gol.fs
```

> Ajusta la tarjeta (`-b`) en `openFPGALoader` si usan otra placa con la GW2A-18.

---

## 7. Estructura del repositorio

```text
.
├── README.md                       ← este archivo
├── comunicacion uart/              ← teoría del protocolo UART
├── uart m5stack/                   ← pantalla Chain RGB y arquitectura (versión caracteres)
├── version_puntajes/               ← pantalla Chain RGB (versión puntajes)
├── borradores/
│   └── Diagramas de flujo/         ← caja negra, diagramas de flujo y de bloques TX y RX
├── codigos_m5stack_videojuego/     ← animaciones en Verilog (gol, copa, llamas, …)
├── docs/
│   ├── Bibliografia/               ← hoja de datos de la pantalla
│   └── Codigos/                    ← ejemplos de referencia del fabricante (Arduino)
└── entrega/                        ← entrega final
```

---

## 8. Bibliografía

- M5Stack, *Chain RGB — protocolo UART*: [`docs/Bibliografia/CHAIN_RGB_UART.pdf`](docs/Bibliografia/CHAIN_RGB_UART.pdf)
- Ejemplos de código de la librería `M5Chain`: [`docs/Codigos/`](docs/Codigos/)
