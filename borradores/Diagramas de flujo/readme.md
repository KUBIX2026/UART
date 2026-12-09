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

## 2. Diagrama de flujo alto nivel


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


<img width="457" height="822" alt="Diiagrama de alto nivel drawio" src="https://github.com/user-attachments/assets/88e2e5b1-a76b-4185-8cb2-a6c52729ddab" />

https://app.diagrams.net/#G19qfT_Q6RILMO-Q5b0wqX86SVoXaOM9mz#%7B%22pageId%22%3A%22kFR_IakVobOjuWFXO5UI%22%7D


## 3. Diagrama de flujo bajo nivel 

<img width="1033" height="1226" alt="IMG_20261027_055616" src="https://github.com/user-attachments/assets/f7ad405b-bc97-4791-9761-45765be5bb98" />

https://app.diagrams.net/#G1gHrmP_RaB_9LmWl1FmsUWOWBrPjck9kX#%7B%22pageId%22%3A%22sy22FyMqmS826iZkHVbJ%22%7D



