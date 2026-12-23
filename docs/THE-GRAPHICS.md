# The graphics

Everything is drawn from the bytes of the ROM. The enemies and targets have [their page](THE-ENEMIES.html); the stages, [theirs](THE-STAGES.html).

## The ship and the weapons

| | |
|---|---|
| The ship, two sprites one on top of the other: grey and white. On catching an item, the white one blinks red | ![the ship](imagenes/nave.png) |
| The shot and the laser | ![the shots](imagenes/disparos.png) |
| The bomb, smaller and smaller as it falls | ![the bomb](imagenes/bomba.png) |
| The crosshair | ![the crosshair](imagenes/mira.png) |
| The explosion, the same for the ship, the enemies and the bomb | ![the explosion](imagenes/explosion.png) |

## The terrain

The three stages are made of these 96 characters of 8 x 8, each with its own colours (0x7EDC and 0x81DC).

![the terrain](imagenes/fondo.png)

## The letters

There are 48. Between the digits and the A come six pieces of frame, for the windows, and the copyright sign. Entering a name skips the pieces of frame but not the signs at the end: you can sign with a star.

![the letters](imagenes/letras.png)

## The title

![the title](imagenes/titulo.png)

It has its own characters. The slanted black pieces are characters; the red points, eight sprites (0xBE41).

![the title's characters](imagenes/titulo_letras.png)
