# Los enemigos

El programa numera 33 tipos de cosas que vuelan, del 0x01 al 0x21, y no les da nombre. Cada tipo es una rutina que lo mueve y una animación con sus puntos (tabla 0x5CBB). Puede haber 16 a la vez; si no hay sitio, el que toca entrar no entra.

Los GIF son el cartucho en marcha, con el mapa parado y un enemigo puesto a mano. "Vuelta" es una vuelta del juego: hay unas sesenta y tantas por segundo.

## Los de la fase 1

| Tipo | Dibujos | Cómo se mueve | Puntos | En las fases 1, 2 y 3 |
|---|---|---|---|---|
| 0x01 | ![0x01](../imagenes/aire_01.png) ![0x01](../imagenes/aire_01.gif) | una rueda. Baja girando y, en la fila 64, se echa en diagonal hacia el lado de la nave (0x63D8) | 200 | 20 · 11 · 22 |
| 0x02 | ![0x02](../imagenes/aire_02.png) ![0x02](../imagenes/aire_02.gif) | baja de dos en dos puntos hasta la fila 64, dispara a la nave y se vuelve por donde vino (0x6386) | 100 | 2 · 6 · 8 |
| 0x03 | ![0x03](../imagenes/aire_03.png) ![0x03](../imagenes/aire_03.gif) | un cohete. Baja recto 64 vueltas y luego da círculos, 24 vueltas por rumbo (0x6330) | 500 | 8 · 6 · 5 |
| 0x04 | ![0x04](../imagenes/aire_04.png) ![0x04](../imagenes/aire_04.gif) | a 32 puntos de la nave deja de bajar y se echa de lado, hacia ella (0x5DEA) | 100 | 3 · 0 · 0 |
| 0x06 | ![0x06](../imagenes/aire_06.png) ![0x06](../imagenes/aire_06.gif) | baja recto y nada más (0x5E56) | 200 | 7 · 0 · 5 |
| 0x08 | ![0x08](../imagenes/aire_08.png) ![0x08](../imagenes/aire_08.gif) | un pájaro. Dispara cada 60 vueltas; al llegar a la altura de la nave, se da la vuelta y sube (0x5EAA) | 100 | 17 · 9 · 8 |
| 0x0A | ![0x0A](../imagenes/aire_0a.png) ![0x0A](../imagenes/aire_0a.gif) | baja y, justo encima de la nave, cruza hacia ella (0x5F0E) | 300 | 5 · 0 · 0 |
| 0x0C | ![0x0C](../imagenes/aire_0c.png) ![0x0C](../imagenes/aire_0c.gif) | un escarabajo. Baja y dispara cada 80 vueltas (0x5F8E) | 400 | 11 · 0 · 0 |

## Los de la fase 2

| Tipo | Dibujos | Cómo se mueve | Puntos | En las fases 1, 2 y 3 |
|---|---|---|---|---|
| 0x05 | ![0x05](../imagenes/aire_05.png) ![0x05](../imagenes/aire_05.gif) | baja en zigzag y cambia de lado cada 50 vueltas (0x5E2E) | 200 | 0 · 27 · 0 |
| 0x07 | ![0x07](../imagenes/aire_07.png) ![0x07](../imagenes/aire_07.gif) | baja hacia el lado de la nave y suelta una bomba cada dos cambios de rumbo (0x5E5B) | 300 | 0 · 5 · 0 |
| 0x0E | ![0x0E](../imagenes/aire_0e.png) ![0x0E](../imagenes/aire_0e.gif) | se para a 100 puntos de la nave y suelta tres disparos por vuelta, durante 32 vueltas (0x5FE4) | 500 | 0 · 13 · 0 |
| 0x10 | ![0x10](../imagenes/aire_10.png) ![0x10](../imagenes/aire_10.gif) | suelta dos bolas, en las filas 100 y 120 (0x609A) | 400 | 0 · 6 · 0 |
| 0x12 | ![0x12](../imagenes/aire_12.png) ![0x12](../imagenes/aire_12.gif) | lo mismo, con cuatro dibujos (0x60E3) | 300 | 0 · 4 · 0 |

## Los de la fase 3

| Tipo | Dibujos | Cómo se mueve | Puntos | En las fases 1, 2 y 3 |
|---|---|---|---|---|
| 0x1A | ![0x1A](../imagenes/aire_1a.png) ![0x1A](../imagenes/aire_1a.gif) | baja a tirones y dispara a la nave cada 70 vueltas (0x6100) | 300 | 0 · 0 · 14 |
| 0x1B | ![0x1B](../imagenes/aire_1b.png) ![0x1B](../imagenes/aire_1b.gif) | hace lo del cohete. Tiene un disparo que nunca sale: ver [Secretos y fallos](SECRETOS-Y-FALLOS.html) (0x6131) | 300 | 0 · 0 · 11 |
| 0x1C | ![0x1C](../imagenes/aire_1c.png) ![0x1C](../imagenes/aire_1c.gif) | un molinete. Da círculos (0x614B) | 300 | 0 · 0 · 14 |
| 0x1D | ![0x1D](../imagenes/aire_1d.png) ![0x1D](../imagenes/aire_1d.gif) | se abre y se cierra, y suelta dos bolas cada 30 vueltas, una por cada lado (0x614E) | 300 | 0 · 0 · 12 |
| 0x1E | ![0x1E](../imagenes/aire_1e.png) ![0x1E](../imagenes/aire_1e.gif) | baja hasta la altura de la nave, le dispara y sube (0x618F) | 300 | 0 · 0 · 5 |
| 0x1F | ![0x1F](../imagenes/aire_1f.png) ![0x1F](../imagenes/aire_1f.gif) | una serpiente. Baja hacia el lado de la nave, disparando (0x61BF) | 300 | 0 · 0 · 17 |
| 0x20 | ![0x20](../imagenes/aire_20.png) ![0x20](../imagenes/aire_20.gif) | lo mismo, con dos dibujos (0x6210) | 300 | 0 · 0 · 4 |


## Lo que sueltan

| Tipo | Dibujos | Qué es | Puntos |
|---|---|---|---|
| 0x13 | ![0x13](../imagenes/aire_13.png) | el disparo apuntado: al nacer mira en cuál de ocho rumbos está la nave y no lo cambia. Se puede derribar (0x6260) | 300 |
| 0x16 | ![0x16](../imagenes/aire_16.png) | la bomba del tipo 0x07, recta, dos puntos por vuelta (0x6279) | 0 |
| 0x17 | ![0x17](../imagenes/aire_17.png) | el disparo recto de 0x08, 0x0C, 0x1F y 0x20 (0x6279) | 0 |
| 0x18 | ![0x18](../imagenes/aire_18.png) | los disparos de tres en tres del 0x0E (0x6279) | 0 |
| 0x19 | ![0x19](../imagenes/aire_19.png) | lo que suelta el 0x10: sube, se abre hacia el lado de la nave y cae (0x6291) | 300 |
| 0x21 | ![0x21](../imagenes/aire_21.png) | las bolas del 0x1D, que crecen y encogen al caer (0x627F) | 300 |

Todo choca con la nave y todo se puede derribar, disparos incluidos.

## Los que no salen nunca

Ningún mapa pone estos cinco, pero están enteros, con su rutina y sus dibujos. Aquí se ven moverse, puestos a mano en la fase 1 y con los dibujos que esa fase tiene en su sitio.

| Tipo | Dibujos | Cómo se mueve | Puntos |
|---|---|---|---|
| 0x09 | ![0x09](../imagenes/aire_09.png) ![0x09](../imagenes/aire_09.gif) | baja y, a la altura de la nave, sube. Sin disparar (0x5EEA) | 200 |
| 0x0B | ![0x0B](../imagenes/aire_0b.png) ![0x0B](../imagenes/aire_0b.gif) | da círculos, diez vueltas por rumbo (0x5F4A) | 100 |
| 0x0D | ![0x0D](../imagenes/aire_0d.png) ![0x0D](../imagenes/aire_0d.gif) | dispara una sola vez, a 90 puntos de la nave (0x5FB5) | 200 |
| 0x0F | ![0x0F](../imagenes/aire_0f.png) ![0x0F](../imagenes/aire_0f.gif) | da círculos parpadeando (0x6058) | 300 |
| 0x11 | ![0x11](../imagenes/aire_11.png) ![0x11](../imagenes/aire_11.gif) | baja a tirones, dos vueltas sí y dos no (0x60C6) | 300 |

Tampoco salen los tipos 0x14 y 0x15, dos disparos de dos puntitos.

## Los objetivos de tierra

Hay sitio para 19. Valen 1.000 puntos y solo los rompe la bomba.

| Tipo | Dibujos | En marcha | Qué hace |
|---|---|---|---|
| 0 | ![tipo 0](../imagenes/tierra_0.png) | ![tipo 0](../imagenes/tierra_0.gif) | se abre y se cierra; al abrirse del todo dispara a la nave |
| 1 | ![tipo 1](../imagenes/tierra_1.png) | ![tipo 1](../imagenes/tierra_1.gif) | una torreta que gira hacia la nave. Solo dispara en 31 vueltas de cada 256 (`tierra_1`, 0x5915) |
| 2 | ![tipo 2](../imagenes/tierra_2.png) | ![tipo 2](../imagenes/tierra_2.gif) | se abre en cinco pasos y dispara en el tercero |
| 3 | ![tipo 3](../imagenes/tierra_3.png) | ![tipo 3](../imagenes/tierra_3.gif) | la misma torreta, en verde: da vueltas sin parar y dispara cuando pasa por el rumbo de la nave |

*Cada uno, puesto a mano y destruido al final.* Lo que queda en el suelo: ![escombros](../imagenes/escombros.png)
