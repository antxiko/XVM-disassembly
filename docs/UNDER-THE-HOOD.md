# Under the hood

## Where it comes from

XVM comes on Namcot's *Disk NG 1*, from 1989. The 32 KB dump taken apart here is that program turned into a cartridge. Compared with the disk, it is the same byte for byte except for 35 of the first 47: the header and the start-up code that sets the slot (`arranque`, 0x400C). On the disk it sits in consecutive sectors from 0x90000 and starts at 0x4010 with `ld sp,0F000h` and `jp 0402Fh`.

## Rebuilding the ROM

The image is not distributed. With yours in the root as `xvm.rom` (32,768 bytes, sha1 `802b4949ae57b7c9cc8f0a4df10b1dd592312c82`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte-for-byte reassembly and checks
    make test         # the tests
    make imagenes     # the pictures on the site (needs PIL)
    make gif          # the GIFs (needs PIL and an MSX1 BIOS)
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

`make verify` reassembles `src/xvm.asm` with pasmo and compares it with the ROM. `make sanity` checks what reassembly cannot see: that no data is being read as code and that not one byte is left unassigned.

## The numbers

| | |
|---|---|
| bytes of code | 10,537 |
| bytes of data, named | 22,231 |
| bytes unidentified | 0 |
| instructions | 5,317 |
| commented instructions | 2,418 (45.5%) |
| routines and labels | 757 (none below 10%) |

## A game that does not wait for the screen

The loop (`bucle`, 0x4B5C) is not synchronised with anything: it goes round and round as fast as the Z80 can. Measured with the BIOS of an MSX1, that is between 60 and 70 turns a second, and fewer the more enemies there are. On a faster computer the game would run faster.

The only thing that keeps time is the music, in the interrupt. And the game takes that over completely: it hooks H.KEYI and returns without going through the rest of the BIOS (`interrupcion`, 0x7087). It reads the keyboard itself, row by row.

On each turn (`vuelta`, 0x4C31): the map, the ship, the ground targets, the crosshair, the shots, the bomb, the enemies and the item.

## The screen

SCREEN 2. The map comes down by copying the name table row by row, from VRAM to RAM and back (`baja_mapa`, 0x4779), so it jumps 8 pixels at a time. The ground targets are not sprites: each one has four characters of its own, and to animate it their drawings are changed (`tierra_dibuja`, 0x574B).

The sprites are 32: the ship (2), the three shots, the item, the crosshair, the bomb and 16 enemies. On each turn the enemies are drawn starting from a different one (`aire`, 0x59BE); as the VDP draws no more than four on the same line, that way they all flicker instead of the same ones always going missing.

## Texts behind the call

The writing routines read the position and the text from the bytes that follow the `call` itself, and return after them (`situa`, 0x408E, and `texto`, 0x41F4). That is why the code is full of data in between.

## The memory

| address | what is there |
|---|---|
| 0xC080 | the turn counter |
| 0xC08F | where the map has got to |
| 0xC17D | where each player resumes, and their last checkpoint (0xC181) |
| 0xC188 | the lives; the stage (0xC190) and the round (0xC192) |
| 0xC194 | the five best scores |
| 0xC1C6 | the points, in hundreds |
| 0xC1DA | the ship: row and column; its speed (0xC1DE) |
| 0xC1E2 | the three shots |
| 0xC1F7 | 19 ground targets, 8 bytes each |
| 0xC28F | 16 enemies, 8 bytes each: type, state, row, column, drawing, colour, count and step |
| 0xC317 | the sound |
| 0xC439 | the recording of the controls, 8,192 bytes |

## The tools

- `tools/z80trace.py` follows the program from the entry points in `src/xvm.entries`; `tools/mkasm.py` writes the listing with the notes in `src/xvm.notes`.
- `tools/cartucho_run.py` runs the cartridge on a Z80 written in Python, with an MSX1 BIOS if there is one.
- `tools/formatos.py` reads the stages, the enemies, the drawings and the texts without running anything, and `tests/test_formatos.py` compares it with the running cartridge.
- `tools/partida.py` plays, `tools/escenas.py` records the GIFs, and `tools/imagenes.py` and `tools/sonidos.py` make the pictures and the MP3s.
