#!/usr/bin/env python3
"""Las imagenes fijas de XVM, dibujadas desde la ROM con tools/formatos.py: fases, enemigos, objetivos y letras.

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import PALETA  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

FONDO = (112, 116, 124)                            # un gris que no usa ningun sprite
GRIS = (70, 74, 82)


def pinta8(im, x, y, pat, col, bajo=(0, 0, 0)):
    for f in range(8):
        t, r = col[f] >> 4, col[f] & 15
        for b in range(8):
            c = t if pat[f] & (0x80 >> b) else r
            im.putpixel((x + b, y + f), PALETA[c] if c else bajo)


def pinta_sprite(im, x, y, dib, color, zoom=1):
    for q in range(4):
        for f in range(8):
            b8 = dib[8 * q + f]
            for b in range(8):
                if b8 & (0x80 >> b):
                    px, py = x + zoom * (8 * (q // 2) + b), y + zoom * (8 * (q % 2) + f)
                    for i in range(zoom):
                        for j in range(zoom):
                            if 0 <= px + i < im.width and 0 <= py + j < im.height:
                                im.putpixel((px + i, py + j), PALETA[color])


def fase(k, enemigos=True):
    """La fase k (0-2) entera; con enemigos, cada uno en la fila y la columna por donde entra."""
    filas, _ = F.fase(k)
    n = len(filas)
    cache = {}
    im = Image.new("RGB", (8 * F.ANCHO, 8 * n))
    for i, (_, ln, _) in enumerate(filas):
        for c, v in enumerate(ln):
            if v not in cache:
                q = Image.new("RGB", (8, 8))
                pinta8(q, 0, 0, *F.casilla(v))
                cache[v] = q
            im.paste(cache[v], (8 * c, 8 * (n - 1 - i)))
    if enemigos:
        for i, (_, _, suc) in enumerate(filas):
            for s in suc:
                if s[0] == "aire":
                    _, _, color, dib = F.aire(s[1])
                    pinta_sprite(im, s[2], 8 * (n - 1 - i) - 4, F.sprite(dib[0], k), color)
    return im


def tira(im):
    """La fase cortada en cuatro columnas, de izquierda a derecha y de abajo arriba, para verla de una vez."""
    n, alto = 4, -(-im.height // 32)
    out = Image.new("RGB", (n * (im.width + 8) - 8, 8 * alto), (24, 26, 30))
    for k in range(n):
        y1 = im.height - k * 8 * alto
        t = im.crop((0, max(0, y1 - 8 * alto), im.width, y1))
        out.paste(t, (k * (im.width + 8), 8 * alto - t.height))
    return out


def fila_sprites(lista, zoom=2, fondo=FONDO):
    """[(dibujo de 32 bytes, color)] en fila."""
    im = Image.new("RGB", (len(lista) * 20 * zoom + 4 * zoom, 24 * zoom), fondo)
    for i, (d, c) in enumerate(lista):
        pinta_sprite(im, (4 + 20 * i) * zoom, 4 * zoom, d, c, zoom)
    return im


def objetivo(t, dibujo, zoom=3):
    im = Image.new("RGB", (16, 16))
    for q in range(4):
        pinta8(im, 8 * (q & 1), 8 if q < 2 else 0, *F.pieza(t, dibujo, q))
    return im.resize((16 * zoom, 16 * zoom), Image.NEAREST)


def objetivos(t, zoom=3):
    n = {0: 3, 1: 8, 2: 5, 3: 8}[t]
    im = Image.new("RGB", (n * 20 * zoom + 4 * zoom, 24 * zoom), GRIS)
    for k in range(n):
        im.paste(objetivo(t, k, zoom), ((4 + 20 * k) * zoom, 4 * zoom))
    return im


def escombros(zoom=3):
    im = Image.new("RGB", (16, 16))
    for q in range(4):
        pinta8(im, 8 * (q & 1), 8 if q < 2 else 0, F.ROM.m(0xBACF + 8 * q, 8), bytes([0xE8]) * 8)
    return im.resize((16 * zoom, 16 * zoom), Image.NEAREST)


def caracteres(lista, por_fila=16, zoom=3):
    n = -(-len(lista) // por_fila)
    im = Image.new("RGB", (por_fila * 10 + 2, n * 10 + 2), GRIS)
    for i, (p, c) in enumerate(lista):
        pinta8(im, 2 + 10 * (i % por_fila), 2 + 10 * (i // por_fila), p, c)
    return im.resize((im.width * zoom, im.height * zoom), Image.NEAREST)


def nave(zoom=4):
    im = Image.new("RGB", (24 * zoom, 24 * zoom), FONDO)
    pinta_sprite(im, 4 * zoom, 4 * zoom, F.sprite(4), 15, zoom)
    pinta_sprite(im, 4 * zoom, 4 * zoom, F.sprite(0), 14, zoom)
    return im


def main(sal):
    os.makedirs(sal, exist_ok=True)

    def g(im, n):
        im.save(os.path.join(sal, n + ".png"), optimize=True)
    for k in range(3):
        im = fase(k)
        g(im, "fase_%d" % (k + 1))
        g(tira(im), "fase_%d_tira" % (k + 1))
        g(fase(k, False), "fase_%d_mapa" % (k + 1))
    for t in range(1, F.TIPOS_AIRE + 1):
        _, _, color, dib = F.aire(t)
        f = next((k for k in range(3) if t in F.tipos_de_fase(k)), None)
        if f is None:                              # los disparos: en la fase de quien los suelta
            quien = [a for a, b in F.SUELTA.items() if b == t]
            f = next((k for k in range(3) for q in quien if q in F.tipos_de_fase(k)), 0)
        vistos = list(dict.fromkeys(dib))
        g(fila_sprites([(F.sprite(d, f), color) for d in vistos], 3), "aire_%02x" % t)
    for t in range(4):
        g(objetivos(t), "tierra_%d" % t)
    g(escombros(), "escombros")
    g(nave(), "nave")
    g(fila_sprites([(F.sprite(8), 15), (F.sprite(0x0C), 7)], 3), "disparos")
    for k in range(4):
        g(fila_sprites([(F.sprite(0x10 + 4 * k), 13)], 3), "premio_%d" % (k + 1))
    g(fila_sprites([(F.sprite(0x20 + 4 * k), 15) for k in range(4)], 3), "explosion")
    g(fila_sprites([(F.sprite(0xE8 + 4 * k), 15) for k in range(5)], 3), "bomba")
    g(fila_sprites([(F.sprite(0xFC), 15)], 3), "mira")
    g(caracteres([F.fondo(c) for c in range(0x80, 0xE0)]), "fondo")
    g(caracteres([(F.ROM.m(0xBAEF + 8 * c, 8), bytes([0xF0]) * 8) for c in range(48)]), "letras")
    col = F.descomprime(0xBE2F)
    g(caracteres([(F.ROM.m(0xBC8F + 8 * c, 8), col[8 * c:8 * c + 8]) for c in range(52)]), "titulo_letras")
    print(len(os.listdir(sal)), "ficheros;", len(col), "colores del titulo")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "docs/imagenes")
