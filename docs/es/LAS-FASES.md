# Las fases

Son tres, y después de la tercera se vuelve a la primera con una ronda más. Cada una es un guion que el juego lee fila a fila: 22 caracteres de ancho y, entre ellos, órdenes para soltar un enemigo, poner un objetivo o marcar un punto de control (`lee_fila`, 0x450D). Cada 36 vueltas del juego baja una fila.

Aquí están enteras, dibujadas desde la ROM y comparadas casilla a casilla con lo que pinta el cartucho hasta el final de cada una: 25.432 casillas, ninguna distinta. Los enemigos están en la fila y la columna por donde entran.

| Fase | Filas | Enemigos | Objetivos de tierra | Puntos de control |
|---|---|---|---|---|
| 1 | 384 | 73 | 49 | 9 |
| 2 | 384 | 87 | 39 | 11 |
| 3 | 388 | 125 | 49 | 9 |

En cada imagen se empieza abajo a la izquierda, se sube y se sigue en la columna de al lado.

## La fase 1

[![la fase 1](../imagenes/fase_1_tira.png)](../imagenes/fase_1.png)

*Pinchando sale en una sola tira, a tamaño real. También [sin enemigos](../imagenes/fase_1_mapa.png).*

![el final de la fase 1](../imagenes/fin_1.gif)

*El final, con su mensaje: "Enhorabuena. Has limpiado la 1.ª fase y tienes que retar a la siguiente".*

## La fase 2

[![la fase 2](../imagenes/fase_2_tira.png)](../imagenes/fase_2.png)

*Entera, [con enemigos](../imagenes/fase_2.png) o [sin ellos](../imagenes/fase_2_mapa.png).*

![la fase 2 jugada](../imagenes/jugada_2.gif)

![el final de la fase 2](../imagenes/fin_2.gif)

*"Eres un buen luchador. La 3.ª fase llega pronto. Buena suerte".*

## La fase 3

[![la fase 3](../imagenes/fase_3_tira.png)](../imagenes/fase_3.png)

*Entera, [con enemigos](../imagenes/fase_3.png) o [sin ellos](../imagenes/fase_3_mapa.png).*

![la fase 3 jugada](../imagenes/jugada_3.gif)

![el final de la fase 3](../imagenes/fin_3.gif)

*"Eres el mejor de los luchadores y tienes que retar otra vez a la 1.ª fase".*

Las partidas las juega el piloto de `tools/partida.py`. En los tres finales lleva la velocidad y el láser al máximo, puestos a mano en la memoria, y juega con rebobinado: si muere, vuelve atrás y lo intenta de otra manera.

## El final de una fase

Cuando se acaba el mapa, la pantalla se queda quieta con la base a la vista y cambia la música. La fase no se da por limpia hasta que no queda **nadie**: ni enemigos ni objetivos enteros (`queda_alguien`, 0x4ECD). Los objetivos que ya se fueron por abajo no cuentan.
