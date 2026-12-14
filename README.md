# UART: Caracteres y interacciones en la pantalla M5Stack.
Transmisor UART (Universal Asynchronous Receiver-Transmitter) implementado en Verilog e integrado como periférico mapeado en memoria (MMIO) dentro del SoC FemtoRV32 (0x00400000 – 0x0040FFFF). Su función principal es enviar por una línea serial (TX, 115200 baudios, formato 8N1) los comandos que muestran los caracteres e interacciones con los diferentes juegos (Pong, carrito, Snake y Space Invaders).

Proyecto *videojuego kubix* - Electronica Digital 1. *Equipo UART_M5STACK*

El presente repositorio contiene el diseño de la comunicaciòn **UART** entre las interacciones para la construcciòn del videojuego, en este caso entre la placa de desarrollo y FPGA y la pantalla auxiliar *M5STACK chain rgb* (matriz led 8x8). En este caso se arman las tramas de comandos de las pantallas y se envìan por un pin de transmisiòn (tx) para poder mostrar caracteres que se reflejan a raìza de las interacciones del usuario con el videojuego, varias de estos caracteres presentados son animaciones que pueden variar o no segùn el videojuego (gol, explosiòn,copa etc.).


| Parámetro | Valor |
|---|---|
| FPGA | Gowin GW2A-LV18PG256 (GW2A-18) |
| Frecuencia | 27 MHz |
| Velocidad UART | 115200 baudios, 8 bits, sin paridad, 1 bit de parada (8N1) |
| Ciclos por bit (`CPB`) | 27 000 000 / 115 200 ≈ 234 |
| Pantalla | M5Stack Chain RGB, 8 × 8 LEDs WS2812E, colores RGB565 |
| Lenguaje | Verilog (hardware) Python (generación de tramas) C(Compilado) |

---

---

## Tabla de contenido

1. [Fundamentos del protocolo UART](#1-Fundamentos-del-protocolo-uart)
2. [Pantalla M5Stack Chain RGB](#2-pantalla-m5stack-chain-rgb)
3. [Diseño del sistema](#3-diseño-del-sistema)
4. [Implementación](#4-implementación)
5. [Animaciones del videojuego](#5-animaciones-del-videojuego)
6. [Cómo compilar y cargar](#6-cómo-compilar-y-cargar)
7. [Estructura del repositorio](#7-estructura-del-repositorio)
8. [Bibliografía](#8-bibliografía)

---

## 1. Fundamentos del protocolo uart
El protocolo UART (*Universal Asynchronous Receiver/Transmitter*) es un protocolo serial **asincrono** es decir: no comparte reloj entre emisor y receptor, asì que ambos deben acordar la misma velocidad (baudios). Cada byte viaje en una trama.

comunicacion uart

## 2. Pantallas M5STACK chain rgb 
Matriz de 8x8 leds rgb con un microcontrolador interno (STM32G031) que recibe comandos mediante el protocolo de comunicaciòn UART. Son pantallas en las cuales se pueden conectar en cadena segùn la necesidad, ya que cada una se identifica por un nùmero index.


## 3. Diseño del sistema 
Aquí tienes una descripción que puedes pegar debajo del título **3. Diseño del sistema**:

```markdown
El sistema está formado por tres partes principales:

- **Controlador principal:** genera la lógica del videojuego y envía los comandos a las pantallas.
- **Módulo de comunicación UART:** convierte cada byte en una trama serial (bit de inicio, 8 bits de datos y bit de parada) y la transmite a la velocidad acordada (baudios).
- **Pantallas M5STACK Chain RGB:** reciben los comandos, identifican a qué pantalla van dirigidos por su número *index* y encienden los LEDs de la matriz 8x8.

Las pantallas se conectan en cadena, por lo que el mismo cable de datos pasa de una a otra. En los diagramas se muestra el diagrama de bloques del sistema y el flujo de envío de datos.

[Ver diagramas](./Diagramas%20)
```

Si tu proyecto usa algo específico (por ejemplo, una FPGA o un microcontrolador en particular), dime cuál y ajusto el texto.

**Un detalle:** en la sección 1 aparece el texto "comunicacion uart" suelto. Eso suele pasar cuando una imagen no carga. Revisa que la ruta de la imagen esté bien escrita.

[Ver diagramas](https://github.com/KUBIX2026/UART/tree/main/Diagramas%20)
## 4. Implementaciòn 
## 5. Animaciones del videojuego 
## 6. Compilaciòn y carga 
## 7. Estructura del repositorio 
## 8. Bibliografìa

