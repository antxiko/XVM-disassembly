# The stages

There are three, and after the third you go back to the first with one more round. Each one is a script that the game reads row by row: 22 characters wide and, among them, orders to let an enemy in, place a target or mark a checkpoint (`lee_fila`, 0x450D). One row comes down every 36 turns of the game.

Here they are in full, drawn from the ROM and compared tile by tile with what the cartridge draws up to the end of each one: 25,432 tiles, none different. The enemies are at the row and column where they come in.

| Stage | Rows | Enemies | Ground targets | Checkpoints |
|---|---|---|---|---|
| 1 | 384 | 73 | 49 | 9 |
| 2 | 384 | 87 | 39 | 11 |
| 3 | 388 | 125 | 49 | 9 |

In each picture you start at the bottom left, go up and carry on in the next column.

## Stage 1

[![stage 1](imagenes/fase_1_tira.png)](imagenes/fase_1.png)

*Clicking gives it in one strip, at real size. Also [without enemies](imagenes/fase_1_mapa.png).*

![the end of stage 1](imagenes/fin_1.gif)

*The end, with its message: "Congratulations. You cleared the 1st stage and you must take on the next one".*

## Stage 2

[![stage 2](imagenes/fase_2_tira.png)](imagenes/fase_2.png)

*In full, [with enemies](imagenes/fase_2.png) or [without](imagenes/fase_2_mapa.png).*

![stage 2, played](imagenes/jugada_2.gif)

![the end of stage 2](imagenes/fin_2.gif)

*"You are a good fighter. The 3rd stage is coming soon. Good luck".*

## Stage 3

[![stage 3](imagenes/fase_3_tira.png)](imagenes/fase_3.png)

*In full, [with enemies](imagenes/fase_3.png) or [without](imagenes/fase_3_mapa.png).*

![stage 3, played](imagenes/jugada_3.gif)

![the end of stage 3](imagenes/fin_3.gif)

*"You are the greatest fighter and you must take on the 1st stage again".*

The games are played by the pilot in `tools/partida.py`. In the three endings it carries top speed and the laser, set by hand in memory, and it plays with rewind: if it dies, it goes back a little and tries another way.

## The end of a stage

When the map runs out, the screen stands still with the base in view and the music changes. The stage does not count as clear until **nobody** is left: no enemies and no whole targets (`queda_alguien`, 0x4ECD). Targets that already went off the bottom do not count.
