# The game

XVM is a vertical shooter for one or two players. There are two weapons for two heights: the shot is for whatever flies and the bomb for whatever is on the ground. The screen scrolls by itself; each stage ends at a base, and you have to clear it to move on.

![the title](imagenes/titulo.gif)

*Switching on, moving the ball in the menu and starting a two-player game.*

![stage 1, played](imagenes/jugada_1.gif)

*The start of stage 1, played by a pilot that decides with the rules in the listing (`tools/partida.py`). Nothing changed in memory.*

## The controls

| | Keyboard | Joystick |
|---|---|---|
| Move the ship | cursor keys | stick |
| Shot | space or X | button A |
| Bomb | Z | button B |
| Pause | ESC | |

The second player uses joystick 2 or the same keyboard (`lee_mando`, 0x5281). Shots and bombs come out on the press, not while holding (`solo_al_pulsar`, 0x44FF): you have to hammer the button.

## The weapons

![the shot and the bomb](imagenes/armas.gif)

There can be three shots on screen at once and only one bomb. The crosshair sits 64 pixels ahead of the ship. The bomb takes 50 turns of the game to fall and explodes for 40 (`bomba`, 0x55B5); it reaches less than 16 pixels each way.

## The items

A ground target may leave an item when destroyed, which comes down swaying. Catching one also gives 1,000 points.

| | Item | What it does |
|---|---|---|
| ![S](imagenes/premio_1.png) | **S**, speed | the ship goes a little faster, up to six times |
| ![P](imagenes/premio_2.png) | **P**, laser | the shot goes faster, hits almost twice as tall and passes through enemies |
| ![T](imagenes/premio_3.png) | **T**, time | everything stops except the ship, for 384 turns: about six seconds |
| ![O](imagenes/premio_4.png) | **O**, life | one more ship |

![speed](imagenes/premio_velocidad.gif) ![laser](imagenes/premio_laser.gif) ![time](imagenes/premio_tiempo.gif)

![life](imagenes/premio_vida.gif)

*All four, placed by hand in the emulator's memory so they can be seen.*

Which item comes out depends on the exact moment the target explodes (`tierra_bomba`, 0x580C): the game looks at its turn counter, which runs from 0 to 255.

| The counter | What comes out |
|---|---|
| 0 to 2 | the life |
| 3 to 6 | time, if at least seven enemies or targets are left and it is not the end of the stage |
| 7 to 126, even | speed, unless it is already at its top |
| 7 to 126, odd | the laser, only once per life |
| 127 to 255 | nothing |

Speed and laser are lost with the life. There are no lives for points: only the O.

## The pause

![the pause](imagenes/pausa.gif)

ESC stops the game and shows the speed, from 1 to 7, and the weapon.

## Dying and going on

![the ship explodes](imagenes/muerte.gif)

You start with three ships. Hitting anything that flies, at less than 14 pixels, means death (`choca_nave`, 0x5B29); what is on the ground does not touch the ship. You go on from the **last but one** checkpoint you went past, not from the last (`orden_control`, 0x46C6). With two players, every death changes player, and each one keeps their own stage.

## The points

Every ground target is worth 1,000, and the enemies from 100 to 500: they are in [The enemies](THE-ENEMIES.html). Crashing into one also gives its points (0x5A77).

The five best scores start with NAMCOT, from 500,000 down to 100,000. Whoever gets in writes eight letters, with the stick and the shot, and there is no going back.

![the five best](imagenes/mejores.png) ![the name](imagenes/nombre.gif)

*On the right, entering the name with a score set by hand.*
