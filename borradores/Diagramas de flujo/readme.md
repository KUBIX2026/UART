## 1. Diagramas de caja negra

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

## 2. Diagrama de flujo 


```mermaid
flowchart TD
    A(["SEND BYTE"]) --> B["TX = 1<br/>DONE_T = 0<br/>count = 0, bit = 0"]

    B --> C{"INIT_T == 1?"}

    C -->|NO| B
    C -->|SI| D["data_reg = DATA_IN"]

    D --> E["TX = 0 (bit de inicio)<br/>count++"]

    E --> F{"count == CPB?"}
    F -->|NO| E
    F -->|SI| G["count = 0"]

    G --> H["TX = data_reg[bit]<br/>count++"]

    H --> I{"count == CPB?"}
    I -->|NO| H
    I -->|SI| J["count = 0"]

    J --> K{"bit == 7?"}

    K -->|NO| L["bit++"]
    L --> H

    K -->|SI| M["TX = 1 (bit de parada)<br/>count++"]

    M --> N{"count == CPB?"}
    N -->|NO| M
    N -->|SI| O["DONE_T = 1"]

    O --> B

    style A fill:#eeeaff,stroke:#8b7bd1,stroke-width:1.5px
    style B fill:#eeeaff,stroke:#a78bfa
    style D fill:#eeeaff,stroke:#a78bfa
    style E fill:#eeeaff,stroke:#a78bfa
    style G fill:#eeeaff,stroke:#a78bfa
    style H fill:#eeeaff,stroke:#a78bfa
    style J fill:#eeeaff,stroke:#a78bfa
    style L fill:#eeeaff,stroke:#a78bfa
    style M fill:#eeeaff,stroke:#a78bfa
    style O fill:#eeeaff,stroke:#a78bfa
    style C fill:#eeeaff,stroke:#a78bfa
    style F fill:#eeeaff,stroke:#a78bfa
    style I fill:#eeeaff,stroke:#a78bfa
    style K fill:#eeeaff,stroke:#a78bfa
    style N fill:#eeeaff,stroke:#a78bfa
```

## 3. Diagramas de bloques

```mermaid
flowchart LR
    INIT["INIT_T"] --> CTRL["CTRL<br/>(máquina de estados)"]

    CTRL --> DONE["DONE_T"]

    CTRL -->|RST_C, INC_C| COUNT["count_clk<br/>(contador de baudios)"]

    COUNT --> COMP_C["comp<br/>count_clk == CPB"]

    COMP_C -->|Z| CTRL
    COMP_C -->|Z| BIT["bit_idx[2:0]<br/>(contador de bits)"]

    CTRL -->|RST_B, INC_B| BIT

    BIT --> COMP_B["comp<br/>bit_idx == 7"]

    COMP_B -->|B| CTRL

    CTRL -->|LOAD| REG["data_reg[7:0]"]

    DATA["DATA_IN[7:0]"] --> REG

    CTRL -->|SEL_TX| MUX["mux_out<br/>SEL_TX = 0: 1<br/>SEL_TX = 1: 0<br/>SEL_TX = 2: data_reg[bit_idx]"]

    BIT --> MUX
    REG --> MUX

    MUX --> TX["TX"]

    style CTRL fill:#eeeaff,stroke:#a78bfa,stroke-width:2px
    style COUNT fill:#eeeaff,stroke:#a78bfa
    style COMP_C fill:#eeeaff,stroke:#a78bfa
    style BIT fill:#eeeaff,stroke:#a78bfa
    style COMP_B fill:#eeeaff,stroke:#a78bfa
    style REG fill:#eeeaff,stroke:#a78bfa
    style MUX fill:#eeeaff,stroke:#a78bfa
    style INIT fill:#eeeaff,stroke:#a78bfa
    style DONE fill:#eeeaff,stroke:#a78bfa
    style DATA fill:#eeeaff,stroke:#a78bfa
    style TX fill:#eeeaff,stroke:#a78bfa
```

## 4. Receptor (UART RX)

El receptor espera el bit de inicio, se ubica en la mitad de cada bit y lee el valor de `RX` en ese punto, porque es donde la señal es más estable.

- `CPB` = ciclos de reloj por bit = 27 MHz / 115200 ≈ 234
- `CPB/2` = media duración de un bit ≈ 117
- Los bits llegan del menos significativo (bit 0) al más significativo (bit 7).

### 4.1 Diagrama de flujo

```mermaid
flowchart TD
    A(["RECEIVE BYTE"]) --> B["BUSY = 0<br/>DONE_R = 0<br/>count = 0, bit = 0"]

    B --> C{"RX == 0?<br/>(bit de inicio)"}
    C -->|NO| B
    C -->|SI| D["BUSY = 1<br/>count++"]

    D --> E{"count == CPB/2?"}
    E -->|NO| D
    E -->|SI| F{"RX == 0?"}

    F -->|"NO (ruido)"| B
    F -->|SI| G["count = 0"]

    G --> H["count++"]
    H --> I{"count == CPB?"}
    I -->|NO| H
    I -->|SI| J["data_reg = {RX, data_reg[7:1]}<br/>(guarda el bit)<br/>count = 0"]

    J --> K{"bit == 7?"}
    K -->|NO| L["bit++"]
    L --> H

    K -->|SI| M["count++"]
    M --> N{"count == CPB?"}
    N -->|NO| M
    N -->|SI| O{"RX == 1?<br/>(bit de parada)"}

    O -->|"NO (error de trama)"| B
    O -->|SI| P["DATA_OUT = data_reg<br/>DONE_R = 1"]

    P --> B

    classDef paso fill:#eeeaff,stroke:#a78bfa
    classDef inicio fill:#eeeaff,stroke:#8b7bd1,stroke-width:1.5px
    class A inicio
    class B,C,D,E,F,G,H,I,J,K,L,M,N,O,P paso
```

### 4.2 Diagrama de bloques

```mermaid
flowchart LR
    RXIN["RX"] --> SYNC["sincronizador<br/>(2 flip-flops)"]
    SYNC -->|rx_s| CTRL["CTRL<br/>(máquina de estados)"]
    SYNC -->|rx_s| REG["data_reg[7:0]<br/>(registro de desplazamiento)"]

    CTRL --> BUSY["BUSY"]
    CTRL --> DONE["DONE_R"]

    CTRL -->|RST_C, INC_C| COUNT["count_clk<br/>(contador de baudios)"]

    COUNT --> COMP_H["comp<br/>count_clk == CPB/2"]
    COUNT --> COMP_C["comp<br/>count_clk == CPB"]

    COMP_H -->|H| CTRL
    COMP_C -->|Z| CTRL

    CTRL -->|RST_B, INC_B| BIT["bit_idx[2:0]<br/>(contador de bits)"]
    BIT --> COMP_B["comp<br/>bit_idx == 7"]
    COMP_B -->|B| CTRL

    CTRL -->|SHIFT| REG
    REG --> OUT["DATA_OUT[7:0]<br/>(registro de salida)"]
    CTRL -->|LOAD| OUT

    classDef bloque fill:#eeeaff,stroke:#a78bfa
    classDef control fill:#eeeaff,stroke:#a78bfa,stroke-width:2px
    class CTRL control
    class RXIN,SYNC,REG,BUSY,DONE,COUNT,COMP_H,COMP_C,BIT,COMP_B,OUT bloque
```

Señales de control que genera `CTRL`:

| Señal | Qué hace |
|---|---|
| `RST_C`, `INC_C` | Reinician o incrementan el contador de baudios |
| `RST_B`, `INC_B` | Reinician o incrementan el contador de bits |
| `SHIFT` | Guarda el bit leído en `data_reg` (desplaza a la derecha) |
| `LOAD` | Copia `data_reg` a `DATA_OUT` cuando el byte llegó bien |

El sincronizador evita errores porque `RX` llega de afuera y no va al ritmo del reloj de la FPGA.
