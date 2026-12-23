# El sonido

Siete músicas y ocho efectos, con los tres canales del PSG. Todo sale de ejecutar el motor del cartucho 60 veces por segundo y sintetizar lo que escribe en el PSG (`tools/sonidos.py`); no está grabado de un MSX.

| Música | |
|---|---|
| Antes de cada vida (0x7C66) | <audio controls src="../audio/empezar.mp3"></audio> |
| Mientras se juega; se repite (0x7BF4) | <audio controls src="../audio/fase.mp3"></audio> |
| La base del final; se repite (0x7E55) | <audio controls src="../audio/final_de_fase.mp3"></audio> |
| La nave estalla (0x7B87) | <audio controls src="../audio/muerte.mp3"></audio> |
| La pausa (0x7BA1) | <audio controls src="../audio/pausa.mp3"></audio> |
| GAME OVER (0x7DFC) | <audio controls src="../audio/game_over.mp3"></audio> |
| La entrada del nombre; se repite (0x7D26) | <audio controls src="../audio/nombre.mp3"></audio> |

Las que se repiten van dos vueltas y se apagan.

| Efecto | |
|---|---|
| El disparo (0x7B65) | <audio controls src="../audio/fx_disparo.mp3"></audio> |
| El láser (0x7B3E) | <audio controls src="../audio/fx_laser.mp3"></audio> |
| Sale la bomba (0x7B53) | <audio controls src="../audio/fx_bomba.mp3"></audio> |
| La bomba estalla (0x7B5B) | <audio controls src="../audio/fx_explosion.mp3"></audio> |
| Un enemigo derribado (0x7B7B) | <audio controls src="../audio/fx_derribo.mp3"></audio> |
| Coger un premio (0x7BB0) | <audio controls src="../audio/fx_premio.mp3"></audio> |
| El reloj del tiempo parado (0x7EC8) | <audio controls src="../audio/fx_tic.mp3"></audio> |
| Cada letra de los mensajes (0x7BDA) | <audio controls src="../audio/fx_tecla.mp3"></audio> |

## El motor

Lleva seis voces: tres de la música y tres del efecto, para los mismos tres canales. Mientras un efecto tiene un canal, la música sigue contando, pero ahí no suena (`nota_musica`, 0x7654). Entre dos efectos manda el de número más bajo (`motor_efecto`, 0x70EC).

Cada voz puede llevar un instrumento: una lista corta con vibrato, trémolo, deslizamiento del tono, descenso del volumen o una envolvente de cuatro tramos (`instrumento`, 0x746E). Hay nueve instrumentos y cuatro envolventes. En una de las cuatro partes de la envolvente [hay un fallo](SECRETOS-Y-FALLOS.html).

En la demo no suena nada (`suena`, 0x48D0).
