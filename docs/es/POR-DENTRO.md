# Por dentro

## De dónde sale

XVM viene en el *Disk NG 1* de Namcot, de 1989. El volcado de 32 KB que se desmonta aquí es ese programa convertido en cartucho. Comparado con el disquete, es lo mismo byte a byte salvo 35 de los 47 primeros: la cabecera y el arranque que pone la ranura (`arranque`, 0x400C). En el disquete está en los sectores seguidos desde 0x90000 y empieza en 0x4010 con `ld sp,0F000h` y `jp 0402Fh`.

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `xvm.rom` (32.768 bytes, sha1 `802b4949ae57b7c9cc8f0a4df10b1dd592312c82`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas
    make imagenes     # las imágenes de la web (necesita PIL)
    make gif          # los GIF (necesita PIL y una BIOS de MSX1)
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

`make verify` reensambla `src/xvm.asm` con pasmo y lo compara con la ROM. `make sanity` comprueba lo que el reensamblado no ve: que ningún dato se lee como código y que no queda un byte sin asignar.

## Las cifras

| | |
|---|---|
| bytes de código | 10.537 |
| bytes de datos, con nombre | 22.231 |
| bytes sin identificar | 0 |
| instrucciones | 5.317 |
| instrucciones comentadas | 2.418 (45,5 %) |
| rutinas y etiquetas | 757 (ninguna por debajo del 10 %) |

## Un juego que no espera a la pantalla

El bucle (`bucle`, 0x4B5C) no se sincroniza con nada: da una vuelta, y otra, tan deprisa como puede el Z80. Medido con la BIOS de un MSX1, salen entre 60 y 70 por segundo, y menos cuantos más enemigos haya. En un ordenador más rápido, el juego iría más rápido.

Lo único que va a su hora es la música, en la interrupción. Y el juego se queda con ella entera: engancha H.KEYI y vuelve sin pasar por el resto de la BIOS (`interrupcion`, 0x7087). El teclado lo lee él, fila a fila.

En cada vuelta (`vuelta`, 0x4C31): el mapa, la nave, los objetivos de tierra, la mira, los disparos, la bomba, los enemigos y el premio.

## La pantalla

SCREEN 2. El mapa baja copiando la tabla de nombres fila a fila, de la VRAM a la RAM y de vuelta (`baja_mapa`, 0x4779), así que salta de 8 en 8 puntos. Los objetivos de tierra no son sprites: cada uno tiene reservados cuatro caracteres, y para animarlo se cambian sus dibujos (`tierra_dibuja`, 0x574B).

Los sprites son 32: la nave (2), los tres disparos, el premio, la mira, la bomba y 16 enemigos. En cada vuelta los enemigos se pintan empezando por uno distinto (`aire`, 0x59BE); como el VDP no pinta más de cuatro en la misma línea, así parpadean todos en lugar de perderse siempre los mismos.

## Textos detrás de la llamada

Las rutinas de escribir leen la posición y el texto de los bytes que siguen al propio `call`, y vuelven detrás de ellos (`situa`, 0x408E, y `texto`, 0x41F4). Por eso el código está lleno de datos en medio.

## La memoria

| dirección | qué hay |
|---|---|
| 0xC080 | el contador de vueltas |
| 0xC08F | por dónde va el mapa |
| 0xC17D | dónde se reanuda cada jugador, y su último punto de control (0xC181) |
| 0xC188 | las vidas; la fase (0xC190) y la ronda (0xC192) |
| 0xC194 | los cinco mejores |
| 0xC1C6 | los puntos, en centenas |
| 0xC1DA | la nave: fila y columna; su velocidad (0xC1DE) |
| 0xC1E2 | los tres disparos |
| 0xC1F7 | 19 objetivos de tierra, 8 bytes cada uno |
| 0xC28F | 16 enemigos, 8 bytes cada uno: tipo, estado, fila, columna, dibujo, color, cuenta y paso |
| 0xC317 | el sonido |
| 0xC439 | la grabación del mando, 8.192 bytes |

## Las herramientas

- `tools/z80trace.py` sigue el programa desde las entradas de `src/xvm.entries`; `tools/mkasm.py` escribe el listado con las notas de `src/xvm.notes`.
- `tools/cartucho_run.py` ejecuta el cartucho en un Z80 escrito en Python, con la BIOS de un MSX1 si la hay.
- `tools/formatos.py` lee las fases, los enemigos, los dibujos y los textos sin ejecutar nada, y `tests/test_formatos.py` lo compara con el cartucho en marcha.
- `tools/partida.py` juega, `tools/escenas.py` graba los GIF, y `tools/imagenes.py` y `tools/sonidos.py` hacen las imágenes y los MP3.
