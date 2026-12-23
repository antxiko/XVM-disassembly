# XVM - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **XVM** (Namcot, 1989) para MSX, el juego de naves incluido en el *Disk NG 1*: 32 KB.

- **100 %** del binario explicado: 10.537 bytes de código y 22.231 de datos con nombre; ni un byte sin asignar.
- **45,5 %** de las instrucciones comentadas, 757 rutinas y etiquetas.
- El listado se reensambla en el volcado **byte a byte** (`make verify`).
- Las tres fases enteras, comparadas casilla a casilla con el programa en marcha, y todos los enemigos en movimiento: [LAS FASES](docs/es/LAS-FASES.md), [LOS ENEMIGOS](docs/es/LOS-ENEMIGOS.md).
- La demo que repite tu última partida, el enemigo que nunca dispara y otros hallazgos están en [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Todas las imágenes y sonidos salen de leer la ROM o de ejecutarla en un Z80 escrito en Python.

La web: <https://antxiko.github.io/XVM-disassembly/es/>
(en inglés: <https://antxiko.github.io/XVM-disassembly/>).

## Rehacerlo

La imagen de la ROM no se distribuye. Pon la tuya en la raíz como `xvm.rom` (sha1 `802b4949...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de Namcot (Bandai Namco) y de quien tenga sus derechos. La licencia de `LICENSE` cubre solo las herramientas, comentarios, análisis y documentación de aquí. Ver [AVISO-LEGAL.md](AVISO-LEGAL.md).
