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

## 6. Diagrama de bloques – Arquitectura interna UART TX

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

    CTRL -->|SEL_TX[1:0]| MUX["mux_out<br/>SEL_TX = 0 → 1<br/>SEL_TX = 1 → 0<br/>SEL_TX = 2 → data_reg[bit_idx]"]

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




