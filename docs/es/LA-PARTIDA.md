# La partida

XVM es un juego de naves en vertical, de uno o dos jugadores. Hay dos armas para dos alturas: el disparo es para lo que vuela y la bomba, para lo que está en el suelo. La pantalla baja sola; cada fase acaba en una base, y hay que limpiarla para pasar.

![el título](../imagenes/titulo.gif)

*Encender, mover la bola del menú y empezar una partida de dos.*

![la fase 1 jugada](../imagenes/jugada_1.gif)

*El principio de la fase 1, jugado por un piloto que decide con las reglas del listado (`tools/partida.py`). Nada tocado en la memoria.*

## Los mandos

| | Teclado | Mando |
|---|---|---|
| Mover la nave | cursores | palanca |
| Disparo | espacio o X | botón A |
| Bomba | Z | botón B |
| Pausa | ESC | |

El segundo jugador usa el mando 2 o el mismo teclado (`lee_mando`, 0x5281). El disparo y la bomba salen al pulsar, no por mantener pulsado (`solo_al_pulsar`, 0x44FF): hay que machacar el botón.

## Las armas

![el disparo y la bomba](../imagenes/armas.gif)

Puede haber tres disparos a la vez en pantalla y una sola bomba. La mira va 64 puntos por delante de la nave. La bomba tarda 50 vueltas del juego en caer y estalla durante 40 (`bomba`, 0x55B5); alcanza a menos de 16 puntos en cada dirección.

## Los premios

Un objetivo de tierra destruido puede soltar un premio, que baja meciéndose. Cogerlo da además 1.000 puntos.

| | Premio | Qué hace |
|---|---|---|
| ![S](../imagenes/premio_1.png) | **S**, velocidad | la nave corre un poco más, hasta seis veces |
| ![P](../imagenes/premio_2.png) | **P**, láser | el disparo va más rápido, alcanza casi el doble de alto y atraviesa a los enemigos |
| ![T](../imagenes/premio_3.png) | **T**, tiempo | todo se para menos la nave, durante 384 vueltas: unos seis segundos |
| ![O](../imagenes/premio_4.png) | **O**, vida | una nave más |

![velocidad](../imagenes/premio_velocidad.gif) ![láser](../imagenes/premio_laser.gif) ![tiempo](../imagenes/premio_tiempo.gif)

![vida](../imagenes/premio_vida.gif)

*Los cuatro, puestos a mano en la memoria del emulador para que se vean.*

Qué premio sale depende del momento exacto en que estalla el objetivo (`tierra_bomba`, 0x580C): el juego mira su contador de vueltas, que va de 0 a 255.

| El contador | Sale |
|---|---|
| 0 a 2 | la vida |
| 3 a 6 | el tiempo, si quedan al menos siete enemigos u objetivos y no es el final de la fase |
| 7 a 126, par | la velocidad, si no va ya al máximo |
| 7 a 126, impar | el láser, una sola vez por vida |
| 127 a 255 | nada |

La velocidad y el láser se pierden con la vida. No hay vidas por puntos: solo con la O.

## La pausa

![la pausa](../imagenes/pausa.gif)

ESC para el juego y enseña la velocidad, de 1 a 7, y el arma.

## Morir y seguir

![la nave estalla](../imagenes/muerte.gif)

Se empieza con tres naves. Chocar con cualquier cosa que vuele, a menos de 14 puntos, es morir (`choca_nave`, 0x5B29); lo que está en el suelo no toca a la nave. Se sigue desde el **penúltimo** punto de control por el que se pasó, no desde el último (`orden_control`, 0x46C6). Si juegan dos, cada muerte cambia de jugador, y cada uno lleva su fase.

## Los puntos

Cada objetivo de tierra vale 1.000, y los enemigos de 100 a 500: están en [Los enemigos](LOS-ENEMIGOS.html). Estrellarse contra uno también da sus puntos (0x5A77).

Los cinco mejores empiezan con NAMCOT de 500.000 a 100.000. Quien entra escribe ocho letras, con la palanca y el disparo, y no se puede volver atrás.

![los cinco mejores](../imagenes/mejores.png) ![el nombre](../imagenes/nombre.gif)

*A la derecha, la entrada del nombre con unos puntos puestos a mano.*
