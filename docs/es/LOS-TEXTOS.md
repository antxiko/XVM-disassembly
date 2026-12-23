# Los textos

Todo el juego está en inglés, con sus faltas. Esto es lo que escribe, con su dirección en la ROM; la barra es un cambio de línea.

| Dirección | En pantalla | En castellano |
|---|---|---|
| 0x4AE0 | PLAYER | JUGADOR |
| 0x4AF7 | READY | PREPARADO |
| 0x4B12 | X | X (las vidas que quedan) |
| 0x4B9F | PAUSE | PAUSA |
| 0x4BB5 | ★INFOMATION★ | ★INFORMACIÓN★ (falta la R) |
| 0x4BCA | ●SPEED | ●VELOCIDAD |
| 0x4BE9 | ●BEAM | ●RAYO |
| 0x4BFB | NORMAL | NORMAL |
| 0x4C07 | LASER | LÁSER |
| 0x4D25 | CONGRATURATION | ENHORABUENA (con la R de más) |
| 0x4D46 | YOU CLEARED 1ST / STAGE / AND YOU MUST / CHALLENGE NEXT / STAGE | Has limpiado la 1.ª fase y tienes que retar a la siguiente |
| 0x4DA8 | YOU ARE GOOD / FIGHTER / 3RD STAGE IS / COMMING SOON / GOOD LUCK | Eres un buen luchador. La 3.ª fase llega pronto. Buena suerte |
| 0x4E08 | YOU ARE THE MOST / GRATEST FIGHTER/AND YOU MUST / CHALLENGE 1ST / STAGE AGAIN | Eres el mejor de los luchadores y tienes que retar otra vez a la 1.ª fase |
| 0x4E96 | ROUND | RONDA |
| 0x4EBA | STAGE | FASE |
| 0x4F6E | GAME OVER | FIN DE LA PARTIDA |
| 0x4FEA | INPUT YOUR NAME | ESCRIBE TU NOMBRE |
| 0x5001 | SCORE | PUNTOS |
| 0x500E | NAME | NOMBRE |
| 0x50B7 | SCORE BEST 5 | LAS CINCO MEJORES PUNTUACIONES |
| 0x50D8 | SCORE | PUNTOS |
| 0x50E5 | NAME | NOMBRE |
| 0x50FE | 1ST | 1.º |
| 0x511F | 1ST | 1.º |
| 0x514C | 2ND | 2.º |
| 0x516D | 2ND | 2.º |
| 0x519A | 3RD | 3.º |
| 0x51BB | 3RD | 3.º |
| 0x51E8 | 4TH | 4.º |
| 0x5209 | 4TH | 4.º |
| 0x5236 | 5TH | 5.º |
| 0x5255 | 5TH | 5.º |
| 0x5316 | 00 | los dos ceros fijos de los marcadores |
| 0x5329 | 00 | los dos ceros fijos de los marcadores |
| 0x53DB | HI SCORE | RÉCORD |
| 0x53EF | 1UP | JUGADOR 1 |
| 0x53FE | 2UP | JUGADOR 2 |

En el título, hechos con caracteres del dibujo: "1 PLAYER" (1 jugador), "2 PLAYERS" (2 jugadores), "© 1989 NAMCO LTD." y "ALL RIGHTS RESERVED" (todos los derechos reservados).

Los mensajes de final de fase se escriben letra a letra, con un ruido por letra, en una ventana que guarda lo que hay debajo y luego lo devuelve (`abre_ventana`, 0x42D5).
