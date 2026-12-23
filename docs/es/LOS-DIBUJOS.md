# Los dibujos

Todo está dibujado desde los bytes de la ROM. Los enemigos y los objetivos tienen [su página](LOS-ENEMIGOS.html); las fases, [la suya](LAS-FASES.html).

## La nave y las armas

| | |
|---|---|
| La nave, dos sprites encima uno de otro: gris y blanco. Al coger un premio, el blanco parpadea en rojo | ![la nave](../imagenes/nave.png) |
| El disparo y el láser | ![los disparos](../imagenes/disparos.png) |
| La bomba, cada vez más pequeña según cae | ![la bomba](../imagenes/bomba.png) |
| La mira | ![la mira](../imagenes/mira.png) |
| La explosión, la misma para la nave, los enemigos y la bomba | ![la explosión](../imagenes/explosion.png) |

## El terreno

Las tres fases están hechas con estos 96 caracteres de 8 x 8, cada uno con sus colores (0x7EDC y 0x81DC).

![el terreno](../imagenes/fondo.png)

## Las letras

Hay 48. Entre las cifras y la A van seis trozos de marco, para las ventanas, y el signo del copyright. Al escribir el nombre se saltan los trozos de marco, pero no los signos del final: se puede firmar con una estrella.

![las letras](../imagenes/letras.png)

## El título

![el título](../imagenes/titulo.png)

Tiene sus propios caracteres. Los trozos con el borde inclinado son de caracteres; las puntas rojas, ocho sprites (0xBE41).

![los caracteres del título](../imagenes/titulo_letras.png)
