# Secretos y fallos

Lo marcado con (✓) está comprobado también ejecutando el cartucho.

## La demo eres tú (✓)

Mientras juegas, el juego apunta en la memoria lo que haces con el mando en cada vuelta, hasta 8.192 vueltas (`graba_mando`, 0x5CA7). Si luego dejas quieto el menú, la demo es tu última partida, jugada otra vez con esos mandos (`lee_grabacion`, 0x5C91). Como en el juego no hay azar, sale igual. Se ve la primera vida, o su principio si dura más de unos dos minutos.

![la partida y su demo](../imagenes/demo.gif)

*A la izquierda, una partida; a la derecha, la demo que salió después. 900 vueltas de 900, con la nave, los disparos y los enemigos en el mismo sitio.*

Recién encendido el ordenador no hay partida que repetir, y en su lugar salen los cinco mejores.

## Los premios no son al azar

Dependen de la vuelta en que estalla el objetivo: están en [La partida](LA-PARTIDA.html). En la mitad de los casos no sale nada, y la vida solo sale en 3 de cada 256.

## La ronda no cambia nada

Al acabar la tercera fase se vuelve a la primera y el marcador dice ROUND 2. Ese número solo se escribe en la pantalla (`ronda_y_fase`, 0x4E8E): ninguna otra parte del programa lo lee. La segunda ronda es igual que la primera.

## El enemigo que nunca dispara (✓)

El tipo 0x1B, que sale once veces en la fase 3, lleva escrito un disparo apuntado para cuando está a 48 puntos de la nave (`aire_1b`, 0x6131). Solo lo hace en su primer estado, pero justo antes llama a la rutina de los giros, que lo saca de ese estado. El disparo no sale jamás.

## La tercera fase, próximamente

El mensaje de la segunda fase dice "3RD STAGE IS COMMING SOON", la tercera fase llega pronto. Y llega: empieza en cuanto se cierra la ventana.

El mensaje de la tercera, en cambio, casi no se puede leer: la pantalla se borra nada más escribirse la última letra (0x4E6B), sin la espera que sí tienen los otros dos.

## Un volumen que cae de golpe

La segunda parte de la envolvente del sonido debería bajar el volumen poco a poco. Falta la instrucción que lee el volumen de ahora, y compara el destino consigo mismo menos uno (`envolvente_cae`, 0x781C). Cae de una vez. La tercera parte, casi igual, sí la lleva (0x7860).

## Lo que sobra

- Cinco enemigos completos y dos disparos que ningún mapa usa: [aquí se ven](LOS-ENEMIGOS.html).
- Una orden del mapa para poner un premio a mano (`orden_premio`, 0x4748). Ninguna fase la lleva.
- Cinco órdenes de la música que guardan un número que nadie lee: 0xF5, 0xF8 y 0xFA, y dos del instrumento.
- Una orden de "nota suelta" para la música, sin número que la llame (`tono_suelto`, 0x75DA).
- Los dibujos de la tercera fase se copian de más: detrás van 96 bytes de programa (0x4D0A). Ningún enemigo los usa.

## Faltas

INFOMATION, CONGRATURATION, COMMING y GRATEST.
