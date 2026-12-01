## 1. Diagrama de flujo alto nivel

<img width="457" height="822" alt="Diiagrama de alto nivel drawio" src="https://github.com/user-attachments/assets/88e2e5b1-a76b-4185-8cb2-a6c52729ddab" />

https://app.diagrams.net/#G19qfT_Q6RILMO-Q5b0wqX86SVoXaOM9mz#%7B%22pageId%22%3A%22kFR_IakVobOjuWFXO5UI%22%7D


## 2. Diagrama de flujo bajo nivel 

<img width="1033" height="1226" alt="IMG_20261027_055616" src="https://github.com/user-attachments/assets/f7ad405b-bc97-4791-9761-45765be5bb98" />

https://app.diagrams.net/#G1gHrmP_RaB_9LmWl1FmsUWOWBrPjck9kX#%7B%22pageId%22%3A%22sy22FyMqmS826iZkHVbJ%22%7D

## 3. Diagramas de caja negra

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


<img width="800" height="300" alt="Diagramas uart drawio" src="https://github.com/user-attachments/assets/6b09d11b-e4ad-434a-8af0-473fdccda05b" />
