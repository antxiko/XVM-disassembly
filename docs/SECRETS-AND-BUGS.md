# Secrets and bugs

Those marked (✓) are also checked by running the cartridge.

## The demo is you (✓)

While you play, the game writes down in memory what you do with the controls on every turn, up to 8,192 turns (`graba_mando`, 0x5CA7). If you then leave the menu alone, the demo is your last game, played again with those controls (`lee_grabacion`, 0x5C91). As nothing in the game is random, it comes out the same. It shows the first life, or its start if it lasts more than about two minutes.

![the game and its demo](imagenes/demo.gif)

*On the left, a game; on the right, the demo that came after it. 900 turns out of 900 with the ship, the shots and the enemies in the same place.*

When the computer has just been switched on there is no game to repeat, and the five best scores come up instead.

## The items are not random

They depend on the turn when the target explodes: see [The game](THE-GAME.html). Half the time nothing comes out, and the life only does in 3 out of 256.

## The round changes nothing

After the third stage you go back to the first and the panel says ROUND 2. That number is only written on the screen (`ronda_y_fase`, 0x4E8E): no other part of the program reads it. The second round is the same as the first.

## The enemy that never shoots (✓)

Type 0x1B, which appears eleven times in stage 3, has an aimed shot written for when it is 48 pixels away from the ship (`aire_1b`, 0x6131). It only does it in its first state, but just before that it calls the turning routine, which takes it out of that state. The shot never comes out.

## Third stage, coming soon

The message of the second stage says "3RD STAGE IS COMMING SOON". And it is: it starts as soon as the window closes.

The message of the third, on the other hand, can hardly be read: the screen is wiped as soon as the last letter is written (0x4E6B), without the wait the other two have.

## A volume that falls at once

The second part of the sound envelope should lower the volume little by little. The instruction that reads the current volume is missing, and it compares the target with itself minus one (`envolvente_cae`, 0x781C). It falls in one go. The third part, almost the same, does have it (0x7860).

## What is left over

- Five complete enemies and two shots that no map uses: [here they are](THE-ENEMIES.html).
- A map order to place an item by hand (`orden_premio`, 0x4748). No stage has it.
- Five music orders that store a number nobody reads: 0xF5, 0xF8 and 0xFA, and two of the instrument's.
- A "loose note" order for the music, with no number to call it (`tono_suelto`, 0x75DA).
- The drawings of the third stage are copied too far: 96 bytes of program go along behind them (0x4D0A). No enemy uses them.

## Misspellings

INFOMATION, CONGRATURATION, COMMING and GRATEST.
