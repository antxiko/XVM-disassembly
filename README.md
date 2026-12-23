# XVM - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **XVM** (Namcot, 1989) for the MSX, the shooter included in *Disk NG 1*: 32 KB.

- **100 %** of the binary explained: 10,537 bytes of code and 22,231 of named data; not one byte unassigned.
- **45.5 %** of the instructions commented, 757 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The three stages in full, compared tile by tile with the running program, and every enemy moving: [THE STAGES](docs/THE-STAGES.md), [THE ENEMIES](docs/THE-ENEMIES.md).
- The demo that repeats your last game, the enemy that never shoots and other finds are in [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on a Z80 written in Python.

The site: <https://antxiko.github.io/XVM-disassembly/>
(in Spanish: <https://antxiko.github.io/XVM-disassembly/es/>).

## Rebuilding it

The ROM image is not distributed. Put yours in the root as `xvm.rom` (sha1 `802b4949...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to Namcot (Bandai Namco) and its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
