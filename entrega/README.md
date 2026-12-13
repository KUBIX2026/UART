# Entrega final — Transmisor UART para la pantalla M5Stack Chain RGB

Proyecto *Videojuego Kubix* — Electrónica Digital 1. **Equipo UART_M5STACK.**

El diseño envía por UART las tramas de comandos de la pantalla **M5Stack Chain RGB** (matriz LED 8×8) para mostrar la animación **"gol"** del videojuego. Las tramas están guardadas en una ROM (`frames.hex`) y se transmiten byte a byte con un transmisor UART 8N1 a 115200 baudios.

| Parámetro | Valor |
|---|---|
| Reloj (`CLK`) | 27 MHz |
| Velocidad | 115200 baudios, 8 bits de datos, sin paridad, 1 bit de parada (8N1) |
| `CPB` (ciclos por bit) | 27 000 000 / 115 200 ≈ **234** |
| Módulo superior | `m5stack_gol` |

---

## 1. Estructura de la entrega

```text
entrega/
├── README.md
├── codigo_verilog_testbench_waveform/
│   ├── Makefile
│   ├── comp.v        comp_TB.v        comp_sim.gtkw        comp.svg
│   ├── count_clk.v   count_clk_TB.v   count_clk_sim.gtkw   count_clk.svg
│   ├── count_bit.v   count_bit_TB.v   count_bit_sim.gtkw   count_bit.svg
│   ├── data_reg.v    data_reg_TB.v    data_reg_sim.gtkw    data_reg.svg
│   ├── mux_tx.v      mux_tx_TB.v      mux_tx_sim.gtkw      mux_tx.svg
│   ├── ctrl_tx.v     ctrl_tx_TB.v     ctrl_tx_sim.gtkw     ctrl_tx.svg
│   ├── uart_tx.v     uart_tx_TB.v     uart_tx_sim.gtkw     uart_tx.svg
│   ├── m5stack_gol.v m5stack_gol_TB.v m5stack_gol_sim.gtkw m5stack_gol.svg
│   ├── frames.hex    (ROM con las tramas de la animación)
│   └── gen.py        (genera frames.hex)
└── diagramas_flujo_bloques_estados/
    └── (diagramas de flujo, bloques y estados en .png y .pdf)
```

---

## 2. Jerarquía de módulos

```text
m5stack_gol                 módulo superior: ROM de tramas + unidad de control
└── uart_tx (tx0)           transmisor UART 8N1
    ├── ctrl_tx   (ctrl)    unidad de control (máquina de estados)
    ├── count_clk (cnt_clk) contador de baudios
    ├── comp      (comp_c)  Z = (count_clk == CPB-1)
    ├── count_bit (cnt_bit) contador de bits, bit_idx[2:0]
    ├── comp      (comp_b)  B = (bit_idx == 7)
    ├── data_reg  (dreg)    registro del byte, data_reg[7:0]
    └── mux_tx    (mux)     multiplexor de la salida TX
```

### 2.1 Entradas y salidas

**`m5stack_gol`**

| Señal | Dirección | Ancho | Descripción |
|---|---|---|---|
| `CLK` | entrada | 1 | Reloj de 27 MHz |
| `RST` | entrada | 1 | Reinicio síncrono, activo en 1 |
| `KEY_N` | entrada | 1 | Botón "gol", activo en 0 |
| `TX` | salida | 1 | Línea UART hacia la pantalla |

Parámetros: `CPB = 234`, `T_INICIO = 24'hFFFFFF` (≈0.6 s), `T_GAP = 270000` (≈10 ms entre tramas), `T_PAUSA = 24'h7FFFFF` (≈0.3 s entre pasos).

**`uart_tx`**

| Señal | Dirección | Ancho | Descripción |
|---|---|---|---|
| `CLK` | entrada | 1 | Reloj |
| `RST` | entrada | 1 | Reinicio |
| `INIT_T` | entrada | 1 | Inicia la transmisión de `DATA_IN` |
| `DATA_IN` | entrada | 8 | Byte a enviar |
| `TX` | salida | 1 | Línea serial |
| `BUSY` | salida | 1 | En 1 mientras transmite |
| `DONE_T` | salida | 1 | Pulso de un ciclo al terminar el byte |

### 2.2 Señales de control de `ctrl_tx`

| Señal | Destino | Función |
|---|---|---|
| `RST_C`, `INC_C` | `count_clk` | Reiniciar / incrementar el contador de baudios |
| `RST_B`, `INC_B` | `count_bit` | Reiniciar / incrementar el contador de bits |
| `LOAD` | `data_reg` | Cargar `DATA_IN` en `data_reg` |
| `SEL_TX[1:0]` | `mux_tx` | 0 → `TX = 1`, 1 → `TX = 0`, 2 → `TX = data_reg[bit_idx]` |
| `Z` | desde `comp_c` | Fin de un bit (`count_clk == CPB-1`) |
| `B` | desde `comp_b` | Último bit de datos (`bit_idx == 7`) |

---

## 3. Máquinas de estados

### 3.1 `ctrl_tx` (transmisor UART)

| Estado | Código | Transición | Salidas |
|---|---|---|---|
| `IDLE` (inicial) | 0 | `INIT_T = 1` → `START` | `SEL_TX = 0` (TX = 1), `BUSY = 0`, `RST_C = 1`, `RST_B = 1`, `LOAD = INIT_T` |
| `START` | 1 | `Z = 1` → `DATA` | `SEL_TX = 1` (TX = 0), `BUSY = 1`, `INC_C = 1`, `RST_C = Z` |
| `DATA` | 2 | `Z = 1` y `B = 1` → `STOP` | `SEL_TX = 2` (TX = `data_reg[bit_idx]`), `BUSY = 1`, `INC_C = 1`, `RST_C = Z`, `INC_B = Z·B'` |
| `STOP` | 3 | `Z = 1` → `DONE` | `SEL_TX = 0` (TX = 1), `BUSY = 1`, `INC_C = 1`, `RST_C = Z` |
| `DONE` | 4 | siempre → `IDLE` | `SEL_TX = 0`, `BUSY = 1`, **`DONE_T = 1`** |

### 3.2 `m5stack_gol` (lectura de la ROM y envío de tramas)

| Estado | Código | Transición | Acción |
|---|---|---|---|
| `S_IDLE` (inicial) | 0 | (`first` y `cnt == T_INICIO`) o botón → `S_FETCH` | `cnt++`; al salir: `addr = 0`, `first = 0` |
| `S_FETCH` | 1 | siempre → `S_LATCH` | espera la lectura de la ROM (`word = rom[addr]`) |
| `S_LATCH` | 2 | siempre → `S_BUSY` | `DATA_IN = word[7:0]`, `INIT_T = 1` |
| `S_BUSY` | 3 | `DONE_T = 1` y: `word[10]` → `S_IDLE`; `word[9]` → `S_PAUSE`; `word[8]` → `S_GAP`; si no → `S_FETCH` | `addr++` (excepto al terminar la animación) |
| `S_GAP` | 4 | `cnt == T_GAP` → `S_FETCH` | `cnt++` (≈10 ms entre tramas) |
| `S_PAUSE` | 5 | `cnt == T_PAUSA` → `S_FETCH` | `cnt++` (≈0.3 s entre pasos) |

Formato de cada palabra de la ROM (11 bits): `word[7:0]` = byte, `word[8]` = fin de trama, `word[9]` = fin de paso, `word[10]` = fin de la animación.

---

## 4. Cómo ejecutar

Requisitos: Icarus Verilog, GTKWave, Yosys y `netlistsvg`.

```bash
cd entrega/codigo_verilog_testbench_waveform
make sim            # simulación RTL del diseño completo + GTKWave
make sim_post_syn   # síntesis con Yosys + simulación de la netlist (genera synth.log)
make svg            # genera los .svg de todos los módulos
```

Para simular un módulo en particular:

```bash
make sim TARGET=uart_tx
make sim_post_syn TARGET=uart_tx
```

`make test` corre los testbenches de los 8 módulos sin abrir GTKWave.

---

## 5. Resultados

### 5.1 Testbenches

Todos los testbenches son autoverificables: comparan las salidas con el valor esperado e imprimen `OK` o el número de errores.

| Testbench | Qué comprueba | RTL | Post-síntesis |
|---|---|---|---|
| `comp_TB` | `EQ = 1` solo cuando `IN = 233` | OK | OK |
| `count_clk_TB` | Reinicio, conteo hasta 233, retención con `INC_C = 0` | OK | OK |
| `count_bit_TB` | Conteo de 0 a 7, vuelta a 0, reinicio con `RST_B` | OK | OK |
| `data_reg_TB` | Carga solo con `LOAD = 1`, retención, reinicio | OK | OK |
| `mux_tx_TB` | `SEL_TX = 0, 1, 2` y los 8 valores de `bit_idx` | OK | OK |
| `ctrl_tx_TB` | Secuencia `IDLE → START → DATA (×8) → STOP → DONE → IDLE` y salidas en cada estado | OK | OK |
| `uart_tx_TB` | Envía `0xAA`, `0x55` y `0x3C`; un receptor de prueba muestrea en la mitad de cada bit | OK | OK |
| `m5stack_gol_TB` | Presiona `KEY_N` y recibe las dos primeras tramas (20 bytes); las compara con `frames.hex` | OK | OK |

Salida de `make sim` (diseño completo):

```text
byte  0: aa
byte  1: 55
byte  2: 04
byte  3: 00
byte  4: ff
byte  5: fe
byte  6: 00
byte  7: fd
byte  8: 55
byte  9: aa  <- fin de trama
byte 10: aa
...
byte 19: aa  <- fin de trama
m5stack_gol_TB: OK
```

La advertencia `$readmemh(frames.hex): Not enough words` es esperada: la ROM tiene 512 posiciones y la animación usa 437.

### 5.2 Síntesis (Yosys, `synth -flatten`)

| Módulo | Celdas | Flip-flops |
|---|---|---|
| `uart_tx` | 95 | 24 |
| `m5stack_gol` (diseño completo, con la ROM) | 911 | 86 |

`synth.log` termina con `Found and reported 0 problems`.

---

## 6. Análisis

- **Velocidad real.** Cada bit dura `CPB = 234` ciclos de 37,04 ns, es decir 8,667 µs. La velocidad real es 27 000 000 / 234 = 115 385 baudios, un error de **+0,16 %** respecto a 115200. Un receptor UART tolera alrededor de ±2 %, así que la pantalla recibe los datos sin problema.
- **Duración de un byte.** Un byte ocupa 10 bits (inicio + 8 datos + parada) = 2340 ciclos ≈ 86,7 µs. Entre un byte y el siguiente se suman 4 ciclos de control (`DONE` y tres ciclos en `IDLE` mientras el módulo superior pasa por `S_FETCH`, `S_LATCH` y activa `INIT_T`), que son despreciables.
- **Comparación con `CPB-1`.** El contador empieza en 0, así que contar de 0 a `CPB-1` da exactamente `CPB` ciclos por bit. Si se comparara con `CPB`, cada bit duraría 235 ciclos.
- **Diseño modular.** Separar el transmisor en control (`ctrl_tx`) y camino de datos (`count_clk`, `count_bit`, `comp`, `data_reg`, `mux_tx`) permite probar cada bloque por separado. Los mismos bloques aparecen en el diagrama de bloques y en los SVG generados por Yosys.
- **Sintetizable.** La simulación de la netlist da los mismos resultados que la simulación RTL en los 8 testbenches, lo que confirma que el comportamiento no cambia después de la síntesis.
- **Uso de recursos.** La mayor parte de las celdas del diseño completo corresponde a la ROM de 437 palabras, que Yosys implementa con multiplexores (`$_MUX_`). El transmisor UART ocupa solo 95 celdas.
- **Limitaciones.** El diseño solo transmite (no lee las respuestas de la pantalla) y no usa bit de paridad. La animación está fija en `frames.hex`; para cambiarla hay que editar `gen.py` y volver a sintetizar.
