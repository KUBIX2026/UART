
# Diagramas del sistema 
En esta sección se presentan los diagramas que describen el diseño del módulo UART, encargado de la comunicación entre la FPGA y la pantalla M5Stack Chain RGB. A través de ellos se explica, paso a paso, cómo se envía y se recibe cada byte de información.

La comunicación se realiza a **115200 baudios** en formato **8N1** (8 bits de datos, sin paridad y 1 bit de parada), usando el reloj de **27 MHz** de la FPGA. Con esto, cada bit dura aproximadamente **234 ciclos de reloj** (`CPB`).

Los diagramas se organizan de lo general a lo particular:

1. **Diagramas de caja negra:** muestran el módulo como un bloque cerrado, con sus entradas y salidas, sin entrar en detalle de su funcionamiento interno.
2. **Diagramas de flujo:** describen la secuencia de pasos que sigue el transmisor (TX) para enviar un byte y el receptor (RX) para recibirlo: bit de inicio, 8 bits de datos y bit de parada.
3. **Diagramas de bloques:** presentan la arquitectura interna del hardware: la máquina de estados que controla el proceso, los contadores de tiempo y de bits, los registros de datos y las señales que los conectan.

## Diagrama caja negra
<img width="642" height="681" alt="Diagrama de caja negra  drawio" src="https://github.com/user-attachments/assets/60cc3286-09a8-4dab-adef-174f2ac1ea9d" />

<img width="762" height="312" alt="caja negra sistema  drawio" src="https://github.com/user-attachments/assets/18bb89c2-615c-418c-b1ef-d84be86913f7" />




### Caja negra – Transmisor (UART TX)
Este diagrama muestra el transmisor como un bloque cerrado. Recibe el reloj (`CLK`), el reinicio (`RST`), la orden de enviar (`Start`) y el byte a transmitir (`Data_in`). Como salida entrega la línea serial (`Tx`), la señal `busy`, que indica que está enviando, y `done`, que avisa que terminó.

### Caja negra – Receptor (UART RX)
Este diagrama muestra el receptor como un bloque cerrado. A partir del reloj, el reinicio y la línea serial (`Rx`), entrega el byte recibido (`Data_out`), la señal `busy` mientras recibe y `done` cuando el byte llegó completo.

## Digramas de flujo 
<img width="529" height="1522" alt="Diagrama de flujo drawio" src="https://github.com/user-attachments/assets/bca522ee-9fab-4054-8c22-d16ea3508d90" />

Describe los pasos para enviar un byte. En reposo, la línea permanece en 1. Al recibir la orden de envío, el transmisor pone el bit de inicio en 0, luego envía los 8 bits de datos uno por uno y termina con el bit de parada en 1. Cada bit se mantiene durante `CPB` ciclos de reloj.

## Diagramas de bloques 
<img width="1272" height="739" alt="Diagrama de bloques  drawio" src="https://github.com/user-attachments/assets/17fc0aeb-db55-44f7-b705-6a6c8cab850f" />

Presenta la estructuta interna del transmisor. Una máquina de estados (`CTRL`) coordina todo: el contador de baudios mide la duración de cada bit, el contador de bits lleva la cuenta de los 8 datos, el registro guarda el byte y el multiplexor elige qué valor sale por `TX` (reposo, inicio o dato).

## Diagrama de estados 
<img width="532" height="1142" alt="Diagrama de estados drawio" src="https://github.com/user-attachments/assets/0b130798-4cb7-46c3-809d-3014a1c403d2" />

## Datapath 
<img width="1100" height="486" alt="Datapath drawio" src="https://github.com/user-attachments/assets/b5bf465e-96a9-4d6c-b201-a4a1e63180e7" />

