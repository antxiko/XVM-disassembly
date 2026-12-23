# The texts

The whole game is in English, mistakes and all. This is what it writes, with its address in the ROM; the slash is a line break.

| Address | On screen | In correct English |
|---|---|---|
| 0x4AE0 | PLAYER | PLAYER |
| 0x4AF7 | READY | READY |
| 0x4B12 | X | X (lives left) |
| 0x4B9F | PAUSE | PAUSE |
| 0x4BB5 | ★INFOMATION★ | ★INFORMATION★ (the R is missing) |
| 0x4BCA | ●SPEED | ●SPEED |
| 0x4BE9 | ●BEAM | ●BEAM |
| 0x4BFB | NORMAL | NORMAL |
| 0x4C07 | LASER | LASER |
| 0x4D25 | CONGRATURATION | CONGRATULATIONS (misspelt) |
| 0x4D46 | YOU CLEARED 1ST / STAGE / AND YOU MUST / CHALLENGE NEXT / STAGE | You cleared the 1st stage and you must take on the next one |
| 0x4DA8 | YOU ARE GOOD / FIGHTER / 3RD STAGE IS / COMMING SOON / GOOD LUCK | You are a good fighter. The 3rd stage is coming soon. Good luck |
| 0x4E08 | YOU ARE THE MOST / GRATEST FIGHTER/AND YOU MUST / CHALLENGE 1ST / STAGE AGAIN | You are the greatest fighter and you must take on the 1st stage again |
| 0x4E96 | ROUND | ROUND |
| 0x4EBA | STAGE | STAGE |
| 0x4F6E | GAME OVER | GAME OVER |
| 0x4FEA | INPUT YOUR NAME | INPUT YOUR NAME |
| 0x5001 | SCORE | SCORE |
| 0x500E | NAME | NAME |
| 0x50B7 | SCORE BEST 5 | THE FIVE BEST SCORES |
| 0x50D8 | SCORE | SCORE |
| 0x50E5 | NAME | NAME |
| 0x50FE | 1ST | 1ST |
| 0x511F | 1ST | 1ST |
| 0x514C | 2ND | 2ND |
| 0x516D | 2ND | 2ND |
| 0x519A | 3RD | 3RD |
| 0x51BB | 3RD | 3RD |
| 0x51E8 | 4TH | 4TH |
| 0x5209 | 4TH | 4TH |
| 0x5236 | 5TH | 5TH |
| 0x5255 | 5TH | 5TH |
| 0x5316 | 00 | the two fixed zeros of the scores |
| 0x5329 | 00 | the two fixed zeros of the scores |
| 0x53DB | HI SCORE | HIGH SCORE |
| 0x53EF | 1UP | PLAYER 1 |
| 0x53FE | 2UP | PLAYER 2 |

On the title, made with characters from the drawing: "1 PLAYER", "2 PLAYERS", "© 1989 NAMCO LTD." and "ALL RIGHTS RESERVED".

The end-of-stage messages are written letter by letter, with a noise for each, in a window that keeps what is underneath and puts it back afterwards (`abre_ventana`, 0x42D5).
