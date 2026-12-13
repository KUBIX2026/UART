# UART: Caracteres y interacciones en la pantalla M5Stack.

Proyecto *videojuego kubix* - Electronica Digital 1. *Equipo UART_M5STACK*

El presente repositorio contiene el diseño de la comunicaciòn **UART** entre las interacciones para la construcciòn del videojuego, en este caso entre la placa de desarrollo y FPGA y la pantalla auxiliar *M5STACK chain rgb* (matriz led 8x8). En este caso se arman las tramas de comandos de las pantallas y se envìan por un pin de transmisiòn (tx) para poder mostrar caracteres que se reflejan a raìza de las interacciones del usuario con el videojuego, varias de estos caracteres presentados son animaciones que pueden variar o no segùn el videojuego (gol, explosiòn,copa etc.).
