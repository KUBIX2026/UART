# Diagramas del sistema 
En esta sección se presentan los diagramas que describen el diseño del módulo UART, encargado de la comunicación entre la FPGA y la pantalla M5Stack Chain RGB. A través de ellos se explica, paso a paso, cómo se envía y se recibe cada byte de información.

La comunicación se realiza a **115200 baudios** en formato **8N1** (8 bits de datos, sin paridad y 1 bit de parada), usando el reloj de **27 MHz** de la FPGA. Con esto, cada bit dura aproximadamente **234 ciclos de reloj** (`CPB`).

Los diagramas se organizan de lo general a lo particular:

1. **Diagramas de caja negra:** muestran el módulo como un bloque cerrado, con sus entradas y salidas, sin entrar en detalle de su funcionamiento interno.
2. **Diagramas de flujo:** describen la secuencia de pasos que sigue el transmisor (TX) para enviar un byte y el receptor (RX) para recibirlo: bit de inicio, 8 bits de datos y bit de parada.
3. **Diagramas de bloques:** presentan la arquitectura interna del hardware: la máquina de estados que controla el proceso, los contadores de tiempo y de bits, los registros de datos y las señales que los conectan.

## Diagrama caja negra

