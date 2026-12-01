## 1. Diagrama de flujo alto nivel

<img width="457" height="822" alt="Diiagrama de alto nivel drawio" src="https://github.com/user-attachments/assets/88e2e5b1-a76b-4185-8cb2-a6c52729ddab" />

https://app.diagrams.net/#G19qfT_Q6RILMO-Q5b0wqX86SVoXaOM9mz#%7B%22pageId%22%3A%22kFR_IakVobOjuWFXO5UI%22%7D


## 2. Diagrama de flujo bajo nivel 

<img width="1033" height="1226" alt="IMG_20261027_055616" src="https://github.com/user-attachments/assets/f7ad405b-bc97-4791-9761-45765be5bb98" />

https://app.diagrams.net/#G1gHrmP_RaB_9LmWl1FmsUWOWBrPjck9kX#%7B%22pageId%22%3A%22sy22FyMqmS826iZkHVbJ%22%7D

## 3. Diagrama de caja negra 

flowchart LR
    subgraph EN["ENTRADAS"]
        direction TB
        CLK["CLK"]
        RST["RST"]
        START["Start"]
        DATA["Data_in"]
    end

    UART["UART TX"]

    subgraph SA["SALIDAS"]
        direction TB
        TX["Tx"]
        BUSY["busy"]
        DONE["done"]
    end

    CLK --> UART
    RST --> UART
    START --> UART
    DATA --> UART

    UART --> TX
    UART --> BUSY
    UART --> DONE

    style EN fill:#f0fff4,stroke:#86efac,stroke-width:2px
    style SA fill:#eff6ff,stroke:#818cf8,stroke-width:2px
    style UART fill:#ffffff,stroke:#ef4444,stroke-width:2px


<img width="800" height="300" alt="Diagramas uart drawio" src="https://github.com/user-attachments/assets/6b09d11b-e4ad-434a-8af0-473fdccda05b" />
