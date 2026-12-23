#!/usr/bin/env python3
"""Los datos de XVM, leidos de la ROM: fases, objetivos de tierra, enemigos del aire, caracteres y sonidos.

Cada funcion cita la rutina del cartucho que lee lo mismo. Nada de aqui ejecuta el juego.
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FASES = (0x824C, 0x9284, 0xA691)          # 0x4A22, 0x4D8E y 0x4DF3
FIN_FASES = (0x9284, 0xA691, 0xB8A2)
ANCHO = 22
TIPOS_AIRE = 33


class Rom:
    def __init__(self):
        r = os.path.join(RAIZ, "xvm.rom")
        if not os.path.exists(r):         # un clon del repositorio: el binario de `make verify` es igual
            r = os.path.join(RAIZ, "work", "xvm.bin")
        with open(r, "rb") as f:
            self.b = f.read()

    def m(self, a, n=1):
        return self.b[a - 0x4000:a - 0x4000 + n]

    def c(self, a):
        return self.b[a - 0x4000]

    def w(self, a):
        return self.c(a) | self.c(a + 1) << 8


ROM = Rom()


def fila(p, linea):
    """0x450D: una fila del mapa sobre `linea` (la anterior, que se conserva donde no se escribe).

    Devuelve (siguiente puntero, sucesos, fin). Los sucesos: ("aire", tipo, x), ("premio", tipo, y, x),
    ("tierra", tipo, columna), ("guarda", puntero).
    """
    c, suc = 0, []
    while True:
        v = ROM.c(p)
        p += 1
        if v == 0:
            c = c                         # vuelve al principio sin tocar la columna de la linea
            continue
        if v in (2, 7):
            break
        if v == 1:                        # 0x46F9: repetir
            d, n = ROM.c(p), ROM.c(p + 1)
            p += 2
            linea[c:c + n] = [d] * n
            c += n
        elif v == 3:
            suc.append(("guarda", p))
        elif v == 4:                      # 0x4710: un enemigo por arriba
            suc.append(("aire", ROM.c(p), ROM.c(p + 1)))
            p += 2
        elif v == 5:                      # 0x4748: un premio
            suc.append(("premio", ROM.c(p), ROM.c(p + 1), ROM.c(p + 2)))
            p += 3
        elif v == 6:                      # saltar a una columna
            c = ROM.c(p)
            p += 1
        elif 0x10 <= v < 0x20:            # 0x462E: la mitad de abajo de un objetivo, y su columna derecha
            suc.append(("tierra", v - 0x10, c))
            linea[c:c + 2] = [("t", v - 0x10, 0), ("t", v - 0x10, 1)]
            c += 2
            p += 1
        elif 0x30 <= v < 0x40:            # 0x4691: la mitad de arriba
            linea[c:c + 2] = [("t", v - 0x30, 2), ("t", v - 0x30, 3)]
            c += 2
            p += 1
        else:
            linea[c] = v
            c += 1
        if c >= ANCHO:
            break
    return p, suc, ROM.c(p) == 0


def fase(k):
    """Las filas de una fase, de abajo (la primera que se lee) a arriba."""
    linea, p, out = [0x82] * ANCHO, FASES[k], []
    while True:
        dir_, (p, suc, fin) = p, fila(p, linea)
        out.append((dir_, list(linea), suc))
        if fin:
            return out, p


def aire(t):
    """El tipo t (1-33): (rutina, puntos, color, [dibujos])."""
    a = 0x5CBB + 4 * (t - 1)
    d = ROM.w(a + 2)
    fin = min([ROM.w(0x5CBD + 4 * k) for k in range(TIPOS_AIRE) if ROM.w(0x5CBD + 4 * k) > d] + [0x5DE3])
    return ROM.w(a), ROM.c(d) * 100, ROM.c(d + 1), list(ROM.m(d + 2, fin - d - 2))


def tierra(t):
    """El objetivo t (0-3): (color, cuadros por paso, dibujos, rutina, graficos)."""
    d = ROM.w(0x58CD + 2 * t)
    pasos, k = [], d + 1
    while ROM.c(k) != 0xFF:
        pasos.append(ROM.c(k))
        k += 1
    return ROM.c(0x58D5 + t), ROM.c(d), pasos, ROM.w(0x58FC + 2 * t), ROM.w(0xB8C7 + 2 * t)


def descomprime(p):
    """0x5334: un byte tal cual, 1 + valor + cuantos para repetir, 0 para acabar."""
    out = bytearray()
    while ROM.c(p):
        if ROM.c(p) == 1:
            out += bytes([ROM.c(p + 1)]) * ROM.c(p + 2)
            p += 3
        else:
            out.append(ROM.c(p))
            p += 1
    return bytes(out)


def fondo(c):
    """El caracter c (0x80 en adelante) del fondo: (8 bytes de patron, 8 de color). 0x5362 y 0x5382."""
    col = descomprime(0x81DC)
    k = 8 * (c - 0x80)
    return ROM.m(0x7EDC + k, 8), col[k:k + 8].ljust(8, b"\0")


def pieza(t, dibujo, cuarto):
    """Un cuarto (0-1 abajo, 2-3 arriba) de un objetivo de tierra: patron y color. 0x5723 y 0x45D1."""
    a = ROM.w(0xB8C7 + 2 * t) + 32 * dibujo + 8 * cuarto
    return ROM.m(a, 8), bytes([ROM.c(0x58D5 + t)]) * 8


def casilla(v):
    """Lo que hay en una casilla de `fila`: un caracter del fondo o un cuarto de un objetivo."""
    return pieza(v[1], 0, v[2]) if isinstance(v, tuple) else fondo(v)


def sprite(n, f=0):
    """Los 32 bytes del dibujo n (el numero que va en la ficha) en la fase f (0-2). 0x4A37, 0x4A43 y 0x4CEB."""
    if n >= 0xE8:
        a = 0x6826 + 8 * (n - 0xE8)
    elif n >= 0x80:
        a = ROM.w(0x4D0A + 2 * f) + 8 * (n - 0x80)
    else:
        a = 0x6426 + 8 * n
    return ROM.m(a, 32)


# tipos que ponen los mapas y tipos que sueltan otros
SUELTA = {0x02: 0x13, 0x07: 0x16, 0x08: 0x17, 0x0C: 0x17, 0x0D: 0x17, 0x0E: 0x18, 0x10: 0x19, 0x1A: 0x13, 0x1B: 0x13,
          0x1D: 0x21, 0x1E: 0x13, 0x1F: 0x17, 0x20: 0x17}
EFECTOS = ("premio", "tic", "derribo", "tecla", "bomba", "explosion", "disparo", "laser")
MUSICAS = ("empezar", "nombre", "game_over", "pausa", "muerte", "fase", "final_de_fase")


def tipos_de_fase(f):
    """Los tipos del aire que pone el mapa de la fase f, con cuantos."""
    out = {}
    for _, _, suc in fase(f)[0]:
        for s in suc:
            if s[0] == "aire":
                out[s[1]] = out.get(s[1], 0) + 1
    return dict(sorted(out.items()))


def textos():
    """[(direccion, texto)]: lo que va detras de cada `call` a las rutinas de escribir (0x4164, 0x4177, 0x41F4 y 0x4203).

    / es el cambio de linea (0x0D); la _ y el ^ son una estrella y una bola en las letras del cartucho.
    """
    out = []
    for i in range(0x4900, 0x5480):
        if ROM.c(i) == 0xCD and ROM.w(i + 1) in (0x4164, 0x4177, 0x41F4, 0x4203):
            p = i + 3 + (4 if ROM.w(i + 1) == 0x4177 else 0)
            q = p
            while ROM.c(q):
                q += 1
            t = "".join("/" if c == 13 else chr(c) for c in ROM.m(p, q - p)).replace("_", "*").replace("^", "*")
            t = " ".join(t.replace("//", "/").split()).replace(" /", " / ").replace("/ ", " / ")
            t = " ".join(t.split()).strip("/ ")
            if t:
                out.append((p, t))
    return out


def traducciones():
    """tools/traducciones.tsv: {direccion: (original, castellano, ingles)}."""
    with open(os.path.join(RAIZ, "tools", "traducciones.tsv"), encoding="utf-8") as f:
        filas = [ln.rstrip("\n").split("\t") for ln in f if ln.strip()]
    return {int(a, 16): (o, es, en) for a, o, es, en in filas}


if __name__ == "__main__":
    from collections import Counter
    for k in range(3):
        f, p = fase(k)
        ai, ti, pr = Counter(), Counter(), []
        for n, (a, ln, suc) in enumerate(f):
            for s in suc:
                if s[0] == "aire":
                    ai[s[1]] += 1
                elif s[0] == "tierra":
                    ti[s[1]] += 1
                else:
                    pr.append((n, s))
        print("fase", k + 1, len(f), "filas, acaba en", hex(p), "aire", dict(sorted(ai.items())), "tierra", dict(ti))
        print("   ", [(n, s[0], hex(s[1])) + s[2:] for n, s in pr])
    for t in range(1, 34):
        r, pt, col, dib = aire(t)
        print("aire %02X rutina %04X puntos %d color %d dibujos %s" % (t, r, pt, col, bytes(dib).hex(" ")))
    for t in range(4):
        print("tierra", t, [x if isinstance(x, list) else hex(x) for x in tierra(t)])
