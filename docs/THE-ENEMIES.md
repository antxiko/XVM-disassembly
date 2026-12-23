# The enemies

The program numbers 33 kinds of flying things, from 0x01 to 0x21, and gives them no names. Each type is a routine that moves it and an animation with its points (table 0x5CBB). There can be 16 at once; if there is no room, the next one does not come in.

The GIFs are the running cartridge, with the map stopped and one enemy placed by hand. A "turn" is one turn of the game loop: there are sixty-odd per second.

## Stage 1

| Type | Drawings | How it moves | Points | In stages 1, 2 and 3 |
|---|---|---|---|---|
| 0x01 | ![0x01](imagenes/aire_01.png) ![0x01](imagenes/aire_01.gif) | a wheel. It comes down spinning and, at row 64, slides diagonally towards the ship's side (0x63D8) | 200 | 20 · 11 · 22 |
| 0x02 | ![0x02](imagenes/aire_02.png) ![0x02](imagenes/aire_02.gif) | comes down two pixels at a time to row 64, shoots at the ship and goes back the way it came (0x6386) | 100 | 2 · 6 · 8 |
| 0x03 | ![0x03](imagenes/aire_03.png) ![0x03](imagenes/aire_03.gif) | a rocket. Straight down for 64 turns, then in circles, 24 turns per heading (0x6330) | 500 | 8 · 6 · 5 |
| 0x04 | ![0x04](imagenes/aire_04.png) ![0x04](imagenes/aire_04.gif) | 32 pixels away from the ship it stops coming down and moves sideways, towards it (0x5DEA) | 100 | 3 · 0 · 0 |
| 0x06 | ![0x06](imagenes/aire_06.png) ![0x06](imagenes/aire_06.gif) | comes straight down, nothing else (0x5E56) | 200 | 7 · 0 · 5 |
| 0x08 | ![0x08](imagenes/aire_08.png) ![0x08](imagenes/aire_08.gif) | a bird. Shoots every 60 turns; when level with the ship it turns round and goes back up (0x5EAA) | 100 | 17 · 9 · 8 |
| 0x0A | ![0x0A](imagenes/aire_0a.png) ![0x0A](imagenes/aire_0a.gif) | comes down and, just above the ship, cuts across towards it (0x5F0E) | 300 | 5 · 0 · 0 |
| 0x0C | ![0x0C](imagenes/aire_0c.png) ![0x0C](imagenes/aire_0c.gif) | a beetle. Comes down shooting every 80 turns (0x5F8E) | 400 | 11 · 0 · 0 |

## Stage 2

| Type | Drawings | How it moves | Points | In stages 1, 2 and 3 |
|---|---|---|---|---|
| 0x05 | ![0x05](imagenes/aire_05.png) ![0x05](imagenes/aire_05.gif) | zigzags down, changing sides every 50 turns (0x5E2E) | 200 | 0 · 27 · 0 |
| 0x07 | ![0x07](imagenes/aire_07.png) ![0x07](imagenes/aire_07.gif) | comes down towards the ship's side and drops a bomb every other change of course (0x5E5B) | 300 | 0 · 5 · 0 |
| 0x0E | ![0x0E](imagenes/aire_0e.png) ![0x0E](imagenes/aire_0e.gif) | stops 100 pixels away from the ship and lets go three shots per turn, for 32 turns (0x5FE4) | 500 | 0 · 13 · 0 |
| 0x10 | ![0x10](imagenes/aire_10.png) ![0x10](imagenes/aire_10.gif) | drops two balls, at rows 100 and 120 (0x609A) | 400 | 0 · 6 · 0 |
| 0x12 | ![0x12](imagenes/aire_12.png) ![0x12](imagenes/aire_12.gif) | the same, with four drawings (0x60E3) | 300 | 0 · 4 · 0 |

## Stage 3

| Type | Drawings | How it moves | Points | In stages 1, 2 and 3 |
|---|---|---|---|---|
| 0x1A | ![0x1A](imagenes/aire_1a.png) ![0x1A](imagenes/aire_1a.gif) | comes down in jerks and shoots at the ship every 70 turns (0x6100) | 300 | 0 · 0 · 14 |
| 0x1B | ![0x1B](imagenes/aire_1b.png) ![0x1B](imagenes/aire_1b.gif) | does what the rocket does. It has a shot that never comes out: see [Secrets and bugs](SECRETS-AND-BUGS.html) (0x6131) | 300 | 0 · 0 · 11 |
| 0x1C | ![0x1C](imagenes/aire_1c.png) ![0x1C](imagenes/aire_1c.gif) | a pinwheel. Flies in circles (0x614B) | 300 | 0 · 0 · 14 |
| 0x1D | ![0x1D](imagenes/aire_1d.png) ![0x1D](imagenes/aire_1d.gif) | opens and closes, and drops two balls every 30 turns, one on each side (0x614E) | 300 | 0 · 0 · 12 |
| 0x1E | ![0x1E](imagenes/aire_1e.png) ![0x1E](imagenes/aire_1e.gif) | comes down level with the ship, shoots at it and goes up (0x618F) | 300 | 0 · 0 · 5 |
| 0x1F | ![0x1F](imagenes/aire_1f.png) ![0x1F](imagenes/aire_1f.gif) | a snake. Comes down towards the ship's side, shooting (0x61BF) | 300 | 0 · 0 · 17 |
| 0x20 | ![0x20](imagenes/aire_20.png) ![0x20](imagenes/aire_20.gif) | the same, with two drawings (0x6210) | 300 | 0 · 0 · 4 |


## What they drop

| Type | Drawings | What it is | Points |
|---|---|---|---|
| 0x13 | ![0x13](imagenes/aire_13.png) | the aimed shot: at birth it looks at which of eight headings the ship is on and keeps it. It can be shot down (0x6260) | 300 |
| 0x16 | ![0x16](imagenes/aire_16.png) | type 0x07's bomb, straight down, two pixels per turn (0x6279) | 0 |
| 0x17 | ![0x17](imagenes/aire_17.png) | the straight shot of 0x08, 0x0C, 0x1F and 0x20 (0x6279) | 0 |
| 0x18 | ![0x18](imagenes/aire_18.png) | 0x0E's shots, three at a time (0x6279) | 0 |
| 0x19 | ![0x19](imagenes/aire_19.png) | what 0x10 drops: it goes up, opens out towards the ship's side and falls (0x6291) | 300 |
| 0x21 | ![0x21](imagenes/aire_21.png) | 0x1D's balls, growing and shrinking as they fall (0x627F) | 300 |

Everything crashes into the ship and everything can be shot down, shots included.

## The ones that never appear

No map uses these five, but they are complete, with their routines and drawings. Here they move, placed by hand in stage 1 and with the drawings that stage has in their place.

| Type | Drawings | How it moves | Points |
|---|---|---|---|
| 0x09 | ![0x09](imagenes/aire_09.png) ![0x09](imagenes/aire_09.gif) | comes down and, when level with the ship, goes up. It never shoots (0x5EEA) | 200 |
| 0x0B | ![0x0B](imagenes/aire_0b.png) ![0x0B](imagenes/aire_0b.gif) | flies in circles, ten turns per heading (0x5F4A) | 100 |
| 0x0D | ![0x0D](imagenes/aire_0d.png) ![0x0D](imagenes/aire_0d.gif) | shoots just once, 90 pixels away from the ship (0x5FB5) | 200 |
| 0x0F | ![0x0F](imagenes/aire_0f.png) ![0x0F](imagenes/aire_0f.gif) | flies in circles, flickering (0x6058) | 300 |
| 0x11 | ![0x11](imagenes/aire_11.png) ![0x11](imagenes/aire_11.gif) | comes down in jerks, two turns on and two off (0x60C6) | 300 |

Types 0x14 and 0x15, two shots made of two dots, do not appear either.

## The ground targets

There is room for 19. They are worth 1,000 points and only the bomb breaks them.

| Type | Drawings | Running | What it does |
|---|---|---|---|
| 0 | ![type 0](imagenes/tierra_0.png) | ![type 0](imagenes/tierra_0.gif) | opens and closes; when fully open it shoots at the ship |
| 1 | ![type 1](imagenes/tierra_1.png) | ![type 1](imagenes/tierra_1.gif) | a turret that turns towards the ship. It only shoots in 31 turns out of every 256 (`tierra_1`, 0x5915) |
| 2 | ![type 2](imagenes/tierra_2.png) | ![type 2](imagenes/tierra_2.gif) | opens in five steps and shoots on the third |
| 3 | ![type 3](imagenes/tierra_3.png) | ![type 3](imagenes/tierra_3.gif) | the same turret, in green: it spins without stopping and shoots as it goes past the ship's heading |

*Each one, placed by hand and destroyed at the end.* What is left on the ground: ![rubble](imagenes/escombros.png)
