/* Ver pantallas.h. Se incluye desde main.c (igual que los juegos). */
#include "pantallas.h"
#include <stdint.h>
extern uint64_t milliseconds();   /* ms desde el arranque (libreria femtorv32) */

/* Registros del UART (perip_uart.v): datos en +0x08, control/estado en +0x10.
 *   control (escritura): bit0 = tx_wr (arranca el envio), bit1 = rx_ack, bit2 = led
 *   estado  (lectura)  : bit9 = tx_busy
 * En la placa hay que escribir el dato y luego dar un pulso (1 y 0) al bit0.
 * El simulador del repo FemtoSoC ya envia al escribir el dato; el pulso no le afecta. */
#ifndef PANT_UART_BASE
#define PANT_UART_BASE 0x00400000u
#endif
#ifndef PANT_UART_DAT
#define PANT_UART_DAT  (*(volatile uint32_t *)(PANT_UART_BASE + 0x08u))
#define PANT_UART_CTRL (*(volatile uint32_t *)(PANT_UART_BASE + 0x10u))
#endif

/* ---------------- Protocolo Chain RGB (CHAIN_RGB_UART.pdf) ----------------
 * AA 55 | len_lo len_hi | idx cmd datos... | crc | 55 AA
 * len = datos + 3 ; crc = (idx + cmd + datos) & 0xFF                       */
#define PANT_GAP_MS 10   /* pausa entre tramas (la misma de las pruebas en la placa) */

static uint8_t pant_frame(uint8_t *q, uint8_t idx, uint8_t cmd,
                          const uint8_t *d, uint8_t n) {
  uint8_t crc = (uint8_t)(idx + cmd), k = 0;
  q[k++] = 0xAA; q[k++] = 0x55;
  q[k++] = (uint8_t)(n + 3); q[k++] = 0;
  q[k++] = idx; q[k++] = cmd;
  for (uint8_t i = 0; i < n; i++) { q[k++] = d[i]; crc = (uint8_t)(crc + d[i]); }
  q[k++] = crc; q[k++] = 0x55; q[k++] = 0xAA;
  return k;
}

/* ------------------------------- dibujos 8x8 ------------------------------ */
static uint16_t pant_color(char c) {
  switch (c) {
  case 'W': return 0xFFFF;  /* blanco */
  case 'Y': return 0xFFE0;  /* amarillo */
  case 'O': return 0xFD20;  /* naranja */
  case 'R': return 0xF800;  /* rojo */
  case 'G': return 0x07E0;  /* verde */
  default:  return 0;       /* apagado */
  }
}

typedef const char *const PantSprite[8];

static PantSprite S_COPA = {".YYYYYY.","YYYYYYYY","Y.YYYY.Y","Y.YYYY.Y",
                            ".YYYYYY.","..YYYY..","...YY...","..YYYY.."};
static PantSprite S_CALAVERA = {"..WWWW..",".WWWWWW.","WWRWWRWW","WWRWWRWW",
                                "WWWWWWWW",".WW..WW.","..WWWW..",".W.WW.W."};
static PantSprite S_MUERTA = {"..GGGG..",".GGGGGG.","G.G..G.G","GG.GG.GG",
                              "G.G..G.G","GGG..GGG","GG.GG.GG","..GGGG.."};
static PantSprite S_BALON = {"..WWWW..",".WWWWWW.","WWW..WWW","WW....WW",
                             "WW....WW","WWW..WWW",".WWWWWW.","..WWWW.."};
static PantSprite S_CARA = {"..YYYY..",".YYYYYY.","YY.YY.YY","YYYYYYYY",
                            "Y.YYYY.Y","YY..RRYY",".YYYYYY.","..YYYY.."};
static PantSprite S_EXP0 = {"........","........","........","...YY...",
                            "...YY...","........","........","........"};
static PantSprite S_EXP1 = {"........","...O....","..OYYO..",".OYWWYO.",
                            ".OYWWYO.","..OYYO..","...O....","........"};
static PantSprite S_EXP2 = {".R.OO.R.","..ROOR..","ROYYYYOR",".OYWWYO.",
                            ".OYWWYO.","ROYYYYOR","..ROOR..",".R.OO.R."};
static PantSprite S_EXP3 = {"R..O...R","..R..O..",".O....R.","...R...O",
                            "O...R...",".R...O..","..O..R.O","R...O..."};
static PantSprite S_FUE0 = {"...Y....","..YO..Y.","..OO.YO.",".OOOOOOR",
                            "ROOYYOOR","RROYYORR","RRROORRR",".RRRRRR."};
static PantSprite S_FUE1 = {"....Y...",".Y..OY..",".OY.OO..",".OOOOOO.",
                            "ROOYYOOR","RROYYORR","RRROORRR",".RRRRRR."};
static PantSprite S_FUE2 = {"..Y.....","..O.Y.Y.",".OO.OYO.","ROOOOOOO",
                            "ROOYYOOR","RROYYORR","RRRYYRRR",".RRRRRR."};

/* ------------------------------ las animaciones ---------------------------
 * Cada paso manda UNA trama y despues espera 'ms' milisegundos.            */
enum { OP_FIN, OP_ENUM, OP_MODO, OP_LIMPIAR, OP_DIBUJAR, OP_PANTALLA, OP_LENGUA };

typedef struct { uint8_t op; const char *const *spr; uint16_t ms; } PantPaso;

#define LIMPIAR(ms)      {OP_LIMPIAR, 0, ms}
#define DIBUJAR(s, ms)   {OP_DIBUJAR, s, ms}
#define PANTALLA(s, ms)  {OP_PANTALLA, s, ms}
#define LENGUA(izq, ms)  {OP_LENGUA, (const char *const *)(izq), ms}
#define FIN              {OP_FIN, 0, 0}

static const PantPaso A_INICIO[]    = {{OP_ENUM, 0, 200}, {OP_MODO, 0, 50}, FIN};
static const PantPaso A_APAGAR[]    = {LIMPIAR(0), FIN};
static const PantPaso A_EXPLOSION[] = {
  LIMPIAR(0), DIBUJAR(S_EXP0, 140), LIMPIAR(0), DIBUJAR(S_EXP1, 140),
  LIMPIAR(0), DIBUJAR(S_EXP2, 140), LIMPIAR(0), DIBUJAR(S_EXP3, 140),
  LIMPIAR(0), FIN};
static const PantPaso A_GOL[] = {
  LIMPIAR(0), DIBUJAR(S_BALON, 300), LIMPIAR(300), DIBUJAR(S_BALON, 300),
  LIMPIAR(300), DIBUJAR(S_BALON, 1200), LIMPIAR(0), FIN};
static const PantPaso A_CARITA[] = {
  LIMPIAR(0), DIBUJAR(S_CARA, 300), LENGUA(1, 300), LENGUA(0, 300),
  LENGUA(1, 300), LIMPIAR(0), FIN};
static const PantPaso A_LLAMAS[] = {
  PANTALLA(S_FUE0, 150), PANTALLA(S_FUE1, 150), PANTALLA(S_FUE2, 150),
  PANTALLA(S_FUE0, 150), PANTALLA(S_FUE1, 150), PANTALLA(S_FUE2, 150),
  PANTALLA(S_FUE0, 150), PANTALLA(S_FUE1, 150), PANTALLA(S_FUE2, 150),
  PANTALLA(S_FUE0, 150), PANTALLA(S_FUE1, 150), PANTALLA(S_FUE2, 150),
  LIMPIAR(0), FIN};
static const PantPaso A_COPA[]      = {LIMPIAR(0), DIBUJAR(S_COPA, 0), FIN};
static const PantPaso A_CALAVERA[]  = {LIMPIAR(0), DIBUJAR(S_CALAVERA, 0), FIN};
static const PantPaso A_MUERTA[]    = {LIMPIAR(0), DIBUJAR(S_MUERTA, 0), FIN};

/* ------------------------------ el motor ---------------------------------- */
static uint8_t  pant_q[256];            /* la trama que se esta enviando */
static uint16_t pant_q_len, pant_q_pos;
static uint8_t  pant_tmp[200];
static const PantPaso *pant_paso;       /* animacion en curso (0 = ninguna) */
static uint8_t  pant_i;                 /* paso actual */
static uint8_t  pant_prio;              /* prioridad de la animacion en curso */
static uint8_t  pant_fija;              /* 1: hay un estado final en pantalla */
static int8_t   pant_pend = -1;         /* evento pedido, esperando turno */
static uint8_t  pant_listo;             /* ya se enumero la cadena */
static uint32_t pant_espera;            /* ms (de milliseconds()) para el siguiente paso */

void pantallas_evento(int ev) {
  /* Prioridad: 3 apagar, 2 estados finales, 1 efectos pasajeros. */
  uint8_t prio = (ev == PANT_APAGAR) ? 3 :
                 (ev == PANT_COPA || ev == PANT_CALAVERA || ev == PANT_CARA_MUERTA) ? 2 : 1;
  if (prio < 3 && pant_fija && prio < 2)
    return;                              /* un estado final no se pisa con un efecto */
  if (pant_paso && prio < pant_prio)
    return;                              /* hay algo mas importante en curso */
  pant_pend = (int8_t)ev;
}

static const PantPaso *pant_animacion(int ev, uint8_t *prio, uint8_t *fija) {
  *prio = 1; *fija = 0;
  switch (ev) {
  case PANT_EXPLOSION:   return A_EXPLOSION;
  case PANT_GOL:         return A_GOL;
  case PANT_CARITA:      return A_CARITA;
  case PANT_LLAMAS:      return A_LLAMAS;
  case PANT_COPA:        *prio = 2; *fija = 1; return A_COPA;
  case PANT_CALAVERA:    *prio = 2; *fija = 1; return A_CALAVERA;
  case PANT_CARA_MUERTA: *prio = 2; *fija = 1; return A_MUERTA;
  default:               *prio = 3; return A_APAGAR;
  }
}

/* Arma en pant_q la trama del paso 's'. */
static void pant_armar(const PantPaso *s) {
  uint8_t n = 0, p = PANTALLA_JUEGO;
  pant_q_pos = 0;
  switch (s->op) {
  case OP_ENUM:                          /* "cuantas pantallas hay" (broadcast) */
    pant_tmp[0] = 0;
    pant_q_len = pant_frame(pant_q, 0xFF, 0xFE, pant_tmp, 1);
    break;
  case OP_MODO:                          /* modo pixeles */
    pant_tmp[0] = 0;
    pant_q_len = pant_frame(pant_q, p, 0x10, pant_tmp, 1);
    break;
  case OP_LIMPIAR:
    pant_q_len = pant_frame(pant_q, p, 0xE4, pant_tmp, 0);
    break;
  case OP_DIBUJAR:                       /* solo los pixeles encendidos */
    for (uint8_t y = 0; y < 8; y++)
      for (uint8_t x = 0; x < 8; x++) {
        char c = s->spr[y][x];
        if (c == '.') continue;
        uint16_t k = pant_color(c);
        pant_tmp[1 + 3 * n] = (uint8_t)((x << 3) | y);
        pant_tmp[2 + 3 * n] = (uint8_t)(k & 0xFF);
        pant_tmp[3 + 3 * n] = (uint8_t)(k >> 8);
        n++;
      }
    pant_tmp[0] = n;
    pant_q_len = pant_frame(pant_q, p, 0x30, pant_tmp, (uint8_t)(1 + 3 * n));
    break;
  case OP_PANTALLA:                      /* los 64 pixeles de una vez (no titila) */
    for (uint8_t y = 0; y < 8; y++)
      for (uint8_t x = 0; x < 8; x++) {
        uint16_t k = pant_color(s->spr[y][x]);
        pant_tmp[n++] = (uint8_t)(k & 0xFF);
        pant_tmp[n++] = (uint8_t)(k >> 8);
      }
    pant_q_len = pant_frame(pant_q, p, 0x31, pant_tmp, 128);
    break;
  case OP_LENGUA: {                      /* mueve la lengua: solo 4 pixeles */
    int izq = (int)(uintptr_t)s->spr;
    uint8_t off1 = (uint8_t)((izq ? 4 : 2) << 3 | 5), off2 = (uint8_t)((izq ? 5 : 3) << 3 | 5);
    uint8_t on1  = (uint8_t)((izq ? 2 : 4) << 3 | 5), on2  = (uint8_t)((izq ? 3 : 5) << 3 | 5);
    uint16_t rojo = pant_color('R');
    pant_tmp[0] = 4;
    pant_tmp[1] = off1; pant_tmp[2] = 0;  pant_tmp[3] = 0;
    pant_tmp[4] = off2; pant_tmp[5] = 0;  pant_tmp[6] = 0;
    pant_tmp[7] = on1;  pant_tmp[8] = (uint8_t)(rojo & 0xFF); pant_tmp[9]  = (uint8_t)(rojo >> 8);
    pant_tmp[10] = on2; pant_tmp[11] = (uint8_t)(rojo & 0xFF); pant_tmp[12] = (uint8_t)(rojo >> 8);
    pant_q_len = pant_frame(pant_q, p, 0x30, pant_tmp, 13);
    break; }
  default:
    pant_q_len = 0;
  }
}

void pantallas_tick(void) {
  /* 1) Si hay una trama a medias, mandar UN byte si el UART esta libre. */
  if (pant_q_pos < pant_q_len) {
    if (!(PANT_UART_CTRL & 512)) {       /* bit 9 = ocupado */
      PANT_UART_DAT = pant_q[pant_q_pos++];
      PANT_UART_CTRL = 1u;               /* pulso tx_wr: arranca el envio */
      PANT_UART_CTRL = 0u;
    }
    return;
  }

  uint32_t ahora = (uint32_t)milliseconds();

  /* 2) Primera vez: enumerar la cadena antes de cualquier efecto. */
  if (!pant_listo) {
    pant_listo = 1;
    pant_paso = A_INICIO; pant_i = 0; pant_prio = 0; pant_espera = ahora; /* prio 0: los eventos esperan su turno */
  }

  /* 3) Sin animacion en curso: tomar el evento pendiente. */
  if (!pant_paso) {
    if (pant_pend < 0) return;
    uint8_t fija;
    pant_paso = pant_animacion(pant_pend, &pant_prio, &fija);
    if (pant_prio == 3) pant_fija = 0;   /* apagar libera el estado final */
    if (fija) pant_fija = 1;
    pant_pend = -1; pant_i = 0; pant_espera = ahora;
  } else if (pant_pend >= 0 && pant_prio < 3 && pant_paso != A_INICIO) {
    /* Evento nuevo mientras corre otro: se cambia al terminar la trama actual. */
    uint8_t prio, fija;
    const PantPaso *nueva = pant_animacion(pant_pend, &prio, &fija);
    if (nueva != pant_paso && prio >= pant_prio) {
      pant_paso = nueva; pant_prio = prio; pant_i = 0; pant_espera = ahora;
      if (prio == 3) pant_fija = 0;
      if (fija) pant_fija = 1;
    }
    pant_pend = -1;
  }

  /* 4) Esperar el tiempo del paso anterior y mandar el siguiente. */
  if ((int32_t)(ahora - pant_espera) < 0) return;
  const PantPaso *s = &pant_paso[pant_i];
  if (s->op == OP_FIN) { pant_paso = 0; return; }
  pant_armar(s);
  pant_espera = ahora + s->ms + PANT_GAP_MS;
  pant_i++;
}
