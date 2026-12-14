#ifndef PANTALLAS_H
#define PANTALLAS_H
/*
 * Efectos en las pantallas M5Stack Chain RGB (8x8) conectadas por UART.
 *
 *   pantallas_evento(PANT_EXPLOSION);   <- se llama donde ocurre el evento
 *   pantallas_tick();                   <- se llama en cada vuelta del lazo principal
 *
 * Ninguna de las dos espera: el efecto avanza un poquito en cada tick, asi que
 * el juego nunca se congela.
 */
#include <stdint.h>

#ifndef PANTALLA_JUEGO
#define PANTALLA_JUEGO 1   /* pantalla de la cadena (1..4) donde salen los efectos */
#endif

enum {
  PANT_EXPLOSION,   /* Space Invaders: muere un sprite */
  PANT_GOL,         /* Pong: gol */
  PANT_CARITA,      /* Snake: come */
  PANT_CARA_MUERTA, /* Snake: muere   (se queda hasta PANT_APAGAR) */
  PANT_LLAMAS,      /* Road Fighter: choque */
  PANT_COPA,        /* victoria       (se queda hasta PANT_APAGAR) */
  PANT_CALAVERA,    /* mueren los jugadores (se queda hasta PANT_APAGAR) */
  PANT_APAGAR       /* limpia la pantalla (al empezar una partida) */
};

void pantallas_evento(int evento);
void pantallas_tick(void);

#endif
